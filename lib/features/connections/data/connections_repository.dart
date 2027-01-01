import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/providers.dart';
import 'package:uuid/uuid.dart';

class LinkedNoteEntry {
  const LinkedNoteEntry({
    required this.link,
    required this.note,
    required this.isBacklink,
  });

  final NoteLink link;
  final Note note;
  final bool isBacklink;
}

class ConnectionsRepository {
  ConnectionsRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  /// Manually connects two notes (confirmed link, never auto-confirmed).
  Future<void> linkNotes({
    required String sourceNoteId,
    required String targetNoteId,
    String label = '',
    bool isSuggested = false,
  }) async {
    if (sourceNoteId == targetNoteId) return;
    final existing = await (_db.select(_db.noteLinks)
          ..where(
            (t) =>
                (t.sourceNoteId.equals(sourceNoteId) &
                    t.targetNoteId.equals(targetNoteId)) |
                (t.sourceNoteId.equals(targetNoteId) &
                    t.targetNoteId.equals(sourceNoteId)),
          ))
        .getSingleOrNull();
    if (existing != null) {
      if (existing.isSuggested && !isSuggested) {
        await approveSuggestion(existing.id);
      }
      return;
    }

    await _db.into(_db.noteLinks).insert(
          NoteLinksCompanion.insert(
            id: _uuid.v4(),
            sourceNoteId: sourceNoteId,
            targetNoteId: targetNoteId,
            label: Value(label),
            isSuggested: Value(isSuggested),
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<void> approveSuggestion(String linkId) async {
    await (_db.update(_db.noteLinks)..where((t) => t.id.equals(linkId)))
        .write(const NoteLinksCompanion(isSuggested: Value(false)));
  }

  Future<void> deleteLink(String linkId) async {
    await (_db.delete(_db.noteLinks)..where((t) => t.id.equals(linkId))).go();
  }

  Stream<List<NoteLink>> watchAllConfirmedLinks() {
    return (_db.select(_db.noteLinks)
          ..where((t) => t.isSuggested.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Stream<List<NoteLink>> watchSuggestedLinks() {
    return (_db.select(_db.noteLinks)
          ..where((t) => t.isSuggested.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// Watches both outgoing links and backlinks for a given note.
  Stream<List<LinkedNoteEntry>> watchConnectionsForNote(String noteId) {
    final linksStream = (_db.select(_db.noteLinks)
          ..where(
            (t) =>
                t.isSuggested.equals(false) &
                (t.sourceNoteId.equals(noteId) | t.targetNoteId.equals(noteId)),
          ))
        .watch();

    return linksStream.asyncMap((links) async {
      final results = <LinkedNoteEntry>[];
      for (final link in links) {
        final isBacklink = link.targetNoteId == noteId;
        final otherId = isBacklink ? link.sourceNoteId : link.targetNoteId;
        final otherNote = await (_db.select(_db.notes)
              ..where((t) => t.id.equals(otherId)))
            .getSingleOrNull();
        if (otherNote != null) {
          results.add(
            LinkedNoteEntry(link: link, note: otherNote, isBacklink: isBacklink),
          );
        }
      }
      return results;
    });
  }

  /// Computes local-only connection suggestions based on shared significant words.
  /// Never creates permanent links automatically.
  Future<List<({Note a, Note b, List<String> sharedTerms})>>
      computeLocalSuggestions({int limit = 5}) async {
    final allNotes = await (_db.select(_db.notes)
          ..where((t) => t.isArchived.equals(false)))
        .get();
    if (allNotes.length < 2) return [];

    final existingLinks = await _db.select(_db.noteLinks).get();
    final linkedPairs = <String>{};
    for (final l in existingLinks) {
      linkedPairs.add('${l.sourceNoteId}|${l.targetNoteId}');
      linkedPairs.add('${l.targetNoteId}|${l.sourceNoteId}');
    }

    final tokenMap = <String, Set<String>>{};
    for (final n in allNotes) {
      tokenMap[n.id] = _extractSignificantTerms('${n.title} ${n.content}');
    }

    final suggestions = <({Note a, Note b, List<String> sharedTerms})>[];
    for (var i = 0; i < allNotes.length; i++) {
      for (var j = i + 1; j < allNotes.length; j++) {
        final a = allNotes[i];
        final b = allNotes[j];
        if (linkedPairs.contains('${a.id}|${b.id}')) continue;
        final shared = tokenMap[a.id]!.intersection(tokenMap[b.id]!);
        if (shared.length >= 2) {
          suggestions.add((
            a: a,
            b: b,
            sharedTerms: shared.take(4).toList(),
          ));
        }
      }
    }

    suggestions.sort((x, y) => y.sharedTerms.length.compareTo(x.sharedTerms.length));
    return suggestions.take(limit).toList();
  }

  Set<String> _extractSignificantTerms(String text) {
    const stopWords = {
      'the', 'and', 'for', 'that', 'with', 'this', 'from', 'have', 'were',
      'they', 'their', 'about', 'would', 'there', 'which', 'when', 'what',
      'your', 'into', 'some', 'could', 'other', 'than', 'then', 'them',
      'these', 'only', 'just', 'like', 'more', 'been', 'also', 'very',
    };
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 5 && !stopWords.contains(w))
        .toSet();
  }

  // --- Annotations ---

  Stream<List<Annotation>> watchAnnotationsForNote(String noteId) {
    return (_db.select(_db.annotations)
          ..where((t) => t.noteId.equals(noteId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<Annotation> addAnnotation({
    required String noteId,
    required String commentText,
    String quoteText = '',
    int startOffset = 0,
    int endOffset = 0,
  }) async {
    final now = DateTime.now();
    final id = _uuid.v4();
    await _db.transaction(() async {
      await _db.into(_db.annotations).insert(
            AnnotationsCompanion.insert(
              id: id,
              noteId: noteId,
              quoteText: Value(quoteText),
              commentText: commentText,
              startOffset: Value(startOffset),
              endOffset: Value(endOffset),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _db.upsertFts(
        entityId: noteId,
        entityType: 'annotation',
        title: quoteText,
        body: commentText,
      );
    });
    return (_db.select(_db.annotations)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> deleteAnnotation(String annotationId) async {
    await (_db.delete(_db.annotations)..where((t) => t.id.equals(annotationId))).go();
  }

  /// Converts an annotation into an independent note and links it to the source note.
  Future<Note> convertAnnotationToNote(Annotation annotation) async {
    final now = DateTime.now();
    final newNoteId = _uuid.v4();
    final title = annotation.quoteText.trim().isNotEmpty
        ? annotation.quoteText.trim().substring(
            0,
            annotation.quoteText.trim().length.clamp(0, 60),
          )
        : 'Annotation Note';
    final body = annotation.quoteText.trim().isNotEmpty
        ? '> ${annotation.quoteText.trim()}\n\n${annotation.commentText}'
        : annotation.commentText;

    await _db.transaction(() async {
      await _db.into(_db.notes).insert(
            NotesCompanion.insert(
              id: newNoteId,
              title: Value(title),
              content: Value(body),
              createdAt: now,
              updatedAt: now,
              lastOpenedAt: now,
            ),
          );
      await _db.upsertFts(
        entityId: newNoteId,
        entityType: 'note',
        title: title,
        body: body,
      );
      await (_db.update(_db.annotations)..where((t) => t.id.equals(annotation.id)))
          .write(AnnotationsCompanion(convertedNoteId: Value(newNoteId)));
      await _db.into(_db.noteLinks).insert(
            NoteLinksCompanion.insert(
              id: _uuid.v4(),
              sourceNoteId: annotation.noteId,
              targetNoteId: newNoteId,
              label: const Value('annotation'),
              isSuggested: const Value(false),
              createdAt: now,
            ),
          );
    });

    return (_db.select(_db.notes)..where((t) => t.id.equals(newNoteId))).getSingle();
  }
}

final connectionsRepositoryProvider = Provider<ConnectionsRepository>((ref) {
  return ConnectionsRepository(ref.watch(databaseProvider));
});

final allConfirmedLinksProvider = StreamProvider<List<NoteLink>>((ref) {
  return ref.watch(connectionsRepositoryProvider).watchAllConfirmedLinks();
});
