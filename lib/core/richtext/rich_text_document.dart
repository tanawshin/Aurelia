import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Toolbar highlight state for a formatting attribute across the current cursor
/// or text selection.
enum FormatToggleState { off, on, mixed }

/// Extensible character-level style flags.
/// Designed so underline, strikethrough, and highlight can be exposed in the UI
/// without changing the underlying document model.
class RichTextStyleFlags {
  const RichTextStyleFlags({
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strikethrough = false,
    this.highlightColorValue,
  });

  static const none = RichTextStyleFlags();

  final bool bold;
  final bool italic;
  final bool underline;
  final bool strikethrough;
  final int? highlightColorValue;

  bool get isPlain =>
      !bold &&
      !italic &&
      !underline &&
      !strikethrough &&
      highlightColorValue == null;

  RichTextStyleFlags copyWith({
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strikethrough,
    int? highlightColorValue,
    bool clearHighlight = false,
  }) {
    return RichTextStyleFlags(
      bold: bold ?? this.bold,
      italic: italic ?? this.italic,
      underline: underline ?? this.underline,
      strikethrough: strikethrough ?? this.strikethrough,
      highlightColorValue: clearHighlight
          ? null
          : (highlightColorValue ?? this.highlightColorValue),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RichTextStyleFlags &&
      other.bold == bold &&
      other.italic == italic &&
      other.underline == underline &&
      other.strikethrough == strikethrough &&
      other.highlightColorValue == highlightColorValue;

  @override
  int get hashCode =>
      Object.hash(bold, italic, underline, strikethrough, highlightColorValue);
}

/// Character-range inline formatting span `[start, end)` over plain text.
class InlineFormatSpan {
  const InlineFormatSpan({
    required this.start,
    required this.end,
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strikethrough = false,
    this.highlightColorValue,
  });

  final int start;
  final int end;
  final bool bold;
  final bool italic;
  final bool underline;
  final bool strikethrough;
  final int? highlightColorValue;

  RichTextStyleFlags get style => RichTextStyleFlags(
        bold: bold,
        italic: italic,
        underline: underline,
        strikethrough: strikethrough,
        highlightColorValue: highlightColorValue,
      );

  bool get isPlain => style.isPlain;

  InlineFormatSpan copyWith({
    int? start,
    int? end,
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strikethrough,
    int? highlightColorValue,
  }) {
    return InlineFormatSpan(
      start: start ?? this.start,
      end: end ?? this.end,
      bold: bold ?? this.bold,
      italic: italic ?? this.italic,
      underline: underline ?? this.underline,
      strikethrough: strikethrough ?? this.strikethrough,
      highlightColorValue: highlightColorValue ?? this.highlightColorValue,
    );
  }

  Map<String, dynamic> toJson() => {
        'start': start,
        'end': end,
        if (bold) 'bold': true,
        if (italic) 'italic': true,
        if (underline) 'underline': true,
        if (strikethrough) 'strikethrough': true,
        if (highlightColorValue != null)
          'highlightColorValue': highlightColorValue,
      };

  factory InlineFormatSpan.fromJson(Map<String, dynamic> json) =>
      InlineFormatSpan(
        start: (json['start'] as num?)?.toInt() ?? 0,
        end: (json['end'] as num?)?.toInt() ?? 0,
        bold: (json['bold'] as bool?) ?? false,
        italic: (json['italic'] as bool?) ?? false,
        underline: (json['underline'] as bool?) ?? false,
        strikethrough: (json['strikethrough'] as bool?) ?? false,
        highlightColorValue: json['highlightColorValue'] as int?,
      );

  @override
  bool operator ==(Object other) =>
      other is InlineFormatSpan &&
      other.start == start &&
      other.end == end &&
      other.style == style;

  @override
  int get hashCode => Object.hash(start, end, style);
}

/// Shared, immutable character-range rich-text document model used across
/// Aurelia's Note Editor and Wallpaper Studio (Editor, Preview, and Export).
class RichTextDocument {
  RichTextDocument({
    required this.plainText,
    List<InlineFormatSpan> spans = const [],
  }) : spans = _normalizeSpans(spans, plainText.length);

  static final RichTextDocument empty = RichTextDocument(plainText: '');

  final String plainText;
  final List<InlineFormatSpan> spans;

  static final RegExp _markupPattern = RegExp(
    r'(\*\*\*(.+?)\*\*\*|\*\*(.+?)\*\*|\*([^*\n]+?)\*|__(.+?)__|<u>(.+?)</u>)',
    dotAll: false,
  );

  /// Parses existing plain text or inline-marked text (`***bold italic***`,
  /// `**bold**`, `*italic*`, `__underline__`, `<u>underline</u>`) into a
  /// normalized [RichTextDocument] with clean [plainText] and character-range
  /// [spans]. Fully backward-compatible with all existing Aurelia notes.
  factory RichTextDocument.fromMarkup(String raw) {
    if (raw.isEmpty) return RichTextDocument.empty;

    final buf = StringBuffer();
    final extracted = <InlineFormatSpan>[];
    final lines = raw.split('\n');

    for (var li = 0; li < lines.length; li++) {
      if (li > 0) buf.write('\n');
      final line = lines[li];
      int cursor = 0;

      for (final match in _markupPattern.allMatches(line)) {
        if (match.start > cursor) {
          buf.write(line.substring(cursor, match.start));
        }
        final spanStart = buf.length;
        if (match.group(2) != null) {
          final inner = match.group(2)!;
          buf.write(inner);
          extracted.add(InlineFormatSpan(
            start: spanStart,
            end: buf.length,
            bold: true,
            italic: true,
          ));
        } else if (match.group(3) != null) {
          final inner = match.group(3)!;
          buf.write(inner);
          extracted.add(InlineFormatSpan(
            start: spanStart,
            end: buf.length,
            bold: true,
          ));
        } else if (match.group(4) != null) {
          final inner = match.group(4)!;
          buf.write(inner);
          extracted.add(InlineFormatSpan(
            start: spanStart,
            end: buf.length,
            italic: true,
          ));
        } else if (match.group(5) != null) {
          final inner = match.group(5)!;
          buf.write(inner);
          extracted.add(InlineFormatSpan(
            start: spanStart,
            end: buf.length,
            underline: true,
          ));
        } else if (match.group(6) != null) {
          final inner = match.group(6)!;
          buf.write(inner);
          extracted.add(InlineFormatSpan(
            start: spanStart,
            end: buf.length,
            underline: true,
          ));
        }
        cursor = match.end;
      }

      if (cursor < line.length) {
        buf.write(line.substring(cursor));
      }
    }

    return RichTextDocument(plainText: buf.toString(), spans: extracted);
  }

  /// Serializes this document back to lossless inline markup for SQLite note
  /// storage (keeping FTS5 full-text search and revision history compatible).
  /// Splits spans across newlines so per-line parsing round-trips cleanly.
  String toMarkup() {
    if (plainText.isEmpty || spans.isEmpty) return plainText;
    final styles = _toPerCharStyles();
    final out = StringBuffer();
    int i = 0;

    while (i < plainText.length) {
      if (plainText[i] == '\n') {
        out.write('\n');
        i++;
        continue;
      }
      final st = styles[i];
      int j = i + 1;
      while (j < plainText.length &&
          plainText[j] != '\n' &&
          styles[j] == st) {
        j++;
      }
      var segment = plainText.substring(i, j);
      if (st.underline) {
        segment = '__${segment}__';
      }
      if (st.bold && st.italic) {
        segment = '***$segment***';
      } else if (st.bold) {
        segment = '**$segment**';
      } else if (st.italic) {
        segment = '*$segment*';
      }
      out.write(segment);
      i = j;
    }

    return out.toString();
  }

  /// Returns the character style at [offset] (0-indexed).
  RichTextStyleFlags styleAt(int offset) {
    if (plainText.isEmpty) return RichTextStyleFlags.none;
    final clamped = offset.clamp(0, plainText.length - 1);
    for (final s in spans) {
      if (clamped >= s.start && clamped < s.end) return s.style;
      if (s.start > clamped) break;
    }
    return RichTextStyleFlags.none;
  }

  /// Returns the style immediately preceding a collapsed cursor (or at offset 0).
  RichTextStyleFlags styleForCollapsedCursor(int offset) {
    if (plainText.isEmpty) return RichTextStyleFlags.none;
    if (offset <= 0) return styleAt(0);
    return styleAt(offset - 1);
  }

  /// Computes whether [bold] is `off`, `on`, or `mixed` across [selection].
  FormatToggleState boldStateForSelection(
    TextSelection selection, {
    required bool typingBold,
  }) {
    return _attributeStateForSelection(
      selection,
      typingActive: typingBold,
      selector: (s) => s.bold,
    );
  }

  /// Computes whether [italic] is `off`, `on`, or `mixed` across [selection].
  FormatToggleState italicStateForSelection(
    TextSelection selection, {
    required bool typingItalic,
  }) {
    return _attributeStateForSelection(
      selection,
      typingActive: typingItalic,
      selector: (s) => s.italic,
    );
  }

  FormatToggleState _attributeStateForSelection(
    TextSelection selection, {
    required bool typingActive,
    required bool Function(RichTextStyleFlags) selector,
  }) {
    if (!selection.isValid || selection.isCollapsed || plainText.isEmpty) {
      return typingActive ? FormatToggleState.on : FormatToggleState.off;
    }
    final start = selection.start.clamp(0, plainText.length);
    final end = selection.end.clamp(0, plainText.length);
    if (start >= end) {
      return typingActive ? FormatToggleState.on : FormatToggleState.off;
    }

    final styles = _toPerCharStyles();
    bool sawOn = false;
    bool sawOff = false;

    for (var i = start; i < end; i++) {
      if (plainText[i] == '\n') continue;
      if (selector(styles[i])) {
        sawOn = true;
      } else {
        sawOff = true;
      }
      if (sawOn && sawOff) return FormatToggleState.mixed;
    }

    if (sawOn && !sawOff) return FormatToggleState.on;
    return FormatToggleState.off;
  }

  /// Toggles Bold over `[start, end)` without disturbing Italic or other styles.
  RichTextDocument toggleBold(int start, int end) {
    final state = boldStateForSelection(
      TextSelection(baseOffset: start, extentOffset: end),
      typingBold: false,
    );
    final nextBold = state != FormatToggleState.on;
    return applyStyle(start, end, bold: nextBold);
  }

  /// Toggles Italic over `[start, end)` without disturbing Bold or other styles.
  RichTextDocument toggleItalic(int start, int end) {
    final state = italicStateForSelection(
      TextSelection(baseOffset: start, extentOffset: end),
      typingItalic: false,
    );
    final nextItalic = state != FormatToggleState.on;
    return applyStyle(start, end, italic: nextItalic);
  }

  /// Applies one or more explicit style flags to `[start, end)` while keeping
  /// all unspecified flags and all characters outside `[start, end)` untouched.
  RichTextDocument applyStyle(
    int start,
    int end, {
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strikethrough,
    int? highlightColorValue,
    bool clearHighlight = false,
  }) {
    final s = start.clamp(0, plainText.length);
    final e = end.clamp(0, plainText.length);
    if (s >= e) return this;

    final styles = _toPerCharStyles();
    for (var i = s; i < e; i++) {
      if (plainText[i] == '\n') continue;
      styles[i] = styles[i].copyWith(
        bold: bold,
        italic: italic,
        underline: underline,
        strikethrough: strikethrough,
        highlightColorValue: highlightColorValue,
        clearHighlight: clearHighlight,
      );
    }

    return RichTextDocument(
      plainText: plainText,
      spans: _fromPerCharStyles(styles),
    );
  }

  /// Updates the document after a text edit (`plainText` -> `newText`),
  /// preserving all unaffected formatting spans and applying [typingStyle]
  /// to newly inserted characters.
  RichTextDocument applyTextEdit(
    String newText, {
    required RichTextStyleFlags typingStyle,
  }) {
    if (newText == plainText) return this;
    if (newText.isEmpty) return RichTextDocument.empty;

    final oldStyles = _toPerCharStyles();
    final oldLen = plainText.length;
    final newLen = newText.length;

    int prefix = 0;
    final minLen = math.min(oldLen, newLen);
    while (prefix < minLen && plainText.codeUnitAt(prefix) == newText.codeUnitAt(prefix)) {
      prefix++;
    }

    int oldSuffix = oldLen;
    int newSuffix = newLen;
    while (oldSuffix > prefix &&
        newSuffix > prefix &&
        plainText.codeUnitAt(oldSuffix - 1) == newText.codeUnitAt(newSuffix - 1)) {
      oldSuffix--;
      newSuffix--;
    }

    final insertedLen = newSuffix - prefix;
    final newStyles = List<RichTextStyleFlags>.filled(
      newLen,
      RichTextStyleFlags.none,
    );

    // 1. Copy prefix styles verbatim
    for (var i = 0; i < prefix; i++) {
      newStyles[i] = oldStyles[i];
    }

    // 2. Apply active typingStyle to newly inserted characters
    for (var i = 0; i < insertedLen; i++) {
      final idx = prefix + i;
      newStyles[idx] =
          newText[idx] == '\n' ? RichTextStyleFlags.none : typingStyle;
    }

    // 3. Copy suffix styles verbatim
    final suffixLen = oldLen - oldSuffix;
    for (var i = 0; i < suffixLen; i++) {
      newStyles[newSuffix + i] = oldStyles[oldSuffix + i];
    }

    return RichTextDocument(
      plainText: newText,
      spans: _fromPerCharStyles(newStyles),
    );
  }

  /// Renders this rich-text document into a Flutter [TextSpan], preserving
  /// per-character Bold/Italic/Underline/Strikethrough/Highlight spans alongside
  /// element-level typography (`baseStyle`, `forceBold`, `forceItalic`, etc.).
  TextSpan buildTextSpan({
    required TextStyle baseStyle,
    TextStyle? headingStyle,
    Color? quoteAccentColor,
    bool forceBold = false,
    bool forceItalic = false,
    bool forceUnderline = false,
    bool parseBlockPrefixes = false,
  }) {
    final effectiveBase = baseStyle.copyWith(
      fontWeight: forceBold ? FontWeight.w700 : baseStyle.fontWeight,
      fontStyle: forceItalic ? FontStyle.italic : baseStyle.fontStyle,
      decoration: forceUnderline
          ? TextDecoration.underline
          : baseStyle.decoration,
    );

    if (plainText.isEmpty) {
      return TextSpan(text: '', style: effectiveBase);
    }

    final styles = _toPerCharStyles();
    final children = <InlineSpan>[];

    int lineStart = 0;
    while (lineStart <= plainText.length) {
      final nl = plainText.indexOf('\n', lineStart);
      final lineEnd = nl == -1 ? plainText.length : nl;
      if (lineStart > 0) {
        children.add(TextSpan(text: '\n', style: effectiveBase));
      }

      var contentStart = lineStart;
      var lineBaseStyle = effectiveBase;

      if (parseBlockPrefixes && lineEnd > lineStart) {
        final line = plainText.substring(lineStart, lineEnd);
        if (line.startsWith('### ')) {
          contentStart = lineStart + 4;
          lineBaseStyle = (headingStyle ?? effectiveBase).copyWith(
            fontSize: (baseStyle.fontSize ?? 16.0) * 1.12,
            fontWeight: FontWeight.w600,
            color: baseStyle.color,
            height: baseStyle.height,
            letterSpacing: baseStyle.letterSpacing,
            shadows: baseStyle.shadows,
          );
        } else if (line.startsWith('## ')) {
          contentStart = lineStart + 3;
          lineBaseStyle = (headingStyle ?? effectiveBase).copyWith(
            fontSize: (baseStyle.fontSize ?? 16.0) * 1.22,
            fontWeight: FontWeight.w600,
            color: baseStyle.color,
            height: baseStyle.height,
            letterSpacing: baseStyle.letterSpacing,
            shadows: baseStyle.shadows,
          );
        } else if (line.startsWith('# ')) {
          contentStart = lineStart + 2;
          lineBaseStyle = (headingStyle ?? effectiveBase).copyWith(
            fontSize: (baseStyle.fontSize ?? 16.0) * 1.35,
            fontWeight: FontWeight.w700,
            color: baseStyle.color,
            height: baseStyle.height,
            letterSpacing: baseStyle.letterSpacing,
            shadows: baseStyle.shadows,
          );
        } else if (line.startsWith('> ')) {
          contentStart = lineStart + 2;
          children.add(
            TextSpan(
              text: '│ ',
              style: effectiveBase.copyWith(
                color: quoteAccentColor ?? const Color(0xFF829477),
                fontWeight: FontWeight.w700,
              ),
            ),
          );
          lineBaseStyle = effectiveBase.copyWith(fontStyle: FontStyle.italic);
        } else if (line.startsWith('- ') || line.startsWith('* ')) {
          contentStart = lineStart + 2;
          children.add(TextSpan(text: '• ', style: effectiveBase));
        }
      }

      int runStart = contentStart;
      while (runStart < lineEnd) {
        final st = styles[runStart];
        int runEnd = runStart + 1;
        while (runEnd < lineEnd && styles[runEnd] == st) {
          runEnd++;
        }
        final runText = plainText.substring(runStart, runEnd);
        children.add(
          TextSpan(
            text: runText,
            style: _applyFlagsToStyle(lineBaseStyle, st),
          ),
        );
        runStart = runEnd;
      }

      if (nl == -1) break;
      lineStart = nl + 1;
    }

    return TextSpan(children: children, style: effectiveBase);
  }

  static TextStyle _applyFlagsToStyle(TextStyle base, RichTextStyleFlags st) {
    if (st.isPlain) return base;
    final decorations = <TextDecoration>[];
    if (base.decoration != null && base.decoration != TextDecoration.none) {
      decorations.add(base.decoration!);
    }
    if (st.underline && !decorations.contains(TextDecoration.underline)) {
      decorations.add(TextDecoration.underline);
    }
    if (st.strikethrough && !decorations.contains(TextDecoration.lineThrough)) {
      decorations.add(TextDecoration.lineThrough);
    }
    final boldWeight = (base.fontWeight != null && base.fontWeight!.value >= 600)
        ? FontWeight.w800
        : FontWeight.w700;
    return base.copyWith(
      fontWeight: st.bold ? boldWeight : base.fontWeight,
      fontStyle: st.italic ? FontStyle.italic : base.fontStyle,
      decoration: decorations.isEmpty
          ? TextDecoration.none
          : TextDecoration.combine(decorations),
      backgroundColor: st.highlightColorValue != null
          ? Color(st.highlightColorValue!)
          : base.backgroundColor,
    );
  }

  List<RichTextStyleFlags> _toPerCharStyles() {
    final len = plainText.length;
    final styles = List<RichTextStyleFlags>.filled(len, RichTextStyleFlags.none);
    for (final s in spans) {
      final from = s.start.clamp(0, len);
      final to = s.end.clamp(0, len);
      for (var i = from; i < to; i++) {
        styles[i] = RichTextStyleFlags(
          bold: styles[i].bold || s.bold,
          italic: styles[i].italic || s.italic,
          underline: styles[i].underline || s.underline,
          strikethrough: styles[i].strikethrough || s.strikethrough,
          highlightColorValue:
              s.highlightColorValue ?? styles[i].highlightColorValue,
        );
      }
    }
    return styles;
  }

  static List<InlineFormatSpan> _fromPerCharStyles(
    List<RichTextStyleFlags> styles,
  ) {
    final result = <InlineFormatSpan>[];
    int i = 0;
    while (i < styles.length) {
      final st = styles[i];
      if (st.isPlain) {
        i++;
        continue;
      }
      int j = i + 1;
      while (j < styles.length && styles[j] == st) {
        j++;
      }
      result.add(
        InlineFormatSpan(
          start: i,
          end: j,
          bold: st.bold,
          italic: st.italic,
          underline: st.underline,
          strikethrough: st.strikethrough,
          highlightColorValue: st.highlightColorValue,
        ),
      );
      i = j;
    }
    return result;
  }

  static List<InlineFormatSpan> _normalizeSpans(
    List<InlineFormatSpan> raw,
    int textLength,
  ) {
    if (raw.isEmpty || textLength <= 0) return const [];
    final styles = List<RichTextStyleFlags>.filled(
      textLength,
      RichTextStyleFlags.none,
    );
    for (final s in raw) {
      if (s.isPlain) continue;
      final from = s.start.clamp(0, textLength);
      final to = s.end.clamp(0, textLength);
      for (var i = from; i < to; i++) {
        styles[i] = RichTextStyleFlags(
          bold: styles[i].bold || s.bold,
          italic: styles[i].italic || s.italic,
          underline: styles[i].underline || s.underline,
          strikethrough: styles[i].strikethrough || s.strikethrough,
          highlightColorValue:
              s.highlightColorValue ?? styles[i].highlightColorValue,
        );
      }
    }
    return _fromPerCharStyles(styles);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! RichTextDocument || other.plainText != plainText) return false;
    if (other.spans.length != spans.length) return false;
    for (var i = 0; i < spans.length; i++) {
      if (other.spans[i] != spans[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(plainText, Object.hashAll(spans));
}
