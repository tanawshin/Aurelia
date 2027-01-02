import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:marginalia/core/fonts/aurelia_fonts.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/note_rich_text_parser.dart';

/// Single shared text-layout & measurement engine used identically by:
/// 1. The interactive Wallpaper Studio Editor (text container + selection boundary)
/// 2. Magnetic grid / edge-aware alignment / safe-area checks (`ElementBounds`)
/// 3. The Wallpaper Preview
/// 4. High-Resolution Export
///
/// Uses Flutter's actual [TextPainter] layout engine (never character-count
/// heuristics) so wrapped line count, exact rendered height, and selection
/// boundaries match the real glyphs across every font, size, alignment, and
/// line/letter spacing.
class TextLayoutResult {
  const TextLayoutResult({
    required this.textSpan,
    required this.baseStyle,
    required this.textAlign,
    required this.containerWidth,
    required this.contentWidth,
    required this.contentHeight,
    required this.lineCount,
    required this.paddingH,
    required this.paddingV,
  });

  final TextSpan textSpan;
  final TextStyle baseStyle;
  final TextAlign textAlign;

  /// The user-chosen text-box width in canonical canvas pixels.
  final double containerWidth;

  /// Actual widest rendered line width (including background padding & stroke).
  final double contentWidth;

  /// Exact rendered height covering every wrapped line, descenders, padding & stroke.
  final double contentHeight;

  /// Number of laid-out visual lines after dynamic word wrapping.
  final int lineCount;

  final double paddingH;
  final double paddingV;
}

class TextLayoutMetrics {
  /// Builds the exact [TextStyle], [TextSpan], and [TextPainter] measurement
  /// for a [CanvasElement] of kind [ElementKind.text] at [containerWidth] px.
  static TextLayoutResult measureTextElement(
    CanvasElement el, {
    required double containerWidth,
  }) {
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

    final baseStyle = font
        .apply(
          fontSize: el.fontSize,
          fontWeight: weight,
          color: Color(el.colorValue),
          height: el.lineSpacing,
          letterSpacing: el.letterSpacing,
        )
        .copyWith(
          fontStyle: el.italic ? FontStyle.italic : font.fontStyle,
          decoration:
              el.underline ? TextDecoration.underline : TextDecoration.none,
          shadows: el.shadowEnabled
              ? const [
                  Shadow(
                    blurRadius: 8,
                    color: Colors.black54,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        );

    final TextSpan span;
    if (el.parseRichText) {
      span = NoteRichTextParser.buildTextSpan(
        text: display,
        baseStyle: baseStyle,
        headingStyle: baseStyle.copyWith(fontWeight: FontWeight.w700),
        quoteAccentColor: Color(el.borderColorValue),
        forceItalic: el.italic,
        forceUnderline: el.underline,
      );
    } else {
      span = TextSpan(text: display, style: baseStyle);
    }

    final padH = el.textBgStyle == TextBgStyle.none
        ? 0.0
        : (el.textBgStyle == TextBgStyle.highlight ? 8.0 : 14.0);
    final padV = el.textBgStyle == TextBgStyle.none
        ? 0.0
        : (el.textBgStyle == TextBgStyle.highlight ? 4.0 : 10.0);

    final safeContainerW = math.max(32.0, containerWidth);
    final innerMaxW = math.max(16.0, safeContainerW - padH * 2);

    final painter = TextPainter(
      text: span,
      textAlign: align,
      textDirection: TextDirection.ltr,
      textHeightBehavior: const TextHeightBehavior(
        applyHeightToFirstAscent: true,
        applyHeightToLastDescent: true,
      ),
    )..layout(minWidth: innerMaxW, maxWidth: innerMaxW);

    final lines = painter.computeLineMetrics();
    final lineCount = math.max(1, lines.length);
    final strokeExtra = el.strokeWidth > 0.2 ? el.strokeWidth : 0.0;
    // Small vertical safety allowance for cursive/italic overhang and descenders
    final italicExtra = (el.italic || font.fontStyle == FontStyle.italic) ? 2.0 : 0.0;
    final renderedHeight =
        math.max(el.fontSize * el.lineSpacing, painter.height) +
            padV * 2 +
            strokeExtra +
            italicExtra;

    double maxLineW = 0.0;
    for (final m in lines) {
      if (m.width > maxLineW) maxLineW = m.width;
    }
    final renderedWidth = math.min(
      safeContainerW,
      math.max(maxLineW + padH * 2 + strokeExtra, 24.0),
    );

    painter.dispose();

    return TextLayoutResult(
      textSpan: span,
      baseStyle: baseStyle,
      textAlign: align,
      containerWidth: safeContainerW,
      contentWidth: renderedWidth,
      contentHeight: renderedHeight,
      lineCount: lineCount,
      paddingH: padH,
      paddingV: padV,
    );
  }
}
