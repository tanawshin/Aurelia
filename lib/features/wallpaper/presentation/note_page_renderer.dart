import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:marginalia/core/fonts/aurelia_fonts.dart';
import 'package:marginalia/core/richtext/rich_text_document.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/marginalia_theme.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';

/// Pure-content, high-resolution renderer for [ElementKind.notePage] that
/// faithfully reproduces an Aurelia note's visual identity (cover image,
/// journal-page background/filters, title font, date, rich-text body,
/// attachments, and marginal annotations) with ZERO editor UI chrome.
class NotePageRenderer extends StatelessWidget {
  const NotePageRenderer({
    super.key,
    required this.element,
    required this.widthPx,
    this.highRes = false,
  });

  final CanvasElement element;
  final double widthPx;
  final bool highRes;

  @override
  Widget build(BuildContext context) {
    final data = element.notePageData ?? NotePageElementData(body: element.text);
    final titleFont = AureliaFonts.byId(data.titleFontId);
    final bodyFont = AureliaFonts.byId(element.fontId);
    final textColor = Color(element.colorValue);
    final secondaryColor = Color(data.secondaryTextColorValue);
    final cardBgColor = Color(data.cardBgColorValue);
    final borderColor = Color(data.borderColorValue);
    final accentColor = Color(data.accentColorValue);
    final mutedPink = Color(data.mutedPinkColorValue);

    final align = switch (element.textAlign) {
      'center' => TextAlign.center,
      'right' => TextAlign.right,
      _ => TextAlign.left,
    };

    final bodyWeight = FontWeight.values.firstWhere(
      (w) => w.value == element.fontWeight,
      orElse: () => FontWeight.w400,
    );

    final shadows = element.shadowEnabled
        ? const [
            Shadow(blurRadius: 6, color: Colors.black45, offset: Offset(0, 1)),
          ]
        : null;

    final miniTheme = MarginaliaThemeData.cottagecore.copyWith(
      cardBg: cardBgColor,
      borderColor: borderColor,
      primaryAccent: accentColor,
      secondaryAccent: accentColor.withValues(alpha: 0.7),
      mutedPink: mutedPink,
      primaryText: textColor,
      secondaryText: secondaryColor,
    );

    final hasJournalPageBg = data.placementMode == 'journal_page' &&
        data.journalPageBgImagePath != null &&
        data.journalPageBgImagePath!.isNotEmpty &&
        File(data.journalPageBgImagePath!).existsSync();

    final hasCardSurface = data.textSurfaceOpacity > 0.01 || hasJournalPageBg;

    final baseBodyStyle = bodyFont
        .apply(
          fontSize: element.fontSize,
          fontWeight: bodyWeight,
          color: textColor,
          height: element.lineSpacing,
          letterSpacing: element.letterSpacing,
        )
        .copyWith(shadows: shadows);

    final headingStyle = titleFont
        .apply(
          fontSize: data.titleFontSize,
          fontWeight: FontWeight.w600,
          color: textColor,
        )
        .copyWith(shadows: shadows);

    final hasCover = data.coverImagePath != null &&
        data.coverImagePath!.isNotEmpty &&
        File(data.coverImagePath!).existsSync();

    Widget pageContent = SizedBox(
      width: widthPx,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasCover) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(
                File(data.coverImagePath!),
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                cacheWidth: highRes ? null : 1080,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 14),
          ],

          Container(
            decoration: BoxDecoration(
              color: data.textSurfaceOpacity > 0.01
                  ? cardBgColor.withValues(alpha: data.textSurfaceOpacity)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: hasCardSurface
                  ? Border.all(
                      color: borderColor.withValues(alpha: 0.65),
                      width: 0.8,
                    )
                  : null,
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                if (hasJournalPageBg)
                  Positioned.fill(
                    child: _JournalPageBgLayer(
                      data: data,
                      fallbackColor: cardBgColor,
                      highRes: highRes,
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: hasCardSurface ? data.paddingH : 4.0,
                    vertical: hasCardSurface ? data.paddingV : 4.0,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: align == TextAlign.center
                        ? CrossAxisAlignment.center
                        : (align == TextAlign.right
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start),
                    children: [
                      if (data.title.isNotEmpty) ...[
                        Text(
                          titleFont.isDisplayCaps
                              ? data.title.toUpperCase()
                              : data.title,
                          textAlign: align,
                          style: headingStyle,
                        ),
                        const SizedBox(height: 4),
                      ],
                      if (data.showCreatedDate &&
                          data.createdAtLabel.isNotEmpty) ...[
                        Text(
                          data.createdAtLabel,
                          textAlign: align,
                          style: TextStyle(
                            fontSize: 11,
                            color: secondaryColor,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (data.body.isNotEmpty)
                        RichText(
                          textAlign: align,
                          text: (data.richSpans.isNotEmpty
                                  ? RichTextDocument(
                                      plainText: data.body,
                                      spans: data.richSpans,
                                    )
                                  : RichTextDocument.fromMarkup(data.body))
                              .buildTextSpan(
                            baseStyle: baseBodyStyle,
                            headingStyle: headingStyle,
                            quoteAccentColor: accentColor,
                            forceItalic: element.italic,
                            forceUnderline: element.underline,
                            parseBlockPrefixes: true,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Image Attachments (pure visual, zero delete buttons)
          if (data.attachmentImagePaths.isNotEmpty) ...[
            BotanicalDivider(
              theme: miniTheme,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: data.attachmentImagePaths
                  .where((p) => File(p).existsSync())
                  .take(4)
                  .map(
                    (path) => ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        File(path),
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        cacheWidth: highRes ? null : 512,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],

          // Marginal Annotations (pure visual, zero action buttons)
          if (data.annotations.isNotEmpty) ...[
            BotanicalDivider(
              theme: miniTheme,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            ...data.annotations.take(3).map((ann) {
              final quote = ann['quote'] ?? '';
              final comment = ann['comment'] ?? '';
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cardBgColor.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor, width: 0.8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (quote.isNotEmpty)
                      Text(
                        '“$quote”',
                        style: TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: secondaryColor,
                        ),
                      ),
                    if (comment.isNotEmpty) ...[
                      if (quote.isNotEmpty) const SizedBox(height: 3),
                      Text(
                        comment,
                        style: TextStyle(fontSize: 12, color: textColor),
                      ),
                    ],
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );

    // Apply proportional vertical crop for Mode C (Crop) without reflowing lines
    if (data.cropHeightFraction < 0.99) {
      final alignY = -1.0 + (2.0 * data.cropTopFraction.clamp(0.0, 1.0));
      pageContent = ClipRect(
        child: Align(
          alignment: Alignment(0.0, alignY),
          heightFactor: data.cropHeightFraction.clamp(0.2, 1.0),
          child: pageContent,
        ),
      );
    }

    return pageContent;
  }
}

class _JournalPageBgLayer extends StatelessWidget {
  const _JournalPageBgLayer({
    required this.data,
    required this.fallbackColor,
    required this.highRes,
  });

  final NotePageElementData data;
  final Color fallbackColor;
  final bool highRes;

  @override
  Widget build(BuildContext context) {
    final fit = switch (data.journalPageBgFit) {
      'contain' => BoxFit.contain,
      'stretch' => BoxFit.fill,
      'original' => BoxFit.none,
      _ => BoxFit.cover,
    };

    final alignment = switch (data.journalPageBgAlignment) {
      'top' => Alignment.topCenter,
      'bottom' => Alignment.bottomCenter,
      'left' => Alignment.centerLeft,
      'right' => Alignment.centerRight,
      _ => Alignment.center,
    };

    Widget img = Image.file(
      File(data.journalPageBgImagePath!),
      fit: fit,
      alignment: alignment,
      cacheWidth: highRes ? null : 1200,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );

    img = ColorFiltered(
      colorFilter: ColorFilter.matrix(
        _brightnessSaturationMatrix(
          data.journalPageBgBrightness,
          data.journalPageBgSaturation,
        ),
      ),
      child: img,
    );

    if (data.journalPageBgScale != 1.0 ||
        data.journalPageBgOffsetX != 0.0 ||
        data.journalPageBgOffsetY != 0.0) {
      img = Transform.translate(
        offset: Offset(data.journalPageBgOffsetX, data.journalPageBgOffsetY),
        child: Transform.scale(
          scale: data.journalPageBgScale.clamp(0.5, 3.0),
          child: img,
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: fallbackColor),
        Opacity(
          opacity: data.journalPageBgOpacity.clamp(0.05, 1.0),
          child: img,
        ),
        if (data.journalPageBgBlur > 0.2)
          BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: data.journalPageBgBlur.clamp(0.0, 24.0),
              sigmaY: data.journalPageBgBlur.clamp(0.0, 24.0),
            ),
            child: const SizedBox.expand(),
          ),
        if (data.journalPageOverlayColor != null &&
            data.journalPageOverlayOpacity > 0.01)
          ColoredBox(
            color: Color(data.journalPageOverlayColor!).withValues(
              alpha: data.journalPageOverlayOpacity.clamp(0.0, 0.85),
            ),
          ),
      ],
    );
  }

  List<double> _brightnessSaturationMatrix(double brightness, double saturation) {
    final b = brightness * 255.0;
    final s = saturation.clamp(0.0, 2.0);
    const rw = 0.2126, gw = 0.7152, bw = 0.0722;
    final invS = 1.0 - s;
    final r = invS * rw, g = invS * gw, bl = invS * bw;
    return [
      r + s, g, bl, 0, b,
      r, g + s, bl, 0, b,
      r, g, bl + s, 0, b,
      0, 0, 0, 1, 0,
    ];
  }
}
