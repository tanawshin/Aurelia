import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:uuid/uuid.dart';

class WallpaperProjectRepository {
  WallpaperProjectRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  Stream<List<WallpaperProject>> watchAllProjects() {
    return (_db.select(_db.wallpaperProjects)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<WallpaperProject?> getProjectById(String id) {
    return (_db.select(_db.wallpaperProjects)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> saveProject(
    WallpaperComposition composition, {
    String? thumbnailPath,
  }) async {
    final now = DateTime.now();
    final existing = await getProjectById(composition.id);

    await _db.into(_db.wallpaperProjects).insertOnConflictUpdate(
          WallpaperProjectsCompanion.insert(
            id: composition.id,
            name: composition.name,
            sourceNoteId: Value(composition.sourceNoteId),
            aspectPreset: Value(composition.aspectPreset),
            compositionJson: composition.toJsonString(),
            thumbnailPath: Value(thumbnailPath ?? existing?.thumbnailPath),
            createdAt: existing?.createdAt ?? now,
            updatedAt: now,
          ),
        );
  }

  Future<WallpaperComposition> duplicateProject(WallpaperProject source) async {
    final parsed = WallpaperComposition.fromJsonString(source.compositionJson);
    final copy = parsed.copyWith(
      id: _uuid.v4(),
      name: '${parsed.name} Copy',
    );
    await saveProject(copy, thumbnailPath: source.thumbnailPath);
    return copy;
  }

  Future<void> renameProject(String id, String newName) async {
    final existing = await getProjectById(id);
    if (existing == null) return;
    final parsed = WallpaperComposition.fromJsonString(existing.compositionJson);
    await saveProject(parsed.copyWith(name: newName.trim()));
  }

  /// Deletes project metadata only; never deletes images referenced by notes or other projects.
  Future<void> deleteProject(String id) async {
    await (_db.delete(_db.wallpaperProjects)..where((t) => t.id.equals(id))).go();
  }
}

final wallpaperProjectRepositoryProvider = Provider<WallpaperProjectRepository>((ref) {
  return WallpaperProjectRepository(ref.watch(databaseProvider));
});

final allWallpaperProjectsProvider = StreamProvider<List<WallpaperProject>>((ref) {
  return ref.watch(wallpaperProjectRepositoryProvider).watchAllProjects();
});
