import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:marginalia/core/richtext/rich_text_document.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/grid_alignment_engine.dart';
import 'package:marginalia/features/wallpaper/domain/note_rich_text_parser.dart';
import 'package:marginalia/features/wallpaper/domain/studio_controller.dart';
import 'package:marginalia/features/wallpaper/domain/studio_presets.dart';
import 'package:marginalia/features/wallpaper/domain/text_layout_metrics.dart';
import 'package:marginalia/features/wallpaper/presentation/note_page_renderer.dart';

/// Shared resolution-independent canvas used identically by:
/// 1. The interactive Wallpaper Studio Editor (`interactive: true`)
/// 2. The live Phone Preview (`interactive: false`)
/// 3. High-resolution PNG/JPEG Export (`interactive: false, highRes: true`)
///
/// All elements are laid out inside the exact canonical coordinate space
/// (`360 × (360 / aspectRatio)`) and scaled uniformly via [FittedBox], so line
/// wraps, spacing, fonts, and positions never drift across screens or exports.
class CompositionCanvasWidget extends StatelessWidget {
  const CompositionCanvasWidget({
    super.key,
    required this.composition,
    this.interactive = false,
    this.highRes = false,
    this.aspectRatio = 9 / 19.5,
    this.controller,
    this.onTapSlot,
    this.onDoubleTapText,
  });

  final WallpaperComposition composition;
  final bool interactive;
  final bool highRes;
  final double aspectRatio;
  final StudioController? controller;
  final ValueChanged<CollageSlot>? onTapSlot;
  final ValueChanged<CanvasElement>? onDoubleTapText;

  @override
  Widget build(BuildContext context) {
    final refSize = canonicalCanvasSize(aspectRatio);

    return LayoutBuilder(
      builder: (context, constraints) {
        final renderedScale = constraints.maxWidth > 0 && refSize.width > 0
            ? (math.min(
                constraints.maxWidth / refSize.width,
                constraints.maxHeight / refSize.height,
              ))
            : 1.0;

        return FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: refSize.width,
            height: refSize.height,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: interactive ? () => controller?.selectElement(null) : null,
              onPanStart: (interactive && (controller?.isDrawingMode ?? false))
                  ? (details) => controller!.startStroke(
                        Offset(
                          (details.localPosition.dx / refSize.width)
                              .clamp(0.0, 1.0),
                          (details.localPosition.dy / refSize.height)
                              .clamp(0.0, 1.0),
                        ),
                      )
                  : null,
              onPanUpdate: (interactive && (controller?.isDrawingMode ?? false))
                  ? (details) => controller!.appendStrokePoint(
                        Offset(
                          (details.localPosition.dx / refSize.width)
                              .clamp(0.0, 1.0),
                          (details.localPosition.dy / refSize.height)
                              .clamp(0.0, 1.0),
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
                    _BackgroundRenderer(
                      bg: composition.background,
                      highRes: highRes,
                    ),

                    // 2. Collage Layout Slots (if any)
                    if (composition.layout != null)
                      _CollageLayoutRenderer(
                        layout: composition.layout!,
                        canvasSize: refSize,
                        interactive: interactive &&
                            !(controller?.isDrawingMode ?? false),
                        highRes: highRes,
                        onTapSlot: onTapSlot,
                      ),

                    // 3. Freehand Drawing Layer
                    CustomPaint(
                      size: refSize,
                      painter: _DrawingPainter(
                        strokes: composition.drawings,
                        activeStroke:
                            interactive ? controller?.activeStroke : null,
                      ),
                    ),

                    // 4. Independent Canvas Elements
                    ...composition.elements.map((el) {
                      final selectedIds = controller?.selectedElementIds ?? const {};
                      final selected =
                          interactive && selectedIds.contains(el.id);
                      final isSingleSelected = interactive &&
                          selectedIds.length == 1 &&
                          selectedIds.contains(el.id);
                      final isGrouped = el.groupId != null &&
                          el.groupId!.isNotEmpty &&
                          (controller?.isGroupSelected ?? false) &&
                          selected;

                      return _ElementLayer(
                        key: ValueKey(el.id),
                        element: el,
                        canvasSize: refSize,
                        renderedScale: renderedScale <= 0 ? 1.0 : renderedScale,
                        aspectRatio: aspectRatio,
                        interactive: interactive &&
                            !(controller?.isDrawingMode ?? false),
                        selected: selected,
                        showHandles: isSingleSelected && !el.locked,
                        isGrouped: isGrouped,
                        controller: controller,
                        onDoubleTapText: onDoubleTapText,
                      );
                    }),

                    // 5. Visual-only Grid, Margin, Boundary, Alignment & Rotation Guides (NEVER exported)
                    if (interactive && controller != null)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _GridAndGuidesPainter(
                              settings: controller!.gridSettings,
                              activeGuides: controller!.activeGuides,
                              activeRotationGuide:
                                  controller!.activeRotationGuide,
                            ),
                          ),
                        ),
                      ),
                    if (interactive &&
                        (controller?.showSafeAreaGuides ?? false))
                      const _SafeAreaGuidesOverlay(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CenteredAtDelegate extends SingleChildLayoutDelegate {
  _CenteredAtDelegate({required this.center});

  final Offset center;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      const BoxConstraints(
        minWidth: 0,
        maxWidth: double.infinity,
        minHeight: 0,
        maxHeight: double.infinity,
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    return Offset(
      center.dx - childSize.width / 2,
      center.dy - childSize.height / 2,
    );
  }

  @override
  bool shouldRelayout(covariant _CenteredAtDelegate oldDelegate) =>
      oldDelegate.center != center;
}

class _BackgroundRenderer extends StatelessWidget {
  const _BackgroundRenderer({required this.bg, required this.highRes});

  final CompositionBackground bg;
  final bool highRes;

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

    final hasThemeBg = bg.themeBgImagePath != null &&
        bg.themeBgImagePath!.isNotEmpty &&
        File(bg.themeBgImagePath!).existsSync();

    final hasImage = bg.kind == BackgroundKind.image &&
        bg.imagePath != null &&
        bg.imagePath!.isNotEmpty &&
        File(bg.imagePath!).existsSync();

    return Stack(
      fit: StackFit.expand,
      children: [
        base,
        if (hasThemeBg) ...[
          Opacity(
            opacity: bg.themeBgOpacity.clamp(0.05, 0.85),
            child: Image.file(
              File(bg.themeBgImagePath!),
              fit: BoxFit.cover,
              cacheWidth: highRes ? null : 1600,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          ColoredBox(
            color: Color(bg.colorValue).withValues(alpha: 0.45),
          ),
        ],
        if (hasImage) ...[
          _buildFilteredBgImage(),
          if (bg.blur > 0.2)
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: bg.blur, sigmaY: bg.blur),
              child: const SizedBox.expand(),
            ),
        ],
        if (bg.overlayOpacity > 0.01)
          ColoredBox(
            color:
                Color(bg.overlayColorValue).withValues(alpha: bg.overlayOpacity),
          ),
      ],
    );
  }

  Widget _buildFilteredBgImage() {
    final fit = switch (bg.fit) {
      'contain' => BoxFit.contain,
      'stretch' => BoxFit.fill,
      'original' => BoxFit.none,
      _ => BoxFit.cover,
    };

    final alignment = switch (bg.alignment) {
      'top' => Alignment.topCenter,
      'bottom' => Alignment.bottomCenter,
      'left' => Alignment.centerLeft,
      'right' => Alignment.centerRight,
      _ => Alignment.center,
    };

    Widget imgWidget = Image.file(
      File(bg.imagePath!),
      fit: fit,
      alignment: alignment,
      cacheWidth: highRes ? null : 1600,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );

    imgWidget = ColorFiltered(
      colorFilter: ColorFilter.matrix(
        _colorMatrix(bg.brightness, bg.contrast, bg.saturation),
      ),
      child: imgWidget,
    );

    if (bg.scale != 1.0 || bg.offsetX != 0.0 || bg.offsetY != 0.0) {
      imgWidget = Transform.translate(
        offset: Offset(bg.offsetX, bg.offsetY),
        child: Transform.scale(
          scale: bg.scale.clamp(0.5, 3.0),
          child: imgWidget,
        ),
      );
    }

    return Opacity(
      opacity: bg.opacity.clamp(0.05, 1.0),
      child: imgWidget,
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
    required this.highRes,
    this.onTapSlot,
  });

  final CollageLayout layout;
  final Size canvasSize;
  final bool interactive;
  final bool highRes;
  final ValueChanged<CollageSlot>? onTapSlot;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: layout.slots.map((slot) {
        final left = slot.left * canvasSize.width + layout.spacing / 2;
        final top = slot.top * canvasSize.height + layout.spacing / 2;
        final w = math.max(10.0, slot.width * canvasSize.width - layout.spacing);
        final h = math.max(10.0, slot.height * canvasSize.height - layout.spacing);
        final hasImg =
            slot.imagePath != null && File(slot.imagePath!).existsSync();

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
                      cacheWidth: highRes ? null : 1080,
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
    required this.renderedScale,
    required this.aspectRatio,
    required this.interactive,
    required this.selected,
    required this.showHandles,
    required this.isGrouped,
    this.controller,
    this.onDoubleTapText,
  });

  final CanvasElement element;
  final Size canvasSize;
  final double renderedScale;
  final double aspectRatio;
  final bool interactive;
  final bool selected;
  final bool showHandles;
  final bool isGrouped;
  final StudioController? controller;
  final ValueChanged<CanvasElement>? onDoubleTapText;

  @override
  State<_ElementLayer> createState() => _ElementLayerState();
}

class _ElementLayerState extends State<_ElementLayer> {
  WallpaperComposition? _beforeGesture;
  Map<String, CanvasElement>? _groupStartSnapshot;
  late double _startX;
  late double _startY;
  late double _startScale;
  late double _startRotation;
  late Offset _startFocal;

  double _handleStartValue = 1.0;

  @override
  Widget build(BuildContext context) {
    final el = widget.element;
    final boxW = el.width * widget.canvasSize.width;
    final boxH = el.height * widget.canvasSize.height;
    final center = Offset(
      el.x * widget.canvasSize.width,
      el.y * widget.canvasSize.height,
    );

    Widget content;
    switch (el.kind) {
      case ElementKind.notePage:
        content = NotePageRenderer(
          element: el,
          widthPx: boxW,
          highRes: !widget.interactive,
        );
      case ElementKind.text:
        content = _buildTextElement(el, boxW);
      case ElementKind.image:
        content = _buildImageElement(el, boxW, boxH);
      case ElementKind.sticker:
        content = _buildStickerElement(el);
      case ElementKind.shape:
        content = _buildShapeElement(el, boxW, boxH);
    }

    if (widget.selected) {
      final borderColor = el.locked
          ? Colors.amber
          : (widget.isGrouped
              ? const Color(0xFFD9A6A0)
              : const Color(0xFF829477));
      final isTextLike =
          el.kind == ElementKind.text || el.kind == ElementKind.notePage;
      const double handleMargin = 14.0;

      content = Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.all(handleMargin),
            child: Container(
              key: ValueKey('selection_box_${el.id}'),
              decoration: BoxDecoration(
                border: Border.all(
                  color: borderColor,
                  width: widget.isGrouped ? 2.0 : 1.5,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: content,
            ),
          ),

          if (widget.showHandles) ...[
            // Top-right: Font-Size Scaling Handle ("Aa") for text/notePage
            if (isTextLike)
              Positioned(
                top: 2,
                right: 2,
                child: GestureDetector(
                  key: ValueKey('font_scale_${el.id}'),
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (_) {
                    _beforeGesture = widget.controller?.composition;
                    _handleStartValue = el.fontSize;
                  },
                  onPanUpdate: (details) {
                    final deltaPt =
                        (details.delta.dx - details.delta.dy) * 0.25;
                    _handleStartValue =
                        (_handleStartValue + deltaPt).clamp(8.0, 96.0);
                    widget.controller
                        ?.scaleFontSizeLive(el.id, _handleStartValue);
                  },
                  onPanEnd: (_) {
                    if (_beforeGesture != null) {
                      widget.controller?.endTransformGesture(_beforeGesture!);
                      _beforeGesture = null;
                    }
                  },
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: const Color(0xFF829477),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'Aa',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),

            // Left-edge: Text-Box Width Resize Handle (dynamic reflow only)
            if (isTextLike)
              Positioned(
                left: 6,
                top: handleMargin,
                bottom: handleMargin,
                child: Center(
                  child: GestureDetector(
                    key: ValueKey('resize_left_${el.id}'),
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (_) {
                      _beforeGesture = widget.controller?.composition;
                      _handleStartValue = el.width;
                    },
                    onPanUpdate: (details) {
                      final safeScale = el.scale.clamp(0.3, 3.5);
                      final deltaFrac = (-details.delta.dx * 2.0) /
                          (widget.canvasSize.width * safeScale);
                      _handleStartValue =
                          (_handleStartValue + deltaFrac).clamp(0.14, 0.96);
                      widget.controller
                          ?.resizeTextBoxWidthLive(el.id, _handleStartValue);
                    },
                    onPanEnd: (_) {
                      if (_beforeGesture != null) {
                        widget.controller?.endTransformGesture(_beforeGesture!);
                        _beforeGesture = null;
                      }
                    },
                    child: Container(
                      width: 14,
                      height: 36,
                      alignment: Alignment.center,
                      child: Container(
                        width: 6,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: const Color(0xFF829477),
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Right-edge: Text-Box Width Resize Handle (dynamic reflow only)
            if (isTextLike)
              Positioned(
                right: 6,
                top: handleMargin,
                bottom: handleMargin,
                child: Center(
                  child: GestureDetector(
                    key: ValueKey('resize_right_${el.id}'),
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (_) {
                      _beforeGesture = widget.controller?.composition;
                      _handleStartValue = el.width;
                    },
                    onPanUpdate: (details) {
                      final safeScale = el.scale.clamp(0.3, 3.5);
                      final deltaFrac = (details.delta.dx * 2.0) /
                          (widget.canvasSize.width * safeScale);
                      _handleStartValue =
                          (_handleStartValue + deltaFrac).clamp(0.14, 0.96);
                      widget.controller
                          ?.resizeTextBoxWidthLive(el.id, _handleStartValue);
                    },
                    onPanEnd: (_) {
                      if (_beforeGesture != null) {
                        widget.controller?.endTransformGesture(_beforeGesture!);
                        _beforeGesture = null;
                      }
                    },
                    child: Container(
                      width: 14,
                      height: 36,
                      alignment: Alignment.center,
                      child: Container(
                        width: 6,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: const Color(0xFF829477),
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Bottom-right: Visual Element Scale Handle (all elements)
            Positioned(
              bottom: 2,
              right: 2,
              child: GestureDetector(
                key: ValueKey('element_scale_${el.id}'),
                behavior: HitTestBehavior.opaque,
                onPanStart: (_) {
                  _beforeGesture = widget.controller?.composition;
                  _handleStartValue = el.scale;
                },
                onPanUpdate: (details) {
                  final deltaScale =
                      (details.delta.dx + details.delta.dy) / 180.0;
                  _handleStartValue =
                      (_handleStartValue + deltaScale).clamp(0.30, 3.5);
                  widget.controller?.scaleElementLive(el.id, _handleStartValue);
                },
                onPanEnd: (_) {
                  if (_beforeGesture != null) {
                    widget.controller?.endTransformGesture(_beforeGesture!);
                    _beforeGesture = null;
                  }
                },
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B7058),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.open_in_full_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // Bottom-left: Rotate Handle with Magnetic Angle Snapping (all elements)
            Positioned(
              bottom: 2,
              left: 2,
              child: GestureDetector(
                key: ValueKey('rotate_handle_${el.id}'),
                behavior: HitTestBehavior.opaque,
                onPanStart: (_) {
                  _beforeGesture = widget.controller?.composition;
                  _handleStartValue = el.rotation;
                },
                onPanUpdate: (details) {
                  _handleStartValue +=
                      (details.delta.dx - details.delta.dy * 0.35) * 0.015;
                  widget.controller
                      ?.rotateElementLive(el.id, _handleStartValue);
                },
                onPanEnd: (_) {
                  if (_beforeGesture != null) {
                    widget.controller?.endTransformGesture(_beforeGesture!);
                    _beforeGesture = null;
                  }
                },
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: const Color(0xFF403E34),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.rotate_right_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    }

    final transformed = Opacity(
      opacity: el.opacity.clamp(0.05, 1.0),
      child: Transform.rotate(
        angle: el.rotation,
        alignment: Alignment.center,
        child: Transform.scale(
          scale: el.scale,
          alignment: Alignment.center,
          child: content,
        ),
      ),
    );

    final child = widget.interactive
        ? GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => widget.controller?.selectElement(el.id),
            onLongPress: () => widget.controller?.toggleMultiSelect(el.id),
            onDoubleTap: (el.kind == ElementKind.text ||
                    el.kind == ElementKind.notePage)
                ? () => widget.onDoubleTapText?.call(el)
                : null,
            onScaleStart: (details) {
              final ctrl = widget.controller;
              if (ctrl == null) return;
              if (!ctrl.selectedElementIds.contains(el.id)) {
                ctrl.selectElement(el.id);
              }
              if (el.locked) return;
              _beforeGesture = ctrl.composition;
              _startX = el.x;
              _startY = el.y;
              _startScale = el.scale;
              _startRotation = el.rotation;
              _startFocal = details.focalPoint;
              if (ctrl.selectedElementIds.length >= 2) {
                _groupStartSnapshot = {
                  for (final e in ctrl.selectedElements) e.id: e,
                };
              } else {
                _groupStartSnapshot = null;
              }
            },
            onScaleUpdate: (details) {
              final ctrl = widget.controller;
              if (ctrl == null || el.locked) return;
              final delta = (details.focalPoint - _startFocal) /
                  widget.renderedScale;
              final normDelta = Offset(
                delta.dx / widget.canvasSize.width,
                delta.dy / widget.canvasSize.height,
              );

              if (_groupStartSnapshot != null &&
                  _groupStartSnapshot!.length >= 2) {
                if ((details.scale - 1.0).abs() > 0.02) {
                  ctrl.scaleSelectedGroupLive(
                    details.scale,
                    _groupStartSnapshot!,
                  );
                } else {
                  ctrl.moveSelectedGroupLive(
                    normalizedDelta: normDelta,
                    startSnapshot: _groupStartSnapshot!,
                    anchorId: el.id,
                    aspectRatio: widget.aspectRatio,
                  );
                }
              } else {
                ctrl.transformElementLive(
                  id: el.id,
                  x: _startX + normDelta.dx,
                  y: _startY + normDelta.dy,
                  scale: _startScale * details.scale,
                  rotation: _startRotation + details.rotation,
                  aspectRatio: widget.aspectRatio,
                );
              }
            },
            onScaleEnd: (_) {
              if (_beforeGesture != null) {
                widget.controller?.endTransformGesture(_beforeGesture!);
                _beforeGesture = null;
              }
              _groupStartSnapshot = null;
            },
            child: transformed,
          )
        : transformed;

    return Positioned.fill(
      child: CustomSingleChildLayout(
        delegate: _CenteredAtDelegate(center: center),
        child: child,
      ),
    );
  }

  Widget _buildTextElement(CanvasElement el, double maxW) {
    final layout = TextLayoutMetrics.measureTextElement(
      el,
      containerWidth: maxW,
    );

    Widget buildRich(TextSpan span) {
      return RichText(
        textAlign: layout.textAlign,
        softWrap: true,
        textHeightBehavior: const TextHeightBehavior(
          applyHeightToFirstAscent: true,
          applyHeightToLastDescent: true,
        ),
        text: span,
      );
    }

    Widget textWidget = buildRich(layout.textSpan);

    // Optional text outline / stroke rendered cleanly underneath fill text
    if (el.strokeWidth > 0.2) {
      final strokeStyle = layout.baseStyle.copyWith(
        color: null,
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = el.strokeWidth
          ..color = Color(el.strokeColorValue ?? 0xFF000000),
      );
      final strokeDoc = el.richSpans.isNotEmpty
          ? RichTextDocument(
              plainText: layout.textSpan.toPlainText(),
              spans: el.richSpans,
            )
          : (el.parseRichText
              ? RichTextDocument.fromMarkup(layout.textSpan.toPlainText())
              : RichTextDocument(plainText: layout.textSpan.toPlainText()));
      final strokeSpan = strokeDoc.buildTextSpan(
        baseStyle: strokeStyle,
        headingStyle: strokeStyle.copyWith(fontWeight: FontWeight.w700),
        quoteAccentColor: Color(el.strokeColorValue ?? 0xFF000000),
        forceItalic: el.italic,
        forceUnderline: el.underline,
        parseBlockPrefixes: el.parseRichText && el.richSpans.isEmpty,
      );
      textWidget = Stack(
        children: [
          buildRich(strokeSpan),
          textWidget,
        ],
      );
    }

    if (el.textBgStyle != TextBgStyle.none) {
      final bgColor =
          Color(el.textBgColorValue).withValues(alpha: el.textBgOpacity);
      textWidget = Container(
        padding: EdgeInsets.symmetric(
          horizontal: layout.paddingH,
          vertical: layout.paddingV,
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
      constraints: BoxConstraints(
        minWidth: layout.containerWidth,
        maxWidth: layout.containerWidth,
        minHeight: layout.contentHeight,
      ),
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
            ? Image.file(
                File(el.imagePath!),
                fit: BoxFit.cover,
                cacheWidth: widget.interactive ? 1080 : null,
              )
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
        final rrect = RRect.fromRectAndRadius(
            Offset.zero & size, const Radius.circular(16));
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
        canvas.drawLine(
            Offset(size.width - 14, y - 8), Offset(size.width - 4, y), stroke);
        canvas.drawLine(
            Offset(size.width - 14, y + 8), Offset(size.width - 4, y), stroke);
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
        ..color =
            Color(s.colorValue).withValues(alpha: s.isHighlighter ? 0.38 : 1.0)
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
            height: 112,
            color: Colors.amber.withValues(alpha: 0.14),
            alignment: Alignment.center,
            child: const Text(
              'Lock-screen clock & status area',
              style: TextStyle(fontSize: 11, color: Colors.black54),
            ),
          ),
          const Spacer(),
          Container(
            height: 76,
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
    this.activeRotationGuide,
  });

  final GridSettings settings;
  final List<AlignmentGuideLine> activeGuides;
  final RotationGuideState? activeRotationGuide;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Configurable Grid Lines (Square / 3x3 / 4x4 / 5x5 / 6x6 / Custom)
    if (settings.visible) {
      final gridPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..strokeWidth = 0.8;
      final divs = settings.effectiveDivisions;
      for (var i = 1; i < divs; i++) {
        final x = (size.width / divs) * i;
        final y = (size.height / divs) * i;
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
      if (settings.showCenterLines) {
        final centerPaint = Paint()
          ..color = const Color(0xFFA8B79A).withValues(alpha: 0.5)
          ..strokeWidth = 1.1;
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

    // 2. Canvas Boundary Guides
    if (settings.showCanvasBoundaries) {
      final boundaryPaint = Paint()
        ..color = const Color(0xFF8B7058).withValues(alpha: 0.65)
        ..strokeWidth = 1.4
        ..style = PaintingStyle.stroke;
      canvas.drawRect(
        Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
        boundaryPaint,
      );
    }

    // 3. Margin Guides
    if (settings.showMarginGuides) {
      final marginPaint = Paint()
        ..color = const Color(0xFFD9A6A0).withValues(alpha: 0.6)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      final mx = size.width * GridAlignmentEngine.canvasMargin;
      final my = size.height * GridAlignmentEngine.canvasMargin;
      canvas.drawRect(
        Rect.fromLTRB(mx, my, size.width - mx, size.height - my),
        marginPaint,
      );
    }

    // 4. Dynamic Alignment, Equal-Spacing & Grid-Intersection Guides (drag only)
    for (final guide in activeGuides) {
      final color = switch (guide.kind) {
        GuideKind.center => const Color(0xFF829477),
        GuideKind.equalSpacing => const Color(0xFFD9A6A0),
        GuideKind.grid => const Color(0xFFE0C070),
        GuideKind.canvasEdge => const Color(0xFF8B7058),
        GuideKind.element => const Color(0xFF88D4E8),
      };
      final paint = Paint()
        ..color = color
        ..strokeWidth = 1.6;
      if (guide.orientation == GuideOrientation.vertical) {
        final x = guide.position * size.width;
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
        if (guide.intersectionOtherAxis != null) {
          canvas.drawCircle(
            Offset(x, guide.intersectionOtherAxis! * size.height),
            4.5,
            Paint()..color = color,
          );
        }
      } else {
        final y = guide.position * size.height;
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    }

    // 5. Temporary Visual Rotation Angle Guide & Degree Pill (rotation only)
    final rot = activeRotationGuide;
    if (rot != null) {
      final cx = rot.centerX * size.width;
      final cy = rot.centerY * size.height;
      final guideColor = rot.isSnapped
          ? const Color(0xFF829477)
          : const Color(0xFFFFFDF6).withValues(alpha: 0.72);
      final lineLength = math.max(size.width, size.height) * 0.9;
      final dx = math.cos(rot.angleRadians) * lineLength;
      final dy = math.sin(rot.angleRadians) * lineLength;

      canvas.drawLine(
        Offset(cx - dx, cy - dy),
        Offset(cx + dx, cy + dy),
        Paint()
          ..color = guideColor
          ..strokeWidth = rot.isSnapped ? 1.8 : 1.0,
      );
      canvas.drawCircle(
        Offset(cx, cy),
        3.5,
        Paint()..color = guideColor,
      );

      final degLabel = '${rot.degrees.round() % 360}°';
      final tp = TextPainter(
        text: TextSpan(
          text: degLabel,
          style: const TextStyle(
            color: Color(0xFFFFFDF6),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final pillW = tp.width + 14;
      final pillH = tp.height + 8;
      final pillLeft = (cx - pillW / 2).clamp(8.0, size.width - pillW - 8.0);
      final pillTop = (cy - 44.0).clamp(8.0, size.height - pillH - 8.0);
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(pillLeft, pillTop, pillW, pillH),
        const Radius.circular(10),
      );
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = rot.isSnapped
              ? const Color(0xFF5F7255)
              : const Color(0xFF403E34).withValues(alpha: 0.88),
      );
      tp.paint(canvas, Offset(pillLeft + 7, pillTop + 4));
      tp.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _GridAndGuidesPainter oldDelegate) =>
      oldDelegate.settings != settings ||
      oldDelegate.activeGuides != activeGuides ||
      oldDelegate.activeRotationGuide != activeRotationGuide;
}
