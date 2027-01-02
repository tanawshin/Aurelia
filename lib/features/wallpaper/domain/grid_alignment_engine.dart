import 'dart:math' as math;

import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/note_rich_text_parser.dart';
import 'package:marginalia/features/wallpaper/domain/text_layout_metrics.dart';

enum GridType {
  square('Square', 8),
  grid3x3('3×3', 3),
  grid4x4('4×4', 4),
  grid5x5('5×5', 5),
  grid6x6('6×6', 6),
  custom('Custom', 8);

  const GridType(this.label, this.divisions);
  final String label;
  final int divisions;
}

class GridSettings {
  const GridSettings({
    this.visible = false,
    this.gridType = GridType.grid3x3,
    this.customDivisions = 8,
    this.showCenterLines = true,
    this.showCanvasBoundaries = false,
    this.showMarginGuides = false,
    this.showSafeAreaGuides = false,
    this.snapToGrid = true,
    this.snapToCanvas = true,
    this.snapToCenter = true,
    this.snapToElements = true,
    this.snapToEqualSpacing = true,
    this.snapSensitivity = 0.022,
    this.snapToRotation = true,
    this.rotationSnapThresholdDeg = 5.0,
  });

  final bool visible;
  final GridType gridType;
  final int customDivisions;
  final bool showCenterLines;
  final bool showCanvasBoundaries;
  final bool showMarginGuides;
  final bool showSafeAreaGuides;
  final bool snapToGrid;
  final bool snapToCanvas;
  final bool snapToCenter;
  final bool snapToElements;
  final bool snapToEqualSpacing;
  final double snapSensitivity;
  final bool snapToRotation;
  final double rotationSnapThresholdDeg;

  int get effectiveDivisions =>
      gridType == GridType.custom ? customDivisions.clamp(2, 12) : gridType.divisions;

  bool get anySnappingEnabled =>
      snapToGrid ||
      snapToCanvas ||
      snapToCenter ||
      snapToElements ||
      snapToEqualSpacing;

  GridSettings copyWith({
    bool? visible,
    GridType? gridType,
    int? customDivisions,
    bool? showCenterLines,
    bool? showCanvasBoundaries,
    bool? showMarginGuides,
    bool? showSafeAreaGuides,
    bool? snapToGrid,
    bool? snapToCanvas,
    bool? snapToCenter,
    bool? snapToElements,
    bool? snapToEqualSpacing,
    double? snapSensitivity,
    bool? snapToRotation,
    double? rotationSnapThresholdDeg,
  }) {
    return GridSettings(
      visible: visible ?? this.visible,
      gridType: gridType ?? this.gridType,
      customDivisions: (customDivisions ?? this.customDivisions).clamp(2, 12),
      showCenterLines: showCenterLines ?? this.showCenterLines,
      showCanvasBoundaries: showCanvasBoundaries ?? this.showCanvasBoundaries,
      showMarginGuides: showMarginGuides ?? this.showMarginGuides,
      showSafeAreaGuides: showSafeAreaGuides ?? this.showSafeAreaGuides,
      snapToGrid: snapToGrid ?? this.snapToGrid,
      snapToCanvas: snapToCanvas ?? this.snapToCanvas,
      snapToCenter: snapToCenter ?? this.snapToCenter,
      snapToElements: snapToElements ?? this.snapToElements,
      snapToEqualSpacing: snapToEqualSpacing ?? this.snapToEqualSpacing,
      snapSensitivity: (snapSensitivity ?? this.snapSensitivity).clamp(0.008, 0.045),
      snapToRotation: snapToRotation ?? this.snapToRotation,
      rotationSnapThresholdDeg:
          (rotationSnapThresholdDeg ?? this.rotationSnapThresholdDeg).clamp(2.0, 12.0),
    );
  }

  Map<String, dynamic> toJson() => {
        'visible': visible,
        'gridType': gridType.name,
        'customDivisions': customDivisions,
        'showCenterLines': showCenterLines,
        'showCanvasBoundaries': showCanvasBoundaries,
        'showMarginGuides': showMarginGuides,
        'showSafeAreaGuides': showSafeAreaGuides,
        'snapToGrid': snapToGrid,
        'snapToCanvas': snapToCanvas,
        'snapToCenter': snapToCenter,
        'snapToElements': snapToElements,
        'snapToEqualSpacing': snapToEqualSpacing,
        'snapSensitivity': snapSensitivity,
        'snapToRotation': snapToRotation,
        'rotationSnapThresholdDeg': rotationSnapThresholdDeg,
      };

  factory GridSettings.fromJson(Map<String, dynamic> json) => GridSettings(
        visible: (json['visible'] as bool?) ?? false,
        gridType: GridType.values.firstWhere(
          (g) => g.name == json['gridType'],
          orElse: () => GridType.grid3x3,
        ),
        customDivisions: ((json['customDivisions'] as num?)?.toInt() ?? 8).clamp(2, 12),
        showCenterLines: (json['showCenterLines'] as bool?) ?? true,
        showCanvasBoundaries: (json['showCanvasBoundaries'] as bool?) ?? false,
        showMarginGuides: (json['showMarginGuides'] as bool?) ?? false,
        showSafeAreaGuides: (json['showSafeAreaGuides'] as bool?) ?? false,
        snapToGrid: (json['snapToGrid'] as bool?) ?? true,
        snapToCanvas: (json['snapToCanvas'] as bool?) ?? true,
        snapToCenter: (json['snapToCenter'] as bool?) ?? true,
        snapToElements: (json['snapToElements'] as bool?) ?? true,
        snapToEqualSpacing: (json['snapToEqualSpacing'] as bool?) ?? true,
        snapSensitivity:
            ((json['snapSensitivity'] as num?)?.toDouble() ?? 0.022).clamp(0.008, 0.045),
        snapToRotation: (json['snapToRotation'] as bool?) ?? true,
        rotationSnapThresholdDeg:
            ((json['rotationSnapThresholdDeg'] as num?)?.toDouble() ?? 5.0)
                .clamp(2.0, 12.0),
      );
}

enum GuideOrientation { vertical, horizontal }

enum GuideKind { center, canvasEdge, element, grid, equalSpacing }

class AlignmentGuideLine {
  const AlignmentGuideLine({
    required this.orientation,
    required this.position,
    this.kind = GuideKind.element,
    this.intersectionOtherAxis,
  });

  final GuideOrientation orientation;
  /// Normalized position 0..1 along X (for vertical) or Y (for horizontal)
  final double position;
  final GuideKind kind;
  final double? intersectionOtherAxis;

  bool get isEqualSpacing => kind == GuideKind.equalSpacing;
}

class RotationSnapResult {
  const RotationSnapResult({
    required this.radians,
    required this.normalizedDegrees,
    required this.snappedDegrees,
  });

  final double radians;
  final double normalizedDegrees;
  final double? snappedDegrees;

  bool get isSnapped => snappedDegrees != null;
}

class RotationGuideState {
  const RotationGuideState({
    required this.centerX,
    required this.centerY,
    required this.angleRadians,
    required this.degrees,
    required this.isSnapped,
  });

  final double centerX;
  final double centerY;
  final double angleRadians;
  final double degrees;
  final bool isSnapped;
}

class ElementBounds {
  const ElementBounds({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    required this.centerX,
    required this.centerY,
    required this.width,
    required this.height,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;
  final double centerX;
  final double centerY;
  final double width;
  final double height;

  /// Measures normalized element bounds (0..1) inside the canonical canvas
  /// using actual [TextPainter] layout for text elements so alignment,
  /// snapping, and safe-area checks match the real rendered glyphs.
  static ElementBounds estimate(
    CanvasElement el, {
    double aspectRatio = 9 / 19.5,
  }) {
    final canvas = canonicalCanvasSize(aspectRatio);
    final w = (el.width * el.scale).clamp(0.04, 1.5);
    double h;

    switch (el.kind) {
      case ElementKind.text:
        final boxWidthPx = math.max(32.0, el.width * canvas.width);
        try {
          final layout = TextLayoutMetrics.measureTextElement(
            el,
            containerWidth: boxWidthPx,
          );
          h = ((layout.contentHeight / canvas.height) * el.scale)
              .clamp(0.03, 2.0);
        } catch (_) {
          // Pure Dart fallback when Flutter text binding is unavailable
          final avgCharPx = math.max(4.5, el.fontSize * 0.54 + el.letterSpacing);
          final charsPerLine = math.max(6, (boxWidthPx / avgCharPx).floor());
          int totalLines = 0;
          final text = el.text.isEmpty ? ' ' : el.text;
          for (final line in text.split('\n')) {
            totalLines += line.isEmpty ? 1 : (line.length / charsPerLine).ceil();
          }
          final padPx = el.textBgStyle == TextBgStyle.none ? 4.0 : 20.0;
          final heightPx = totalLines * el.fontSize * el.lineSpacing + padPx;
          h = ((heightPx / canvas.height) * el.scale).clamp(0.03, 2.0);
        }
      case ElementKind.notePage:
        final data = el.notePageData;
        final boxWidthPx = math.max(80.0, el.width * canvas.width) -
            ((data?.paddingH ?? 20.0) * 2);
        final bodyFontSize = el.fontSize;
        final avgCharPx = math.max(4.5, bodyFontSize * 0.53 + el.letterSpacing);
        final charsPerLine = math.max(10, (boxWidthPx / avgCharPx).floor());
        int bodyLines = 0;
        final body = data?.body ?? el.text;
        for (final line in body.split('\n')) {
          bodyLines += line.isEmpty ? 1 : (line.length / charsPerLine).ceil();
        }
        double heightPx = (data?.paddingV ?? 16.0) * 2;
        if (data?.coverImagePath != null && data!.coverImagePath!.isNotEmpty) {
          heightPx += 174.0;
        }
        if (data?.title.isNotEmpty ?? false) {
          heightPx += (data!.titleFontSize * 1.3) + 6.0;
        }
        if (data?.showCreatedDate ?? false) {
          heightPx += 28.0;
        }
        heightPx += bodyLines * bodyFontSize * el.lineSpacing;
        if (data != null && data.attachmentImagePaths.isNotEmpty) {
          heightPx += 130.0;
        }
        if (data != null && data.annotations.isNotEmpty) {
          heightPx += data.annotations.length * 64.0 + 36.0;
        }
        final cropFactor = data?.cropHeightFraction.clamp(0.2, 1.0) ?? 1.0;
        h = (((heightPx * cropFactor) / canvas.height) * el.scale)
            .clamp(0.12, 1.8);
      case ElementKind.image:
      case ElementKind.shape:
      case ElementKind.sticker:
        h = (el.height * el.scale).clamp(0.04, 1.5);
    }

    return ElementBounds(
      left: el.x - w / 2,
      top: el.y - h / 2,
      right: el.x + w / 2,
      bottom: el.y + h / 2,
      centerX: el.x,
      centerY: el.y,
      width: w,
      height: h,
    );
  }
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

class _SnapCandidate {
  const _SnapCandidate({
    required this.delta,
    required this.guidePos,
    required this.kind,
    required this.priority,
  });

  final double delta;
  final double guidePos;
  final GuideKind kind;
  final int priority;
}

/// Reusable Instagram-inspired Grid, Dynamic Alignment & Magnetic Snapping Engine.
class GridAlignmentEngine {
  static const double snapThreshold = 0.022;
  static const double canvasMargin = 0.06;
  static const List<double> snapAnglesDeg = [
    0.0,
    45.0,
    90.0,
    135.0,
    180.0,
    225.0,
    270.0,
    315.0,
  ];

  /// Computes magnetic angle snapping independently of position snapping.
  static RotationSnapResult computeRotationSnap({
    required double rawRadians,
    required GridSettings settings,
  }) {
    final rawDeg = rawRadians * 180.0 / math.pi;
    final normDeg = ((rawDeg % 360.0) + 360.0) % 360.0;

    if (!settings.snapToRotation) {
      return RotationSnapResult(
        radians: rawRadians,
        normalizedDegrees: normDeg,
        snappedDegrees: null,
      );
    }

    final threshold = settings.rotationSnapThresholdDeg;
    double? bestAngle;
    double bestDist = double.infinity;

    for (final target in snapAnglesDeg) {
      final diff = ((normDeg - target + 540.0) % 360.0) - 180.0;
      final dist = diff.abs();
      if (dist <= threshold && dist < bestDist) {
        bestDist = dist;
        bestAngle = target;
      }
    }

    if (bestAngle != null) {
      return RotationSnapResult(
        radians: bestAngle * math.pi / 180.0,
        normalizedDegrees: bestAngle,
        snappedDegrees: bestAngle,
      );
    }

    return RotationSnapResult(
      radians: rawRadians,
      normalizedDegrees: normDeg,
      snappedDegrees: null,
    );
  }

  /// Computes snapped (x, y) coordinates and active temporary alignment guides
  /// for a moving element relative to the canvas, grid, edges, and all other elements.
  static SnapResult computeSnap({
    required CanvasElement moving,
    required double rawX,
    required double rawY,
    required List<CanvasElement> allElements,
    required GridSettings settings,
    Set<String> ignoreElementIds = const {},
    double aspectRatio = 9 / 19.5,
  }) {
    final clampedX = rawX.clamp(0.02, 0.98);
    final clampedY = rawY.clamp(0.02, 0.98);

    if (!settings.anySnappingEnabled) {
      return SnapResult(x: clampedX, y: clampedY, guides: const []);
    }

    final threshold = settings.snapSensitivity;
    final movedEl = moving.copyWith(x: clampedX, y: clampedY);
    final mBounds = ElementBounds.estimate(movedEl, aspectRatio: aspectRatio);
    final halfW = mBounds.width / 2;
    final halfH = mBounds.height / 2;

    final others = allElements
        .where((e) => e.id != moving.id && !ignoreElementIds.contains(e.id))
        .toList();
    final otherBounds = others
        .map((e) => ElementBounds.estimate(e, aspectRatio: aspectRatio))
        .toList();

    final xCandidates = <_SnapCandidate>[];
    final yCandidates = <_SnapCandidate>[];

    void addX(double target, double source, GuideKind kind, int priority) {
      final delta = target - source;
      if (delta.abs() <= threshold) {
        xCandidates.add(_SnapCandidate(
          delta: delta,
          guidePos: target,
          kind: kind,
          priority: priority,
        ));
      }
    }

    void addY(double target, double source, GuideKind kind, int priority) {
      final delta = target - source;
      if (delta.abs() <= threshold) {
        yCandidates.add(_SnapCandidate(
          delta: delta,
          guidePos: target,
          kind: kind,
          priority: priority,
        ));
      }
    }

    // 1. Canvas Center Lines
    if (settings.snapToCenter) {
      addX(0.5, mBounds.centerX, GuideKind.center, 0);
      addY(0.5, mBounds.centerY, GuideKind.center, 0);
    }

    // 2. Canvas Edges & Margin Guides
    if (settings.snapToCanvas) {
      for (final edge in [0.0, canvasMargin, 1.0 - canvasMargin, 1.0]) {
        if (edge == 0.0 || edge == canvasMargin) {
          addX(edge, mBounds.left, GuideKind.canvasEdge, 2);
          addY(edge, mBounds.top, GuideKind.canvasEdge, 2);
        }
        if (edge == 1.0 || edge == 1.0 - canvasMargin) {
          addX(edge, mBounds.right, GuideKind.canvasEdge, 2);
          addY(edge, mBounds.bottom, GuideKind.canvasEdge, 2);
        }
        if (edge == canvasMargin || edge == 1.0 - canvasMargin) {
          addX(edge, mBounds.centerX, GuideKind.canvasEdge, 2);
          addY(edge, mBounds.centerY, GuideKind.canvasEdge, 2);
        }
      }
    }

    // 3. Element-to-Element Alignment (centers & all edges)
    if (settings.snapToElements) {
      for (final ob in otherBounds) {
        addX(ob.centerX, mBounds.centerX, GuideKind.element, 1);
        addX(ob.left, mBounds.left, GuideKind.element, 1);
        addX(ob.right, mBounds.right, GuideKind.element, 1);
        addX(ob.right, mBounds.left, GuideKind.element, 1);
        addX(ob.left, mBounds.right, GuideKind.element, 1);

        addY(ob.centerY, mBounds.centerY, GuideKind.element, 1);
        addY(ob.top, mBounds.top, GuideKind.element, 1);
        addY(ob.bottom, mBounds.bottom, GuideKind.element, 1);
        addY(ob.bottom, mBounds.top, GuideKind.element, 1);
        addY(ob.top, mBounds.bottom, GuideKind.element, 1);
      }
    }

    // 4. Equal Spacing (vertical AND horizontal)
    if (settings.snapToEqualSpacing && others.length >= 2) {
      final sortedY = [...others]..sort((a, b) => a.y.compareTo(b.y));
      for (var i = 0; i < sortedY.length - 1; i++) {
        final gap = sortedY[i + 1].y - sortedY[i].y;
        if (gap < 0.05) continue;
        final below = sortedY[i + 1].y + gap;
        final above = sortedY[i].y - gap;
        final mid = (sortedY[i].y + sortedY[i + 1].y) / 2;
        if (below <= 0.98) addY(below, mBounds.centerY, GuideKind.equalSpacing, 1);
        if (above >= 0.02) addY(above, mBounds.centerY, GuideKind.equalSpacing, 1);
        addY(mid, mBounds.centerY, GuideKind.equalSpacing, 1);
      }

      final sortedX = [...others]..sort((a, b) => a.x.compareTo(b.x));
      for (var i = 0; i < sortedX.length - 1; i++) {
        final gap = sortedX[i + 1].x - sortedX[i].x;
        if (gap < 0.05) continue;
        final right = sortedX[i + 1].x + gap;
        final left = sortedX[i].x - gap;
        final mid = (sortedX[i].x + sortedX[i + 1].x) / 2;
        if (right <= 0.98) addX(right, mBounds.centerX, GuideKind.equalSpacing, 1);
        if (left >= 0.02) addX(left, mBounds.centerX, GuideKind.equalSpacing, 1);
        addX(mid, mBounds.centerX, GuideKind.equalSpacing, 1);
      }
    }

    // 5. Grid Lines & Intersections
    if (settings.snapToGrid && settings.visible) {
      final divs = settings.effectiveDivisions;
      final gridFactor = 0.9;
      for (var k = 1; k < divs; k++) {
        final line = k / divs;
        if (((line - mBounds.centerX).abs()) <= threshold * gridFactor) {
          addX(line, mBounds.centerX, GuideKind.grid, 3);
        }
        if (((line - (mBounds.centerX - halfW)).abs()) <= threshold * gridFactor) {
          addX(line, mBounds.centerX - halfW, GuideKind.grid, 3);
        }
        if (((line - (mBounds.centerX + halfW)).abs()) <= threshold * gridFactor) {
          addX(line, mBounds.centerX + halfW, GuideKind.grid, 3);
        }
        if (((line - mBounds.centerY).abs()) <= threshold * gridFactor) {
          addY(line, mBounds.centerY, GuideKind.grid, 3);
        }
        if (((line - (mBounds.centerY - halfH)).abs()) <= threshold * gridFactor) {
          addY(line, mBounds.centerY - halfH, GuideKind.grid, 3);
        }
        if (((line - (mBounds.centerY + halfH)).abs()) <= threshold * gridFactor) {
          addY(line, mBounds.centerY + halfH, GuideKind.grid, 3);
        }
      }
    }

    _SnapCandidate? bestOf(List<_SnapCandidate> list) {
      if (list.isEmpty) return null;
      list.sort((a, b) {
        final diff = a.delta.abs().compareTo(b.delta.abs());
        if (diff != 0 && (a.delta.abs() - b.delta.abs()).abs() > 0.004) return diff;
        return a.priority.compareTo(b.priority);
      });
      return list.first;
    }

    final bestX = bestOf(xCandidates);
    final bestY = bestOf(yCandidates);

    final nx = (clampedX + (bestX?.delta ?? 0.0)).clamp(0.02, 0.98);
    final ny = (clampedY + (bestY?.delta ?? 0.0)).clamp(0.02, 0.98);
    final guides = <AlignmentGuideLine>[];

    final bothGrid =
        bestX?.kind == GuideKind.grid && bestY?.kind == GuideKind.grid;

    if (bestX != null) {
      guides.add(AlignmentGuideLine(
        orientation: GuideOrientation.vertical,
        position: bestX.guidePos,
        kind: bestX.kind,
        intersectionOtherAxis: bothGrid ? bestY!.guidePos : null,
      ));
    }
    if (bestY != null) {
      guides.add(AlignmentGuideLine(
        orientation: GuideOrientation.horizontal,
        position: bestY.guidePos,
        kind: bestY.kind,
        intersectionOtherAxis: bothGrid ? bestX!.guidePos : null,
      ));
    }

    return SnapResult(x: nx, y: ny, guides: guides);
  }
}
