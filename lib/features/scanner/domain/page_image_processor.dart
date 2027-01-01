import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

class PageProcessingOptions {
  const PageProcessingOptions({
    this.autoCrop = true,
    this.reduceShadows = true,
    this.enhanceContrast = true,
    this.sharpen = true,
    this.rotationDegrees = 0,
  });

  final bool autoCrop;
  final bool reduceShadows;
  final bool enhanceContrast;
  final bool sharpen;
  final int rotationDegrees;
}

class ProcessedPageResult {
  const ProcessedPageResult({
    required this.processedBytes,
    required this.thumbnailBytes,
    required this.width,
    required this.height,
  });

  final Uint8List processedBytes;
  final Uint8List thumbnailBytes;
  final int width;
  final int height;
}

/// Local-only image processing pipeline for scanned notebook pages.
/// Implements EXIF orientation, rotation correction, automatic page boundary
/// detection & cropping, shadow reduction, contrast enhancement, sharpening,
/// and thumbnail generation — without ever modifying the original image file.
class PageImageProcessor {
  Future<ProcessedPageResult> processPage(
    File originalFile, {
    PageProcessingOptions options = const PageProcessingOptions(),
  }) async {
    final rawBytes = await originalFile.readAsBytes();
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      throw const FormatException('Unable to decode scanned image');
    }

    // 1. Respect EXIF orientation
    img.Image working = img.bakeOrientation(decoded);

    // 2. Manual/auto rotation correction
    if (options.rotationDegrees % 360 != 0) {
      working = img.copyRotate(working, angle: options.rotationDegrees);
    }

    // Resize very large camera captures to keep processing fast on Android
    if (working.width > 1800 || working.height > 1800) {
      working = img.copyResize(
        working,
        width: working.width >= working.height ? 1800 : null,
        height: working.height > working.width ? 1800 : null,
        interpolation: img.Interpolation.linear,
      );
    }

    // 3. Automatic page boundary detection & cropping
    if (options.autoCrop) {
      working = _detectAndCropPageBounds(working);
    }

    // 4. Shadow reduction via local background normalization
    if (options.reduceShadows) {
      working = _reduceShadows(working);
    }

    // 5. Contrast enhancement
    if (options.enhanceContrast) {
      working = img.adjustColor(working, contrast: 1.22, brightness: 1.04);
    }

    // 6. Image sharpening (3x3 unsharp kernel)
    if (options.sharpen) {
      working = img.convolution(
        working,
        filter: [
          0, -1, 0,
          -1, 5, -1,
          0, -1, 0,
        ],
        div: 1,
      );
    }

    final processedBytes = Uint8List.fromList(img.encodeJpg(working, quality: 90));
    final thumb = img.copyResize(working, width: 320);
    final thumbnailBytes = Uint8List.fromList(img.encodeJpg(thumb, quality: 80));

    return ProcessedPageResult(
      processedBytes: processedBytes,
      thumbnailBytes: thumbnailBytes,
      width: working.width,
      height: working.height,
    );
  }

  /// Detects bright paper region against darker desk/background margins
  /// and crops to the detected page boundary with a small safety margin.
  img.Image _detectAndCropPageBounds(img.Image src) {
    final w = src.width;
    final h = src.height;
    if (w < 64 || h < 64) return src;

    // Sample luminance on a coarse grid for speed
    const step = 4;
    int minX = w, minY = h, maxX = 0, maxY = 0;

    // Compute average border luminance to distinguish background from paper
    double borderSum = 0;
    int borderCount = 0;
    for (int x = 0; x < w; x += step) {
      borderSum += _luminance(src.getPixel(x, 0));
      borderSum += _luminance(src.getPixel(x, h - 1));
      borderCount += 2;
    }
    final borderMean = borderSum / math.max(1, borderCount);
    final threshold = math.min(210.0, borderMean + 28.0);

    int brightPixels = 0;
    for (int y = 0; y < h; y += step) {
      for (int x = 0; x < w; x += step) {
        if (_luminance(src.getPixel(x, y)) >= threshold) {
          brightPixels++;
          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }
    }

    // Only crop if a meaningful page rectangle was detected (>20% of frame)
    final totalSampled = (w / step) * (h / step);
    if (brightPixels < totalSampled * 0.2 || maxX <= minX || maxY <= minY) {
      return src;
    }

    final pad = (math.min(w, h) * 0.015).round();
    final cropX = math.max(0, minX - pad);
    final cropY = math.max(0, minY - pad);
    final cropW = math.min(w - cropX, (maxX - minX) + pad * 2);
    final cropH = math.min(h - cropY, (maxY - minY) + pad * 2);

    if (cropW < w * 0.35 || cropH < h * 0.35) return src;
    return img.copyCrop(src, x: cropX, y: cropY, width: cropW, height: cropH);
  }

  /// Reduces uneven lighting/shadows by normalizing against a heavily blurred
  /// estimate of the page illumination field.
  img.Image _reduceShadows(img.Image src) {
    final small = img.copyResize(src, width: math.max(32, src.width ~/ 12));
    final blurredSmall = img.gaussianBlur(small, radius: 6);
    final bgField = img.copyResize(blurredSmall, width: src.width, height: src.height);

    final out = img.Image.from(src);
    for (int y = 0; y < src.height; y++) {
      for (int x = 0; x < src.width; x++) {
        final p = src.getPixel(x, y);
        final bg = bgField.getPixel(x, y);
        final r = _normalizeChannel(p.r.toDouble(), bg.r.toDouble());
        final g = _normalizeChannel(p.g.toDouble(), bg.g.toDouble());
        final b = _normalizeChannel(p.b.toDouble(), bg.b.toDouble());
        out.setPixelRgb(x, y, r, g, b);
      }
    }
    return out;
  }

  int _normalizeChannel(double val, double bg) {
    final safeBg = math.max(40.0, bg);
    final normalized = (val / safeBg) * 245.0;
    return normalized.clamp(0, 255).round();
  }

  double _luminance(img.Pixel p) {
    return 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
  }
}
