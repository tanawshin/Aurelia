import 'package:intl/intl.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:uuid/uuid.dart';

/// Converts an existing Aurelia [Note] (with its optional [NoteAppearance] and
/// [NoteTypography]) into a [WallpaperComposition] using one of three modes:
///
/// - [NoteConversionMode.preserveAppearance]: Keeps the original look, fonts,
///   colours, spacing, and background of the note as closely as possible.
/// - [NoteConversionMode.customise]: Imports title, date, quotations, headings,
///   and paragraphs as independently movable/editable Story elements.
/// - [NoteConversionMode.keepLayout]: Preserves original left-aligned page
///   arrangement, line breaks, and proportions with long-note sectioning support.
///
/// Never modifies the original note record.
class NoteToCompositionConverter {
  static const _uuid = Uuid();
  static const int longNoteThreshold = 450;

  static bool isLongNote(Note note) => note.content.length > longNoteThreshold;

  /// Splits a long note into readable page-sized sections without silently
  /// discarding any content.
  static List<String> splitIntoSections(String content, {int maxChars = 420}) {
    if (content.length <= maxChars) return [content];
    final paragraphs = content.split('\n');
    final sections = <String>[];
    final buf = StringBuffer();

    for (final para in paragraphs) {
      if (buf.isNotEmpty && buf.length + para.length + 1 > maxChars) {
        sections.add(buf.toString().trimRight());
        buf.clear();
      }
      if (buf.isNotEmpty) buf.writeln();
      buf.write(para);
    }
    if (buf.isNotEmpty) sections.add(buf.toString().trimRight());
    return sections.isEmpty ? [content] : sections;
  }

  static WallpaperComposition convert({
    required Note note,
    NoteAppearance? appearance,
    NoteTypography? typography,
    NoteConversionMode mode = NoteConversionMode.customise,
    LayoutFitMode fitMode = LayoutFitMode.scaleToFit,
    int sectionIndex = 0,
  }) {
    switch (mode) {
      case NoteConversionMode.preserveAppearance:
        return _convertPreserveAppearance(
          note: note,
          appearance: appearance,
          typography: typography,
        );
      case NoteConversionMode.keepLayout:
        return _convertKeepLayout(
          note: note,
          appearance: appearance,
          typography: typography,
          fitMode: fitMode,
          sectionIndex: sectionIndex,
        );
      case NoteConversionMode.customise:
      case NoteConversionMode.scratch:
        return _convertCustomise(
          note: note,
          appearance: appearance,
          typography: typography,
        );
    }
  }

  /// Mode A: Preserve Note Appearance
  static WallpaperComposition _convertPreserveAppearance({
    required Note note,
    NoteAppearance? appearance,
    NoteTypography? typography,
  }) {
    final background = _buildBackground(appearance, defaultPaper: 0xFFF7F4EA);
    final hasBgImage = background.kind == BackgroundKind.image;
    final textColor = appearance?.textColor ??
        (hasBgImage ? 0xFFFFFDF6 : 0xFF403E34);
    final titleFontId = typography?.titleFontId ?? 'libre_baskerville';
    final bodyFontId = typography?.bodyFontId ?? 'inter';
    final fontSize = (typography?.fontSize ?? 16.0).clamp(13.0, 24.0);
    final fontWeight = typography?.fontWeight ?? 400;
    final lineSpacing = typography?.lineSpacing ?? 1.6;
    final letterSpacing = typography?.letterSpacing ?? 0.0;
    final surfaceOpacity = appearance?.textSurfaceOpacity ?? 0.0;

    final elements = <CanvasElement>[];

    if (note.title.trim().isNotEmpty) {
      elements.add(
        CanvasElement(
          id: _uuid.v4(),
          kind: ElementKind.text,
          text: note.title.trim(),
          fontId: titleFontId,
          fontSize: 24.0,
          fontWeight: 600,
          colorValue: textColor,
          textAlign: 'left',
          x: 0.5,
          y: 0.22,
          width: 0.84,
          textBgStyle: surfaceOpacity > 0.01 ? TextBgStyle.rounded : TextBgStyle.none,
          textBgColorValue: 0xFFFFFDF6,
          textBgOpacity: surfaceOpacity,
          shadowEnabled: hasBgImage && surfaceOpacity < 0.1,
        ),
      );
    }

    if (note.content.trim().isNotEmpty) {
      elements.add(
        CanvasElement(
          id: _uuid.v4(),
          kind: ElementKind.text,
          text: note.content.trim(),
          fontId: bodyFontId,
          fontSize: fontSize,
          fontWeight: fontWeight,
          colorValue: textColor,
          textAlign: 'left',
          lineSpacing: lineSpacing,
          letterSpacing: letterSpacing,
          x: 0.5,
          y: 0.48,
          width: 0.84,
          textBgStyle: surfaceOpacity > 0.01 ? TextBgStyle.rounded : TextBgStyle.none,
          textBgColorValue: 0xFFFFFDF6,
          textBgOpacity: surfaceOpacity,
          shadowEnabled: hasBgImage && surfaceOpacity < 0.1,
        ),
      );
    }

    return WallpaperComposition(
      id: _uuid.v4(),
      name: note.title.trim().isEmpty ? 'Note Wallpaper' : '${note.title.trim()} (Preserved)',
      sourceNoteId: note.id,
      conversionMode: NoteConversionMode.preserveAppearance,
      background: background,
      elements: elements,
    );
  }

  /// Mode B: Customise as Wallpaper (independent editable elements)
  static WallpaperComposition _convertCustomise({
    required Note note,
    NoteAppearance? appearance,
    NoteTypography? typography,
  }) {
    final background = _buildBackground(appearance, defaultPaper: 0xFFF7F4EA);
    final hasBgImage = background.kind == BackgroundKind.image;
    final defaultTextColor = appearance?.textColor ??
        (hasBgImage ? 0xFFFFFDF6 : 0xFF403E34);
    final titleFontId = typography?.titleFontId ?? 'libre_baskerville';
    final bodyFontId = typography?.bodyFontId ?? 'inter';
    final bodySize = (typography?.fontSize ?? 17.0).clamp(14.0, 24.0);
    final lineSpacing = typography?.lineSpacing ?? 1.5;
    final letterSpacing = typography?.letterSpacing ?? 0.0;

    final elements = <CanvasElement>[];
    double cursorY = 0.24;

    if (note.title.trim().isNotEmpty) {
      elements.add(
        CanvasElement(
          id: _uuid.v4(),
          kind: ElementKind.text,
          text: note.title.trim(),
          fontId: titleFontId,
          fontSize: 26.0,
          fontWeight: 600,
          colorValue: defaultTextColor,
          x: 0.5,
          y: cursorY,
          width: 0.84,
          shadowEnabled: hasBgImage,
        ),
      );
      cursorY += 0.09;
    }

    elements.add(
      CanvasElement(
        id: _uuid.v4(),
        kind: ElementKind.text,
        text: DateFormat.yMMMMd().format(note.createdAt),
        fontId: bodyFontId,
        fontSize: 12.0,
        colorValue: defaultTextColor,
        opacity: 0.72,
        x: 0.5,
        y: cursorY,
        width: 0.65,
        letterSpacing: 0.8,
      ),
    );
    cursorY += 0.09;

    final rawBlocks = note.content
        .split(RegExp(r'\n\s*\n'))
        .map((b) => b.trim())
        .where((b) => b.isNotEmpty)
        .take(5)
        .toList();

    for (final block in rawBlocks) {
      final isQuote = block.startsWith('>');
      final isHeading = block.startsWith('#');
      final cleaned = block
          .replaceFirst(RegExp(r'^>\s*'), '')
          .replaceFirst(RegExp(r'^#{1,3}\s*'), '')
          .trim();
      if (cleaned.isEmpty) continue;

      elements.add(
        CanvasElement(
          id: _uuid.v4(),
          kind: ElementKind.text,
          text: isQuote ? '“$cleaned”' : cleaned,
          fontId: isQuote || isHeading ? titleFontId : bodyFontId,
          fontSize: isHeading ? 21.0 : bodySize,
          fontWeight: isHeading ? 600 : 400,
          italic: isQuote,
          colorValue: defaultTextColor,
          lineSpacing: lineSpacing,
          letterSpacing: letterSpacing,
          textBgStyle: isQuote ? TextBgStyle.rounded : TextBgStyle.none,
          textBgColorValue: hasBgImage ? 0xFF1A201B : 0xFFE9E2CB,
          textBgOpacity: isQuote ? 0.55 : 0.0,
          shadowEnabled: hasBgImage,
          x: 0.5,
          y: cursorY.clamp(0.22, 0.82),
          width: 0.84,
        ),
      );
      cursorY += 0.14;
    }

    return WallpaperComposition(
      id: _uuid.v4(),
      name: note.title.trim().isEmpty ? 'Note Wallpaper' : '${note.title.trim()} Wallpaper',
      sourceNoteId: note.id,
      conversionMode: NoteConversionMode.customise,
      background: background,
      elements: elements,
    );
  }

  /// Mode C: Keep Original Note Layout (preserves exact line breaks, alignment, and proportions)
  static WallpaperComposition _convertKeepLayout({
    required Note note,
    NoteAppearance? appearance,
    NoteTypography? typography,
    required LayoutFitMode fitMode,
    required int sectionIndex,
  }) {
    final background = _buildBackground(appearance, defaultPaper: 0xFFFFFDF6);
    final hasBgImage = background.kind == BackgroundKind.image;
    final textColor = appearance?.textColor ??
        (hasBgImage ? 0xFFFFFDF6 : 0xFF403E34);
    final bodyFontId = typography?.bodyFontId ?? 'inter';

    final sections = splitIntoSections(note.content);
    final safeIdx = sectionIndex.clamp(0, sections.length - 1);
    final bodyText =
        fitMode == LayoutFitMode.section ? sections[safeIdx] : note.content;

    final scaleFactor = fitMode == LayoutFitMode.scaleToFit && isLongNote(note)
        ? 0.86
        : 1.0;

    final fullPageText = [
      if (note.title.trim().isNotEmpty && safeIdx == 0) note.title.trim(),
      if (safeIdx == 0) DateFormat.yMMMd().format(note.createdAt),
      if (bodyText.trim().isNotEmpty) bodyText,
    ].join('\n\n');

    final pageElement = CanvasElement(
      id: _uuid.v4(),
      kind: ElementKind.text,
      text: fullPageText,
      fontId: bodyFontId,
      fontSize: ((typography?.fontSize ?? 15.0) * scaleFactor).clamp(12.0, 22.0),
      fontWeight: typography?.fontWeight ?? 400,
      colorValue: textColor,
      textAlign: 'left',
      lineSpacing: typography?.lineSpacing ?? 1.55,
      letterSpacing: typography?.letterSpacing ?? 0.0,
      x: 0.5,
      y: 0.44,
      width: 0.88,
      textBgStyle: TextBgStyle.rounded,
      textBgColorValue: hasBgImage ? 0xFF1A201B : 0xFFFFFDF6,
      textBgOpacity: hasBgImage ? 0.65 : 0.92,
    );

    final suffix = sections.length > 1 && fitMode == LayoutFitMode.section
        ? ' (Page ${safeIdx + 1}/${sections.length})'
        : ' (Layout)';

    return WallpaperComposition(
      id: _uuid.v4(),
      name: (note.title.trim().isEmpty ? 'Note' : note.title.trim()) + suffix,
      sourceNoteId: note.id,
      conversionMode: NoteConversionMode.keepLayout,
      layoutFitMode: fitMode,
      background: background,
      elements: [pageElement],
    );
  }

  static CompositionBackground _buildBackground(
    NoteAppearance? appearance, {
    required int defaultPaper,
  }) {
    final hasBgImage = appearance?.backgroundImagePath != null &&
        appearance!.backgroundImagePath!.isNotEmpty;
    if (hasBgImage) {
      return CompositionBackground(
        kind: BackgroundKind.image,
        colorValue: 0xFF1E241E,
        imagePath: appearance.backgroundImagePath,
        fit: appearance.displayMode,
        opacity: appearance.opacity.clamp(0.2, 1.0),
        brightness: appearance.brightness,
        saturation: appearance.saturation,
        blur: appearance.blur,
        overlayColorValue: appearance.overlayColor ?? 0xFF000000,
        overlayOpacity:
            appearance.overlayOpacity > 0 ? appearance.overlayOpacity : 0.22,
      );
    }
    return CompositionBackground(
      kind: BackgroundKind.solid,
      colorValue: defaultPaper,
    );
  }
}
