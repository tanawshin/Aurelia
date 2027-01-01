import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class AttachmentsRepository {
  AttachmentsRepository(this._db, this._storage);

  final AppDatabase _db;
  final MarginaliaStorage _storage;
  static const _uuid = Uuid();

  Stream<List<Attachment>> watchAttachmentsForNote(String noteId) {
    return (_db.select(_db.attachments)
          ..where((t) => t.noteId.equals(noteId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// Stores an image or document in local application-private storage and links it to a note.
  Future<Attachment> attachFileToNote({
    required String noteId,
    required File sourceFile,
    String mimeType = 'image/jpeg',
    String caption = '',
  }) async {
    final id = _uuid.v4();
    final ext = p.extension(sourceFile.path).isEmpty ? '.jpg' : p.extension(sourceFile.path);
    final originalName = p.basename(sourceFile.path);
    final isImage = mimeType.startsWith('image/');
    final targetDir = isImage ? _storage.imagesDir : _storage.attachmentsDir;
    final storedPath = await _storage.storeFile(
      source: sourceFile,
      targetDir: targetDir,
      targetFileName: '$id$ext',
    );
    final sizeBytes = await File(storedPath).length();

    await _db.into(_db.attachments).insert(
          AttachmentsCompanion.insert(
            id: id,
            noteId: noteId,
            filePath: storedPath,
            originalName: originalName,
            mimeType: Value(mimeType),
            sizeBytes: Value(sizeBytes),
            caption: Value(caption),
            createdAt: DateTime.now(),
          ),
        );

    return (_db.select(_db.attachments)..where((t) => t.id.equals(id))).getSingle();
  }

  /// Copies a custom cover or background image into local images/ storage.
  Future<String> storeCustomImage(File sourceFile, {String prefix = 'custom'}) async {
    final id = _uuid.v4();
    final ext = p.extension(sourceFile.path).isEmpty ? '.jpg' : p.extension(sourceFile.path);
    return _storage.storeFile(
      source: sourceFile,
      targetDir: _storage.imagesDir,
      targetFileName: '${prefix}_$id$ext',
    );
  }

  /// Removes attachment record from a note without affecting note content.
  Future<void> removeAttachment(String attachmentId) async {
    await (_db.delete(_db.attachments)..where((t) => t.id.equals(attachmentId))).go();
  }
}

final attachmentsRepositoryProvider = Provider<AttachmentsRepository>((ref) {
  return AttachmentsRepository(
    ref.watch(databaseProvider),
    ref.watch(storageProvider),
  );
});
