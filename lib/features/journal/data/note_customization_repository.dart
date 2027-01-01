import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// Persists per-note custom backgrounds, per-note typography, and wallpaper presets
/// locally in SQLite without ever overwriting original images.
class NoteCustomizationRepository {
  NoteCustomizationRepository(this._db, this._storage);

  final AppDatabase _db;
  final MarginaliaStorage _storage;
  static const _uuid = Uuid();

  // --- Note Appearance (Backgrounds & Readability) ---

  Stream<NoteAppearance?> watchAppearance(String noteId) {
    return (_db.select(_db.noteAppearances)..where((t) => t.noteId.equals(noteId)))
        .watchSingleOrNull();
  }

  Future<NoteAppearance?> getAppearance(String noteId) {
    return (_db.select(_db.noteAppearances)..where((t) => t.noteId.equals(noteId)))
        .getSingleOrNull();
  }

  Future<void> saveAppearance(NoteAppearancesCompanion companion) async {
    await _db.into(_db.noteAppearances).insertOnConflictUpdate(companion);
  }

  Future<void> removeBackgroundImage(String noteId) async {
    final existing = await getAppearance(noteId);
    if (existing == null) return;
    await saveAppearance(
      existing
          .toCompanion(true)
          .copyWith(
            backgroundImagePath: const Value(null),
            updatedAt: Value(DateTime.now()),
          ),
    );
  }

  /// Lists all locally stored images in Aurelia's image collection so users can
  /// reuse them across multiple notes without duplicating files.
  List<File> listLocalImages() {
    if (!_storage.imagesDir.existsSync()) return const [];
    final allowed = {'.jpg', '.jpeg', '.png', '.webp'};
    final files = _storage.imagesDir
        .listSync()
        .whereType<File>()
        .where((f) => allowed.contains(p.extension(f.path).toLowerCase()))
        .toList();
    files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    return files;
  }

  // --- Per-Note Typography ---

  Stream<NoteTypography?> watchTypography(String noteId) {
    return (_db.select(_db.noteTypographies)..where((t) => t.noteId.equals(noteId)))
        .watchSingleOrNull();
  }

  Future<NoteTypography?> getTypography(String noteId) {
    return (_db.select(_db.noteTypographies)..where((t) => t.noteId.equals(noteId)))
        .getSingleOrNull();
  }

  Future<void> saveTypography(NoteTypographiesCompanion companion) async {
    await _db.into(_db.noteTypographies).insertOnConflictUpdate(companion);
  }

  // --- Wallpaper Presets ---

  Stream<List<WallpaperPreset>> watchWallpaperPresets() {
    return (_db.select(_db.wallpaperPresets)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<void> saveWallpaperPreset({
    required String name,
    required String layoutType,
    required String configJson,
  }) async {
    await _db.into(_db.wallpaperPresets).insert(
          WallpaperPresetsCompanion.insert(
            id: _uuid.v4(),
            name: name,
            layoutType: Value(layoutType),
            configJson: configJson,
            createdAt: DateTime.now(),
          ),
        );
  }
}

final noteCustomizationRepositoryProvider =
    Provider<NoteCustomizationRepository>((ref) {
  return NoteCustomizationRepository(
    ref.watch(databaseProvider),
    ref.watch(storageProvider),
  );
});
