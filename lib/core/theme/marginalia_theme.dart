import 'package:flutter/material.dart';

/// Complete theme definition for Marginalia, supporting both built-in
/// Cottagecore-inspired palettes and user-created custom themes.
class MarginaliaThemeData {
  const MarginaliaThemeData({
    required this.id,
    required this.name,
    required this.isBuiltIn,
    required this.isDark,
    required this.primaryBg,
    required this.secondaryBg,
    required this.cardBg,
    required this.primaryAccent,
    required this.secondaryAccent,
    required this.mutedPink,
    required this.warmBrown,
    required this.primaryText,
    required this.secondaryText,
    required this.borderColor,
    required this.highlightColor,
    this.fontFamilyHeading = 'serif',
    this.fontFamilyBody = 'sans-serif',
    this.backgroundImagePath,
    this.backgroundOpacity = 0.15,
  });

  final String id;
  final String name;
  final bool isBuiltIn;
  final bool isDark;
  final Color primaryBg;
  final Color secondaryBg;
  final Color cardBg;
  final Color primaryAccent;
  final Color secondaryAccent;
  final Color mutedPink;
  final Color warmBrown;
  final Color primaryText;
  final Color secondaryText;
  final Color borderColor;
  final Color highlightColor;
  final String fontFamilyHeading;
  final String fontFamilyBody;
  final String? backgroundImagePath;
  final double backgroundOpacity;

  /// Default Light Theme: Cottagecore (exact specification palette with WCAG AA secondary text)
  static const cottagecore = MarginaliaThemeData(
    id: 'cottagecore',
    name: 'Cottagecore',
    isBuiltIn: true,
    isDark: false,
    primaryBg: Color(0xFFF7F4EA),
    secondaryBg: Color(0xFFEEEBDD),
    cardBg: Color(0xFFFFFDF6),
    primaryAccent: Color(0xFF829477),
    secondaryAccent: Color(0xFFA8B79A),
    mutedPink: Color(0xFFD9A6A0),
    warmBrown: Color(0xFF8B7058),
    primaryText: Color(0xFF403E34),
    secondaryText: Color(0xFF6B675B),
    borderColor: Color(0xFFDDD8C9),
    highlightColor: Color(0xFFE9E2CB),
    fontFamilyHeading: 'serif',
    fontFamilyBody: 'sans-serif',
  );

  /// Dark Cottagecore: deep forest green, muted sage, warm charcoal, soft ivory
  static const darkCottagecore = MarginaliaThemeData(
    id: 'dark_cottagecore',
    name: 'Dark Cottagecore',
    isBuiltIn: true,
    isDark: true,
    primaryBg: Color(0xFF1A201B),
    secondaryBg: Color(0xFF222A23),
    cardBg: Color(0xFF273028),
    primaryAccent: Color(0xFF8FA683),
    secondaryAccent: Color(0xFF6B8062),
    mutedPink: Color(0xFFC48F89),
    warmBrown: Color(0xFFB39579),
    primaryText: Color(0xFFEDE8DC),
    secondaryText: Color(0xFFB5B0A3),
    borderColor: Color(0xFF39443A),
    highlightColor: Color(0xFF313B32),
    fontFamilyHeading: 'serif',
    fontFamilyBody: 'sans-serif',
  );

  /// Vintage Library: aged parchment, mahogany leather, antique brass
  static const vintageLibrary = MarginaliaThemeData(
    id: 'vintage_library',
    name: 'Vintage Library',
    isBuiltIn: true,
    isDark: false,
    primaryBg: Color(0xFFF3EBDC),
    secondaryBg: Color(0xFFE8DCC6),
    cardBg: Color(0xFFFAF5EA),
    primaryAccent: Color(0xFF7B4B3A),
    secondaryAccent: Color(0xFFA67B5B),
    mutedPink: Color(0xFFC68B77),
    warmBrown: Color(0xFF5C3A21),
    primaryText: Color(0xFF33271E),
    secondaryText: Color(0xFF635246),
    borderColor: Color(0xFFD5C4A8),
    highlightColor: Color(0xFFE5D6BA),
    fontFamilyHeading: 'serif',
    fontFamilyBody: 'serif',
  );

  /// Minimalist Paper: crisp warm paper, charcoal ink, subtle stone
  static const minimalistPaper = MarginaliaThemeData(
    id: 'minimalist_paper',
    name: 'Minimalist Paper',
    isBuiltIn: true,
    isDark: false,
    primaryBg: Color(0xFFFAF9F6),
    secondaryBg: Color(0xFFF1EFEA),
    cardBg: Color(0xFFFFFFFF),
    primaryAccent: Color(0xFF5A6558),
    secondaryAccent: Color(0xFF8C968A),
    mutedPink: Color(0xFFC9A9A6),
    warmBrown: Color(0xFF7A6F64),
    primaryText: Color(0xFF262624),
    secondaryText: Color(0xFF5E5D59),
    borderColor: Color(0xFFE3E0D8),
    highlightColor: Color(0xFFECEAE3),
    fontFamilyHeading: 'serif',
    fontFamilyBody: 'sans-serif',
  );

  static const List<MarginaliaThemeData> builtInThemes = [
    cottagecore,
    darkCottagecore,
    vintageLibrary,
    minimalistPaper,
  ];

  /// Computes the WCAG 2.1 contrast ratio (1.0 to 21.0) between two colors.
  static double contrastRatio(Color a, Color b) {
    final l1 = a.computeLuminance();
    final l2 = b.computeLuminance();
    final lighter = l1 > l2 ? l1 : l2;
    final darker = l1 > l2 ? l2 : l1;
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Picks whichever warm Cottagecore ink (soft ivory or deep charcoal) gives
  /// stronger contrast against [background].
  static Color bestInkFor(
    Color background, {
    Color lightInk = const Color(0xFFFFFDF6),
    Color darkInk = const Color(0xFF26251F),
  }) {
    final lightRatio = contrastRatio(lightInk, background);
    final darkRatio = contrastRatio(darkInk, background);
    return lightRatio >= darkRatio ? lightInk : darkInk;
  }

  /// Guarantees that [foreground] achieves at least [minRatio] contrast against
  /// [background] by gently blending toward [bestInkFor] only when needed.
  static Color ensureReadable(
    Color foreground,
    Color background, {
    double minRatio = 4.5,
  }) {
    if (contrastRatio(foreground, background) >= minRatio) {
      return foreground;
    }
    final target = bestInkFor(background);
    for (var step = 1; step <= 16; step++) {
      final candidate = Color.lerp(foreground, target, step / 16.0)!;
      if (contrastRatio(candidate, background) >= minRatio) {
        return candidate;
      }
    }
    return target;
  }

  MarginaliaThemeData copyWith({
    String? id,
    String? name,
    bool? isBuiltIn,
    bool? isDark,
    Color? primaryBg,
    Color? secondaryBg,
    Color? cardBg,
    Color? primaryAccent,
    Color? secondaryAccent,
    Color? mutedPink,
    Color? warmBrown,
    Color? primaryText,
    Color? secondaryText,
    Color? borderColor,
    Color? highlightColor,
    String? fontFamilyHeading,
    String? fontFamilyBody,
    String? backgroundImagePath,
    bool clearBackgroundImage = false,
    double? backgroundOpacity,
  }) {
    return MarginaliaThemeData(
      id: id ?? this.id,
      name: name ?? this.name,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      isDark: isDark ?? this.isDark,
      primaryBg: primaryBg ?? this.primaryBg,
      secondaryBg: secondaryBg ?? this.secondaryBg,
      cardBg: cardBg ?? this.cardBg,
      primaryAccent: primaryAccent ?? this.primaryAccent,
      secondaryAccent: secondaryAccent ?? this.secondaryAccent,
      mutedPink: mutedPink ?? this.mutedPink,
      warmBrown: warmBrown ?? this.warmBrown,
      primaryText: primaryText ?? this.primaryText,
      secondaryText: secondaryText ?? this.secondaryText,
      borderColor: borderColor ?? this.borderColor,
      highlightColor: highlightColor ?? this.highlightColor,
      fontFamilyHeading: fontFamilyHeading ?? this.fontFamilyHeading,
      fontFamilyBody: fontFamilyBody ?? this.fontFamilyBody,
      backgroundImagePath:
          clearBackgroundImage ? null : (backgroundImagePath ?? this.backgroundImagePath),
      backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
    );
  }

  /// Builds a Flutter [ThemeData] with consistent, WCAG-verified semantic roles
  /// (primary text, secondary text, disabled text, input text, button text).
  ThemeData toMaterialTheme() {
    final effPrimaryText = ensureReadable(primaryText, primaryBg, minRatio: 4.5);
    final effSecondaryText = ensureReadable(secondaryText, primaryBg, minRatio: 4.5);
    final effDisabledText = effPrimaryText.withValues(alpha: 0.42);
    final effOnPrimary = bestInkFor(
      primaryAccent,
      lightInk: const Color(0xFFFFFDF6),
      darkInk: const Color(0xFF1F241D),
    );
    final effOnSecondary = bestInkFor(
      secondaryAccent,
      lightInk: const Color(0xFFFFFDF6),
      darkInk: const Color(0xFF1F241D),
    );
    final effInputLabel = ensureReadable(secondaryText, cardBg, minRatio: 4.5);
    final effFloatingLabel = ensureReadable(primaryText, primaryBg, minRatio: 4.5);
    final effFocusBorder = ensureReadable(primaryAccent, primaryBg, minRatio: 3.0);

    final colorScheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: primaryAccent,
      onPrimary: effOnPrimary,
      secondary: secondaryAccent,
      onSecondary: effOnSecondary,
      tertiary: mutedPink,
      onTertiary: bestInkFor(mutedPink),
      error: const Color(0xFFB35C52),
      onError: Colors.white,
      surface: cardBg,
      onSurface: effPrimaryText,
      onSurfaceVariant: effSecondaryText,
      surfaceContainerHighest: secondaryBg,
      outline: borderColor,
    );

    final textTheme = TextTheme(
      displaySmall: TextStyle(
        fontFamily: fontFamilyHeading,
        fontSize: 30,
        fontWeight: FontWeight.w500,
        color: effPrimaryText,
        letterSpacing: -0.3,
        height: 1.2,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamilyHeading,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: effPrimaryText,
        height: 1.25,
      ),
      headlineSmall: TextStyle(
        fontFamily: fontFamilyHeading,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: effPrimaryText,
        height: 1.3,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamilyHeading,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: effPrimaryText,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamilyBody,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: effPrimaryText,
      ),
      titleSmall: TextStyle(
        fontFamily: fontFamilyBody,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: effPrimaryText,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontFamilyBody,
        fontSize: 16,
        color: effPrimaryText,
        height: 1.6,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamilyBody,
        fontSize: 14,
        color: effPrimaryText,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamilyBody,
        fontSize: 12,
        color: effSecondaryText,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamilyBody,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: effPrimaryText,
        letterSpacing: 0.2,
      ),
      labelMedium: TextStyle(
        fontFamily: fontFamilyBody,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: effSecondaryText,
        letterSpacing: 0.2,
      ),
      labelSmall: TextStyle(
        fontFamily: fontFamilyBody,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: effSecondaryText,
        letterSpacing: 0.4,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: primaryBg,
      disabledColor: effDisabledText,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: effPrimaryText),
      appBarTheme: AppBarTheme(
        backgroundColor: primaryBg,
        foregroundColor: effPrimaryText,
        iconTheme: IconThemeData(color: effPrimaryText),
        actionsIconTheme: IconThemeData(color: effPrimaryText),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall?.copyWith(color: effPrimaryText),
      ),
      listTileTheme: ListTileThemeData(
        textColor: effPrimaryText,
        iconColor: effPrimaryText,
        subtitleTextStyle: textTheme.bodySmall,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return effDisabledText;
          if (states.contains(WidgetState.selected)) return effOnPrimary;
          return effSecondaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return borderColor.withValues(alpha: 0.4);
          }
          if (states.contains(WidgetState.selected)) return primaryAccent;
          return secondaryBg;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.transparent;
          return borderColor;
        }),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: effFocusBorder,
        selectionColor: primaryAccent.withValues(alpha: 0.28),
        selectionHandleColor: effFocusBorder,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryAccent,
          foregroundColor: effOnPrimary,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: effPrimaryText,
          side: BorderSide(color: borderColor),
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryAccent,
        foregroundColor: effOnPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: TextStyle(color: effInputLabel, fontFamily: fontFamilyBody),
        labelStyle: TextStyle(color: effInputLabel, fontFamily: fontFamilyBody),
        floatingLabelStyle: TextStyle(
          color: effFloatingLabel,
          fontFamily: fontFamilyBody,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: effFocusBorder, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardBg,
        indicatorColor: highlightColor,
        elevation: 0,
        height: 64,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamilyBody,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? effFocusBorder : effSecondaryText,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? effFocusBorder : effSecondaryText,
            size: 25,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: secondaryBg,
        selectedColor: highlightColor,
        side: BorderSide(color: borderColor),
        labelStyle: TextStyle(color: effPrimaryText, fontSize: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
