import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:marginalia/features/recognition/domain/local_recognition_engine.dart';
import 'package:marginalia/features/scanner/data/scanner_repository.dart';
import 'package:marginalia/features/scanner/domain/page_image_processor.dart';

Future<File> _writeTestJpg(Directory dir, String name, {int width = 200, int height = 260}) async {
  final canvas = img.Image(width: width, height: height);
  img.fill(canvas, color: img.ColorRgb8(245, 240, 230));
  // Draw simulated dark ink strokes
  for (int y = 40; y < 80; y += 2) {
    for (int x = 30; x < 170; x++) {
      canvas.setPixelRgb(x, y, 40, 38, 34);
    }
  }
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(img.encodeJpg(canvas, quality: 90));
  return file;
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('aurelia_scanner_test_');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('AndroidOnDeviceRecognitionEngine', () {
    test('transcribes multi-paragraph, lists, numbers, and punctuation preserving structure', () async {
      final jpg = await _writeTestJpg(tempDir, 'handwritten_page.jpg');
      final engine = AndroidOnDeviceRecognitionEngine(
        invoker: (_) async => {
          'fullText': 'Autumn Notes\n- Collect pressed leaves (x3)\n- 2 + 2 = 4\nThe morning light was soft and golden.',
          'blocks': [
            {
              'text': 'The morning light was soft and golden.',
              'lines': ['The morning light was soft', 'and golden.'],
              'x': 0.06,
              'y': 0.45,
              'width': 0.85,
              'height': 0.14,
              'confidence': 0.91,
            },
            {
              'text': 'Autumn Notes',
              'lines': ['Autumn Notes'],
              'x': 0.06,
              'y': 0.05,
              'width': 0.45,
              'height': 0.06,
              'confidence': 0.95,
            },
            {
              'text': '- Collect pressed leaves (x3)\n- 2 + 2 = 4',
              'lines': ['- Collect pressed leaves (x3)', '- 2 + 2 = 4'],
              'x': 0.08,
              'y': 0.20,
              'width': 0.78,
              'height': 0.14,
              'confidence': 0.88,
            },
          ],
        },
      );

      final res = await engine.recognizePage(jpg);
      expect(res.hasError, isFalse);
      expect(res.hasText, isTrue);
      expect(res.blocks.length, 3);
      // Sorted in reading order: heading -> list -> paragraph
      expect(res.blocks[0].blockType, 'heading');
      expect(res.blocks[0].content, 'Autumn Notes');
      expect(res.blocks[1].blockType, 'list');
      expect(res.blocks[1].content, contains('2 + 2 = 4'));
      expect(res.blocks[2].blockType, 'paragraph');
      expect(res.blocks[2].content, 'The morning light was soft\nand golden.');
      expect(
        res.fullText,
        'Autumn Notes\n\n- Collect pressed leaves (x3)\n- 2 + 2 = 4\n\nThe morning light was soft\nand golden.',
      );
    });

    test('returns clear error messages for unsupported format, empty file, unreadable ink, and timeout', () async {
      final engine = AndroidOnDeviceRecognitionEngine(
        invoker: (_) async => {'fullText': '', 'blocks': []},
      );

      // 1. Unsupported format
      final txtFile = File('${tempDir.path}/notes.txt')..writeAsStringSync('not an image');
      final badFmt = await engine.recognizePage(txtFile);
      expect(badFmt.hasError, isTrue);
      expect(badFmt.errorMessage, contains('Unsupported image format'));
      expect(badFmt.fullText, isEmpty);

      // 2. Empty 0-byte image
      final emptyJpg = File('${tempDir.path}/empty.jpg')..writeAsBytesSync(const []);
      final emptyRes = await engine.recognizePage(emptyJpg);
      expect(emptyRes.hasError, isTrue);
      expect(emptyRes.errorMessage, contains('empty'));

      // 3. No readable text detected (never fabricates placeholder text)
      final validJpg = await _writeTestJpg(tempDir, 'blank.jpg');
      final blankRes = await engine.recognizePage(validJpg);
      expect(blankRes.hasError, isTrue);
      expect(blankRes.hasText, isFalse);
      expect(blankRes.fullText, isEmpty);
      expect(blankRes.errorMessage, contains('No readable handwriting'));

      // 4. Platform timeout
      final timeoutEngine = AndroidOnDeviceRecognitionEngine(
        invoker: (_) async => throw PlatformException(code: 'TIMEOUT'),
      );
      final timeoutRes = await timeoutEngine.recognizePage(validJpg);
      expect(timeoutRes.hasError, isTrue);
      expect(timeoutRes.errorMessage, contains('timed out'));
    });
  });

  group('ScannerRepository end-to-end transcription, retry, and note export', () {
    test('falls back to original image, supports rotate & retry, and saves edited text with original image attached', () async {
      final db = AppDatabase.inMemory();
      final storage = await MarginaliaStorage.initializeAt(tempDir);
      final jpg = await _writeTestJpg(tempDir, 'faint_note.jpg');

      int callCount = 0;
      final engine = AndroidOnDeviceRecognitionEngine(
        invoker: (path) async {
          callCount++;
          // Simulate processed image washing out faint ink on first call,
          // while original image succeeds on fallback
          if (callCount == 1 && path.contains('_processed')) {
            return {'fullText': '', 'blocks': []};
          }
          return {
            'fullText': 'Dear journal, today the rain smelled like cedar.',
            'blocks': [
              {
                'text': 'Dear journal, today the rain smelled like cedar.',
                'lines': ['Dear journal, today the rain smelled like cedar.'],
                'x': 0.05,
                'y': 0.10,
                'width': 0.88,
                'height': 0.10,
                'confidence': 0.92,
              },
            ],
          };
        },
      );

      final repo = ScannerRepository(db, storage, PageImageProcessor(), engine);
      final page = await repo.ingestScannedPage(sourceFile: jpg);

      expect(page.extractedText, 'Dear journal, today the rain smelled like cedar.');
      expect(File(page.originalImagePath).existsSync(), isTrue);

      // Rotate 90° and retry transcription without modifying original image bytes
      final origBytesBefore = await File(page.originalImagePath).readAsBytes();
      final retryRes = await repo.retranscribePage(page.id, rotationDegrees: 90);
      expect(retryRes.hasText, isTrue);
      final origBytesAfter = await File(page.originalImagePath).readAsBytes();
      expect(origBytesAfter, origBytesBefore);

      // User edits transcription and saves as Aurelia note with original image attached
      const editedText = 'Dear journal, today the rain smelled like cedar & pine.';
      await repo.updateExtractedText(page.id, editedText);
      final note = await repo.convertFullPageToNote(
        page,
        editedContent: editedText,
        attachOriginalImage: true,
      );

      expect(note.content, editedText);
      final attachments = await (db.select(db.attachments)
            ..where((t) => t.noteId.equals(note.id)))
          .get();
      expect(attachments.length, 1);
      expect(attachments.first.filePath, page.originalImagePath);

      await db.close();
    });
  });
}
