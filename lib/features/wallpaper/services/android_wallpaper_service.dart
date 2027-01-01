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

/// Renders a RepaintBoundary wallpaper preview to a high-resolution local PNG or JPEG
/// and optionally applies it via Android's native WallpaperManager.
class AndroidWallpaperService {
  static const _channel = MethodChannel('com.aurelia/wallpaper');

  static Future<File> exportBoundaryToFile({
    required GlobalKey boundaryKey,
    required MarginaliaStorage storage,
    double pixelRatio = 3.0,
    WallpaperExportFormat format = WallpaperExportFormat.png,
  }) async {
    final boundary =
        boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('Wallpaper preview is not ready yet.');
    }

    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Failed to encode wallpaper image.');
    }

    final pngBytes = byteData.buffer.asUint8List();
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
