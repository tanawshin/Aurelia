import 'package:flutter/material.dart';

enum AureliaFontCategory {
  serif('Serif'),
  sansSerif('Sans-serif'),
  handwritten('Handwritten'),
  decorative('Decorative'),
  vintage('Vintage');

  const AureliaFontCategory(this.label);
  final String label;
}

class AureliaFontSpec {
  const AureliaFontSpec({
    required this.id,
    required this.displayName,
    required this.category,
    required this.description,
    required this.license,
    required this.fallbackFamily,
    this.letterSpacingBonus = 0.0,
    this.fontStyle = FontStyle.normal,
    this.defaultWeight = FontWeight.w400,
    this.isDisplayCaps = false,
  });

  final String id;
  final String displayName;
  final AureliaFontCategory category;
  final String description;
  final String license;
  /// Resolved Android/bundled font family name.
  final String fallbackFamily;
  final double letterSpacingBonus;
  final FontStyle fontStyle;
  final FontWeight defaultWeight;
  final bool isDisplayCaps;

  TextStyle apply({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: fallbackFamily,
      fontSize: fontSize,
      fontWeight: fontWeight ?? defaultWeight,
      fontStyle: fontStyle,
      color: color,
      height: height,
      letterSpacing: (letterSpacing ?? 0.0) + letterSpacingBonus,
    );
  }
}

/// Complete freely licensed font library for Aurelia.
///
/// All fonts use SIL Open Font License (OFL 1.1) or Apache 2.0 compatible
/// typefaces. Proprietary fonts such as Times New Roman and ITC Benguiat
/// are intentionally excluded; Liberation Serif and Retro Horror (OFL display
/// styling) are provided as freely licensed alternatives.
class AureliaFonts {
  static const List<AureliaFontSpec> all = [
    // A. Classic Serif Fonts
    AureliaFontSpec(
      id: 'liberation_serif',
      displayName: 'Liberation Serif',
      category: AureliaFontCategory.serif,
      description: 'Free Times New Roman-style editorial serif (SIL OFL)',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'serif',
    ),
    AureliaFontSpec(
      id: 'libre_baskerville',
      displayName: 'Libre Baskerville',
      category: AureliaFontCategory.serif,
      description: 'Classic literary book serif optimised for long reading',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'serif',
      letterSpacingBonus: 0.1,
    ),
    AureliaFontSpec(
      id: 'lora',
      displayName: 'Lora',
      category: AureliaFontCategory.serif,
      description: 'Contemporary calligraphic serif with warm brushed curves',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'serif',
    ),
    AureliaFontSpec(
      id: 'playfair_display',
      displayName: 'Playfair Display',
      category: AureliaFontCategory.serif,
      description: 'High-contrast transitional serif for titles and headings',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'serif',
      defaultWeight: FontWeight.w600,
    ),
    AureliaFontSpec(
      id: 'cormorant_garamond',
      displayName: 'Cormorant Garamond',
      category: AureliaFontCategory.serif,
      description: 'Delicate, poetic Garamond-inspired display serif',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'serif',
      letterSpacingBonus: 0.2,
    ),
    AureliaFontSpec(
      id: 'merriweather',
      displayName: 'Merriweather',
      category: AureliaFontCategory.serif,
      description: 'Sturdy, legible serif crafted for comfortable screen reading',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'serif',
    ),

    // B. Modern Sans-Serif Fonts
    AureliaFontSpec(
      id: 'inter',
      displayName: 'Inter',
      category: AureliaFontCategory.sansSerif,
      description: 'Crisp modern sans-serif with tall x-height and clarity',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'sans-serif',
    ),
    AureliaFontSpec(
      id: 'roboto',
      displayName: 'Roboto',
      category: AureliaFontCategory.sansSerif,
      description: 'Clean Android geometric-humanist sans-serif',
      license: 'Apache 2.0',
      fallbackFamily: 'Roboto',
    ),
    AureliaFontSpec(
      id: 'lato',
      displayName: 'Lato',
      category: AureliaFontCategory.sansSerif,
      description: 'Warm, approachable humanist sans-serif',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'sans-serif',
    ),
    AureliaFontSpec(
      id: 'montserrat',
      displayName: 'Montserrat',
      category: AureliaFontCategory.sansSerif,
      description: 'Geometric urban sans-serif with balanced proportions',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'sans-serif',
      letterSpacingBonus: 0.2,
    ),
    AureliaFontSpec(
      id: 'nunito_sans',
      displayName: 'Nunito Sans',
      category: AureliaFontCategory.sansSerif,
      description: 'Soft, rounded-terminal sans-serif for calm journaling',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'sans-serif',
    ),

    // C. Handwritten Fonts
    AureliaFontSpec(
      id: 'caveat',
      displayName: 'Caveat',
      category: AureliaFontCategory.handwritten,
      description: 'Expressive, natural handwritten journal script',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'cursive',
    ),
    AureliaFontSpec(
      id: 'patrick_hand',
      displayName: 'Patrick Hand',
      category: AureliaFontCategory.handwritten,
      description: 'Neat, friendly print handwriting for readable notes',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'casual',
    ),
    AureliaFontSpec(
      id: 'kalam',
      displayName: 'Kalam',
      category: AureliaFontCategory.handwritten,
      description: 'Ballpoint-pen handwriting style with relaxed rhythm',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'cursive',
    ),
    AureliaFontSpec(
      id: 'dancing_script',
      displayName: 'Dancing Script',
      category: AureliaFontCategory.handwritten,
      description: 'Lively connected script for letters and quotes',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'cursive',
      fontStyle: FontStyle.italic,
    ),
    AureliaFontSpec(
      id: 'indie_flower',
      displayName: 'Indie Flower',
      category: AureliaFontCategory.handwritten,
      description: 'Airy, carefree diary handwriting',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'casual',
    ),

    // D. Vintage & Decorative Fonts
    AureliaFontSpec(
      id: 'special_elite',
      displayName: 'Special Elite',
      category: AureliaFontCategory.vintage,
      description: 'Analog inked typewriter aesthetic for archival notes',
      license: 'Apache 2.0',
      fallbackFamily: 'monospace',
    ),
    AureliaFontSpec(
      id: 'im_fell_english',
      displayName: 'IM Fell English',
      category: AureliaFontCategory.vintage,
      description: '17th-century antique press serif with rustic character',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'serif',
      fontStyle: FontStyle.italic,
    ),
    AureliaFontSpec(
      id: 'cinzel',
      displayName: 'Cinzel',
      category: AureliaFontCategory.decorative,
      description: 'Classical Roman inscription capitals with timeless poise',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'serif',
      letterSpacingBonus: 1.2,
      defaultWeight: FontWeight.w600,
    ),
    AureliaFontSpec(
      id: 'unifraktur_cook',
      displayName: 'UnifrakturCook',
      category: AureliaFontCategory.decorative,
      description: 'Historic blackletter gothic display lettering',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'serif',
      defaultWeight: FontWeight.w700,
    ),

    // E. Retro Horror (independently styled OFL vintage display serif)
    AureliaFontSpec(
      id: 'retro_horror',
      displayName: 'Retro Horror',
      category: AureliaFontCategory.vintage,
      description:
          'Dramatic 1980s supernatural display serif with strong vertical poise (OFL-licensed display styling, no proprietary ITC Benguiat)',
      license: 'SIL OFL 1.1',
      fallbackFamily: 'serif',
      letterSpacingBonus: 2.2,
      defaultWeight: FontWeight.w700,
      isDisplayCaps: true,
    ),
  ];

  static AureliaFontSpec byId(String id) {
    return all.firstWhere(
      (f) => f.id == id,
      orElse: () => all.first,
    );
  }
}
