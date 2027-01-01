import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:marginalia/core/fonts/aurelia_fonts.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/grid_alignment_engine.dart';
import 'package:marginalia/features/wallpaper/domain/studio_controller.dart';
import 'package:marginalia/features/wallpaper/domain/studio_presets.dart';

/// Renders a [WallpaperComposition] cleanly.
///
/// When [interactive] is `false` (used for Preview and High-Res Export),
/// zero selection borders, handles, or guides are rendered.
class CompositionCanvasWidget extends StatelessWidget {
  const CompositionCanvasWidget({
    super.key,
    required this.composition,
    this.interactive = false,
    this.controller,
    this.onTapSlot,
    this.onDoubleTapText,
  });

  final WallpaperComposition composition;
  final bool interactive;
  final StudioController? controller;
  final ValueChanged<CollageSlot>? onTapSlot;
  final ValueChanged<CanvasElement>? onDoubleTapText;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: interactive ? () => controller?.selectElement(null) : null,
          onPanStart: (interactive && (controller?.isDrawingMode ?? false))
              ? (details) => controller!.startStroke(
                    Offset(
                      (details.localPosition.dx / canvasSize.width).clamp(0.0, 1.0),
                      (details.localPosition.dy / canvasSize.height).clamp(0.0, 1.0),
                    ),
                  )
              : null,
          onPanUpdate: (interactive && (controller?.isDrawingMode ?? false))
              ? (details) => controller!.appendStrokePoint(
                    Offset(
                      (details.localPosition.dx / canvasSize.width).clamp(0.0, 1.0),
                      (details.localPosition.dy / canvasSize.height).clamp(0.0, 1.0),
                    ),
                  )
              : null,
          onPanEnd: (interactive && (controller?.isDrawingMode ?? false))
              ? (_) => controller!.endStroke()
              : null,
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Background Layer
                _BackgroundRenderer(bg: composition.background),

                // 2. Collage Layout Slots (if any)
                if (composition.layout != null)
                  _CollageLayoutRenderer(
                    layout: composition.layout!,
                    canvasSize: canvasSize,
                    interactive: interactive && !(controller?.isDrawingMode ?? false),
                    onTapSlot: onTapSlot,
                  ),

                // 3. Freehand Drawing Layer
                CustomPaint(
                  size: canvasSize,
                  painter: _DrawingPainter(
                    strokes: composition.drawings,
                    activeStroke: interactive ? controller?.activeStroke : null,
                  ),
                ),

                // 4. Independent Canvas Elements (Text, Image, Sticker, Shape)
                ...composition.elements.map((el) {
                  final selected =
                      interactive && controller?.selectedElementId == el.id;
                  return _ElementLayer(
                    key: ValueKey(el.id),
                    element: el,
                    canvasSize: canvasSize,
                    interactive: interactive && !(controller?.isDrawingMode ?? false),
                    selected: selected,
                    controller: controller,
                    onDoubleTapText: onDoubleTapText,
                  );
                }),

                // 5. Visual-only Grid, Margin, Dynamic Alignment & Safe-Area Guides (NEVER exported)
                if (interactive && controller != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _GridAndGuidesPainter(
                          settings: controller!.gridSettings,
                          activeGuides: controller!.activeGuides,
                        ),
                      ),
                    ),
                  ),
                if (interactive && (controller?.showSafeAreaGuides ?? false))
                  const _SafeAreaGuidesOverlay(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BackgroundRenderer extends StatelessWidget {
  const _BackgroundRenderer({required this.bg});

  final CompositionBackground bg;

  @override
  Widget build(BuildContext context) {
    Widget base;
    if (bg.kind == BackgroundKind.gradient && bg.gradientColors.length >= 2) {
      base = Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bg.gradientColors.map((c) => Color(c)).toList(),
          ),
        ),
      );
    } else {
      base = ColoredBox(color: Color(bg.colorValue));
    }

    final hasImage = bg.kind == BackgroundKind.image &&
        bg.imagePath != null &&
        bg.imagePath!.isNotEmpty &&
        File(bg.imagePath!).existsSync();

    if (!hasImage) {
      return Stack(
        fit: StackFit.expand,
        children: [
          base,
          if (bg.overlayOpacity > 0.01)
            ColoredBox(
              color: Color(bg.overlayColorValue).withValues(alpha: bg.overlayOpacity),
            ),
        ],
      );
    }

    final fit = switch (bg.fit) {
      'contain' => BoxFit.contain,
      'stretch' => BoxFit.fill,
      'original' => BoxFit.none,
      _ => BoxFit.cover,
    };

    Widget imgWidget = Image.file(
      File(bg.imagePath!),
      fit: fit,
      cacheWidth: 1600,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );

    imgWidget = ColorFiltered(
      colorFilter: ColorFilter.matrix(
        _colorMatrix(bg.brightness, bg.contrast, bg.saturation),
      ),
      child: imgWidget,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        base,
        Opacity(opacity: bg.opacity.clamp(0.05, 1.0), child: imgWidget),
        if (bg.blur > 0.2)
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: bg.blur, sigmaY: bg.blur),
            child: const SizedBox.expand(),
          ),
        if (bg.overlayOpacity > 0.01)
          ColoredBox(
            color: Color(bg.overlayColorValue).withValues(alpha: bg.overlayOpacity),
          ),
      ],
    );
  }

  List<double> _colorMatrix(double brightness, double contrast, double saturation) {
    final c = contrast.clamp(0.5, 1.8);
    final t = (1.0 - c) * 128.0 + brightness * 255.0;
    final s = saturation.clamp(0.0, 2.0);
    const rw = 0.2126, gw = 0.7152, bw = 0.0722;
    final invS = 1.0 - s;
    final r = invS * rw, g = invS * gw, b = invS * bw;
    return [
      (r + s) * c, g * c, b * c, 0, t,
      r * c, (g + s) * c, b * c, 0, t,
      r * c, g * c, (b + s) * c, 0, t,
      0, 0, 0, 1, 0,
    ];
  }
}

class _CollageLayoutRenderer extends StatelessWidget {
  const _CollageLayoutRenderer({
    required this.layout,
    required this.canvasSize,
    required this.interactive,
    this.onTapSlot,
  });

  final CollageLayout layout;
  final Size canvasSize;
  final bool interactive;
  final ValueChanged<CollageSlot>? onTapSlot;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: layout.slots.map((slot) {
        final left = slot.left * canvasSize.width + layout.spacing / 2;
        final top = slot.top * canvasSize.height + layout.spacing / 2;
        final w = math.max(10.0, slot.width * canvasSize.width - layout.spacing);
        final h = math.max(10.0, slot.height * canvasSize.height - layout.spacing);
        final hasImg = slot.imagePath != null && File(slot.imagePath!).existsSync();

        return Positioned(
          left: left,
          top: top,
          width: w,
          height: h,
          child: GestureDetector(
            onTap: interactive ? () => onTapSlot?.call(slot) : null,
            child: Container(
              decoration: BoxDecoration(
                color: hasImg ? Colors.transparent : Colors.black12,
                borderRadius: BorderRadius.circular(layout.borderRadius),
                border: layout.borderWidth > 0
                    ? Border.all(
                        color: Color(layout.borderColorValue),
                        width: layout.borderWidth,
                      )
                    : null,
              ),
              clipBehavior: Clip.antiAlias,
              child: hasImg
                  ? Image.file(
                      File(slot.imagePath!),
                      fit: BoxFit.cover,
                      cacheWidth: 1080,
                    )
                  : (interactive
                      ? const Center(
                          child: Icon(Icons.add_photo_alternate_outlined,
                              color: Colors.black38, size: 28),
                        )
                      : const SizedBox.shrink()),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ElementLayer extends StatefulWidget {
  const _ElementLayer({
    super.key,
    required this.element,
    required this.canvasSize,
    required this.interactive,
    required this.selected,
    this.controller,
    this.onDoubleTapText,
  });

  final CanvasElement element;
  final Size canvasSize;
  final bool interactive;
  final bool selected;
  final StudioController? controller;
  final ValueChanged<CanvasElement>? onDoubleTapText;

  @override
  State<_ElementLayer> createState() => _ElementLayerState();
}

class _ElementLayerState extends State<_ElementLayer> {
  WallpaperComposition? _beforeGesture;
  late double _startX;
  late double _startY;
  late double _startScale;
  late double _startRotation;
  late Offset _startFocal;

  @override
  Widget build(BuildContext context) {
    final el = widget.element;
    final boxW = el.width * widget.canvasSize.width;
    final cx = el.x * widget.canvasSize.width;
    final cy = el.y * widget.canvasSize.height;

    Widget content;
    switch (el.kind) {
      case ElementKind.text:
        content = _buildTextElement(el, boxW);
      case ElementKind.image:
        content = _buildImageElement(el, boxW, el.height * widget.canvasSize.height);
      case ElementKind.sticker:
        content = _buildStickerElement(el);
      case ElementKind.shape:
        content = _buildShapeElement(el, boxW, el.height * widget.canvasSize.height);
    }

    if (widget.selected) {
      content = Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: el.locked ? Colors.amber : const Color(0xFF829477),
            width: 1.6,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(4),
        child: content,
      );
    }

    final transformed = Opacity(
      opacity: el.opacity.clamp(0.05, 1.0),
      child: Transform.rotate(
        angle: el.rotation,
        child: Transform.scale(
          scale: el.scale,
          child: content,
        ),
      ),
    );

    return Positioned(
      left: cx - boxW / 2,
      top: cy - (el.kind == ElementKind.text ? 40 : (el.height * widget.canvasSize.height) / 2),
      width: boxW,
      child: widget.interactive
          ? GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => widget.controller?.selectElement(el.id),
              onDoubleTap: el.kind == ElementKind.text
                  ? () => widget.onDoubleTapText?.call(el)
                  : null,
              onScaleStart: (details) {
                widget.controller?.selectElement(el.id);
                if (el.locked) return;
                _beforeGesture = widget.controller?.composition;
                _startX = el.x;
                _startY = el.y;
                _startScale = el.scale;
                _startRotation = el.rotation;
                _startFocal = details.focalPoint;
              },
              onScaleUpdate: (details) {
                if (el.locked) return;
                final delta = details.focalPoint - _startFocal;
                final nx = _startX + delta.dx / widget.canvasSize.width;
                final ny = _startY + delta.dy / widget.canvasSize.height;
                widget.controller?.transformElementLive(
                  id: el.id,
                  x: nx,
                  y: ny,
                  scale: _startScale * details.scale,
                  rotation: _startRotation + details.rotation,
                );
              },
              onScaleEnd: (_) {
                if (_beforeGesture != null) {
                  widget.controller?.endTransformGesture(_beforeGesture!);
                  _beforeGesture = null;
                }
              },
              child: Center(child: transformed),
            )
          : Center(child: transformed),
    );
  }

  Widget _buildTextElement(CanvasElement el, double maxW) {
    final font = AureliaFonts.byId(el.fontId);
    final align = switch (el.textAlign) {
      'left' => TextAlign.left,
      'right' => TextAlign.right,
      _ => TextAlign.center,
    };
    final weight = FontWeight.values.firstWhere(
      (w) => w.value == el.fontWeight,
      orElse: () => FontWeight.w400,
    );
    final display = font.isDisplayCaps ? el.text.toUpperCase() : el.text;

    final style = font
        .apply(
          fontSize: el.fontSize,
          fontWeight: weight,
          color: Color(el.colorValue),
          height: el.lineSpacing,
          letterSpacing: el.letterSpacing,
        )
        .copyWith(
          fontStyle: el.italic ? FontStyle.italic : font.fontStyle,
          shadows: el.shadowEnabled
              ? const [
                  Shadow(blurRadius: 8, color: Colors.black54, offset: Offset(0, 2)),
                ]
              : null,
        );

    Widget textWidget = Text(display, textAlign: align, style: style);

    if (el.textBgStyle != TextBgStyle.none) {
      final bgColor = Color(el.textBgColorValue).withValues(alpha: el.textBgOpacity);
      textWidget = Container(
        padding: EdgeInsets.symmetric(
          horizontal: el.textBgStyle == TextBgStyle.highlight ? 8 : 14,
          vertical: el.textBgStyle == TextBgStyle.highlight ? 4 : 10,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(
            el.textBgStyle == TextBgStyle.rounded ? 14 : 4,
          ),
        ),
        child: textWidget,
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxW),
      child: textWidget,
    );
  }

  Widget _buildImageElement(CanvasElement el, double w, double h) {
    final hasFile = el.imagePath != null && File(el.imagePath!).existsSync();
    return ClipRRect(
      borderRadius: BorderRadius.circular(el.borderRadius),
      child: SizedBox(
        width: w,
        height: h,
        child: hasFile
            ? Image.file(File(el.imagePath!), fit: BoxFit.cover, cacheWidth: 1080)
            : Container(
                color: Colors.black12,
                child: const Icon(Icons.broken_image_outlined),
              ),
      ),
    );
  }

  Widget _buildStickerElement(CanvasElement el) {
    final sticker = StudioPresets.stickerById(el.stickerId ?? 'star');
    return Text(
      sticker.symbol,
      style: TextStyle(
        fontSize: 44,
        color: Color(el.colorValue),
        height: 1.0,
      ),
    );
  }

  Widget _buildShapeElement(CanvasElement el, double w, double h) {
    return CustomPaint(
      size: Size(w, h),
      painter: _ShapePainter(element: el),
    );
  }
}

class _ShapePainter extends CustomPainter {
  _ShapePainter({required this.element});

  final CanvasElement element;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()
      ..color = Color(element.colorValue).withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Color(element.borderColorValue)
      ..strokeWidth = element.borderWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    switch (element.shapeKind) {
      case ShapeKind.rect:
        final rect = Offset.zero & size;
        canvas.drawRect(rect, fill);
        canvas.drawRect(rect, stroke);
      case ShapeKind.roundedRect:
        final rrect = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16));
        canvas.drawRRect(rrect, fill);
        canvas.drawRRect(rrect, stroke);
      case ShapeKind.circle:
        final r = math.min(size.width, size.height) / 2;
        final c = Offset(size.width / 2, size.height / 2);
        canvas.drawCircle(c, r, fill);
        canvas.drawCircle(c, r, stroke);
      case ShapeKind.line:
        canvas.drawLine(
          Offset(0, size.height / 2),
          Offset(size.width, size.height / 2),
          stroke,
        );
      case ShapeKind.arrow:
        final y = size.height / 2;
        canvas.drawLine(Offset(0, y), Offset(size.width - 6, y), stroke);
        canvas.drawLine(Offset(size.width - 14, y - 8), Offset(size.width - 4, y), stroke);
        canvas.drawLine(Offset(size.width - 14, y + 8), Offset(size.width - 4, y), stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _ShapePainter oldDelegate) =>
      oldDelegate.element != element;
}

class _DrawingPainter extends CustomPainter {
  _DrawingPainter({required this.strokes, this.activeStroke});

  final List<DrawingStroke> strokes;
  final DrawingStroke? activeStroke;

  @override
  void paint(Canvas canvas, Size size) {
    final all = activeStroke == null ? strokes : [...strokes, activeStroke!];
    for (final s in all) {
      if (s.points.length < 2) continue;
      final paint = Paint()
        ..color = Color(s.colorValue).withValues(alpha: s.isHighlighter ? 0.38 : 1.0)
        ..strokeWidth = s.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      final path = Path()
        ..moveTo(s.points.first.dx * size.width, s.points.first.dy * size.height);
      for (var i = 1; i < s.points.length; i++) {
        path.lineTo(s.points[i].dx * size.width, s.points[i].dy * size.height);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) => true;
}

class _SafeAreaGuidesOverlay extends StatelessWidget {
  const _SafeAreaGuidesOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Column(
        children: [
          Container(
            height: 92,
            color: Colors.amber.withValues(alpha: 0.14),
            alignment: Alignment.center,
            child: const Text(
              'Lock-screen clock & status area',
              style: TextStyle(fontSize: 11, color: Colors.black54),
            ),
          ),
          const Spacer(),
          Container(
            height: 54,
            color: Colors.amber.withValues(alpha: 0.14),
            alignment: Alignment.center,
            child: const Text(
              'Home-screen dock & navigation area',
              style: TextStyle(fontSize: 11, color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}

class _GridAndGuidesPainter extends CustomPainter {
  _GridAndGuidesPainter({
    required this.settings,
    required this.activeGuides,
  });

  final GridSettings settings;
  final List<AlignmentGuideLine> activeGuides;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Configurable Grid Lines (Square / 3x3 / 4x4 / 5x5 / 6x6)
    if (settings.visible) {
      final gridPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.24)
        ..strokeWidth = 0.8;
      final divs = settings.gridType.divisions;
      for (var i = 1; i < divs; i++) {
        final x = (size.width / divs) * i;
        final y = (size.height / divs) * i;
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
      if (settings.showCenterLines) {
        final centerPaint = Paint()
          ..color = const Color(0xFFA8B79A).withValues(alpha: 0.45)
          ..strokeWidth = 1.0;
        canvas.drawLine(
          Offset(size.width / 2, 0),
          Offset(size.width / 2, size.height),
          centerPaint,
        );
        canvas.drawLine(
          Offset(0, size.height / 2),
          Offset(size.width, size.height / 2),
          centerPaint,
        );
      }
    }

    // 2. Margin Guides
    if (settings.showMarginGuides) {
      final marginPaint = Paint()
        ..color = const Color(0xFFD9A6A0).withValues(alpha: 0.5)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      final mx = size.width * GridAlignmentEngine.canvasMargin;
      final my = size.height * GridAlignmentEngine.canvasMargin;
      canvas.drawRect(
        Rect.fromLTRB(mx, my, size.width - mx, size.height - my),
        marginPaint,
      );
    }

    // 3. Dynamic Alignment & Equal-Spacing Guides (active during drag only)
    for (final guide in activeGuides) {
      final paint = Paint()
        ..color = guide.isEqualSpacing
            ? const Color(0xFFD9A6A0)
            : const Color(0xFF829477)
        ..strokeWidth = 1.6;
      if (guide.orientation == GuideOrientation.vertical) {
        final x = guide.position * size.width;
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      } else {
        final y = guide.position * size.height;
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GridAndGuidesPainter oldDelegate) =>
      oldDelegate.settings != settings || oldDelegate.activeGuides != activeGuides;
}
