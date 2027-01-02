import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:marginalia/features/recognition/domain/local_recognition_engine.dart';
import 'package:marginalia/features/scanner/domain/page_image_processor.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class ScannerRepository {
  ScannerRepository(this._db, this._storage, this._processor, this._recognizer);

  final AppDatabase _db;
  final MarginaliaStorage _storage;
  final PageImageProcessor _processor;
  final HandwritingRecognitionEngine _recognizer;
  static const _uuid = Uuid();

  // --- Digital Notebooks ---

  Stream<List<Notebook>> watchNotebooks() {
    return (_db.select(_db.notebooks)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<Notebook> createNotebook({
    required String name,
    String description = '',
    String? coverImagePath,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    await _db.transaction(() async {
      await _db.into(_db.notebooks).insert(
            NotebooksCompanion.insert(
              id: id,
              name: name,
              description: Value(description),
              coverImagePath: Value(coverImagePath),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _db.upsertFts(
        entityId: id,
        entityType: 'notebook',
        title: name,
        body: description,
      );
    });
    return (_db.select(_db.notebooks)..where((t) => t.id.equals(id))).getSingle();
  }

  // --- Scanned Pages ---

  Stream<List<ScannedPage>> watchRecentScannedPages({int limit = 20}) {
    return (_db.select(_db.scannedPages)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .watch();
  }

  Future<ScannedPage?> getScannedPage(String id) {
    return (_db.select(_db.scannedPages)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Stream<List<TextBlock>> watchBlocksForPage(String pageId) {
    return (_db.select(_db.textBlocks)
          ..where((t) => t.scannedPageId.equals(pageId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .watch();
  }

  /// Imports or captures a page, ALWAYS preserving the original image untouched,
  /// processes a clean copy, segments content blocks, and indexes extracted text.
  Future<ScannedPage> ingestScannedPage({
    required File sourceFile,
    String? notebookId,
    PageProcessingOptions options = const PageProcessingOptions(),
    RecognitionLanguage language = RecognitionLanguage.english,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    final ext = p.extension(sourceFile.path).isEmpty ? '.jpg' : p.extension(sourceFile.path);

    // 1. Preserve original image permanently
    final originalPath = await _storage.storeFile(
      source: sourceFile,
      targetDir: _storage.scannedPagesDir,
      targetFileName: '${id}_original$ext',
    );

    // 2. Process image locally (crop, shadow reduction, contrast, sharpen)
    final processed = await _processor.processPage(File(originalPath), options: options);
    final processedPath = await _storage.writeBytesSafely(
      bytes: processed.processedBytes,
      targetDir: _storage.scannedPagesDir,
      targetFileName: '${id}_processed.jpg',
    );
    final thumbnailPath = await _storage.writeBytesSafely(
      bytes: processed.thumbnailBytes,
      targetDir: _storage.thumbnailsDir,
      targetFileName: '${id}_thumb.jpg',
    );

    // 3. Run on-device handwriting & text recognition (try enhanced copy first,
    //    then fall back to untouched original if enhancement washed out faint ink)
    var recognition = await _recognizer.recognizePage(
      File(processedPath),
      language: language,
    );
    if (!recognition.hasText) {
      final originalTry = await _recognizer.recognizePage(
        File(originalPath),
        language: language,
      );
      if (originalTry.hasText) {
        recognition = originalTry;
      }
    }

    // Determine next page number in notebook
    final existingPages = await (_db.select(_db.scannedPages)
          ..where((t) => notebookId == null
              ? t.notebookId.isNull()
              : t.notebookId.equals(notebookId)))
        .get();
    final pageNumber = existingPages.length + 1;

    await _db.transaction(() async {
      await _db.into(_db.scannedPages).insert(
            ScannedPagesCompanion.insert(
              id: id,
              notebookId: Value(notebookId),
              originalImagePath: originalPath,
              processedImagePath: Value(processedPath),
              thumbnailPath: Value(thumbnailPath),
              extractedText: Value(recognition.fullText),
              pageNumber: Value(pageNumber),
              languageCode: Value(language.code),
              createdAt: now,
              updatedAt: now,
            ),
          );

      for (var i = 0; i < recognition.blocks.length; i++) {
        final b = recognition.blocks[i];
        await _db.into(_db.textBlocks).insert(
              TextBlocksCompanion.insert(
                id: _uuid.v4(),
                scannedPageId: id,
                blockType: Value(b.blockType),
                content: Value(b.content),
                x: Value(b.x),
                y: Value(b.y),
                width: Value(b.width),
                height: Value(b.height),
                confidence: Value(b.confidence),
                orderIndex: Value(i),
              ),
            );
      }

      await _db.upsertFts(
        entityId: id,
        entityType: 'scanned_page',
        title: 'Scanned Page $pageNumber',
        body: recognition.fullText,
      );
    });

    return (await getScannedPage(id))!;
  }

  /// Updates manually corrected text for a block and keeps the parent page in sync.
  Future<void> updateBlockText(String blockId, String newContent) async {
    final block = await (_db.select(_db.textBlocks)
          ..where((t) => t.id.equals(blockId)))
        .getSingleOrNull();
    if (block == null) return;

    await _db.transaction(() async {
      await (_db.update(_db.textBlocks)..where((t) => t.id.equals(blockId)))
          .write(TextBlocksCompanion(content: Value(newContent)));

      final allBlocks = await (_db.select(_db.textBlocks)
            ..where((t) => t.scannedPageId.equals(block.scannedPageId))
            ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
          .get();
      final combined = allBlocks.map((b) => b.content).join('\n\n');

      await (_db.update(_db.scannedPages)
            ..where((t) => t.id.equals(block.scannedPageId)))
          .write(
        ScannedPagesCompanion(
          extractedText: Value(combined),
          updatedAt: Value(DateTime.now()),
        ),
      );

      final page = await getScannedPage(block.scannedPageId);
      if (page != null) {
        await _db.upsertFts(
          entityId: page.id,
          entityType: 'scanned_page',
          title: 'Scanned Page ${page.pageNumber}',
          body: combined,
        );
      }
    });
  }

  /// Converts a single text block into an independent note.
  Future<Note> convertBlockToNote(TextBlock block, {String? customTitle}) async {
    final now = DateTime.now();
    final noteId = _uuid.v4();
    final title = customTitle ??
        (block.content.trim().isEmpty
            ? 'Scanned Block'
            : block.content.trim().split('\n').first.substring(
                  0,
                  block.content.trim().split('\n').first.length.clamp(0, 50),
                ));

    await _db.transaction(() async {
      await _db.into(_db.notes).insert(
            NotesCompanion.insert(
              id: noteId,
              title: Value(title),
              content: Value(block.content),
              createdAt: now,
              updatedAt: now,
              lastOpenedAt: now,
            ),
          );
      await _db.upsertFts(
        entityId: noteId,
        entityType: 'note',
        title: title,
        body: block.content,
      );
      await (_db.update(_db.textBlocks)..where((t) => t.id.equals(block.id)))
          .write(TextBlocksCompanion(convertedNoteId: Value(noteId)));
    });

    return (_db.select(_db.notes)..where((t) => t.id.equals(noteId))).getSingle();
  }

  /// Updates the full-page extracted transcription text directly and syncs FTS5.
  Future<void> updateExtractedText(String pageId, String newText) async {
    final page = await getScannedPage(pageId);
    if (page == null) return;
    await _db.transaction(() async {
      await (_db.update(_db.scannedPages)..where((t) => t.id.equals(pageId)))
          .write(
        ScannedPagesCompanion(
          extractedText: Value(newText),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await _db.upsertFts(
        entityId: page.id,
        entityType: 'scanned_page',
        title: 'Scanned Page ${page.pageNumber}',
        body: newText,
      );
    });
  }

  /// Retries on-device handwriting transcription for an existing scanned page
  /// without re-capturing or re-uploading, and without modifying the original image.
  Future<RecognitionResult> retranscribePage(
    String pageId, {
    int rotationDegrees = 0,
    bool useOriginalImage = false,
    RecognitionLanguage language = RecognitionLanguage.english,
  }) async {
    final page = await getScannedPage(pageId);
    if (page == null) {
      return RecognitionResult(
        fullText: '',
        blocks: const [],
        languageCode: language.code,
        engineName: _recognizer.engineName,
        errorMessage: 'Scanned page record not found.',
      );
    }

    String targetPath = useOriginalImage
        ? page.originalImagePath
        : (page.processedImagePath ?? page.originalImagePath);

    if (rotationDegrees % 360 != 0) {
      final processed = await _processor.processPage(
        File(page.originalImagePath),
        options: PageProcessingOptions(rotationDegrees: rotationDegrees),
      );
      targetPath = await _storage.writeBytesSafely(
        bytes: processed.processedBytes,
        targetDir: _storage.scannedPagesDir,
        targetFileName: '${page.id}_processed.jpg',
      );
      await (_db.update(_db.scannedPages)..where((t) => t.id.equals(page.id)))
          .write(
        ScannedPagesCompanion(
          processedImagePath: Value(targetPath),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }

    var recognition = await _recognizer.recognizePage(
      File(targetPath),
      language: language,
    );
    if (!recognition.hasText && targetPath != page.originalImagePath) {
      final fallback = await _recognizer.recognizePage(
        File(page.originalImagePath),
        language: language,
      );
      if (fallback.hasText) {
        recognition = fallback;
      }
    }

    if (recognition.hasText) {
      await _db.transaction(() async {
        await (_db.update(_db.scannedPages)..where((t) => t.id.equals(page.id)))
            .write(
          ScannedPagesCompanion(
            extractedText: Value(recognition.fullText),
            updatedAt: Value(DateTime.now()),
          ),
        );
        await (_db.delete(_db.textBlocks)
              ..where((t) => t.scannedPageId.equals(page.id)))
            .go();
        for (var i = 0; i < recognition.blocks.length; i++) {
          final b = recognition.blocks[i];
          await _db.into(_db.textBlocks).insert(
                TextBlocksCompanion.insert(
                  id: _uuid.v4(),
                  scannedPageId: page.id,
                  blockType: Value(b.blockType),
                  content: Value(b.content),
                  x: Value(b.x),
                  y: Value(b.y),
                  width: Value(b.width),
                  height: Value(b.height),
                  confidence: Value(b.confidence),
                  orderIndex: Value(i),
                ),
              );
        }
        await _db.upsertFts(
          entityId: page.id,
          entityType: 'scanned_page',
          title: 'Scanned Page ${page.pageNumber}',
          body: recognition.fullText,
        );
      });
    }

    return recognition;
  }

  /// Converts the complete scanned page into a single note, optionally
  /// preserving the original scanned image as an attachment on the note.
  Future<Note> convertFullPageToNote(
    ScannedPage page, {
    String? title,
    String? editedContent,
    bool attachOriginalImage = true,
  }) async {
    final now = DateTime.now();
    final noteId = _uuid.v4();
    final content = editedContent ?? page.extractedText;
    final noteTitle = title ?? 'Scanned Page ${page.pageNumber}';

    await _db.transaction(() async {
      await _db.into(_db.notes).insert(
            NotesCompanion.insert(
              id: noteId,
              title: Value(noteTitle),
              content: Value(content),
              notebookId: Value(page.notebookId),
              createdAt: now,
              updatedAt: now,
              lastOpenedAt: now,
            ),
          );
      if (attachOriginalImage &&
          page.originalImagePath.isNotEmpty &&
          File(page.originalImagePath).existsSync()) {
        final ext = p.extension(page.originalImagePath).toLowerCase();
        final mime = switch (ext) {
          '.png' => 'image/png',
          '.webp' => 'image/webp',
          _ => 'image/jpeg',
        };
        await _db.into(_db.attachments).insert(
              AttachmentsCompanion.insert(
                id: _uuid.v4(),
                noteId: noteId,
                filePath: page.originalImagePath,
                originalName: p.basename(page.originalImagePath),
                mimeType: Value(mime),
                createdAt: now,
              ),
            );
      }
      await _db.upsertFts(
        entityId: noteId,
        entityType: 'note',
        title: noteTitle,
        body: content,
      );
      await (_db.update(_db.scannedPages)..where((t) => t.id.equals(page.id)))
          .write(ScannedPagesCompanion(linkedNoteId: Value(noteId)));
    });

    return (_db.select(_db.notes)..where((t) => t.id.equals(noteId))).getSingle();
  }

  Future<void> linkPageToExistingNote(String pageId, String noteId) async {
    await (_db.update(_db.scannedPages)..where((t) => t.id.equals(pageId)))
        .write(ScannedPagesCompanion(linkedNoteId: Value(noteId)));
  }
}

final pageImageProcessorProvider = Provider((_) => PageImageProcessor());

final recognitionEngineProvider = Provider<HandwritingRecognitionEngine>(
  (_) => AndroidOnDeviceRecognitionEngine(),
);

final scannerRepositoryProvider = Provider<ScannerRepository>((ref) {
  return ScannerRepository(
    ref.watch(databaseProvider),
    ref.watch(storageProvider),
    ref.watch(pageImageProcessorProvider),
    ref.watch(recognitionEngineProvider),
  );
});

final recentScannedPagesProvider = StreamProvider<List<ScannedPage>>((ref) {
  return ref.watch(scannerRepositoryProvider).watchRecentScannedPages();
});

final notebooksProvider = StreamProvider<List<Notebook>>((ref) {
  return ref.watch(scannerRepositoryProvider).watchNotebooks();
});
