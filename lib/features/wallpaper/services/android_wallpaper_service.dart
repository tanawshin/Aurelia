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

enum WallpaperExportFormat {
  png('png', 'image/png'),
  jpeg('jpg', 'image/jpeg');

  const WallpaperExportFormat(this.extension, this.mimeType);
  final String extension;
  final String mimeType;
}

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

class SavedWallpaperResult {
  const SavedWallpaperResult({
    required this.localFile,
    required this.displayLocation,
    required this.format,
    required this.widthPx,
    required this.savedToGallery,
  });

  final File localFile;
  final String displayLocation;
  final WallpaperExportFormat format;
  final int widthPx;
  final bool savedToGallery;
}

/// Renders a RepaintBoundary wallpaper preview to an exact high-resolution
/// local PNG or JPEG, saves it to Android Pictures/Aurelia via MediaStore,
/// and optionally applies it via Android's native WallpaperManager.
class AndroidWallpaperService {
  static const _channel = MethodChannel('com.aurelia/wallpaper');

  static Future<({Uint8List bytes, int widthPx})> _renderBoundaryBytes({
    required GlobalKey boundaryKey,
    double pixelRatio = 3.0,
    int? targetWidthPx,
    WallpaperExportFormat format = WallpaperExportFormat.png,
  }) async {
    final boundary =
        boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('Wallpaper preview is not ready yet.');
    }

    if (boundary.debugNeedsPaint) {
      WidgetsBinding.instance.scheduleFrame();
      await WidgetsBinding.instance.endOfFrame;
    }

    final logicalW = boundary.size.width;
    if (logicalW <= 0 || boundary.size.height <= 0) {
      throw StateError('Wallpaper preview has zero size.');
    }

    final effectiveRatio = (targetWidthPx != null && targetWidthPx > 0)
        ? (targetWidthPx / logicalW).clamp(1.0, 6.0)
        : pixelRatio.clamp(1.0, 6.0);

    final image = await boundary.toImage(pixelRatio: effectiveRatio);
    final int renderedWidth = image.width;
    final Uint8List pngBytes;
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null || byteData.lengthInBytes == 0) {
        throw StateError('Failed to encode wallpaper image.');
      }
      pngBytes = byteData.buffer.asUint8List();
    } finally {
      image.dispose();
    }

    if (format == WallpaperExportFormat.jpeg) {
      final decoded = img.decodePng(pngBytes);
      if (decoded == null) {
        throw StateError('Failed to convert rendered wallpaper to JPEG.');
      }
      final jpgBytes = Uint8List.fromList(img.encodeJpg(decoded, quality: 95));
      return (bytes: jpgBytes, widthPx: renderedWidth);
    }

    return (bytes: pngBytes, widthPx: renderedWidth);
  }

  /// Renders and saves the wallpaper to Aurelia's local wallpapers folder.
  static Future<File> exportBoundaryToFile({
    required GlobalKey boundaryKey,
    required MarginaliaStorage storage,
    double pixelRatio = 3.0,
    int? targetWidthPx,
    WallpaperExportFormat format = WallpaperExportFormat.png,
  }) async {
    final rendered = await _renderBoundaryBytes(
      boundaryKey: boundaryKey,
      pixelRatio: pixelRatio,
      targetWidthPx: targetWidthPx,
      format: format,
    );
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final savedPath = await storage.writeBytesSafely(
      bytes: rendered.bytes,
      targetDir: storage.wallpapersDir,
      targetFileName: 'aurelia_wallpaper_$stamp.${format.extension}',
    );
    final file = File(savedPath);
    if (!await file.exists() || await file.length() == 0) {
      throw StateError('Saved wallpaper file could not be verified on disk.');
    }
    return file;
  }

  /// Renders the wallpaper at the selected resolution/format, archives it locally,
  /// and saves it to the Android device Gallery (`Pictures/Aurelia`) via MediaStore.
  static Future<SavedWallpaperResult> saveWallpaperToDevice({
    required GlobalKey boundaryKey,
    required MarginaliaStorage storage,
    int? targetWidthPx,
    WallpaperExportFormat format = WallpaperExportFormat.png,
    bool? isAndroidOverride,
    Future<({Uint8List bytes, int widthPx})> Function()? renderOverride,
  }) async {
    final rendered = renderOverride != null
        ? await renderOverride()
        : await _renderBoundaryBytes(
            boundaryKey: boundaryKey,
            targetWidthPx: targetWidthPx,
            format: format,
          );
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final fileName = 'aurelia_wallpaper_$stamp.${format.extension}';
    final localPath = await storage.writeBytesSafely(
      bytes: rendered.bytes,
      targetDir: storage.wallpapersDir,
      targetFileName: fileName,
    );
    final localFile = File(localPath);
    if (!await localFile.exists() || await localFile.length() == 0) {
      throw StateError('Failed to write wallpaper to local storage.');
    }

    final useAndroidGallery = isAndroidOverride ?? Platform.isAndroid;
    if (useAndroidGallery) {
      final response = await _channel.invokeMapMethod<String, dynamic>(
        'saveToGallery',
        {
          'filePath': localFile.path,
          'displayName': fileName,
          'mimeType': format.mimeType,
        },
      );
      if (response == null || response['saved'] != true) {
        throw StateError('Android could not save the wallpaper to Pictures/Aurelia.');
      }
      final location =
          (response['location'] as String?) ?? 'Pictures/Aurelia/$fileName';
      return SavedWallpaperResult(
        localFile: localFile,
        displayLocation: location,
        format: format,
        widthPx: rendered.widthPx,
        savedToGallery: true,
      );
    }

    return SavedWallpaperResult(
      localFile: localFile,
      displayLocation: localFile.path,
      format: format,
      widthPx: rendered.widthPx,
      savedToGallery: false,
    );
  }

  /// Renders a temporary PNG solely for applying as Android wallpaper without
  /// creating duplicate files in the user's saved wallpapers or Gallery.
  static Future<File> exportTempWallpaperForApply({
    required GlobalKey boundaryKey,
    required MarginaliaStorage storage,
    int? targetWidthPx,
    Future<({Uint8List bytes, int widthPx})> Function()? renderOverride,
  }) async {
    final rendered = renderOverride != null
        ? await renderOverride()
        : await _renderBoundaryBytes(
            boundaryKey: boundaryKey,
            targetWidthPx: targetWidthPx,
            format: WallpaperExportFormat.png,
          );
    final tempPath = await storage.writeBytesSafely(
      bytes: rendered.bytes,
      targetDir: storage.recoveryDir,
      targetFileName: 'aurelia_apply_pending.png',
    );
    final file = File(tempPath);
    if (!await file.exists() || await file.length() == 0) {
      throw StateError('Failed to prepare wallpaper image for application.');
    }
    return file;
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
