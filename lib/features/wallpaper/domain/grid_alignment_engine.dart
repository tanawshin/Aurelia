import 'dart:math' as math;

import 'package:marginalia/features/wallpaper/domain/composition_models.dart';

enum GridType {
  square('Square', 8),
  grid3x3('3×3', 3),
  grid4x4('4×4', 4),
  grid5x5('5×5', 5),
  grid6x6('6×6', 6);

  const GridType(this.label, this.divisions);
  final String label;
  final int divisions;
}

class GridSettings {
  const GridSettings({
    this.visible = false,
    this.gridType = GridType.grid3x3,
    this.showCenterLines = true,
    this.showMarginGuides = false,
    this.showSafeAreaGuides = false,
    this.snapToGrid = true,
    this.snapToCanvas = true,
    this.snapToElements = true,
    this.snapToCenter = true,
  });

  final bool visible;
  final GridType gridType;
  final bool showCenterLines;
  final bool showMarginGuides;
  final bool showSafeAreaGuides;
  final bool snapToGrid;
  final bool snapToCanvas;
  final bool snapToElements;
  final bool snapToCenter;

  bool get anySnappingEnabled =>
      snapToGrid || snapToCanvas || snapToElements || snapToCenter;

  GridSettings copyWith({
    bool? visible,
    GridType? gridType,
    bool? showCenterLines,
    bool? showMarginGuides,
    bool? showSafeAreaGuides,
    bool? snapToGrid,
    bool? snapToCanvas,
    bool? snapToElements,
    bool? snapToCenter,
  }) {
    return GridSettings(
      visible: visible ?? this.visible,
      gridType: gridType ?? this.gridType,
      showCenterLines: showCenterLines ?? this.showCenterLines,
      showMarginGuides: showMarginGuides ?? this.showMarginGuides,
      showSafeAreaGuides: showSafeAreaGuides ?? this.showSafeAreaGuides,
      snapToGrid: snapToGrid ?? this.snapToGrid,
      snapToCanvas: snapToCanvas ?? this.snapToCanvas,
      snapToElements: snapToElements ?? this.snapToElements,
      snapToCenter: snapToCenter ?? this.snapToCenter,
    );
  }

  Map<String, dynamic> toJson() => {
        'visible': visible,
        'gridType': gridType.name,
        'showCenterLines': showCenterLines,
        'showMarginGuides': showMarginGuides,
        'showSafeAreaGuides': showSafeAreaGuides,
        'snapToGrid': snapToGrid,
        'snapToCanvas': snapToCanvas,
        'snapToElements': snapToElements,
        'snapToCenter': snapToCenter,
      };

  factory GridSettings.fromJson(Map<String, dynamic> json) => GridSettings(
        visible: (json['visible'] as bool?) ?? false,
        gridType: GridType.values.firstWhere(
          (g) => g.name == json['gridType'],
          orElse: () => GridType.grid3x3,
        ),
        showCenterLines: (json['showCenterLines'] as bool?) ?? true,
        showMarginGuides: (json['showMarginGuides'] as bool?) ?? false,
        showSafeAreaGuides: (json['showSafeAreaGuides'] as bool?) ?? false,
        snapToGrid: (json['snapToGrid'] as bool?) ?? true,
        snapToCanvas: (json['snapToCanvas'] as bool?) ?? true,
        snapToElements: (json['snapToElements'] as bool?) ?? true,
        snapToCenter: (json['snapToCenter'] as bool?) ?? true,
      );
}

enum GuideOrientation { vertical, horizontal }

class AlignmentGuideLine {
  const AlignmentGuideLine({
    required this.orientation,
    required this.position,
    this.isEqualSpacing = false,
  });

  final GuideOrientation orientation;
  /// Normalized position 0..1 along X (for vertical) or Y (for horizontal)
  final double position;
  final bool isEqualSpacing;
}

class SnapResult {
  const SnapResult({
    required this.x,
    required this.y,
    required this.guides,
  });

  final double x;
  final double y;
  final List<AlignmentGuideLine> guides;
}

/// Reusable Instagram-inspired Grid, Dynamic Alignment & Magnetic Snapping Engine.
class GridAlignmentEngine {
  static const double snapThreshold = 0.022;
  static const double canvasMargin = 0.06;

  /// Computes snapped (x, y) coordinates and active temporary alignment guides
  /// for a moving element relative to the canvas, grid, and all other elements.
  static SnapResult computeSnap({
    required CanvasElement moving,
    required double rawX,
    required double rawY,
    required List<CanvasElement> allElements,
    required GridSettings settings,
  }) {
    double nx = rawX.clamp(0.05, 0.95);
    double ny = rawY.clamp(0.05, 0.95);
    final guides = <AlignmentGuideLine>[];

    if (!settings.anySnappingEnabled) {
      return SnapResult(x: nx, y: ny, guides: const []);
    }

    final others = allElements.where((e) => e.id != moving.id).toList();
    bool snappedX = false;
    bool snappedY = false;

    // 1. Canvas Center Lines
    if (settings.snapToCenter) {
      if ((nx - 0.5).abs() <= snapThreshold) {
        nx = 0.5;
        snappedX = true;
        guides.add(const AlignmentGuideLine(
          orientation: GuideOrientation.vertical,
          position: 0.5,
        ));
      }
      if ((ny - 0.5).abs() <= snapThreshold) {
        ny = 0.5;
        snappedY = true;
        guides.add(const AlignmentGuideLine(
          orientation: GuideOrientation.horizontal,
          position: 0.5,
        ));
      }
    }

    // 2. Canvas Edges / Margins
    if (settings.snapToCanvas) {
      if (!snappedX) {
        for (final edge in [canvasMargin, 1.0 - canvasMargin]) {
          if ((nx - edge).abs() <= snapThreshold) {
            nx = edge;
            snappedX = true;
            guides.add(AlignmentGuideLine(
              orientation: GuideOrientation.vertical,
              position: edge,
            ));
            break;
          }
        }
      }
      if (!snappedY) {
        for (final edge in [canvasMargin, 1.0 - canvasMargin]) {
          if ((ny - edge).abs() <= snapThreshold) {
            ny = edge;
            snappedY = true;
            guides.add(AlignmentGuideLine(
              orientation: GuideOrientation.horizontal,
              position: edge,
            ));
            break;
          }
        }
      }
    }

    // 3. Element-to-Element Alignment (center, left, right, top, bottom)
    if (settings.snapToElements) {
      for (final other in others) {
        if (!snappedX && (nx - other.x).abs() <= snapThreshold) {
          nx = other.x;
          snappedX = true;
          guides.add(AlignmentGuideLine(
            orientation: GuideOrientation.vertical,
            position: other.x,
          ));
        }
        if (!snappedY && (ny - other.y).abs() <= snapThreshold) {
          ny = other.y;
          snappedY = true;
          guides.add(AlignmentGuideLine(
            orientation: GuideOrientation.horizontal,
            position: other.y,
          ));
        }
      }

      // Equal vertical spacing detection when 2+ other elements exist
      if (!snappedY && others.length >= 2) {
        final sorted = [...others]..sort((a, b) => a.y.compareTo(b.y));
        for (var i = 0; i < sorted.length - 1; i++) {
          final gap = sorted[i + 1].y - sorted[i].y;
          if (gap < 0.05) continue;
          final belowTarget = sorted[i + 1].y + gap;
          final aboveTarget = sorted[i].y - gap;
          if (belowTarget <= 0.95 && (ny - belowTarget).abs() <= snapThreshold) {
            ny = belowTarget;
            snappedY = true;
            guides.add(AlignmentGuideLine(
              orientation: GuideOrientation.horizontal,
              position: ny,
              isEqualSpacing: true,
            ));
            break;
          }
          if (aboveTarget >= 0.05 && (ny - aboveTarget).abs() <= snapThreshold) {
            ny = aboveTarget;
            snappedY = true;
            guides.add(AlignmentGuideLine(
              orientation: GuideOrientation.horizontal,
              position: ny,
              isEqualSpacing: true,
            ));
            break;
          }
        }
      }
    }

    // 4. Grid Lines & Intersections
    if (settings.snapToGrid && settings.visible) {
      final divs = math.max(2, settings.gridType.divisions);
      if (!snappedX) {
        final nearestX = (nx * divs).round() / divs;
        if ((nx - nearestX).abs() <= snapThreshold * 0.85) {
          nx = nearestX.clamp(0.05, 0.95);
          guides.add(AlignmentGuideLine(
            orientation: GuideOrientation.vertical,
            position: nx,
          ));
        }
      }
      if (!snappedY) {
        final nearestY = (ny * divs).round() / divs;
        if ((ny - nearestY).abs() <= snapThreshold * 0.85) {
          ny = nearestY.clamp(0.05, 0.95);
          guides.add(AlignmentGuideLine(
            orientation: GuideOrientation.horizontal,
            position: ny,
          ));
        }
      }
    }

    return SnapResult(x: nx, y: ny, guides: guides);
  }
}
