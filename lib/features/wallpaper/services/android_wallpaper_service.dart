import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:image/image.dart' as img;
import 'package:marginalia/core/storage/marginalia_storage.dart';

enum WallpaperTarget {
  home('home', 'Home Screen'),
  lock('lock', 'Lock Screen'),
  both('both', 'Home & Lock Screen');

  const WallpaperTarget(this.key, this.label);
  final String key;
  final String label;
}

enum WallpaperExportFormat { png, jpeg }

enum WallpaperResolution {
  fhd1080('1080p', '1080p', 1080),
  qhd1440('1440p', '1440p', 1440),
  device('device', 'Device', 0);

  const WallpaperResolution(this.key, this.label, this.widthPx);
  final String key;
  final String label;
  final int widthPx;

  static WallpaperResolution fromKey(String key) {
    return WallpaperResolution.values.firstWhere(
      (r) => r.key == key,
      orElse: () => WallpaperResolution.fhd1080,
    );
  }
}

/// Renders a RepaintBoundary wallpaper preview to an exact high-resolution
/// local PNG or JPEG and optionally applies it via Android's native WallpaperManager.
class AndroidWallpaperService {
  static const _channel = MethodChannel('com.aurelia/wallpaper');

  static Future<File> exportBoundaryToFile({
    required GlobalKey boundaryKey,
    required MarginaliaStorage storage,
    double pixelRatio = 3.0,
    int? targetWidthPx,
    WallpaperExportFormat format = WallpaperExportFormat.png,
  }) async {
    final boundary =
        boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('Wallpaper preview is not ready yet.');
    }

    final logicalW = boundary.size.width;
    final effectiveRatio = (targetWidthPx != null && targetWidthPx > 0 && logicalW > 0)
        ? (targetWidthPx / logicalW).clamp(1.0, 6.0)
        : pixelRatio.clamp(1.0, 6.0);

    final image = await boundary.toImage(pixelRatio: effectiveRatio);
    final Uint8List pngBytes;
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Failed to encode wallpaper image.');
      }
      pngBytes = byteData.buffer.asUint8List();
    } finally {
      image.dispose();
    }

    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');

    if (format == WallpaperExportFormat.jpeg) {
      final decoded = img.decodePng(pngBytes);
      final jpgBytes = decoded != null
          ? img.encodeJpg(decoded, quality: 95)
          : pngBytes;
      final savedPath = await storage.writeBytesSafely(
        bytes: jpgBytes,
        targetDir: storage.wallpapersDir,
        targetFileName: 'aurelia_wallpaper_$stamp.jpg',
      );
      return File(savedPath);
    }

    final savedPath = await storage.writeBytesSafely(
      bytes: pngBytes,
      targetDir: storage.wallpapersDir,
      targetFileName: 'aurelia_wallpaper_$stamp.png',
    );
    return File(savedPath);
  }

  static Future<bool> setAsAndroidWallpaper({
    required File file,
    required WallpaperTarget target,
  }) async {
    final result = await _channel.invokeMethod<bool>('setWallpaper', {
      'filePath': file.path,
      'target': target.key,
    });
    return result ?? false;
  }
}
