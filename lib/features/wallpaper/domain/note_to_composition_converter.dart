import 'package:intl/intl.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:uuid/uuid.dart';

/// Converts an existing Aurelia [Note] (along with its optional [NoteAppearance]
/// and [NoteTypography]) into an independently editable [WallpaperComposition].
///
/// - Preserves the note's background image without modifying the original file.
/// - Splits title, creation date, headings, quotations, and paragraphs into
///   separate movable & styleable [CanvasElement]s.
/// - Never modifies the original note record.
class NoteToCompositionConverter {
  static const _uuid = Uuid();

  static WallpaperComposition convert({
    required Note note,
    NoteAppearance? appearance,
    NoteTypography? typography,
  }) {
    final hasBgImage = appearance?.backgroundImagePath != null &&
        appearance!.backgroundImagePath!.isNotEmpty;

    final background = hasBgImage
        ? CompositionBackground(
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
          )
        : const CompositionBackground(
            kind: BackgroundKind.solid,
            colorValue: 0xFFF7F4EA,
          );

    final defaultTextColor = appearance?.textColor ??
        (hasBgImage ? 0xFFFFFDF6 : 0xFF403E34);
    final titleFontId = typography?.titleFontId ?? 'libre_baskerville';
    final bodyFontId = typography?.bodyFontId ?? 'inter';
    final bodySize = (typography?.fontSize ?? 17.0).clamp(14.0, 24.0);
    final lineSpacing = typography?.lineSpacing ?? 1.5;
    final letterSpacing = typography?.letterSpacing ?? 0.0;

    final elements = <CanvasElement>[];
    double cursorY = 0.24;

    // 1. Title element (independent)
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

    // 2. Creation date element (independent — user can move or delete it)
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

    // 3. Split note body into independent blocks (quotations, headings, paragraphs)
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
      background: background,
      elements: elements,
    );
  }
}
