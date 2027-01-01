import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:marginalia/core/autosave/autosave_controller.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:marginalia/features/wallpaper/data/wallpaper_project_repository.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/studio_controller.dart';
import 'package:path/path.dart' as p;

/// Debounced autosave & crash-recovery draft controller for Wallpaper Studio,
/// mirroring [AutosaveController] in the Note Editor without ever modifying
/// the original note.
class WallpaperAutosaveController extends ChangeNotifier {
  WallpaperAutosaveController({
    required this.studioController,
    required WallpaperProjectRepository repository,
    required MarginaliaStorage storage,
    this.debounceDuration = const Duration(milliseconds: 600),
  })  : _repository = repository,
        _storage = storage {
    studioController.addListener(_onStudioChanged);
  }

  final StudioController studioController;
  final WallpaperProjectRepository _repository;
  final MarginaliaStorage _storage;
  final Duration debounceDuration;

  AutosaveStatus _status = AutosaveStatus.idle;
  AutosaveStatus get status => _status;

  Timer? _debounceTimer;
  bool _isDisposed = false;
  int _draftGeneration = 0;
  String? _lastWrittenDraftJson;
  Future<void> _draftChain = Future<void>.value();

  String get statusLabel {
    switch (_status) {
      case AutosaveStatus.saving:
        return 'Saving...';
      case AutosaveStatus.saved:
        return 'Saved';
      case AutosaveStatus.recoveringDraft:
        return 'Recovering draft...';
      case AutosaveStatus.error:
        return 'Save pending';
      case AutosaveStatus.idle:
        return '';
    }
  }

  File _draftFile(String projectId) =>
      File(p.join(_storage.recoveryDir.path, 'wallpaper_draft_$projectId.json'));

  /// Checks for a newer unrecovered wallpaper crash draft on disk.
  static Future<WallpaperComposition?> recoverDraftIfNewer({
    required String projectId,
    required MarginaliaStorage storage,
    DateTime? persistedUpdatedAt,
  }) async {
    final file =
        File(p.join(storage.recoveryDir.path, 'wallpaper_draft_$projectId.json'));
    if (!await file.exists()) return null;
    try {
      final stat = await file.stat();
      if (persistedUpdatedAt != null &&
          stat.modified.isBefore(persistedUpdatedAt)) {
        return null;
      }
      final raw = await file.readAsString();
      return WallpaperComposition.fromJsonString(raw);
    } catch (_) {
      return null;
    }
  }

  void _onStudioChanged() {
    if (!studioController.hasUnsavedChanges) return;
    _setStatus(AutosaveStatus.saving);

    final comp = studioController.composition;
    final json = comp.toJsonString();
    if (json != _lastWrittenDraftJson) {
      _lastWrittenDraftJson = json;
      final gen = ++_draftGeneration;
      final fileName = 'wallpaper_draft_${comp.id}.json';
      final bytes = utf8.encode(json);
      _draftChain = _draftChain.then((_) async {
        if (gen != _draftGeneration) return;
        try {
          await _storage.writeBytesSafely(
            bytes: bytes,
            targetDir: _storage.recoveryDir,
            targetFileName: fileName,
          );
        } catch (_) {
          // Best-effort crash draft; SQLite commit remains authoritative.
        }
      });
    }

    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () {
      unawaited(flushNow());
    });
  }

  Future<void> flushNow() async {
    _debounceTimer?.cancel();
    if (!studioController.hasUnsavedChanges) return;

    final comp = studioController.composition;
    _draftGeneration++;
    _lastWrittenDraftJson = null;
    _setStatus(AutosaveStatus.saving);
    try {
      await _draftChain;
      await _repository.saveProject(comp);
      final draft = _draftFile(comp.id);
      if (await draft.exists()) {
        await draft.delete();
      }
      studioController.markSaved();
      _setStatus(AutosaveStatus.saved);
    } catch (_) {
      _setStatus(AutosaveStatus.error);
    }
  }

  void _setStatus(AutosaveStatus next) {
    if (_isDisposed || _status == next) return;
    _status = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    studioController.removeListener(_onStudioChanged);
    _debounceTimer?.cancel();
    if (studioController.hasUnsavedChanges) {
      final comp = studioController.composition;
      _draftGeneration++;
      unawaited(
        _draftChain.then((_) async {
          try {
            await _repository.saveProject(comp);
            final draft = _draftFile(comp.id);
            if (await draft.exists()) await draft.delete();
          } catch (_) {
            // Avoid unhandled async error if DB/storage closed during teardown.
          }
        }),
      );
    }
    super.dispose();
  }
}
