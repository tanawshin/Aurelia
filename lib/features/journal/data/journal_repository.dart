import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/providers.dart';
import 'package:uuid/uuid.dart';

class JournalRepository {
  JournalRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  Stream<List<Note>> watchAllNotes({bool? onlyFragments}) {
    final query = _db.select(_db.notes)
      ..where((t) => t.isArchived.equals(false));
    if (onlyFragments != null) {
      query.where((t) => t.isFragment.equals(onlyFragments));
    }
    query.orderBy([
      (t) => OrderingTerm.desc(t.isPinned),
      (t) => OrderingTerm.desc(t.updatedAt),
    ]);
    return query.watch();
  }

  Stream<List<Note>> watchRecentNotes({int limit = 5}) {
    return (_db.select(_db.notes)
          ..where((t) => t.isArchived.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
          ..limit(limit))
        .watch();
  }

  Future<Note?> getNoteById(String id) {
    return (_db.select(_db.notes)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<Note> createNote({
    String title = '',
    String content = '',
    bool isFragment = false,
    String? notebookId,
  }) async {
    final now = DateTime.now();
    final id = _uuid.v4();
    final companion = NotesCompanion.insert(
      id: id,
      title: Value(title),
      content: Value(content),
      isFragment: Value(isFragment),
      notebookId: Value(notebookId),
      createdAt: now,
      updatedAt: now,
      lastOpenedAt: now,
    );

    await _db.transaction(() async {
      await _db.into(_db.notes).insert(companion);
      await _db.upsertFts(
        entityId: id,
        entityType: isFragment ? 'fragment' : 'note',
        title: title,
        body: content,
      );
    });

    return (await getNoteById(id))!;
  }

  /// Persists note edits inside a SQLite transaction, updates FTS5,
  /// and creates a revision checkpoint when meaningful changes occur.
  Future<void> saveNoteTransactional({
    required String noteId,
    required String title,
    required String content,
    required int cursorOffset,
    required double scrollOffset,
    bool forceCheckpoint = false,
  }) async {
    final now = DateTime.now();

    await _db.transaction(() async {
      final existing = await getNoteById(noteId);
      if (existing == null) return;

      await (_db.update(_db.notes)..where((t) => t.id.equals(noteId))).write(
        NotesCompanion(
          title: Value(title),
          content: Value(content),
          cursorOffset: Value(cursorOffset),
          scrollOffset: Value(scrollOffset),
          updatedAt: Value(now),
          lastOpenedAt: Value(now),
        ),
      );

      await _db.upsertFts(
        entityId: noteId,
        entityType: existing.isFragment ? 'fragment' : 'note',
        title: title,
        body: content,
      );

      // Clear crash-recovery draft once committed cleanly
      await (_db.delete(_db.draftRecovery)..where((t) => t.noteId.equals(noteId))).go();

      // Sensible revision checkpointing: avoid duplicating on every keystroke
      final latestVersion = await (_db.select(_db.noteVersions)
            ..where((t) => t.noteId.equals(noteId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(1))
          .getSingleOrNull();

      final charDelta = latestVersion == null
          ? content.length
          : (content.length - latestVersion.content.length).abs() +
              (title != latestVersion.title ? 20 : 0);
      final timeDelta = latestVersion == null
          ? const Duration(hours: 1)
          : now.difference(latestVersion.createdAt);

      final shouldCheckpoint = forceCheckpoint ||
          (content.trim().isNotEmpty &&
              (latestVersion == null ||
                  charDelta >= 40 ||
                  (timeDelta >= const Duration(minutes: 5) &&
                      (content != latestVersion.content || title != latestVersion.title))));

      if (shouldCheckpoint) {
        await _db.into(_db.noteVersions).insert(
              NoteVersionsCompanion.insert(
                id: _uuid.v4(),
                noteId: noteId,
                title: title,
                content: content,
                summary: Value(_buildRevisionSummary(title, content)),
                createdAt: now,
              ),
            );
      }
    });
  }

  /// Writes an immediate crash-recovery draft without touching the main note row.
  Future<void> writeDraftRecovery({
    required String noteId,
    required String title,
    required String content,
    required int cursorOffset,
    required double scrollOffset,
  }) async {
    await _db.into(_db.draftRecovery).insertOnConflictUpdate(
          DraftRecoveryCompanion.insert(
            noteId: noteId,
            title: Value(title),
            content: Value(content),
            cursorOffset: Value(cursorOffset),
            scrollOffset: Value(scrollOffset),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<DraftRecoveryData?> getDraftRecovery(String noteId) {
    return (_db.select(_db.draftRecovery)..where((t) => t.noteId.equals(noteId)))
        .getSingleOrNull();
  }

  Future<void> clearDraftRecovery(String noteId) async {
    await (_db.delete(_db.draftRecovery)..where((t) => t.noteId.equals(noteId))).go();
  }

  Future<void> togglePin(String noteId, bool isPinned) async {
    await (_db.update(_db.notes)..where((t) => t.id.equals(noteId)))
        .write(NotesCompanion(isPinned: Value(isPinned)));
  }

  Future<void> updateCoverImage(String noteId, String? imagePath) async {
    await (_db.update(_db.notes)..where((t) => t.id.equals(noteId)))
        .write(NotesCompanion(coverImagePath: Value(imagePath)));
  }

  Future<void> promoteFragmentToNote(String noteId, String title) async {
    await _db.transaction(() async {
      await (_db.update(_db.notes)..where((t) => t.id.equals(noteId))).write(
        NotesCompanion(
          isFragment: const Value(false),
          title: Value(title),
          updatedAt: Value(DateTime.now()),
        ),
      );
      final note = await getNoteById(noteId);
      if (note != null) {
        await _db.deleteFts(entityId: noteId, entityType: 'fragment');
        await _db.upsertFts(
          entityId: noteId,
          entityType: 'note',
          title: note.title,
          body: note.content,
        );
      }
    });
  }

  Future<void> deleteNote(String noteId) async {
    await _db.transaction(() async {
      final existing = await getNoteById(noteId);
      await (_db.delete(_db.notes)..where((t) => t.id.equals(noteId))).go();
      await (_db.delete(_db.draftRecovery)..where((t) => t.noteId.equals(noteId))).go();
      if (existing != null) {
        await _db.deleteFts(
          entityId: noteId,
          entityType: existing.isFragment ? 'fragment' : 'note',
        );
      }
    });
  }

  Future<void> markOpened(String noteId) async {
    await (_db.update(_db.notes)..where((t) => t.id.equals(noteId)))
        .write(NotesCompanion(lastOpenedAt: Value(DateTime.now())));
  }

  // --- Revision History ---

  Stream<List<NoteVersion>> watchRevisions(String noteId) {
    return (_db.select(_db.noteVersions)
          ..where((t) => t.noteId.equals(noteId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<void> restoreRevision(String noteId, NoteVersion version) async {
    await saveNoteTransactional(
      noteId: noteId,
      title: version.title,
      content: version.content,
      cursorOffset: 0,
      scrollOffset: 0,
      forceCheckpoint: true,
    );
  }

  String _buildRevisionSummary(String title, String content) {
    final words = content.trim().isEmpty
        ? 0
        : content.trim().split(RegExp(r'\s+')).length;
    final label = title.trim().isEmpty ? 'Untitled' : title.trim();
    return '$label • $words words';
  }
}

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  return JournalRepository(ref.watch(databaseProvider));
});

final allNotesProvider = StreamProvider<List<Note>>((ref) {
  return ref.watch(journalRepositoryProvider).watchAllNotes();
});

final recentNotesProvider = StreamProvider<List<Note>>((ref) {
  return ref.watch(journalRepositoryProvider).watchRecentNotes(limit: 5);
});
