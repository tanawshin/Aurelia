import 'package:flutter/material.dart';

/// Canonical resolution-independent canvas width (logical pixels).
/// Editor, Preview, and High-Res Export all lay out elements inside this exact
/// coordinate space and scale uniformly via FittedBox / pixelRatio so line wraps,
/// spacing, and relative positioning match 1:1 across every screen and resolution.
const double kCanonicalCanvasWidth = 360.0;

Size canonicalCanvasSize(double aspectRatio) {
  final safeRatio = aspectRatio.clamp(0.35, 1.0);
  return Size(kCanonicalCanvasWidth, kCanonicalCanvasWidth / safeRatio);
}

/// Deterministic, offline rich-text parser matching Aurelia's note formatting
/// toolbar: headings (`#`, `##`, `###`), blockquotes (`>`), bullets (`-`/`*`),
/// `***bold italic***`, `**bold**`, `*italic*`, `__underline__`, and
/// `<u>underline</u>`. Unmatched delimiters are rendered literally.
class NoteRichTextParser {
  static final RegExp _inlinePattern = RegExp(
    r'(\*\*\*(.+?)\*\*\*|\*\*(.+?)\*\*|\*([^*\n]+?)\*|__(.+?)__|<u>(.+?)</u>)',
    dotAll: false,
  );

  static TextSpan buildTextSpan({
    required String text,
    required TextStyle baseStyle,
    required TextStyle headingStyle,
    required Color quoteAccentColor,
    bool forceItalic = false,
    bool forceUnderline = false,
  }) {
    final effectiveBase = baseStyle.copyWith(
      fontStyle: forceItalic ? FontStyle.italic : baseStyle.fontStyle,
      decoration: forceUnderline
          ? TextDecoration.underline
          : baseStyle.decoration,
    );

    if (text.isEmpty) {
      return TextSpan(text: '', style: effectiveBase);
    }

    final lines = text.split('\n');
    final children = <InlineSpan>[];

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (i > 0) {
        children.add(TextSpan(text: '\n', style: effectiveBase));
      }

      if (line.startsWith('### ')) {
        final content = line.substring(4);
        final hStyle = headingStyle.copyWith(
          fontSize: (baseStyle.fontSize ?? 16.0) * 1.12,
          fontWeight: FontWeight.w600,
          color: baseStyle.color,
          height: baseStyle.height,
          letterSpacing: baseStyle.letterSpacing,
          shadows: baseStyle.shadows,
        );
        children.addAll(_parseInline(content, hStyle));
      } else if (line.startsWith('## ')) {
        final content = line.substring(3);
        final hStyle = headingStyle.copyWith(
          fontSize: (baseStyle.fontSize ?? 16.0) * 1.22,
          fontWeight: FontWeight.w600,
          color: baseStyle.color,
          height: baseStyle.height,
          letterSpacing: baseStyle.letterSpacing,
          shadows: baseStyle.shadows,
        );
        children.addAll(_parseInline(content, hStyle));
      } else if (line.startsWith('# ')) {
        final content = line.substring(2);
        final hStyle = headingStyle.copyWith(
          fontSize: (baseStyle.fontSize ?? 16.0) * 1.35,
          fontWeight: FontWeight.w700,
          color: baseStyle.color,
          height: baseStyle.height,
          letterSpacing: baseStyle.letterSpacing,
          shadows: baseStyle.shadows,
        );
        children.addAll(_parseInline(content, hStyle));
      } else if (line.startsWith('> ')) {
        final content = line.substring(2);
        children.add(
          TextSpan(
            text: '│ ',
            style: effectiveBase.copyWith(
              color: quoteAccentColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
        children.addAll(
          _parseInline(
            content,
            effectiveBase.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      } else if (line.startsWith('- ') || line.startsWith('* ')) {
        final content = line.substring(2);
        children.add(TextSpan(text: '• ', style: effectiveBase));
        children.addAll(_parseInline(content, effectiveBase));
      } else {
        children.addAll(_parseInline(line, effectiveBase));
      }
    }

    return TextSpan(children: children, style: effectiveBase);
  }

  static List<InlineSpan> _parseInline(String input, TextStyle style) {
    final spans = <InlineSpan>[];
    int cursor = 0;

    for (final match in _inlinePattern.allMatches(input)) {
      if (match.start > cursor) {
        spans.add(TextSpan(
          text: input.substring(cursor, match.start),
          style: style,
        ));
      }

      if (match.group(2) != null) {
        // ***bold italic***
        spans.add(TextSpan(
          text: match.group(2),
          style: style.copyWith(
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.italic,
          ),
        ));
      } else if (match.group(3) != null) {
        // **bold**
        spans.add(TextSpan(
          text: match.group(3),
          style: style.copyWith(fontWeight: FontWeight.w700),
        ));
      } else if (match.group(4) != null) {
        // *italic*
        spans.add(TextSpan(
          text: match.group(4),
          style: style.copyWith(fontStyle: FontStyle.italic),
        ));
      } else if (match.group(5) != null) {
        // __underline__
        spans.add(TextSpan(
          text: match.group(5),
          style: style.copyWith(decoration: TextDecoration.underline),
        ));
      } else if (match.group(6) != null) {
        // <u>underline</u>
        spans.add(TextSpan(
          text: match.group(6),
          style: style.copyWith(decoration: TextDecoration.underline),
        ));
      }

      cursor = match.end;
    }

    if (cursor < input.length) {
      spans.add(TextSpan(text: input.substring(cursor), style: style));
    }
    return spans;
  }
}
