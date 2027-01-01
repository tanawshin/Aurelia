import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:marginalia/core/database/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Notes,
    NoteVersions,
    Annotations,
    NoteLinks,
    Notebooks,
    ScannedPages,
    TextBlocks,
    Attachments,
    EchoSchedule,
    DraftRecovery,
    CustomThemes,
    UserPreferences,
    NoteAppearances,
    NoteTypographies,
    WallpaperPresets,
    WallpaperProjects,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  factory AppDatabase.fromFile(File file) {
    return AppDatabase(NativeDatabase.createInBackground(file));
  }

  factory AppDatabase.inMemory() {
    return AppDatabase(NativeDatabase.memory());
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _createIndexesAndFts();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(noteAppearances);
            await m.createTable(noteTypographies);
            await m.createTable(wallpaperPresets);
          }
          if (from < 3) {
            await m.createTable(wallpaperProjects);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          await customStatement('PRAGMA journal_mode = WAL');
        },
      );

  Future<void> _createIndexesAndFts() async {
    // Performance indexes
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_notes_updated ON notes(updated_at DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_notes_fragment ON notes(is_fragment, updated_at DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_note_versions_note ON note_versions(note_id, created_at DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_annotations_note ON annotations(note_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_note_links_source ON note_links(source_note_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_note_links_target ON note_links(target_note_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_scanned_pages_notebook ON scanned_pages(notebook_id, page_number)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_text_blocks_page ON text_blocks(scanned_page_id, order_index)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_attachments_note ON attachments(note_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_echo_schedule_trigger ON echo_schedule(trigger_at, is_completed)',
    );

    // SQLite FTS5 virtual table for fast local full-text search
    await customStatement('''
      CREATE VIRTUAL TABLE IF NOT EXISTS marginalia_fts USING fts5(
        entity_id UNINDEXED,
        entity_type UNINDEXED,
        title,
        body,
        tokenize = 'unicode61'
      )
    ''');
  }

  /// Runs SQLite PRAGMA integrity_check and returns true if the database is healthy.
  Future<bool> checkIntegrity() async {
    final rows = await customSelect('PRAGMA integrity_check').get();
    if (rows.isEmpty) return false;
    return rows.first.data.values.first?.toString().toLowerCase() == 'ok';
  }

  /// Upserts an entity into the FTS5 index.
  Future<void> upsertFts({
    required String entityId,
    required String entityType,
    required String title,
    required String body,
  }) async {
    await transaction(() async {
      await customStatement(
        'DELETE FROM marginalia_fts WHERE entity_id = ? AND entity_type = ?',
        [entityId, entityType],
      );
      await customStatement(
        'INSERT INTO marginalia_fts (entity_id, entity_type, title, body) VALUES (?, ?, ?, ?)',
        [entityId, entityType, title, body],
      );
    });
  }

  /// Removes an entity from the FTS5 index.
  Future<void> deleteFts({
    required String entityId,
    required String entityType,
  }) async {
    await customStatement(
      'DELETE FROM marginalia_fts WHERE entity_id = ? AND entity_type = ?',
      [entityId, entityType],
    );
  }

  /// Full-text search across notes, fragments, annotations, scanned pages, and notebooks.
  Future<List<FtsSearchResult>> searchFts(String rawQuery, {int limit = 50}) async {
    final sanitized = _sanitizeFtsQuery(rawQuery);
    if (sanitized.isEmpty) return [];

    final rows = await customSelect(
      '''
      SELECT entity_id, entity_type, title,
             snippet(marginalia_fts, 3, '«', '»', '…', 18) AS snippet,
             bm25(marginalia_fts) AS rank
      FROM marginalia_fts
      WHERE marginalia_fts MATCH ?
      ORDER BY rank
      LIMIT ?
      ''',
      variables: [Variable.withString(sanitized), Variable.withInt(limit)],
    ).get();

    return rows
        .map(
          (r) => FtsSearchResult(
            entityId: r.read<String>('entity_id'),
            entityType: r.read<String>('entity_type'),
            title: r.read<String>('title'),
            snippet: r.read<String>('snippet'),
            rank: r.read<double>('rank'),
          ),
        )
        .toList();
  }

  /// Rebuilds the entire FTS5 index from all local tables.
  Future<void> rebuildFtsIndex() async {
    await transaction(() async {
      await customStatement('DELETE FROM marginalia_fts');

      final allNotes = await select(notes).get();
      for (final n in allNotes) {
        await customStatement(
          'INSERT INTO marginalia_fts (entity_id, entity_type, title, body) VALUES (?, ?, ?, ?)',
          [n.id, n.isFragment ? 'fragment' : 'note', n.title, n.content],
        );
      }

      final allAnnotations = await select(annotations).get();
      for (final a in allAnnotations) {
        await customStatement(
          'INSERT INTO marginalia_fts (entity_id, entity_type, title, body) VALUES (?, ?, ?, ?)',
          [a.noteId, 'annotation', a.quoteText, a.commentText],
        );
      }

      final allPages = await select(scannedPages).get();
      for (final p in allPages) {
        await customStatement(
          'INSERT INTO marginalia_fts (entity_id, entity_type, title, body) VALUES (?, ?, ?, ?)',
          [p.id, 'scanned_page', 'Scanned Page ${p.pageNumber}', p.extractedText],
        );
      }

      final allNotebooks = await select(notebooks).get();
      for (final nb in allNotebooks) {
        await customStatement(
          'INSERT INTO marginalia_fts (entity_id, entity_type, title, body) VALUES (?, ?, ?, ?)',
          [nb.id, 'notebook', nb.name, nb.description],
        );
      }
    });
  }

  String _sanitizeFtsQuery(String input) {
    final cleaned = input
        .replaceAll(RegExp(r'["*^{}()\[\]:]'), ' ')
        .trim();
    if (cleaned.isEmpty) return '';
    final tokens = cleaned.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    return tokens.map((t) => '"$t"*').join(' ');
  }

  // --- User Preferences ---

  Future<String?> getPreference(String key) async {
    final row = await (select(userPreferences)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setPreference(String key, String value) async {
    await into(userPreferences).insertOnConflictUpdate(
      UserPreferencesCompanion.insert(
        key: key,
        value: value,
        updatedAt: DateTime.now(),
      ),
    );
  }
}

class FtsSearchResult {
  const FtsSearchResult({
    required this.entityId,
    required this.entityType,
    required this.title,
    required this.snippet,
    required this.rank,
  });

  final String entityId;
  final String entityType;
  final String title;
  final String snippet;
  final double rank;
}
