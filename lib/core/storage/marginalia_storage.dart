import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Manages Marginalia's local-first, application-private directory hierarchy.
///
/// Directory layout:
/// marginalia/
///   database/marginalia.sqlite
///   notebooks/
///   attachments/
///   images/
///   documents/
///   scanned_pages/
///   thumbnails/
///   backups/
///   recovery/
class MarginaliaStorage {
  MarginaliaStorage._(this.rootDir);

  final Directory rootDir;

  Directory get databaseDir => Directory(p.join(rootDir.path, 'database'));
  Directory get notebooksDir => Directory(p.join(rootDir.path, 'notebooks'));
  Directory get attachmentsDir => Directory(p.join(rootDir.path, 'attachments'));
  Directory get imagesDir => Directory(p.join(rootDir.path, 'images'));
  Directory get documentsDir => Directory(p.join(rootDir.path, 'documents'));
  Directory get scannedPagesDir => Directory(p.join(rootDir.path, 'scanned_pages'));
  Directory get thumbnailsDir => Directory(p.join(rootDir.path, 'thumbnails'));
  Directory get backupsDir => Directory(p.join(rootDir.path, 'backups'));
  Directory get recoveryDir => Directory(p.join(rootDir.path, 'recovery'));
  Directory get wallpapersDir => Directory(p.join(rootDir.path, 'wallpapers'));

  File get databaseFile => File(p.join(databaseDir.path, 'marginalia.sqlite'));

  static Future<MarginaliaStorage> initialize() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final root = Directory(p.join(appDocDir.path, 'marginalia'));
    final storage = MarginaliaStorage._(root);
    await storage.ensureDirectories();
    return storage;
  }

  /// Creates a storage instance rooted at a custom directory (useful for tests).
  static Future<MarginaliaStorage> initializeAt(Directory root) async {
    final storage = MarginaliaStorage._(root);
    await storage.ensureDirectories();
    return storage;
  }

  Future<void> ensureDirectories() async {
    final dirs = [
      rootDir,
      databaseDir,
      notebooksDir,
      attachmentsDir,
      imagesDir,
      documentsDir,
      scannedPagesDir,
      thumbnailsDir,
      backupsDir,
      recoveryDir,
      wallpapersDir,
    ];
    for (final dir in dirs) {
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
    }
  }

  /// Copies a file into the specified subdirectory with a unique filename,
  /// preserving the original file untouched.
  Future<String> storeFile({
    required File source,
    required Directory targetDir,
    required String targetFileName,
  }) async {
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }
    final destPath = p.join(targetDir.path, targetFileName);
    await source.copy(destPath);
    return destPath;
  }

  /// Writes raw bytes into the specified subdirectory safely (write temp then rename).
  Future<String> writeBytesSafely({
    required List<int> bytes,
    required Directory targetDir,
    required String targetFileName,
  }) async {
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }
    final destPath = p.join(targetDir.path, targetFileName);
    final tmpPath = '$destPath.tmp';
    final tmpFile = File(tmpPath);
    await tmpFile.writeAsBytes(bytes, flush: true);
    await tmpFile.rename(destPath);
    return destPath;
  }
}
