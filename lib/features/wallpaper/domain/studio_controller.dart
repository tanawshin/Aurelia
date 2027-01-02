import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/grid_alignment_engine.dart';
import 'package:marginalia/features/wallpaper/domain/note_to_composition_converter.dart';
import 'package:uuid/uuid.dart';

/// Interactive state controller for the Aurelia Wallpaper & Visual Composition Studio.
/// Provides undo/redo history, Instagram-inspired grid & dynamic alignment guides,
/// magnetic snapping, multi-selection, grouping/ungrouping, 3 distinct scaling ops
/// (font size, text-box width, element visual scale), edge-aware alignment/distribution,
/// equalise spacing, locking, layering, duplication, restore-original, and drawing.
class StudioController extends ChangeNotifier {
  StudioController(WallpaperComposition initial) : _current = initial;

  static const _uuid = Uuid();
  static const int _maxHistory = 60;

  WallpaperComposition _current;
  WallpaperComposition get composition => _current;

  GridSettings get gridSettings => _current.gridSettings;

  final List<WallpaperComposition> _undoStack = [];
  final List<WallpaperComposition> _redoStack = [];

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  bool _hasUnsavedChanges = false;
  bool get hasUnsavedChanges => _hasUnsavedChanges;

  String? _selectedElementId;
  String? get selectedElementId => _selectedElementId;

  bool isMultiSelectMode = false;
  final Set<String> _multiSelectedIds = {};

  Set<String> get selectedElementIds {
    if (_multiSelectedIds.isNotEmpty) {
      return Set.unmodifiable(_multiSelectedIds);
    }
    return _selectedElementId != null ? {_selectedElementId!} : const {};
  }

  List<CanvasElement> get selectedElements {
    final ids = selectedElementIds;
    return _current.elements.where((e) => ids.contains(e.id)).toList();
  }

  CanvasElement? get selectedElement => _selectedElementId == null
      ? null
      : _current.elements.where((e) => e.id == _selectedElementId).firstOrNull;

  bool get isGroupSelected {
    final els = selectedElements;
    if (els.length < 2) return false;
    final gid = els.first.groupId;
    if (gid == null || gid.isEmpty) return false;
    return els.every((e) => e.groupId == gid);
  }

  String get selectionSummaryLabel {
    final els = selectedElements;
    if (els.isEmpty) return '';
    if (isGroupSelected) return 'Group (${els.length})';
    if (els.length > 1) return '${els.length} Selected';
    return switch (els.first.kind) {
      ElementKind.notePage => 'Note Page',
      ElementKind.text => 'Text',
      ElementKind.image => 'Image',
      ElementKind.sticker => 'Sticker',
      ElementKind.shape => 'Shape',
    };
  }

  bool get showSafeAreaGuides => _current.gridSettings.showSafeAreaGuides;
  bool get canRestoreOriginal => _current.originalSnapshotJson != null;

  List<AlignmentGuideLine> activeGuides = const [];
  RotationGuideState? activeRotationGuide;

  // Drawing mode state
  bool isDrawingMode = false;
  bool isEraserMode = false;
  bool isHighlighterMode = false;
  int drawingColorValue = 0xFF403E34;
  double drawingStrokeWidth = 4.0;
  DrawingStroke? activeStroke;

  /// Warns if any text or notePage element sits inside typical Android
  /// lock-screen clock (top 18%) or bottom navigation/dock area (bottom 14%).
  bool hasSafeAreaWarningForRatio(double aspectRatio) {
    return _current.elements.any((e) {
      if (e.kind != ElementKind.text && e.kind != ElementKind.notePage) {
        return false;
      }
      final b = ElementBounds.estimate(e, aspectRatio: aspectRatio);
      return b.top < 0.16 || b.bottom > 0.88;
    });
  }

  bool get hasSafeAreaWarning => hasSafeAreaWarningForRatio(9 / 19.5);

  void markSaved() {
    _hasUnsavedChanges = false;
    notifyListeners();
  }

  void toggleMultiSelectMode() {
    isMultiSelectMode = !isMultiSelectMode;
    notifyListeners();
  }

  void selectElement(String? id) {
    if (id == null) {
      _multiSelectedIds.clear();
      if (_selectedElementId == null) return;
      _selectedElementId = null;
      notifyListeners();
      return;
    }

    if (isMultiSelectMode) {
      toggleMultiSelect(id);
      return;
    }

    final el = _current.elements.where((e) => e.id == id).firstOrNull;
    if (el == null) return;

    // Auto-select all members of a group when tapping any grouped element
    if (el.groupId != null && el.groupId!.isNotEmpty) {
      _multiSelectedIds
        ..clear()
        ..addAll(
          _current.elements
              .where((e) => e.groupId == el.groupId)
              .map((e) => e.id),
        );
      _selectedElementId = id;
      notifyListeners();
      return;
    }

    _multiSelectedIds.clear();
    if (_selectedElementId == id) return;
    _selectedElementId = id;
    notifyListeners();
  }

  void toggleMultiSelect(String id) {
    if (_multiSelectedIds.isEmpty && _selectedElementId != null) {
      _multiSelectedIds.add(_selectedElementId!);
    }
    if (_multiSelectedIds.contains(id)) {
      _multiSelectedIds.remove(id);
    } else {
      _multiSelectedIds.add(id);
    }
    _selectedElementId =
        _multiSelectedIds.isNotEmpty ? _multiSelectedIds.last : null;
    notifyListeners();
  }

  void updateGridSettings(GridSettings settings) {
    _current = _current.copyWith(gridSettings: settings);
    _hasUnsavedChanges = true;
    notifyListeners();
  }

  void toggleSafeAreaGuides() {
    updateGridSettings(
      gridSettings.copyWith(
        showSafeAreaGuides: !gridSettings.showSafeAreaGuides,
      ),
    );
  }

  void setDrawingMode(bool enabled) {
    isDrawingMode = enabled;
    if (enabled) {
      _selectedElementId = null;
      _multiSelectedIds.clear();
    }
    notifyListeners();
  }

  void _commit(WallpaperComposition next) {
    _undoStack.add(_current);
    if (_undoStack.length > _maxHistory) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
    _current = next;
    _hasUnsavedChanges = true;
    notifyListeners();
  }

  void undo() {
    if (!canUndo) return;
    _redoStack.add(_current);
    _current = _undoStack.removeLast();
    _hasUnsavedChanges = true;
    final existingIds = _current.elements.map((e) => e.id).toSet();
    _multiSelectedIds.removeWhere((id) => !existingIds.contains(id));
    if (_selectedElementId != null && !existingIds.contains(_selectedElementId)) {
      _selectedElementId =
          _multiSelectedIds.isNotEmpty ? _multiSelectedIds.last : null;
    }
    notifyListeners();
  }

  void redo() {
    if (!canRedo) return;
    _undoStack.add(_current);
    _current = _redoStack.removeLast();
    _hasUnsavedChanges = true;
    final existingIds = _current.elements.map((e) => e.id).toSet();
    _multiSelectedIds.removeWhere((id) => !existingIds.contains(id));
    if (_selectedElementId != null && !existingIds.contains(_selectedElementId)) {
      _selectedElementId =
          _multiSelectedIds.isNotEmpty ? _multiSelectedIds.last : null;
    }
    notifyListeners();
  }

  void rename(String newName) {
    _commit(_current.copyWith(name: newName));
  }

  void setAspectPreset(String preset, {double? customRatio}) {
    _commit(_current.copyWith(
      aspectPreset: preset,
      customAspectRatio: customRatio ?? _current.customAspectRatio,
    ));
  }

  void setOutputResolution(String resolution) {
    _commit(_current.copyWith(outputResolution: resolution));
  }

  void updateBackground(CompositionBackground bg) {
    _commit(_current.copyWith(background: bg));
  }

  void setLayout(CollageLayout? layout) {
    _commit(layout == null
        ? _current.copyWith(clearLayout: true)
        : _current.copyWith(layout: layout));
  }

  void updateLayoutSlotImage(String slotId, String? imagePath) {
    final layout = _current.layout;
    if (layout == null) return;
    final updatedSlots = layout.slots
        .map((s) => s.id == slotId
            ? (imagePath == null
                ? s.copyWith(clearImage: true)
                : s.copyWith(imagePath: imagePath))
            : s)
        .toList();
    _commit(_current.copyWith(layout: layout.copyWith(slots: updatedSlots)));
  }

  void applyTemplate(WallpaperComposition template) {
    _commit(template.copyWith(
      id: _current.id,
      sourceNoteId: _current.sourceNoteId,
      originalSnapshotJson: _current.originalSnapshotJson,
      gridSettings: _current.gridSettings,
    ));
    _selectedElementId = null;
    _multiSelectedIds.clear();
  }

  // --- Restore Original / Reset Typography ---

  void restoreOriginalComposition() {
    final raw = _current.originalSnapshotJson;
    if (raw == null || raw.isEmpty) return;
    final original = WallpaperComposition.fromJsonString(raw);
    _commit(
      original.copyWith(
        id: _current.id,
        name: _current.name,
        aspectPreset: _current.aspectPreset,
        customAspectRatio: _current.customAspectRatio,
        gridSettings: _current.gridSettings,
        outputResolution: _current.outputResolution,
        originalSnapshotJson: raw,
      ),
    );
    _selectedElementId =
        _current.elements.isNotEmpty ? _current.elements.first.id : null;
    _multiSelectedIds.clear();
    notifyListeners();
  }

  void resetSelectedTypography() {
    final el = selectedElement;
    if (el == null) return;

    CanvasElement? orig;
    final raw = _current.originalSnapshotJson;
    if (raw != null && raw.isNotEmpty) {
      final originalComp = WallpaperComposition.fromJsonString(raw);
      orig = originalComp.elements.where((e) => e.id == el.id).firstOrNull;
    }

    if (orig != null) {
      updateElement(
        el.copyWith(
          fontId: orig.fontId,
          fontSize: orig.fontSize,
          fontWeight: orig.fontWeight,
          lineSpacing: orig.lineSpacing,
          letterSpacing: orig.letterSpacing,
          colorValue: orig.colorValue,
          italic: orig.italic,
          underline: orig.underline,
          textAlign: orig.textAlign,
          scale: orig.scale,
          width: orig.width,
        ),
      );
    } else {
      updateElement(
        el.copyWith(
          fontId: el.kind == ElementKind.notePage ? 'inter' : 'libre_baskerville',
          fontSize: el.kind == ElementKind.notePage ? 16.0 : 20.0,
          fontWeight: 400,
          lineSpacing: el.kind == ElementKind.notePage ? 1.6 : 1.45,
          letterSpacing: 0.0,
          italic: false,
          underline: false,
          scale: 1.0,
        ),
      );
    }
  }

  // --- Element Operations ---

  CanvasElement addTextElement({
    String text = 'Tap to edit text',
    String fontId = 'libre_baskerville',
    double fontSize = 22.0,
    int colorValue = 0xFF403E34,
    double y = 0.5,
  }) {
    final el = CanvasElement(
      id: _uuid.v4(),
      kind: ElementKind.text,
      text: text,
      fontId: fontId,
      fontSize: fontSize,
      colorValue: colorValue,
      x: 0.5,
      y: y,
    );
    _commit(_current.copyWith(elements: [..._current.elements, el]));
    _multiSelectedIds.clear();
    _selectedElementId = el.id;
    notifyListeners();
    return el;
  }

  CanvasElement addImageElement(String imagePath) {
    final el = CanvasElement(
      id: _uuid.v4(),
      kind: ElementKind.image,
      imagePath: imagePath,
      x: 0.5,
      y: 0.5,
      width: 0.58,
      height: 0.34,
    );
    _commit(_current.copyWith(elements: [..._current.elements, el]));
    _multiSelectedIds.clear();
    _selectedElementId = el.id;
    notifyListeners();
    return el;
  }

  CanvasElement addStickerElement(String stickerId, {int colorValue = 0xFF829477}) {
    final el = CanvasElement(
      id: _uuid.v4(),
      kind: ElementKind.sticker,
      stickerId: stickerId,
      colorValue: colorValue,
      x: 0.5,
      y: 0.5,
      width: 0.22,
      height: 0.14,
    );
    _commit(_current.copyWith(elements: [..._current.elements, el]));
    _multiSelectedIds.clear();
    _selectedElementId = el.id;
    notifyListeners();
    return el;
  }

  CanvasElement addShapeElement(ShapeKind shapeKind, {int colorValue = 0xFF829477}) {
    final el = CanvasElement(
      id: _uuid.v4(),
      kind: ElementKind.shape,
      shapeKind: shapeKind,
      colorValue: colorValue,
      borderColorValue: colorValue,
      x: 0.5,
      y: 0.5,
      width: 0.38,
      height: shapeKind == ShapeKind.line || shapeKind == ShapeKind.arrow
          ? 0.06
          : 0.18,
    );
    _commit(_current.copyWith(elements: [..._current.elements, el]));
    _multiSelectedIds.clear();
    _selectedElementId = el.id;
    notifyListeners();
    return el;
  }

  void updateElement(CanvasElement updated, {bool recordHistory = true}) {
    final list = _current.elements
        .map((e) => e.id == updated.id ? updated : e)
        .toList();
    if (recordHistory) {
      _commit(_current.copyWith(elements: list));
    } else {
      _current = _current.copyWith(elements: list);
      _hasUnsavedChanges = true;
      notifyListeners();
    }
  }

  // --- Three Distinct Scaling Operations ---

  /// 1. Font Scaling: modifies actual `fontSize` property without changing width or scale.
  void scaleFontSizeLive(String id, double newFontSize) {
    final clamped = newFontSize.clamp(8.0, 96.0);
    final el = _current.elements.where((e) => e.id == id).firstOrNull;
    if (el == null || el.locked) return;
    updateElement(el.copyWith(fontSize: clamped), recordHistory: false);
  }

  void setFontSize(double newFontSize, {bool recordHistory = true}) {
    final clamped = newFontSize.clamp(8.0, 96.0);
    final ids = selectedElementIds;
    if (ids.isEmpty) return;
    final updated = _current.elements.map((e) {
      if (!ids.contains(e.id) || e.locked) return e;
      if (e.kind != ElementKind.text && e.kind != ElementKind.notePage) return e;
      return e.copyWith(fontSize: clamped);
    }).toList();
    if (recordHistory) {
      _commit(_current.copyWith(elements: updated));
    } else {
      _current = _current.copyWith(elements: updated);
      _hasUnsavedChanges = true;
      notifyListeners();
    }
  }

  /// 2. Text-Box Resizing: modifies container `width` (changes line wrapping
  /// dynamically) without altering `fontSize`, visual `scale`, or position.
  void resizeTextBoxWidthLive(String id, double newWidth) {
    final el = _current.elements.where((e) => e.id == id).firstOrNull;
    if (el == null || el.locked) return;
    updateElement(
      el.copyWith(width: newWidth.clamp(0.14, 0.96)),
      recordHistory: false,
    );
  }

  /// 3. Element Visual Scaling: modifies object `scale` while keeping text editable.
  void scaleElementLive(String id, double newScale) {
    final el = _current.elements.where((e) => e.id == id).firstOrNull;
    if (el == null || el.locked) return;
    updateElement(
      el.copyWith(scale: newScale.clamp(0.30, 3.5)),
      recordHistory: false,
    );
  }

  /// Dedicated rotation with magnetic angle snapping (0°, 45°, 90°, 135°, 180°,
  /// 225°, 270°, 315°). Never alters element position, width, or font properties.
  void rotateElementLive(String id, double rawRadians) {
    final el = _current.elements.where((e) => e.id == id).firstOrNull;
    if (el == null || el.locked) return;

    final rotSnap = GridAlignmentEngine.computeRotationSnap(
      rawRadians: rawRadians,
      settings: gridSettings,
    );

    activeRotationGuide = RotationGuideState(
      centerX: el.x,
      centerY: el.y,
      angleRadians: rotSnap.radians,
      degrees: rotSnap.normalizedDegrees,
      isSnapped: rotSnap.isSnapped,
    );

    updateElement(
      el.copyWith(rotation: rotSnap.radians),
      recordHistory: false,
    );
  }

  /// Group Scaling: scales all selected elements proportionally around their centroid.
  void scaleSelectedGroupLive(
    double scaleFactor,
    Map<String, CanvasElement> startSnapshot,
  ) {
    final targets = startSnapshot.values.where((e) => !e.locked).toList();
    if (targets.isEmpty) return;

    final cx = targets.map((e) => e.x).reduce((a, b) => a + b) / targets.length;
    final cy = targets.map((e) => e.y).reduce((a, b) => a + b) / targets.length;

    final updated = _current.elements.map((e) {
      final start = startSnapshot[e.id];
      if (start == null || start.locked) return e;
      final newScale = (start.scale * scaleFactor).clamp(0.30, 3.5);
      final nx = (cx + (start.x - cx) * scaleFactor).clamp(0.02, 0.98);
      final ny = (cy + (start.y - cy) * scaleFactor).clamp(0.02, 0.98);
      return e.copyWith(scale: newScale, x: nx, y: ny);
    }).toList();

    _current = _current.copyWith(elements: updated);
    _hasUnsavedChanges = true;
    notifyListeners();
  }

  /// Live drag/scale/rotate with independent position snapping & rotation snapping.
  void transformElementLive({
    required String id,
    required double x,
    required double y,
    required double scale,
    required double rotation,
    double aspectRatio = 9 / 19.5,
  }) {
    final el = _current.elements.where((e) => e.id == id).firstOrNull;
    if (el == null || el.locked) return;

    final snap = GridAlignmentEngine.computeSnap(
      moving: el,
      rawX: x,
      rawY: y,
      allElements: _current.elements,
      settings: gridSettings,
      aspectRatio: aspectRatio,
    );

    activeGuides = snap.guides;

    double finalRotation = rotation;
    if ((rotation - el.rotation).abs() > 0.002) {
      final rotSnap = GridAlignmentEngine.computeRotationSnap(
        rawRadians: rotation,
        settings: gridSettings,
      );
      finalRotation = rotSnap.radians;
      activeRotationGuide = RotationGuideState(
        centerX: snap.x,
        centerY: snap.y,
        angleRadians: rotSnap.radians,
        degrees: rotSnap.normalizedDegrees,
        isSnapped: rotSnap.isSnapped,
      );
    } else {
      activeRotationGuide = null;
    }

    updateElement(
      el.copyWith(
        x: snap.x,
        y: snap.y,
        scale: scale.clamp(0.30, 3.5),
        rotation: finalRotation,
      ),
      recordHistory: false,
    );
  }

  /// Moves all multi-selected or grouped elements together while snapping the anchor.
  void moveSelectedGroupLive({
    required Offset normalizedDelta,
    required Map<String, CanvasElement> startSnapshot,
    required String anchorId,
    double aspectRatio = 9 / 19.5,
  }) {
    final anchorStart = startSnapshot[anchorId];
    if (anchorStart == null || anchorStart.locked) return;

    final snap = GridAlignmentEngine.computeSnap(
      moving: anchorStart,
      rawX: anchorStart.x + normalizedDelta.dx,
      rawY: anchorStart.y + normalizedDelta.dy,
      allElements: _current.elements,
      settings: gridSettings,
      ignoreElementIds: startSnapshot.keys.toSet(),
      aspectRatio: aspectRatio,
    );

    activeGuides = snap.guides;
    final dx = snap.x - anchorStart.x;
    final dy = snap.y - anchorStart.y;

    final updated = _current.elements.map((e) {
      final start = startSnapshot[e.id];
      if (start == null || start.locked) return e;
      return e.copyWith(
        x: (start.x + dx).clamp(0.02, 0.98),
        y: (start.y + dy).clamp(0.02, 0.98),
      );
    }).toList();

    _current = _current.copyWith(elements: updated);
    _hasUnsavedChanges = true;
    notifyListeners();
  }

  void endTransformGesture(WallpaperComposition beforeGesture) {
    activeGuides = const [];
    activeRotationGuide = null;
    _undoStack.add(beforeGesture);
    if (_undoStack.length > _maxHistory) _undoStack.removeAt(0);
    _redoStack.clear();
    notifyListeners();
  }

  // --- Grouping ---

  void groupSelected() {
    final ids = selectedElementIds;
    if (ids.length < 2) return;
    final gid = _uuid.v4();
    final updated = _current.elements
        .map((e) => ids.contains(e.id) ? e.copyWith(groupId: gid) : e)
        .toList();
    _commit(_current.copyWith(elements: updated));
  }

  void ungroupSelected() {
    final ids = selectedElementIds;
    if (ids.isEmpty) return;
    final updated = _current.elements
        .map((e) => ids.contains(e.id) ? e.copyWith(clearGroupId: true) : e)
        .toList();
    _commit(_current.copyWith(elements: updated));
  }

  // --- Edge-Aware Precision Alignment & Distribution ---

  void alignLeft({double aspectRatio = 9 / 19.5}) {
    final els = selectedElements.where((e) => !e.locked).toList();
    if (els.isEmpty) return;
    final boundsMap = {
      for (final e in els) e.id: ElementBounds.estimate(e, aspectRatio: aspectRatio),
    };
    final targetLeft = els.length == 1
        ? GridAlignmentEngine.canvasMargin
        : boundsMap.values.map((b) => b.left).reduce(math.min);

    final updated = _current.elements.map((e) {
      final b = boundsMap[e.id];
      if (b == null) return e;
      return e.copyWith(x: (targetLeft + b.width / 2).clamp(0.05, 0.95));
    }).toList();
    _commit(_current.copyWith(elements: updated));
  }

  void alignRight({double aspectRatio = 9 / 19.5}) {
    final els = selectedElements.where((e) => !e.locked).toList();
    if (els.isEmpty) return;
    final boundsMap = {
      for (final e in els) e.id: ElementBounds.estimate(e, aspectRatio: aspectRatio),
    };
    final targetRight = els.length == 1
        ? 1.0 - GridAlignmentEngine.canvasMargin
        : boundsMap.values.map((b) => b.right).reduce(math.max);

    final updated = _current.elements.map((e) {
      final b = boundsMap[e.id];
      if (b == null) return e;
      return e.copyWith(x: (targetRight - b.width / 2).clamp(0.05, 0.95));
    }).toList();
    _commit(_current.copyWith(elements: updated));
  }

  void alignCenterH() {
    final els = selectedElements.where((e) => !e.locked).toList();
    if (els.isEmpty) return;
    final targetX = els.length == 1
        ? 0.5
        : els.map((e) => e.x).reduce((a, b) => a + b) / els.length;
    final ids = els.map((e) => e.id).toSet();
    final updated = _current.elements
        .map((e) => ids.contains(e.id) ? e.copyWith(x: targetX) : e)
        .toList();
    _commit(_current.copyWith(elements: updated));
  }

  void alignTop({double aspectRatio = 9 / 19.5}) {
    final els = selectedElements.where((e) => !e.locked).toList();
    if (els.isEmpty) return;
    final boundsMap = {
      for (final e in els) e.id: ElementBounds.estimate(e, aspectRatio: aspectRatio),
    };
    final targetTop = els.length == 1
        ? GridAlignmentEngine.canvasMargin
        : boundsMap.values.map((b) => b.top).reduce(math.min);

    final updated = _current.elements.map((e) {
      final b = boundsMap[e.id];
      if (b == null) return e;
      return e.copyWith(y: (targetTop + b.height / 2).clamp(0.05, 0.95));
    }).toList();
    _commit(_current.copyWith(elements: updated));
  }

  void alignBottom({double aspectRatio = 9 / 19.5}) {
    final els = selectedElements.where((e) => !e.locked).toList();
    if (els.isEmpty) return;
    final boundsMap = {
      for (final e in els) e.id: ElementBounds.estimate(e, aspectRatio: aspectRatio),
    };
    final targetBottom = els.length == 1
        ? 1.0 - GridAlignmentEngine.canvasMargin
        : boundsMap.values.map((b) => b.bottom).reduce(math.max);

    final updated = _current.elements.map((e) {
      final b = boundsMap[e.id];
      if (b == null) return e;
      return e.copyWith(y: (targetBottom - b.height / 2).clamp(0.05, 0.95));
    }).toList();
    _commit(_current.copyWith(elements: updated));
  }

  void alignMiddleV() {
    final els = selectedElements.where((e) => !e.locked).toList();
    if (els.isEmpty) return;
    final targetY = els.length == 1
        ? 0.5
        : els.map((e) => e.y).reduce((a, b) => a + b) / els.length;
    final ids = els.map((e) => e.id).toSet();
    final updated = _current.elements
        .map((e) => ids.contains(e.id) ? e.copyWith(y: targetY) : e)
        .toList();
    _commit(_current.copyWith(elements: updated));
  }

  void alignSelected({double? x, double? y}) {
    final ids = selectedElementIds;
    if (ids.isEmpty) return;
    final updated = _current.elements.map((e) {
      if (!ids.contains(e.id) || e.locked) return e;
      return e.copyWith(x: x ?? e.x, y: y ?? e.y);
    }).toList();
    _commit(_current.copyWith(elements: updated));
  }

  void distributeVertically() {
    final targets = _current.elements
        .where((e) => selectedElementIds.length >= 3
            ? selectedElementIds.contains(e.id)
            : true)
        .where((e) => !e.locked)
        .toList();
    if (targets.length < 3) return;
    targets.sort((a, b) => a.y.compareTo(b.y));
    final firstY = targets.first.y;
    final lastY = targets.last.y;
    final step = (lastY - firstY) / (targets.length - 1);
    final newYMap = <String, double>{};
    for (var i = 0; i < targets.length; i++) {
      newYMap[targets[i].id] = firstY + step * i;
    }
    final updated = _current.elements
        .map((e) => newYMap.containsKey(e.id) ? e.copyWith(y: newYMap[e.id]!) : e)
        .toList();
    _commit(_current.copyWith(elements: updated));
  }

  void distributeHorizontally() {
    final targets = _current.elements
        .where((e) => selectedElementIds.length >= 3
            ? selectedElementIds.contains(e.id)
            : true)
        .where((e) => !e.locked)
        .toList();
    if (targets.length < 3) return;
    targets.sort((a, b) => a.x.compareTo(b.x));
    final firstX = targets.first.x;
    final lastX = targets.last.x;
    final step = (lastX - firstX) / (targets.length - 1);
    final newXMap = <String, double>{};
    for (var i = 0; i < targets.length; i++) {
      newXMap[targets[i].id] = firstX + step * i;
    }
    final updated = _current.elements
        .map((e) => newXMap.containsKey(e.id) ? e.copyWith(x: newXMap[e.id]!) : e)
        .toList();
    _commit(_current.copyWith(elements: updated));
  }

  void equaliseVerticalSpacing({double aspectRatio = 9 / 19.5}) {
    final targets = _current.elements
        .where((e) => selectedElementIds.length >= 3
            ? selectedElementIds.contains(e.id)
            : true)
        .where((e) => !e.locked)
        .toList();
    if (targets.length < 3) return;
    final bounds = {
      for (final e in targets)
        e.id: ElementBounds.estimate(e, aspectRatio: aspectRatio),
    };
    targets.sort((a, b) => bounds[a.id]!.top.compareTo(bounds[b.id]!.top));
    final totalSpan =
        bounds[targets.last.id]!.bottom - bounds[targets.first.id]!.top;
    final totalHeights =
        targets.fold<double>(0.0, (sum, e) => sum + bounds[e.id]!.height);
    final gap = (totalSpan - totalHeights) / (targets.length - 1);

    final newYMap = <String, double>{};
    double cursor = bounds[targets.first.id]!.top;
    for (final e in targets) {
      final h = bounds[e.id]!.height;
      newYMap[e.id] = (cursor + h / 2).clamp(0.05, 0.95);
      cursor += h + gap;
    }
    final updated = _current.elements
        .map((e) => newYMap.containsKey(e.id) ? e.copyWith(y: newYMap[e.id]!) : e)
        .toList();
    _commit(_current.copyWith(elements: updated));
  }

  void equaliseHorizontalSpacing({double aspectRatio = 9 / 19.5}) {
    final targets = _current.elements
        .where((e) => selectedElementIds.length >= 3
            ? selectedElementIds.contains(e.id)
            : true)
        .where((e) => !e.locked)
        .toList();
    if (targets.length < 3) return;
    final bounds = {
      for (final e in targets)
        e.id: ElementBounds.estimate(e, aspectRatio: aspectRatio),
    };
    targets.sort((a, b) => bounds[a.id]!.left.compareTo(bounds[b.id]!.left));
    final totalSpan =
        bounds[targets.last.id]!.right - bounds[targets.first.id]!.left;
    final totalWidths =
        targets.fold<double>(0.0, (sum, e) => sum + bounds[e.id]!.width);
    final gap = (totalSpan - totalWidths) / (targets.length - 1);

    final newXMap = <String, double>{};
    double cursor = bounds[targets.first.id]!.left;
    for (final e in targets) {
      final w = bounds[e.id]!.width;
      newXMap[e.id] = (cursor + w / 2).clamp(0.05, 0.95);
      cursor += w + gap;
    }
    final updated = _current.elements
        .map((e) => newXMap.containsKey(e.id) ? e.copyWith(x: newXMap[e.id]!) : e)
        .toList();
    _commit(_current.copyWith(elements: updated));
  }

  // --- Multi-element Mutations ---

  void duplicateSelected() {
    final els = selectedElements;
    if (els.isEmpty) return;
    final newGroupId = els.length >= 2 ? _uuid.v4() : null;
    final copies = els
        .map((e) => newGroupId != null
            ? e.duplicate().copyWith(groupId: newGroupId)
            : e.duplicate())
        .toList();
    _commit(_current.copyWith(elements: [..._current.elements, ...copies]));
    _multiSelectedIds
      ..clear()
      ..addAll(copies.length > 1 ? copies.map((c) => c.id) : const []);
    _selectedElementId = copies.last.id;
    notifyListeners();
  }

  // --- Optional Note Title & Creation Date Toggles ---

  bool get hasSourceNoteTitle =>
      (_current.sourceNoteTitle?.trim().isNotEmpty ?? false);

  bool get hasSourceNoteCreationDate => _current.sourceNoteCreatedAt != null;

  /// Toggles the independent Note Title text layer on or off (undoable).
  /// Returns `false` if enabling was requested but the original note has no title.
  bool setIncludeNoteTitle(
    bool include, {
    int? colorValue,
    String? fontId,
  }) {
    if (!include) {
      final remaining = _current.elements
          .where((e) => e.metadataRole != 'note_title')
          .toList();
      final removedIds = _current.elements
          .where((e) => e.metadataRole == 'note_title')
          .map((e) => e.id)
          .toSet();
      if (_selectedElementId != null && removedIds.contains(_selectedElementId)) {
        _selectedElementId = null;
      }
      _multiSelectedIds.removeAll(removedIds);
      _commit(
        _current.copyWith(
          elements: remaining,
          includeNoteTitle: false,
        ),
      );
      return true;
    }

    final title = _current.sourceNoteTitle?.trim() ?? '';
    if (title.isEmpty) return false;

    final existing = _current.elements
        .where((e) => e.metadataRole == 'note_title')
        .firstOrNull;
    if (existing != null) {
      _commit(_current.copyWith(includeNoteTitle: true));
      selectElement(existing.id);
      return true;
    }

    final titleEl = NoteToCompositionConverter.createNoteTitleElement(
      title: title,
      fontId: fontId ?? 'libre_baskerville',
      colorValue: colorValue ?? 0xFF403E34,
      y: 0.14,
      shadowEnabled: _current.background.kind == BackgroundKind.image,
    );
    _commit(
      _current.copyWith(
        elements: [..._current.elements, titleEl],
        includeNoteTitle: true,
      ),
    );
    _multiSelectedIds.clear();
    _selectedElementId = titleEl.id;
    notifyListeners();
    return true;
  }

  /// Toggles the independent Note Creation Date text layer on or off (undoable).
  /// Returns `false` if enabling was requested but original creation date is unavailable.
  bool setIncludeCreationDate(
    bool include, {
    int? colorValue,
    String? fontId,
    String? locale,
  }) {
    if (!include) {
      final remaining = _current.elements
          .where((e) => e.metadataRole != 'note_date')
          .toList();
      final removedIds = _current.elements
          .where((e) => e.metadataRole == 'note_date')
          .map((e) => e.id)
          .toSet();
      if (_selectedElementId != null && removedIds.contains(_selectedElementId)) {
        _selectedElementId = null;
      }
      _multiSelectedIds.removeAll(removedIds);
      _commit(
        _current.copyWith(
          elements: remaining,
          includeCreationDate: false,
        ),
      );
      return true;
    }

    final createdAt = _current.sourceNoteCreatedAt;
    if (createdAt == null) return false;

    final existing = _current.elements
        .where((e) => e.metadataRole == 'note_date')
        .firstOrNull;
    if (existing != null) {
      _commit(_current.copyWith(includeCreationDate: true));
      selectElement(existing.id);
      return true;
    }

    final hasTitleOnCanvas =
        _current.elements.any((e) => e.metadataRole == 'note_title');
    final dateEl = NoteToCompositionConverter.createCreationDateElement(
      createdAt: createdAt,
      fontId: fontId ?? 'inter',
      colorValue: colorValue ?? 0xFF6B675B,
      y: hasTitleOnCanvas ? 0.21 : 0.14,
      shadowEnabled: _current.background.kind == BackgroundKind.image,
      locale: locale,
    );
    _commit(
      _current.copyWith(
        elements: [..._current.elements, dateEl],
        includeCreationDate: true,
      ),
    );
    _multiSelectedIds.clear();
    _selectedElementId = dateEl.id;
    notifyListeners();
    return true;
  }

  void deleteSelected() {
    final ids = selectedElementIds;
    if (ids.isEmpty) return;
    final next = _current.elements.where((e) => !ids.contains(e.id)).toList();
    final stillHasTitle = next.any((e) => e.metadataRole == 'note_title');
    final stillHasDate = next.any((e) => e.metadataRole == 'note_date');
    _selectedElementId = null;
    _multiSelectedIds.clear();
    _commit(
      _current.copyWith(
        elements: next,
        includeNoteTitle: _current.includeNoteTitle && stillHasTitle,
        includeCreationDate: _current.includeCreationDate && stillHasDate,
      ),
    );
  }

  void bringSelectedToFront() {
    final ids = selectedElementIds;
    if (ids.isEmpty) return;
    final rest = _current.elements.where((e) => !ids.contains(e.id)).toList();
    final sel = _current.elements.where((e) => ids.contains(e.id)).toList();
    _commit(_current.copyWith(elements: [...rest, ...sel]));
  }

  void sendSelectedToBack() {
    final ids = selectedElementIds;
    if (ids.isEmpty) return;
    final rest = _current.elements.where((e) => !ids.contains(e.id)).toList();
    final sel = _current.elements.where((e) => ids.contains(e.id)).toList();
    _commit(_current.copyWith(elements: [...sel, ...rest]));
  }

  void toggleLockSelected() {
    final els = selectedElements;
    if (els.isEmpty) return;
    final shouldLock = els.any((e) => !e.locked);
    final ids = els.map((e) => e.id).toSet();
    final updated = _current.elements
        .map((e) => ids.contains(e.id) ? e.copyWith(locked: shouldLock) : e)
        .toList();
    _commit(_current.copyWith(elements: updated));
  }

  void resetSelectedPosition() {
    final ids = selectedElementIds;
    if (ids.isEmpty) return;
    final updated = _current.elements
        .map((e) => ids.contains(e.id) && !e.locked
            ? e.copyWith(x: 0.5, y: 0.5, rotation: 0.0, scale: 1.0)
            : e)
        .toList();
    _commit(_current.copyWith(elements: updated));
  }

  // --- Freehand Drawing ---

  void startStroke(Offset normalizedPoint) {
    if (isEraserMode) {
      _eraseNear(normalizedPoint);
      return;
    }
    activeStroke = DrawingStroke(
      points: [normalizedPoint],
      colorValue: drawingColorValue,
      strokeWidth:
          isHighlighterMode ? drawingStrokeWidth * 3.0 : drawingStrokeWidth,
      isHighlighter: isHighlighterMode,
    );
    notifyListeners();
  }

  void appendStrokePoint(Offset normalizedPoint) {
    if (isEraserMode) {
      _eraseNear(normalizedPoint);
      return;
    }
    final s = activeStroke;
    if (s == null) return;
    activeStroke = DrawingStroke(
      points: [...s.points, normalizedPoint],
      colorValue: s.colorValue,
      strokeWidth: s.strokeWidth,
      isHighlighter: s.isHighlighter,
    );
    notifyListeners();
  }

  void endStroke() {
    final s = activeStroke;
    if (s == null) return;
    activeStroke = null;
    if (s.points.length >= 2) {
      _commit(_current.copyWith(drawings: [..._current.drawings, s]));
    } else {
      notifyListeners();
    }
  }

  void _eraseNear(Offset point) {
    final remaining = _current.drawings.where((stroke) {
      return !stroke.points.any((p) => (p - point).distance < 0.045);
    }).toList();
    if (remaining.length != _current.drawings.length) {
      _commit(_current.copyWith(drawings: remaining));
    }
  }
}
