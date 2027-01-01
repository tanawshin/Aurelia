import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:uuid/uuid.dart';

/// Interactive state controller for the Aurelia Wallpaper & Visual Composition Studio.
/// Provides undo/redo history, snapping alignment guides, safe-area warnings,
/// element layering, locking, duplication, and freehand drawing.
class StudioController extends ChangeNotifier {
  StudioController(WallpaperComposition initial) : _current = initial;

  static const _uuid = Uuid();
  static const int _maxHistory = 50;

  WallpaperComposition _current;
  WallpaperComposition get composition => _current;

  final List<WallpaperComposition> _undoStack = [];
  final List<WallpaperComposition> _redoStack = [];

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  bool _hasUnsavedChanges = false;
  bool get hasUnsavedChanges => _hasUnsavedChanges;

  String? _selectedElementId;
  String? get selectedElementId => _selectedElementId;

  CanvasElement? get selectedElement => _selectedElementId == null
      ? null
      : _current.elements.where((e) => e.id == _selectedElementId).firstOrNull;

  bool snappingEnabled = true;
  bool showSafeAreaGuides = false;
  bool showVerticalCenterGuide = false;
  bool showHorizontalCenterGuide = false;

  // Drawing mode state
  bool isDrawingMode = false;
  bool isEraserMode = false;
  bool isHighlighterMode = false;
  int drawingColorValue = 0xFF403E34;
  double drawingStrokeWidth = 4.0;
  DrawingStroke? activeStroke;

  /// Warns if any text element is placed inside typical Android lock-screen clock
  /// (top 22%) or bottom navigation/dock area (bottom 14%).
  bool get hasSafeAreaWarning {
    return _current.elements.any(
      (e) => e.kind == ElementKind.text && (e.y < 0.20 || e.y > 0.86),
    );
  }

  void markSaved() {
    _hasUnsavedChanges = false;
    notifyListeners();
  }

  void selectElement(String? id) {
    if (_selectedElementId == id) return;
    _selectedElementId = id;
    notifyListeners();
  }

  void toggleSnapping() {
    snappingEnabled = !snappingEnabled;
    notifyListeners();
  }

  void toggleSafeAreaGuides() {
    showSafeAreaGuides = !showSafeAreaGuides;
    notifyListeners();
  }

  void setDrawingMode(bool enabled) {
    isDrawingMode = enabled;
    if (enabled) _selectedElementId = null;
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
    if (_selectedElementId != null &&
        !_current.elements.any((e) => e.id == _selectedElementId)) {
      _selectedElementId = null;
    }
    notifyListeners();
  }

  void redo() {
    if (!canRedo) return;
    _undoStack.add(_current);
    _current = _redoStack.removeLast();
    _hasUnsavedChanges = true;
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
    ));
    _selectedElementId = null;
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
      height: shapeKind == ShapeKind.line || shapeKind == ShapeKind.arrow ? 0.06 : 0.18,
    );
    _commit(_current.copyWith(elements: [..._current.elements, el]));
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

  /// Live drag/scale/rotate with optional center-snapping & visual alignment guides.
  void transformElementLive({
    required String id,
    required double x,
    required double y,
    required double scale,
    required double rotation,
  }) {
    final el = _current.elements.where((e) => e.id == id).firstOrNull;
    if (el == null || el.locked) return;

    double nx = x.clamp(0.05, 0.95);
    double ny = y.clamp(0.05, 0.95);
    bool snapV = false;
    bool snapH = false;

    if (snappingEnabled) {
      if ((nx - 0.5).abs() < 0.025) {
        nx = 0.5;
        snapV = true;
      }
      if ((ny - 0.5).abs() < 0.025) {
        ny = 0.5;
        snapH = true;
      }
    }

    showVerticalCenterGuide = snapV;
    showHorizontalCenterGuide = snapH;

    updateElement(
      el.copyWith(
        x: nx,
        y: ny,
        scale: scale.clamp(0.35, 3.5),
        rotation: rotation,
      ),
      recordHistory: false,
    );
  }

  void endTransformGesture(WallpaperComposition beforeGesture) {
    showVerticalCenterGuide = false;
    showHorizontalCenterGuide = false;
    _undoStack.add(beforeGesture);
    if (_undoStack.length > _maxHistory) _undoStack.removeAt(0);
    _redoStack.clear();
    notifyListeners();
  }

  void duplicateSelected() {
    final el = selectedElement;
    if (el == null) return;
    final copy = el.duplicate();
    _commit(_current.copyWith(elements: [..._current.elements, copy]));
    _selectedElementId = copy.id;
    notifyListeners();
  }

  void deleteSelected() {
    if (_selectedElementId == null) return;
    final next = _current.elements.where((e) => e.id != _selectedElementId).toList();
    _selectedElementId = null;
    _commit(_current.copyWith(elements: next));
  }

  void bringSelectedToFront() {
    final el = selectedElement;
    if (el == null) return;
    final rest = _current.elements.where((e) => e.id != el.id).toList();
    _commit(_current.copyWith(elements: [...rest, el]));
  }

  void sendSelectedToBack() {
    final el = selectedElement;
    if (el == null) return;
    final rest = _current.elements.where((e) => e.id != el.id).toList();
    _commit(_current.copyWith(elements: [el, ...rest]));
  }

  void toggleLockSelected() {
    final el = selectedElement;
    if (el == null) return;
    updateElement(el.copyWith(locked: !el.locked));
  }

  void resetSelectedPosition() {
    final el = selectedElement;
    if (el == null || el.locked) return;
    updateElement(el.copyWith(x: 0.5, y: 0.5, rotation: 0.0, scale: 1.0));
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
      strokeWidth: isHighlighterMode ? drawingStrokeWidth * 3.0 : drawingStrokeWidth,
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
