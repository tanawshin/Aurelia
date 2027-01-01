import 'dart:io';

import 'package:intl/intl.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/theme/marginalia_theme.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/grid_alignment_engine.dart';
import 'package:marginalia/features/wallpaper/domain/note_rich_text_parser.dart';
import 'package:uuid/uuid.dart';

/// Converts an existing Aurelia [Note] (along with its active theme,
/// [NoteAppearance], [NoteTypography], [Attachment]s, and [Annotation]s)
/// into a resolution-independent [WallpaperComposition] across three modes:
///
/// - [NoteConversionMode.preserveAppearance]: Reproduces the exact original
///   visual identity (theme, background image/filters, fonts, weight, size,
///   spacing, cover, attachments, annotations, markdown formatting) with zero
///   app chrome.
/// - [NoteConversionMode.customise]: Imports ALL note blocks (title, date,
///   headings, quotes, paragraphs, cover & attachment photos) as independently
///   movable/editable Story layers without truncating content.
/// - [NoteConversionMode.keepLayout]: Preserves the original left-aligned page
///   arrangement, line breaks, and proportions with `scaleToFit`, `crop`,
///   `section`, and `freePosition` options plus multi-page export.
///
/// Never modifies the original note record.
class NoteToCompositionConverter {
  static const _uuid = Uuid();
  static const int longNoteThreshold = 450;

  static bool isLongNote(Note note) => note.content.length > longNoteThreshold;

  /// Splits a long note into readable page-sized sections on paragraph/line
  /// boundaries without silently discarding any content.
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

  /// Generates multiple independent wallpaper compositions for a long note so
  /// no paragraph is cropped or dropped.
  static List<WallpaperComposition> convertAllSections({
    required Note note,
    NoteAppearance? appearance,
    NoteTypography? typography,
    MarginaliaThemeData theme = MarginaliaThemeData.cottagecore,
    List<Attachment> attachments = const [],
    List<Annotation> annotations = const [],
    double aspectRatio = 9 / 19.5,
    int maxChars = 420,
  }) {
    final sections = splitIntoSections(note.content, maxChars: maxChars);
    return List.generate(sections.length, (i) {
      return convert(
        note: note,
        appearance: appearance,
        typography: typography,
        theme: theme,
        attachments: attachments,
        annotations: annotations,
        mode: NoteConversionMode.keepLayout,
        fitMode: LayoutFitMode.section,
        sectionIndex: i,
        aspectRatio: aspectRatio,
        maxChars: maxChars,
      );
    });
  }

  static WallpaperComposition convert({
    required Note note,
    NoteAppearance? appearance,
    NoteTypography? typography,
    MarginaliaThemeData theme = MarginaliaThemeData.cottagecore,
    List<Attachment> attachments = const [],
    List<Annotation> annotations = const [],
    NoteConversionMode mode = NoteConversionMode.customise,
    LayoutFitMode fitMode = LayoutFitMode.scaleToFit,
    int sectionIndex = 0,
    double aspectRatio = 9 / 19.5,
    int maxChars = 420,
  }) {
    WallpaperComposition comp;
    switch (mode) {
      case NoteConversionMode.preserveAppearance:
        comp = _convertPreserveAppearance(
          note: note,
          appearance: appearance,
          typography: typography,
          theme: theme,
          attachments: attachments,
          annotations: annotations,
          fitMode: fitMode,
          sectionIndex: sectionIndex,
          aspectRatio: aspectRatio,
          maxChars: maxChars,
        );
      case NoteConversionMode.keepLayout:
        comp = _convertKeepLayout(
          note: note,
          appearance: appearance,
          typography: typography,
          theme: theme,
          attachments: attachments,
          annotations: annotations,
          fitMode: fitMode,
          sectionIndex: sectionIndex,
          aspectRatio: aspectRatio,
          maxChars: maxChars,
        );
      case NoteConversionMode.customise:
      case NoteConversionMode.scratch:
        comp = _convertCustomise(
          note: note,
          appearance: appearance,
          typography: typography,
          theme: theme,
          attachments: attachments,
          aspectRatio: aspectRatio,
        );
    }

    // Store clean initial snapshot for Restore Original Appearance & Reset Typography
    return comp.copyWith(originalSnapshotJson: comp.toJsonString());
  }

  /// Mode A: Preserve Note Appearance
  static WallpaperComposition _convertPreserveAppearance({
    required Note note,
    NoteAppearance? appearance,
    NoteTypography? typography,
    required MarginaliaThemeData theme,
    required List<Attachment> attachments,
    required List<Annotation> annotations,
    required LayoutFitMode fitMode,
    required int sectionIndex,
    required double aspectRatio,
    required int maxChars,
  }) {
    final background = _buildBackground(
      appearance: appearance,
      theme: theme,
      mode: NoteConversionMode.preserveAppearance,
    );
    final placementMode = appearance?.placementMode ?? 'full_note';
    final effectiveTextColor = appearance?.textColor ?? theme.primaryText.toARGB32();
    final titleFontId = typography?.titleFontId ?? 'libre_baskerville';
    final bodyFontId = typography?.bodyFontId ?? 'inter';
    final fontSize = typography?.fontSize ?? 16.0;
    final fontWeight = typography?.fontWeight ?? 400;
    final lineSpacing = typography?.lineSpacing ?? 1.6;
    final letterSpacing = typography?.letterSpacing ?? 0.0;

    final imageAttachments = attachments
        .where((a) => a.mimeType.startsWith('image/'))
        .map((a) => a.filePath)
        .toList();
    final annotationEntries = annotations
        .map((a) => {'quote': a.quoteText, 'comment': a.commentText})
        .toList();

    final sections = splitIntoSections(note.content, maxChars: maxChars);
    final safeIdx = sectionIndex.clamp(0, sections.length - 1);
    final bodyText =
        fitMode == LayoutFitMode.section ? sections[safeIdx] : note.content;

    final noteData = NotePageElementData(
      title: note.title.trim(),
      createdAtLabel: 'Created ${DateFormat.yMMMd().format(note.createdAt)}',
      showCreatedDate: true,
      body: bodyText,
      titleFontId: titleFontId,
      titleFontSize: 24.0,
      coverImagePath: note.coverImagePath,
      attachmentImagePaths: imageAttachments,
      annotations: annotationEntries,
      secondaryTextColorValue: theme.secondaryText.toARGB32(),
      cardBgColorValue: theme.cardBg.toARGB32(),
      borderColorValue: theme.borderColor.toARGB32(),
      accentColorValue: theme.primaryAccent.toARGB32(),
      mutedPinkColorValue: theme.mutedPink.toARGB32(),
      placementMode: placementMode,
      journalPageBgImagePath: placementMode == 'journal_page'
          ? appearance?.backgroundImagePath
          : null,
      journalPageBgFit: appearance?.displayMode ?? 'cover',
      journalPageBgOpacity: appearance?.opacity ?? 0.35,
      journalPageBgBrightness: appearance?.brightness ?? 0.0,
      journalPageBgBlur: appearance?.blur ?? 0.0,
      journalPageBgSaturation: appearance?.saturation ?? 1.0,
      journalPageBgScale: appearance?.scale ?? 1.0,
      journalPageBgOffsetX: appearance?.offsetX ?? 0.0,
      journalPageBgOffsetY: appearance?.offsetY ?? 0.0,
      journalPageBgAlignment: appearance?.alignment ?? 'center',
      journalPageOverlayColor: appearance?.overlayColor,
      journalPageOverlayOpacity: appearance?.overlayOpacity ?? 0.0,
      textSurfaceOpacity: appearance?.textSurfaceOpacity ?? 0.0,
      paddingH: 20.0,
      paddingV: 16.0,
      cropTopFraction: 0.0,
      cropHeightFraction: fitMode == LayoutFitMode.crop ? 0.55 : 1.0,
    );

    final labelText =
        note.title.trim().isNotEmpty ? note.title.trim() : note.content.trim();

    var pageElement = CanvasElement(
      id: _uuid.v4(),
      kind: ElementKind.notePage,
      text: labelText,
      fontId: bodyFontId,
      fontSize: fontSize,
      fontWeight: fontWeight,
      colorValue: effectiveTextColor,
      textAlign: 'left',
      lineSpacing: lineSpacing,
      letterSpacing: letterSpacing,
      parseRichText: true,
      x: 0.5,
      y: 0.5,
      width: 0.92,
      notePageData: noteData,
    );

    // Proportional scaling only if explicitly in scaleToFit and taller than canvas
    final bounds = ElementBounds.estimate(pageElement, aspectRatio: aspectRatio);
    if (fitMode == LayoutFitMode.scaleToFit && bounds.height > 0.90) {
      final fitScale = (0.88 / bounds.height).clamp(0.45, 1.0);
      pageElement = pageElement.copyWith(scale: fitScale);
    }

    return WallpaperComposition(
      id: _uuid.v4(),
      name: note.title.trim().isEmpty
          ? 'Note Wallpaper'
          : '${note.title.trim()} (Preserved)',
      sourceNoteId: note.id,
      conversionMode: NoteConversionMode.preserveAppearance,
      layoutFitMode: fitMode,
      background: background,
      elements: [pageElement],
    );
  }

  /// Mode B: Customise as Wallpaper (imports ALL blocks as independent editable layers)
  static WallpaperComposition _convertCustomise({
    required Note note,
    NoteAppearance? appearance,
    NoteTypography? typography,
    required MarginaliaThemeData theme,
    required List<Attachment> attachments,
    required double aspectRatio,
  }) {
    final background = _buildBackground(
      appearance: appearance,
      theme: theme,
      mode: NoteConversionMode.customise,
    );
    final hasBgImage = background.kind == BackgroundKind.image;
    final defaultTextColor =
        appearance?.textColor ?? theme.primaryText.toARGB32();
    final titleFontId = typography?.titleFontId ?? 'libre_baskerville';
    final bodyFontId = typography?.bodyFontId ?? 'inter';
    final bodySize = typography?.fontSize ?? 16.0;
    final bodyWeight = typography?.fontWeight ?? 400;
    final lineSpacing = typography?.lineSpacing ?? 1.5;
    final letterSpacing = typography?.letterSpacing ?? 0.0;

    final elements = <CanvasElement>[];
    final canvas = canonicalCanvasSize(aspectRatio);
    double cursorTop = 0.14;

    void placeText(CanvasElement draft) {
      final est = ElementBounds.estimate(draft, aspectRatio: aspectRatio);
      final halfH = est.height / 2;
      final cy = (cursorTop + halfH).clamp(0.10, 0.90);
      elements.add(draft.copyWith(y: cy));
      cursorTop = (cursorTop + est.height + 0.022).clamp(0.10, 0.88);
    }

    if (note.title.trim().isNotEmpty) {
      placeText(
        CanvasElement(
          id: _uuid.v4(),
          kind: ElementKind.text,
          text: note.title.trim(),
          fontId: titleFontId,
          fontSize: 26.0,
          fontWeight: 600,
          colorValue: defaultTextColor,
          parseRichText: true,
          x: 0.5,
          y: 0.24,
          width: 0.84,
          shadowEnabled: hasBgImage,
        ),
      );
    }

    placeText(
      CanvasElement(
        id: _uuid.v4(),
        kind: ElementKind.text,
        text: DateFormat.yMMMMd().format(note.createdAt),
        fontId: bodyFontId,
        fontSize: 12.0,
        colorValue: appearance?.textColor ?? theme.secondaryText.toARGB32(),
        opacity: 0.82,
        x: 0.5,
        y: 0.30,
        width: 0.65,
        letterSpacing: 0.8,
      ),
    );

    // Import ALL non-empty blocks (no .take(5) truncation!)
    final rawBlocks = note.content
        .split(RegExp(r'\n\s*\n'))
        .map((b) => b.trim())
        .where((b) => b.isNotEmpty)
        .toList();

    for (final block in rawBlocks) {
      final isQuote = block.startsWith('>');
      final isHeading = block.startsWith('#');
      final cleaned = block
          .replaceFirst(RegExp(r'^>\s*'), '')
          .replaceFirst(RegExp(r'^#{1,3}\s*'), '')
          .trim();
      if (cleaned.isEmpty) continue;

      placeText(
        CanvasElement(
          id: _uuid.v4(),
          kind: ElementKind.text,
          text: isQuote ? '“$cleaned”' : cleaned,
          fontId: isQuote || isHeading ? titleFontId : bodyFontId,
          fontSize: isHeading ? 21.0 : bodySize,
          fontWeight: isHeading ? 600 : bodyWeight,
          italic: isQuote,
          parseRichText: true,
          colorValue: defaultTextColor,
          lineSpacing: lineSpacing,
          letterSpacing: letterSpacing,
          textBgStyle: isQuote ? TextBgStyle.rounded : TextBgStyle.none,
          textBgColorValue: theme.cardBg.toARGB32(),
          textBgOpacity: isQuote ? (hasBgImage ? 0.65 : 0.85) : 0.0,
          shadowEnabled: hasBgImage && !isQuote,
          x: 0.5,
          y: 0.5,
          width: 0.84,
        ),
      );
    }

    // Append cover image (if present) as independent image element
    if (note.coverImagePath != null && note.coverImagePath!.isNotEmpty) {
      final imgH = (150.0 / canvas.height).clamp(0.14, 0.28);
      final cy = (cursorTop + imgH / 2).clamp(0.18, 0.88);
      elements.add(
        CanvasElement(
          id: _uuid.v4(),
          kind: ElementKind.image,
          imagePath: note.coverImagePath,
          x: 0.5,
          y: cy,
          width: 0.72,
          height: imgH,
        ),
      );
      cursorTop = (cursorTop + imgH + 0.025).clamp(0.18, 0.88);
    }

    // Append image attachments as independent image elements
    for (final att in attachments.where((a) => a.mimeType.startsWith('image/'))) {
      final imgH = (120.0 / canvas.height).clamp(0.12, 0.24);
      final cy = (cursorTop + imgH / 2).clamp(0.18, 0.88);
      elements.add(
        CanvasElement(
          id: _uuid.v4(),
          kind: ElementKind.image,
          imagePath: att.filePath,
          x: 0.5,
          y: cy,
          width: 0.56,
          height: imgH,
        ),
      );
      cursorTop = (cursorTop + imgH + 0.02).clamp(0.18, 0.88);
    }

    return WallpaperComposition(
      id: _uuid.v4(),
      name: note.title.trim().isEmpty
          ? 'Note Wallpaper'
          : '${note.title.trim()} Wallpaper',
      sourceNoteId: note.id,
      conversionMode: NoteConversionMode.customise,
      background: background,
      elements: elements,
    );
  }

  /// Mode C: Keep Original Note Layout (preserves exact arrangement, line breaks, and proportions)
  static WallpaperComposition _convertKeepLayout({
    required Note note,
    NoteAppearance? appearance,
    NoteTypography? typography,
    required MarginaliaThemeData theme,
    required List<Attachment> attachments,
    required List<Annotation> annotations,
    required LayoutFitMode fitMode,
    required int sectionIndex,
    required double aspectRatio,
    required int maxChars,
  }) {
    final background = _buildBackground(
      appearance: appearance,
      theme: theme,
      mode: NoteConversionMode.keepLayout,
    );
    final placementMode = appearance?.placementMode ?? 'journal_page';
    final textColor = appearance?.textColor ?? theme.primaryText.toARGB32();
    final titleFontId = typography?.titleFontId ?? 'libre_baskerville';
    final bodyFontId = typography?.bodyFontId ?? 'inter';
    final fontSize = typography?.fontSize ?? 16.0;
    final fontWeight = typography?.fontWeight ?? 400;
    final lineSpacing = typography?.lineSpacing ?? 1.6;
    final letterSpacing = typography?.letterSpacing ?? 0.0;

    final sections = splitIntoSections(note.content, maxChars: maxChars);
    final safeIdx = sectionIndex.clamp(0, sections.length - 1);
    final bodyText =
        fitMode == LayoutFitMode.section ? sections[safeIdx] : note.content;

    final imageAttachments = attachments
        .where((a) => a.mimeType.startsWith('image/'))
        .map((a) => a.filePath)
        .toList();
    final annotationEntries = annotations
        .map((a) => {'quote': a.quoteText, 'comment': a.commentText})
        .toList();

    final noteData = NotePageElementData(
      title: safeIdx == 0 ? note.title.trim() : '',
      createdAtLabel: safeIdx == 0
          ? 'Created ${DateFormat.yMMMd().format(note.createdAt)}'
          : 'Page ${safeIdx + 1} of ${sections.length}',
      showCreatedDate: true,
      body: bodyText,
      titleFontId: titleFontId,
      titleFontSize: 24.0,
      coverImagePath: safeIdx == 0 ? note.coverImagePath : null,
      attachmentImagePaths: safeIdx == 0 ? imageAttachments : const [],
      annotations: safeIdx == 0 ? annotationEntries : const [],
      secondaryTextColorValue: theme.secondaryText.toARGB32(),
      cardBgColorValue: theme.cardBg.toARGB32(),
      borderColorValue: theme.borderColor.toARGB32(),
      accentColorValue: theme.primaryAccent.toARGB32(),
      mutedPinkColorValue: theme.mutedPink.toARGB32(),
      placementMode: placementMode,
      journalPageBgImagePath: placementMode == 'journal_page'
          ? appearance?.backgroundImagePath
          : null,
      journalPageBgFit: appearance?.displayMode ?? 'cover',
      journalPageBgOpacity: appearance?.opacity ?? 0.35,
      journalPageBgBrightness: appearance?.brightness ?? 0.0,
      journalPageBgBlur: appearance?.blur ?? 0.0,
      journalPageBgSaturation: appearance?.saturation ?? 1.0,
      journalPageBgScale: appearance?.scale ?? 1.0,
      journalPageBgOffsetX: appearance?.offsetX ?? 0.0,
      journalPageBgOffsetY: appearance?.offsetY ?? 0.0,
      journalPageBgAlignment: appearance?.alignment ?? 'center',
      journalPageOverlayColor: appearance?.overlayColor,
      journalPageOverlayOpacity: appearance?.overlayOpacity ?? 0.0,
      textSurfaceOpacity: (appearance?.textSurfaceOpacity ?? 0.0) > 0.01
          ? appearance!.textSurfaceOpacity
          : 0.92,
      paddingH: 20.0,
      paddingV: 16.0,
      cropTopFraction: 0.0,
      cropHeightFraction: fitMode == LayoutFitMode.crop ? 0.55 : 1.0,
    );

    var pageElement = CanvasElement(
      id: _uuid.v4(),
      kind: ElementKind.notePage,
      text: note.title.trim().isNotEmpty ? note.title.trim() : bodyText,
      fontId: bodyFontId,
      fontSize: fontSize,
      fontWeight: fontWeight,
      colorValue: textColor,
      textAlign: 'left',
      lineSpacing: lineSpacing,
      letterSpacing: letterSpacing,
      parseRichText: true,
      x: 0.5,
      y: 0.48,
      width: 0.90,
      notePageData: noteData,
    );

    if (fitMode == LayoutFitMode.scaleToFit) {
      final bounds = ElementBounds.estimate(pageElement, aspectRatio: aspectRatio);
      if (bounds.height > 0.88) {
        pageElement = pageElement.copyWith(
          scale: (0.86 / bounds.height).clamp(0.45, 1.0),
        );
      }
    }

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

  static CompositionBackground _buildBackground({
    required NoteAppearance? appearance,
    required MarginaliaThemeData theme,
    required NoteConversionMode mode,
  }) {
    final baseColor = theme.primaryBg.toARGB32();
    final hasThemeBg = theme.backgroundImagePath != null &&
        theme.backgroundImagePath!.isNotEmpty &&
        File(theme.backgroundImagePath!).existsSync();

    final hasFullNoteImage = appearance?.backgroundImagePath != null &&
        appearance!.backgroundImagePath!.isNotEmpty &&
        ((appearance.placementMode == 'full_note') ||
            mode == NoteConversionMode.customise);

    if (hasFullNoteImage) {
      return CompositionBackground(
        kind: BackgroundKind.image,
        colorValue: baseColor,
        imagePath: appearance.backgroundImagePath,
        fit: appearance.displayMode,
        opacity: appearance.opacity.clamp(0.05, 1.0),
        brightness: appearance.brightness,
        saturation: appearance.saturation,
        blur: appearance.blur,
        scale: appearance.scale,
        offsetX: appearance.offsetX,
        offsetY: appearance.offsetY,
        alignment: appearance.alignment,
        overlayColorValue: appearance.overlayColor ?? 0xFF000000,
        overlayOpacity: appearance.overlayOpacity.clamp(0.0, 0.85),
        themeBgImagePath: hasThemeBg ? theme.backgroundImagePath : null,
        themeBgOpacity: hasThemeBg ? theme.backgroundOpacity : 0.0,
      );
    }

    return CompositionBackground(
      kind: BackgroundKind.solid,
      colorValue: baseColor,
      themeBgImagePath: hasThemeBg ? theme.backgroundImagePath : null,
      themeBgOpacity: hasThemeBg ? theme.backgroundOpacity : 0.0,
    );
  }
}
