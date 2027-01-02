import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

/// Supported recognition languages. Structured so additional scripts
/// such as Bangla ('bn') can be added cleanly alongside English ('en').
enum RecognitionLanguage {
  english('en', 'English'),
  bangla('bn', 'Bangla (Planned)');

  const RecognitionLanguage(this.code, this.displayName);
  final String code;
  final String displayName;
}

class DetectedBlock {
  const DetectedBlock({
    required this.blockType,
    required this.content,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.confidence,
  });

  /// heading | paragraph | list | drawing | marginal_annotation | handwritten
  final String blockType;
  final String content;
  final double x;
  final double y;
  final double width;
  final double height;
  final double confidence;
}

class RecognitionResult {
  const RecognitionResult({
    required this.fullText,
    required this.blocks,
    required this.languageCode,
    required this.engineName,
    this.errorMessage,
  });

  final String fullText;
  final List<DetectedBlock> blocks;
  final String languageCode;
  final String engineName;

  /// Non-null when recognition failed or no readable text could be extracted.
  final String? errorMessage;

  bool get hasError => errorMessage != null && errorMessage!.isNotEmpty;
  bool get hasText => fullText.trim().isNotEmpty;
}

/// Abstract interface for local-only Handwritten Text Recognition (HTR) engines.
abstract class HandwritingRecognitionEngine {
  String get engineName;
  List<RecognitionLanguage> get supportedLanguages;

  Future<RecognitionResult> recognizePage(
    File imageFile, {
    RecognitionLanguage language = RecognitionLanguage.english,
  });
}

/// Injectable platform invoker for on-device OCR so unit tests can verify
/// every success and error path deterministically.
typedef OcrPlatformInvoker = Future<Map<String, dynamic>?> Function(
  String filePath,
);

/// 100% on-device, offline handwriting and text recognition engine backed by
/// bundled Android ML Kit Text Recognition v2 via `com.aurelia/ocr`.
///
/// - Zero cloud uploads, zero network requirement, works in airplane mode.
/// - Preserves paragraph structure, line breaks, lists, numbers, and punctuation.
/// - Never fabricates placeholder text when recognition fails or finds no ink.
class AndroidOnDeviceRecognitionEngine implements HandwritingRecognitionEngine {
  AndroidOnDeviceRecognitionEngine({
    OcrPlatformInvoker? invoker,
    this.timeout = const Duration(seconds: 28),
  }) : _invoker = invoker;

  static const MethodChannel _channel = MethodChannel('com.aurelia/ocr');

  static const Set<String> _supportedExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.bmp',
    '.gif',
    '.heic',
    '.heif',
  };

  final OcrPlatformInvoker? _invoker;
  final Duration timeout;

  @override
  String get engineName => 'Aurelia On-Device Handwriting & OCR (ML Kit)';

  @override
  List<RecognitionLanguage> get supportedLanguages => const [
        RecognitionLanguage.english,
        RecognitionLanguage.bangla,
      ];

  @override
  Future<RecognitionResult> recognizePage(
    File imageFile, {
    RecognitionLanguage language = RecognitionLanguage.english,
  }) async {
    if (!imageFile.existsSync()) {
      return RecognitionResult(
        fullText: '',
        blocks: const [],
        languageCode: language.code,
        engineName: engineName,
        errorMessage: 'The scanned image file could not be found.',
      );
    }

    final fileLength = await imageFile.length();
    if (fileLength == 0) {
      return RecognitionResult(
        fullText: '',
        blocks: const [],
        languageCode: language.code,
        engineName: engineName,
        errorMessage: 'The selected image is empty or unreadable.',
      );
    }

    final ext = p.extension(imageFile.path).toLowerCase();
    if (ext.isNotEmpty && !_supportedExtensions.contains(ext)) {
      return RecognitionResult(
        fullText: '',
        blocks: const [],
        languageCode: language.code,
        engineName: engineName,
        errorMessage:
            'Unsupported image format ($ext). Please use JPEG, PNG, or WebP.',
      );
    }

    try {
      final raw = await _invokePlatform(imageFile.path).timeout(timeout);
      if (raw == null) {
        return RecognitionResult(
          fullText: '',
          blocks: const [],
          languageCode: language.code,
          engineName: engineName,
          errorMessage:
              'On-device transcription returned no data. Please retry.',
        );
      }

      final rawBlocks = (raw['blocks'] as List?) ?? const [];
      final detected = <DetectedBlock>[];

      for (final item in rawBlocks) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final lines = (map['lines'] as List?)
                ?.map((e) => e.toString().trimRight())
                .where((s) => s.trim().isNotEmpty)
                .toList() ??
            const <String>[];
        final text = lines.isNotEmpty
            ? lines.join('\n')
            : (map['text']?.toString().trim() ?? '');
        if (text.isEmpty) continue;

        final x = (map['x'] as num?)?.toDouble().clamp(0.0, 1.0) ?? 0.05;
        final y = (map['y'] as num?)?.toDouble().clamp(0.0, 1.0) ?? 0.05;
        final w = (map['width'] as num?)?.toDouble().clamp(0.05, 1.0) ?? 0.9;
        final h = (map['height'] as num?)?.toDouble().clamp(0.02, 1.0) ?? 0.08;
        final conf =
            (map['confidence'] as num?)?.toDouble().clamp(0.0, 1.0) ?? 0.85;

        detected.add(
          DetectedBlock(
            blockType: _classifyBlock(
              text: text,
              lines: lines,
              x: x,
              y: y,
              width: w,
              height: h,
            ),
            content: text,
            x: x,
            y: y,
            width: w,
            height: h,
            confidence: conf,
          ),
        );
      }

      // Sort in natural top-to-bottom, left-to-right reading order
      detected.sort((a, b) {
        final dy = a.y - b.y;
        if (dy.abs() > 0.025) return dy.compareTo(0);
        return a.x.compareTo(b.x);
      });

      final combinedText = detected.isNotEmpty
          ? detected.map((b) => b.content).join('\n\n')
          : (raw['fullText']?.toString().trim() ?? '');

      if (combinedText.isEmpty) {
        return RecognitionResult(
          fullText: '',
          blocks: const [],
          languageCode: language.code,
          engineName: engineName,
          errorMessage:
              'No readable handwriting or text was detected. Try rotating the image, improving lighting, or retrying.',
        );
      }

      return RecognitionResult(
        fullText: combinedText,
        blocks: detected.isNotEmpty
            ? detected
            : [
                DetectedBlock(
                  blockType: 'paragraph',
                  content: combinedText,
                  x: 0.05,
                  y: 0.05,
                  width: 0.9,
                  height: 0.9,
                  confidence: 0.85,
                ),
              ],
        languageCode: language.code,
        engineName: engineName,
      );
    } on TimeoutException {
      return RecognitionResult(
        fullText: '',
        blocks: const [],
        languageCode: language.code,
        engineName: engineName,
        errorMessage:
            'Transcription timed out. Please retry or crop to a smaller section.',
      );
    } on MissingPluginException {
      return RecognitionResult(
        fullText: '',
        blocks: const [],
        languageCode: language.code,
        engineName: engineName,
        errorMessage:
            'On-device OCR is only available on Android devices.',
      );
    } on PlatformException catch (e) {
      final msg = switch (e.code) {
        'TIMEOUT' =>
          'Transcription timed out. Try cropping the note or retrying.',
        'FILE_NOT_FOUND' => 'The scanned image file is missing or empty.',
        _ => e.message?.isNotEmpty == true
            ? e.message!
            : 'Handwriting recognition failed. Please retry.',
      };
      return RecognitionResult(
        fullText: '',
        blocks: const [],
        languageCode: language.code,
        engineName: engineName,
        errorMessage: msg,
      );
    } catch (e) {
      return RecognitionResult(
        fullText: '',
        blocks: const [],
        languageCode: language.code,
        engineName: engineName,
        errorMessage: 'Could not transcribe image: $e',
      );
    }
  }

  Future<Map<String, dynamic>?> _invokePlatform(String filePath) async {
    if (_invoker != null) {
      return _invoker(filePath);
    }
    final res = await _channel.invokeMapMethod<String, dynamic>(
      'recognizeText',
      {'filePath': filePath},
    );
    return res;
  }

  String _classifyBlock({
    required String text,
    required List<String> lines,
    required double x,
    required double y,
    required double width,
    required double height,
  }) {
    final trimmed = text.trim();
    if (x > 0.68 && width < 0.30) {
      return 'marginal_annotation';
    }
    final listPattern = RegExp(r'^([•\-\*\u2022]|\d+[\.\)])\s+');
    if (lines.isNotEmpty &&
        lines.where((l) => listPattern.hasMatch(l.trim())).length >=
            math.max(1, (lines.length / 2).ceil())) {
      return 'list';
    }
    if (y < 0.16 && lines.length <= 2 && trimmed.length <= 60) {
      return 'heading';
    }
    return 'paragraph';
  }
}

/// Legacy ink-density layout analyzer retained for offline layout-region
/// inspection and unit-test compatibility.
class LocalLayoutRecognitionEngine implements HandwritingRecognitionEngine {
  @override
  String get engineName => 'Aurelia Local Layout Analyzer';

  @override
  List<RecognitionLanguage> get supportedLanguages => const [
        RecognitionLanguage.english,
        RecognitionLanguage.bangla,
      ];

  @override
  Future<RecognitionResult> recognizePage(
    File imageFile, {
    RecognitionLanguage language = RecognitionLanguage.english,
  }) async {
    final bytes = await imageFile.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      return RecognitionResult(
        fullText: '',
        blocks: const [],
        languageCode: language.code,
        engineName: engineName,
        errorMessage: 'Unable to decode scanned image.',
      );
    }

    final analysis = img.copyResize(decoded, width: math.min(600, decoded.width));
    final w = analysis.width;
    final h = analysis.height;

    final rowInk = List<double>.filled(h, 0);
    for (int y = 0; y < h; y++) {
      int dark = 0;
      for (int x = 0; x < w; x++) {
        final p = analysis.getPixel(x, y);
        final lum = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
        if (lum < 175) dark++;
      }
      rowInk[y] = dark / w;
    }

    final bands = <({int startY, int endY, double avgDensity})>[];
    int? bandStart;
    int emptyRun = 0;
    final minGap = math.max(6, (h * 0.015).round());

    for (int y = 0; y < h; y++) {
      final hasInk = rowInk[y] > 0.015;
      if (hasInk) {
        bandStart ??= y;
        emptyRun = 0;
      } else if (bandStart != null) {
        emptyRun++;
        if (emptyRun >= minGap) {
          final endY = y - emptyRun;
          if (endY - bandStart >= 8) {
            final avg = rowInk
                    .sublist(bandStart, endY + 1)
                    .reduce((a, b) => a + b) /
                (endY - bandStart + 1);
            bands.add((startY: bandStart, endY: endY, avgDensity: avg));
          }
          bandStart = null;
          emptyRun = 0;
        }
      }
    }
    if (bandStart != null && h - 1 - bandStart >= 8) {
      final avg =
          rowInk.sublist(bandStart, h).reduce((a, b) => a + b) / (h - bandStart);
      bands.add((startY: bandStart, endY: h - 1, avgDensity: avg));
    }

    final blocks = <DetectedBlock>[];
    for (var i = 0; i < bands.length; i++) {
      final b = bands[i];
      final normY = b.startY / h;
      final normH = (b.endY - b.startY) / h;

      int minX = w, maxX = 0;
      for (int y = b.startY; y <= b.endY; y++) {
        for (int x = 0; x < w; x++) {
          final p = analysis.getPixel(x, y);
          final lum = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
          if (lum < 175) {
            if (x < minX) minX = x;
            if (x > maxX) maxX = x;
          }
        }
      }
      final normX = maxX > minX ? minX / w : 0.05;
      final normW = maxX > minX ? (maxX - minX) / w : 0.9;

      blocks.add(
        DetectedBlock(
          blockType: b.avgDensity > 0.35 && normH > 0.18
              ? 'drawing'
              : (i == 0 && normH < 0.09 ? 'heading' : 'paragraph'),
          content: '',
          x: normX.clamp(0.0, 1.0),
          y: normY.clamp(0.0, 1.0),
          width: normW.clamp(0.05, 1.0),
          height: normH.clamp(0.03, 1.0),
          confidence: 0.5,
        ),
      );
    }

    return RecognitionResult(
      fullText: '',
      blocks: blocks,
      languageCode: language.code,
      engineName: engineName,
      errorMessage: blocks.isEmpty ? 'No ink regions detected on page.' : null,
    );
  }
}
