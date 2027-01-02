import 'dart:convert';
import 'dart:ui';

import 'package:marginalia/core/richtext/rich_text_document.dart';
import 'package:marginalia/features/wallpaper/domain/grid_alignment_engine.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

enum NoteConversionMode {
  preserveAppearance('Preserve Note Appearance'),
  customise('Customise as Wallpaper'),
  scratch('Blank Canvas');

  const NoteConversionMode(this.label);
  final String label;
}

enum LayoutFitMode {
  scaleToFit('Scale to Fit'),
  crop('Crop'),
  section('Select Section'),
  freePosition('Adjust Position');

  const LayoutFitMode(this.label);
  final String label;
}

enum ElementKind { text, image, sticker, shape, notePage }

enum TextBgStyle { none, solid, rounded, highlight }

enum ShapeKind { rect, roundedRect, circle, line, arrow }

enum BackgroundKind { solid, gradient, image }

class CompositionBackground {
  const CompositionBackground({
    this.kind = BackgroundKind.solid,
    this.colorValue = 0xFFF7F4EA,
    this.gradientColors = const [0xFFF7F4EA, 0xFFE9E2CB],
    this.imagePath,
    this.fit = 'cover',
    this.opacity = 1.0,
    this.brightness = 0.0,
    this.contrast = 1.0,
    this.saturation = 1.0,
    this.blur = 0.0,
    this.scale = 1.0,
    this.offsetX = 0.0,
    this.offsetY = 0.0,
    this.alignment = 'center',
    this.overlayColorValue = 0xFF000000,
    this.overlayOpacity = 0.0,
    this.themeBgImagePath,
    this.themeBgOpacity = 0.0,
  });

  final BackgroundKind kind;
  final int colorValue;
  final List<int> gradientColors;
  final String? imagePath;
  /// cover | contain | stretch | original
  final String fit;
  final double opacity;
  final double brightness;
  final double contrast;
  final double saturation;
  final double blur;
  final double scale;
  final double offsetX;
  final double offsetY;
  final String alignment;
  final int overlayColorValue;
  final double overlayOpacity;
  final String? themeBgImagePath;
  final double themeBgOpacity;

  CompositionBackground copyWith({
    BackgroundKind? kind,
    int? colorValue,
    List<int>? gradientColors,
    String? imagePath,
    bool clearImage = false,
    String? fit,
    double? opacity,
    double? brightness,
    double? contrast,
    double? saturation,
    double? blur,
    double? scale,
    double? offsetX,
    double? offsetY,
    String? alignment,
    int? overlayColorValue,
    double? overlayOpacity,
    String? themeBgImagePath,
    bool clearThemeBg = false,
    double? themeBgOpacity,
  }) {
    return CompositionBackground(
      kind: kind ?? this.kind,
      colorValue: colorValue ?? this.colorValue,
      gradientColors: gradientColors ?? this.gradientColors,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
      fit: fit ?? this.fit,
      opacity: opacity ?? this.opacity,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      saturation: saturation ?? this.saturation,
      blur: blur ?? this.blur,
      scale: scale ?? this.scale,
      offsetX: offsetX ?? this.offsetX,
      offsetY: offsetY ?? this.offsetY,
      alignment: alignment ?? this.alignment,
      overlayColorValue: overlayColorValue ?? this.overlayColorValue,
      overlayOpacity: overlayOpacity ?? this.overlayOpacity,
      themeBgImagePath:
          clearThemeBg ? null : (themeBgImagePath ?? this.themeBgImagePath),
      themeBgOpacity: themeBgOpacity ?? this.themeBgOpacity,
    );
  }

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'colorValue': colorValue,
        'gradientColors': gradientColors,
        'imagePath': imagePath,
        'fit': fit,
        'opacity': opacity,
        'brightness': brightness,
        'contrast': contrast,
        'saturation': saturation,
        'blur': blur,
        'scale': scale,
        'offsetX': offsetX,
        'offsetY': offsetY,
        'alignment': alignment,
        'overlayColorValue': overlayColorValue,
        'overlayOpacity': overlayOpacity,
        'themeBgImagePath': themeBgImagePath,
        'themeBgOpacity': themeBgOpacity,
      };

  factory CompositionBackground.fromJson(Map<String, dynamic> json) {
    return CompositionBackground(
      kind: BackgroundKind.values.firstWhere(
        (e) => e.name == json['kind'],
        orElse: () => BackgroundKind.solid,
      ),
      colorValue: (json['colorValue'] as int?) ?? 0xFFF7F4EA,
      gradientColors: (json['gradientColors'] as List?)
              ?.map((e) => e as int)
              .toList() ??
          const [0xFFF7F4EA, 0xFFE9E2CB],
      imagePath: json['imagePath'] as String?,
      fit: (json['fit'] as String?) ?? 'cover',
      opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
      brightness: (json['brightness'] as num?)?.toDouble() ?? 0.0,
      contrast: (json['contrast'] as num?)?.toDouble() ?? 1.0,
      saturation: (json['saturation'] as num?)?.toDouble() ?? 1.0,
      blur: (json['blur'] as num?)?.toDouble() ?? 0.0,
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      offsetX: (json['offsetX'] as num?)?.toDouble() ?? 0.0,
      offsetY: (json['offsetY'] as num?)?.toDouble() ?? 0.0,
      alignment: (json['alignment'] as String?) ?? 'center',
      overlayColorValue: (json['overlayColorValue'] as int?) ?? 0xFF000000,
      overlayOpacity: (json['overlayOpacity'] as num?)?.toDouble() ?? 0.0,
      themeBgImagePath: json['themeBgImagePath'] as String?,
      themeBgOpacity: (json['themeBgOpacity'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Complete original note visual metadata used by [ElementKind.notePage] so
/// Mode A (Preserve Note Appearance) and Mode C (Keep Original Note Layout)
/// reproduce the actual note appearance without app chrome.
class NotePageElementData {
  const NotePageElementData({
    this.title = '',
    this.createdAtLabel = '',
    this.showCreatedDate = true,
    this.body = '',
    this.richSpans = const [],
    this.titleFontId = 'libre_baskerville',
    this.titleFontSize = 24.0,
    this.coverImagePath,
    this.attachmentImagePaths = const [],
    this.annotations = const [],
    this.secondaryTextColorValue = 0xFF817D70,
    this.cardBgColorValue = 0xFFFFFDF6,
    this.borderColorValue = 0xFFDDD8C9,
    this.accentColorValue = 0xFF829477,
    this.mutedPinkColorValue = 0xFFD9A6A0,
    this.placementMode = 'full_note',
    this.journalPageBgImagePath,
    this.journalPageBgFit = 'cover',
    this.journalPageBgOpacity = 0.35,
    this.journalPageBgBrightness = 0.0,
    this.journalPageBgBlur = 0.0,
    this.journalPageBgSaturation = 1.0,
    this.journalPageBgScale = 1.0,
    this.journalPageBgOffsetX = 0.0,
    this.journalPageBgOffsetY = 0.0,
    this.journalPageBgAlignment = 'center',
    this.journalPageOverlayColor,
    this.journalPageOverlayOpacity = 0.0,
    this.textSurfaceOpacity = 0.0,
    this.paddingH = 20.0,
    this.paddingV = 16.0,
    this.cropTopFraction = 0.0,
    this.cropHeightFraction = 1.0,
  });

  final String title;
  final String createdAtLabel;
  final bool showCreatedDate;
  final String body;
  final List<InlineFormatSpan> richSpans;
  final String titleFontId;
  final double titleFontSize;
  final String? coverImagePath;
  final List<String> attachmentImagePaths;
  /// Each entry holds `{'quote': ..., 'comment': ...}`.
  final List<Map<String, String>> annotations;
  final int secondaryTextColorValue;
  final int cardBgColorValue;
  final int borderColorValue;
  final int accentColorValue;
  final int mutedPinkColorValue;
  /// full_note | journal_page
  final String placementMode;
  final String? journalPageBgImagePath;
  final String journalPageBgFit;
  final double journalPageBgOpacity;
  final double journalPageBgBrightness;
  final double journalPageBgBlur;
  final double journalPageBgSaturation;
  final double journalPageBgScale;
  final double journalPageBgOffsetX;
  final double journalPageBgOffsetY;
  final String journalPageBgAlignment;
  final int? journalPageOverlayColor;
  final double journalPageOverlayOpacity;
  final double textSurfaceOpacity;
  final double paddingH;
  final double paddingV;
  final double cropTopFraction;
  final double cropHeightFraction;

  NotePageElementData copyWith({
    String? title,
    String? createdAtLabel,
    bool? showCreatedDate,
    String? body,
    List<InlineFormatSpan>? richSpans,
    String? titleFontId,
    double? titleFontSize,
    String? coverImagePath,
    List<String>? attachmentImagePaths,
    List<Map<String, String>>? annotations,
    int? secondaryTextColorValue,
    int? cardBgColorValue,
    int? borderColorValue,
    int? accentColorValue,
    int? mutedPinkColorValue,
    String? placementMode,
    String? journalPageBgImagePath,
    String? journalPageBgFit,
    double? journalPageBgOpacity,
    double? journalPageBgBrightness,
    double? journalPageBgBlur,
    double? journalPageBgSaturation,
    double? journalPageBgScale,
    double? journalPageBgOffsetX,
    double? journalPageBgOffsetY,
    String? journalPageBgAlignment,
    int? journalPageOverlayColor,
    double? journalPageOverlayOpacity,
    double? textSurfaceOpacity,
    double? paddingH,
    double? paddingV,
    double? cropTopFraction,
    double? cropHeightFraction,
  }) {
    return NotePageElementData(
      title: title ?? this.title,
      createdAtLabel: createdAtLabel ?? this.createdAtLabel,
      showCreatedDate: showCreatedDate ?? this.showCreatedDate,
      body: body ?? this.body,
      richSpans: richSpans ?? this.richSpans,
      titleFontId: titleFontId ?? this.titleFontId,
      titleFontSize: titleFontSize ?? this.titleFontSize,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      attachmentImagePaths: attachmentImagePaths ?? this.attachmentImagePaths,
      annotations: annotations ?? this.annotations,
      secondaryTextColorValue:
          secondaryTextColorValue ?? this.secondaryTextColorValue,
      cardBgColorValue: cardBgColorValue ?? this.cardBgColorValue,
      borderColorValue: borderColorValue ?? this.borderColorValue,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      mutedPinkColorValue: mutedPinkColorValue ?? this.mutedPinkColorValue,
      placementMode: placementMode ?? this.placementMode,
      journalPageBgImagePath:
          journalPageBgImagePath ?? this.journalPageBgImagePath,
      journalPageBgFit: journalPageBgFit ?? this.journalPageBgFit,
      journalPageBgOpacity: journalPageBgOpacity ?? this.journalPageBgOpacity,
      journalPageBgBrightness:
          journalPageBgBrightness ?? this.journalPageBgBrightness,
      journalPageBgBlur: journalPageBgBlur ?? this.journalPageBgBlur,
      journalPageBgSaturation:
          journalPageBgSaturation ?? this.journalPageBgSaturation,
      journalPageBgScale: journalPageBgScale ?? this.journalPageBgScale,
      journalPageBgOffsetX: journalPageBgOffsetX ?? this.journalPageBgOffsetX,
      journalPageBgOffsetY: journalPageBgOffsetY ?? this.journalPageBgOffsetY,
      journalPageBgAlignment:
          journalPageBgAlignment ?? this.journalPageBgAlignment,
      journalPageOverlayColor:
          journalPageOverlayColor ?? this.journalPageOverlayColor,
      journalPageOverlayOpacity:
          journalPageOverlayOpacity ?? this.journalPageOverlayOpacity,
      textSurfaceOpacity: textSurfaceOpacity ?? this.textSurfaceOpacity,
      paddingH: paddingH ?? this.paddingH,
      paddingV: paddingV ?? this.paddingV,
      cropTopFraction: (cropTopFraction ?? this.cropTopFraction).clamp(0.0, 1.0),
      cropHeightFraction:
          (cropHeightFraction ?? this.cropHeightFraction).clamp(0.2, 1.0),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'createdAtLabel': createdAtLabel,
        'showCreatedDate': showCreatedDate,
        'body': body,
        'richSpans': richSpans.map((s) => s.toJson()).toList(),
        'titleFontId': titleFontId,
        'titleFontSize': titleFontSize,
        'coverImagePath': coverImagePath,
        'attachmentImagePaths': attachmentImagePaths,
        'annotations': annotations,
        'secondaryTextColorValue': secondaryTextColorValue,
        'cardBgColorValue': cardBgColorValue,
        'borderColorValue': borderColorValue,
        'accentColorValue': accentColorValue,
        'mutedPinkColorValue': mutedPinkColorValue,
        'placementMode': placementMode,
        'journalPageBgImagePath': journalPageBgImagePath,
        'journalPageBgFit': journalPageBgFit,
        'journalPageBgOpacity': journalPageBgOpacity,
        'journalPageBgBrightness': journalPageBgBrightness,
        'journalPageBgBlur': journalPageBgBlur,
        'journalPageBgSaturation': journalPageBgSaturation,
        'journalPageBgScale': journalPageBgScale,
        'journalPageBgOffsetX': journalPageBgOffsetX,
        'journalPageBgOffsetY': journalPageBgOffsetY,
        'journalPageBgAlignment': journalPageBgAlignment,
        'journalPageOverlayColor': journalPageOverlayColor,
        'journalPageOverlayOpacity': journalPageOverlayOpacity,
        'textSurfaceOpacity': textSurfaceOpacity,
        'paddingH': paddingH,
        'paddingV': paddingV,
        'cropTopFraction': cropTopFraction,
        'cropHeightFraction': cropHeightFraction,
      };

  factory NotePageElementData.fromJson(Map<String, dynamic> json) =>
      NotePageElementData(
        title: (json['title'] as String?) ?? '',
        createdAtLabel: (json['createdAtLabel'] as String?) ?? '',
        showCreatedDate: (json['showCreatedDate'] as bool?) ?? true,
        body: (json['body'] as String?) ?? '',
        richSpans: (json['richSpans'] as List?)
                ?.map((e) => InlineFormatSpan.fromJson(
                      Map<String, dynamic>.from(e as Map),
                    ))
                .toList() ??
            const [],
        titleFontId: (json['titleFontId'] as String?) ?? 'libre_baskerville',
        titleFontSize: (json['titleFontSize'] as num?)?.toDouble() ?? 24.0,
        coverImagePath: json['coverImagePath'] as String?,
        attachmentImagePaths: (json['attachmentImagePaths'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        annotations: (json['annotations'] as List?)
                ?.map((e) => (e as Map).map(
                      (k, v) => MapEntry(k.toString(), v?.toString() ?? ''),
                    ))
                .toList() ??
            const [],
        secondaryTextColorValue:
            (json['secondaryTextColorValue'] as int?) ?? 0xFF817D70,
        cardBgColorValue: (json['cardBgColorValue'] as int?) ?? 0xFFFFFDF6,
        borderColorValue: (json['borderColorValue'] as int?) ?? 0xFFDDD8C9,
        accentColorValue: (json['accentColorValue'] as int?) ?? 0xFF829477,
        mutedPinkColorValue:
            (json['mutedPinkColorValue'] as int?) ?? 0xFFD9A6A0,
        placementMode: (json['placementMode'] as String?) ?? 'full_note',
        journalPageBgImagePath: json['journalPageBgImagePath'] as String?,
        journalPageBgFit: (json['journalPageBgFit'] as String?) ?? 'cover',
        journalPageBgOpacity:
            (json['journalPageBgOpacity'] as num?)?.toDouble() ?? 0.35,
        journalPageBgBrightness:
            (json['journalPageBgBrightness'] as num?)?.toDouble() ?? 0.0,
        journalPageBgBlur:
            (json['journalPageBgBlur'] as num?)?.toDouble() ?? 0.0,
        journalPageBgSaturation:
            (json['journalPageBgSaturation'] as num?)?.toDouble() ?? 1.0,
        journalPageBgScale:
            (json['journalPageBgScale'] as num?)?.toDouble() ?? 1.0,
        journalPageBgOffsetX:
            (json['journalPageBgOffsetX'] as num?)?.toDouble() ?? 0.0,
        journalPageBgOffsetY:
            (json['journalPageBgOffsetY'] as num?)?.toDouble() ?? 0.0,
        journalPageBgAlignment:
            (json['journalPageBgAlignment'] as String?) ?? 'center',
        journalPageOverlayColor: json['journalPageOverlayColor'] as int?,
        journalPageOverlayOpacity:
            (json['journalPageOverlayOpacity'] as num?)?.toDouble() ?? 0.0,
        textSurfaceOpacity:
            (json['textSurfaceOpacity'] as num?)?.toDouble() ?? 0.0,
        paddingH: (json['paddingH'] as num?)?.toDouble() ?? 20.0,
        paddingV: (json['paddingV'] as num?)?.toDouble() ?? 16.0,
        cropTopFraction:
            (json['cropTopFraction'] as num?)?.toDouble() ?? 0.0,
        cropHeightFraction:
            (json['cropHeightFraction'] as num?)?.toDouble() ?? 1.0,
      );
}

class CollageSlot {
  const CollageSlot({
    required this.id,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    this.imagePath,
  });

  final String id;
  /// Normalized coordinates 0..1 relative to canvas
  final double left;
  final double top;
  final double width;
  final double height;
  final String? imagePath;

  CollageSlot copyWith({
    double? left,
    double? top,
    double? width,
    double? height,
    String? imagePath,
    bool clearImage = false,
  }) {
    return CollageSlot(
      id: id,
      left: left ?? this.left,
      top: top ?? this.top,
      width: width ?? this.width,
      height: height ?? this.height,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'left': left,
        'top': top,
        'width': width,
        'height': height,
        'imagePath': imagePath,
      };

  factory CollageSlot.fromJson(Map<String, dynamic> json) => CollageSlot(
        id: json['id'] as String,
        left: (json['left'] as num).toDouble(),
        top: (json['top'] as num).toDouble(),
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        imagePath: json['imagePath'] as String?,
      );
}

class CollageLayout {
  const CollageLayout({
    required this.layoutId,
    required this.name,
    required this.slots,
    this.spacing = 6.0,
    this.borderRadius = 10.0,
    this.borderWidth = 0.0,
    this.borderColorValue = 0xFFFFFFFF,
  });

  final String layoutId;
  final String name;
  final List<CollageSlot> slots;
  final double spacing;
  final double borderRadius;
  final double borderWidth;
  final int borderColorValue;

  CollageLayout copyWith({
    List<CollageSlot>? slots,
    double? spacing,
    double? borderRadius,
    double? borderWidth,
    int? borderColorValue,
  }) {
    return CollageLayout(
      layoutId: layoutId,
      name: name,
      slots: slots ?? this.slots,
      spacing: spacing ?? this.spacing,
      borderRadius: borderRadius ?? this.borderRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      borderColorValue: borderColorValue ?? this.borderColorValue,
    );
  }

  Map<String, dynamic> toJson() => {
        'layoutId': layoutId,
        'name': name,
        'slots': slots.map((s) => s.toJson()).toList(),
        'spacing': spacing,
        'borderRadius': borderRadius,
        'borderWidth': borderWidth,
        'borderColorValue': borderColorValue,
      };

  factory CollageLayout.fromJson(Map<String, dynamic> json) => CollageLayout(
        layoutId: json['layoutId'] as String,
        name: json['name'] as String,
        slots: (json['slots'] as List)
            .map((e) => CollageSlot.fromJson(e as Map<String, dynamic>))
            .toList(),
        spacing: (json['spacing'] as num?)?.toDouble() ?? 6.0,
        borderRadius: (json['borderRadius'] as num?)?.toDouble() ?? 10.0,
        borderWidth: (json['borderWidth'] as num?)?.toDouble() ?? 0.0,
        borderColorValue: (json['borderColorValue'] as int?) ?? 0xFFFFFFFF,
      );
}

class CanvasElement {
  const CanvasElement({
    required this.id,
    required this.kind,
    this.x = 0.5,
    this.y = 0.5,
    this.width = 0.78,
    this.height = 0.22,
    this.rotation = 0.0,
    this.scale = 1.0,
    this.opacity = 1.0,
    this.locked = false,
    // Text properties
    this.text = '',
    this.richSpans = const [],
    this.fontId = 'libre_baskerville',
    this.fontSize = 20.0,
    this.fontWeight = 400,
    this.italic = false,
    this.underline = false,
    this.parseRichText = false,
    this.colorValue = 0xFF403E34,
    this.textAlign = 'center',
    this.letterSpacing = 0.0,
    this.lineSpacing = 1.45,
    this.textBgStyle = TextBgStyle.none,
    this.textBgColorValue = 0xFFFFFDF6,
    this.textBgOpacity = 0.85,
    this.strokeColorValue,
    this.strokeWidth = 0.0,
    this.shadowEnabled = false,
    // Image properties
    this.imagePath,
    this.borderRadius = 12.0,
    // Sticker properties
    this.stickerId,
    // Shape properties
    this.shapeKind = ShapeKind.roundedRect,
    this.borderColorValue = 0xFF829477,
    this.borderWidth = 2.0,
    // Grouping
    this.groupId,
    // Optional metadata role ('note_title' | 'note_date' | null)
    this.metadataRole,
    // Full original note page data (Mode A)
    this.notePageData,
  });

  final String id;
  final ElementKind kind;
  /// Normalized center coordinates (0..1) relative to canvas size
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;
  final double scale;
  final double opacity;
  final bool locked;

  // Text
  final String text;
  final List<InlineFormatSpan> richSpans;
  final String fontId;
  final double fontSize;
  final int fontWeight;
  final bool italic;
  final bool underline;
  final bool parseRichText;
  final int colorValue;
  /// left | center | right
  final String textAlign;
  final double letterSpacing;
  final double lineSpacing;
  final TextBgStyle textBgStyle;
  final int textBgColorValue;
  final double textBgOpacity;
  final int? strokeColorValue;
  final double strokeWidth;
  final bool shadowEnabled;

  // Image
  final String? imagePath;
  final double borderRadius;

  // Sticker
  final String? stickerId;

  // Shape
  final ShapeKind shapeKind;
  final int borderColorValue;
  final double borderWidth;

  // Grouping
  final String? groupId;

  // Optional Note Metadata Role ('note_title' | 'note_date' | null)
  final String? metadataRole;

  // Note Page
  final NotePageElementData? notePageData;

  CanvasElement duplicate() => copyWith(
        id: _uuid.v4(),
        x: (x + 0.04).clamp(0.1, 0.9),
        y: (y + 0.04).clamp(0.1, 0.9),
        locked: false,
        clearGroupId: true,
        clearMetadataRole: true,
      );

  CanvasElement copyWith({
    String? id,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    double? scale,
    double? opacity,
    bool? locked,
    String? text,
    List<InlineFormatSpan>? richSpans,
    String? fontId,
    double? fontSize,
    int? fontWeight,
    bool? italic,
    bool? underline,
    bool? parseRichText,
    int? colorValue,
    String? textAlign,
    double? letterSpacing,
    double? lineSpacing,
    TextBgStyle? textBgStyle,
    int? textBgColorValue,
    double? textBgOpacity,
    int? strokeColorValue,
    double? strokeWidth,
    bool? shadowEnabled,
    String? imagePath,
    double? borderRadius,
    String? stickerId,
    ShapeKind? shapeKind,
    int? borderColorValue,
    double? borderWidth,
    String? groupId,
    bool clearGroupId = false,
    String? metadataRole,
    bool clearMetadataRole = false,
    NotePageElementData? notePageData,
  }) {
    return CanvasElement(
      id: id ?? this.id,
      kind: kind,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      scale: scale ?? this.scale,
      opacity: opacity ?? this.opacity,
      locked: locked ?? this.locked,
      text: text ?? this.text,
      richSpans: richSpans ?? this.richSpans,
      fontId: fontId ?? this.fontId,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      italic: italic ?? this.italic,
      underline: underline ?? this.underline,
      parseRichText: parseRichText ?? this.parseRichText,
      colorValue: colorValue ?? this.colorValue,
      textAlign: textAlign ?? this.textAlign,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      lineSpacing: lineSpacing ?? this.lineSpacing,
      textBgStyle: textBgStyle ?? this.textBgStyle,
      textBgColorValue: textBgColorValue ?? this.textBgColorValue,
      textBgOpacity: textBgOpacity ?? this.textBgOpacity,
      strokeColorValue: strokeColorValue ?? this.strokeColorValue,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      shadowEnabled: shadowEnabled ?? this.shadowEnabled,
      imagePath: imagePath ?? this.imagePath,
      borderRadius: borderRadius ?? this.borderRadius,
      stickerId: stickerId ?? this.stickerId,
      shapeKind: shapeKind ?? this.shapeKind,
      borderColorValue: borderColorValue ?? this.borderColorValue,
      borderWidth: borderWidth ?? this.borderWidth,
      groupId: clearGroupId ? null : (groupId ?? this.groupId),
      metadataRole:
          clearMetadataRole ? null : (metadataRole ?? this.metadataRole),
      notePageData: notePageData ?? this.notePageData,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        'scale': scale,
        'opacity': opacity,
        'locked': locked,
        'text': text,
        'richSpans': richSpans.map((s) => s.toJson()).toList(),
        'fontId': fontId,
        'fontSize': fontSize,
        'fontWeight': fontWeight,
        'italic': italic,
        'underline': underline,
        'parseRichText': parseRichText,
        'colorValue': colorValue,
        'textAlign': textAlign,
        'letterSpacing': letterSpacing,
        'lineSpacing': lineSpacing,
        'textBgStyle': textBgStyle.name,
        'textBgColorValue': textBgColorValue,
        'textBgOpacity': textBgOpacity,
        'strokeColorValue': strokeColorValue,
        'strokeWidth': strokeWidth,
        'shadowEnabled': shadowEnabled,
        'imagePath': imagePath,
        'borderRadius': borderRadius,
        'stickerId': stickerId,
        'shapeKind': shapeKind.name,
        'borderColorValue': borderColorValue,
        'borderWidth': borderWidth,
        'groupId': groupId,
        'metadataRole': metadataRole,
        'notePageData': notePageData?.toJson(),
      };

  factory CanvasElement.fromJson(Map<String, dynamic> json) => CanvasElement(
        id: json['id'] as String,
        kind: ElementKind.values.firstWhere(
          (e) => e.name == json['kind'],
          orElse: () => ElementKind.text,
        ),
        x: (json['x'] as num?)?.toDouble() ?? 0.5,
        y: (json['y'] as num?)?.toDouble() ?? 0.5,
        width: (json['width'] as num?)?.toDouble() ?? 0.78,
        height: (json['height'] as num?)?.toDouble() ?? 0.22,
        rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
        scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
        opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
        locked: (json['locked'] as bool?) ?? false,
        text: (json['text'] as String?) ?? '',
        richSpans: (json['richSpans'] as List?)
                ?.map((e) => InlineFormatSpan.fromJson(
                      Map<String, dynamic>.from(e as Map),
                    ))
                .toList() ??
            const [],
        fontId: (json['fontId'] as String?) ?? 'libre_baskerville',
        fontSize: (json['fontSize'] as num?)?.toDouble() ?? 20.0,
        fontWeight: (json['fontWeight'] as int?) ?? 400,
        italic: (json['italic'] as bool?) ?? false,
        underline: (json['underline'] as bool?) ?? false,
        parseRichText: (json['parseRichText'] as bool?) ?? false,
        colorValue: (json['colorValue'] as int?) ?? 0xFF403E34,
        textAlign: (json['textAlign'] as String?) ?? 'center',
        letterSpacing: (json['letterSpacing'] as num?)?.toDouble() ?? 0.0,
        lineSpacing: (json['lineSpacing'] as num?)?.toDouble() ?? 1.45,
        textBgStyle: TextBgStyle.values.firstWhere(
          (e) => e.name == json['textBgStyle'],
          orElse: () => TextBgStyle.none,
        ),
        textBgColorValue: (json['textBgColorValue'] as int?) ?? 0xFFFFFDF6,
        textBgOpacity: (json['textBgOpacity'] as num?)?.toDouble() ?? 0.85,
        strokeColorValue: json['strokeColorValue'] as int?,
        strokeWidth: (json['strokeWidth'] as num?)?.toDouble() ?? 0.0,
        shadowEnabled: (json['shadowEnabled'] as bool?) ?? false,
        imagePath: json['imagePath'] as String?,
        borderRadius: (json['borderRadius'] as num?)?.toDouble() ?? 12.0,
        stickerId: json['stickerId'] as String?,
        shapeKind: ShapeKind.values.firstWhere(
          (e) => e.name == json['shapeKind'],
          orElse: () => ShapeKind.roundedRect,
        ),
        borderColorValue: (json['borderColorValue'] as int?) ?? 0xFF829477,
        borderWidth: (json['borderWidth'] as num?)?.toDouble() ?? 2.0,
        groupId: json['groupId'] as String?,
        metadataRole: json['metadataRole'] as String?,
        notePageData: json['notePageData'] != null
            ? NotePageElementData.fromJson(
                json['notePageData'] as Map<String, dynamic>,
              )
            : null,
      );
}

class DrawingStroke {
  const DrawingStroke({
    required this.points,
    required this.colorValue,
    required this.strokeWidth,
    this.isHighlighter = false,
  });

  /// Normalized points (0..1) relative to canvas
  final List<Offset> points;
  final int colorValue;
  final double strokeWidth;
  final bool isHighlighter;

  Map<String, dynamic> toJson() => {
        'points': points.map((p) => [p.dx, p.dy]).toList(),
        'colorValue': colorValue,
        'strokeWidth': strokeWidth,
        'isHighlighter': isHighlighter,
      };

  factory DrawingStroke.fromJson(Map<String, dynamic> json) => DrawingStroke(
        points: (json['points'] as List)
            .map((e) => Offset((e[0] as num).toDouble(), (e[1] as num).toDouble()))
            .toList(),
        colorValue: (json['colorValue'] as int?) ?? 0xFF403E34,
        strokeWidth: (json['strokeWidth'] as num?)?.toDouble() ?? 3.5,
        isHighlighter: (json['isHighlighter'] as bool?) ?? false,
      );
}

class WallpaperComposition {
  const WallpaperComposition({
    required this.id,
    required this.name,
    this.sourceNoteId,
    this.conversionMode = NoteConversionMode.scratch,
    this.layoutFitMode = LayoutFitMode.scaleToFit,
    this.aspectPreset = '9:19.5',
    this.customAspectRatio = 9 / 19.5,
    this.background = const CompositionBackground(),
    this.layout,
    this.elements = const [],
    this.drawings = const [],
    this.gridSettings = const GridSettings(),
    this.originalSnapshotJson,
    this.outputResolution = '1080p',
    this.includeNoteTitle = false,
    this.includeCreationDate = false,
    this.sourceNoteTitle,
    this.sourceNoteCreatedAtIso,
  });

  final String id;
  final String name;
  final String? sourceNoteId;
  final NoteConversionMode conversionMode;
  final LayoutFitMode layoutFitMode;
  /// 9:16 | 9:19.5 | 9:20 | device | custom
  final String aspectPreset;
  final double customAspectRatio;
  final CompositionBackground background;
  final CollageLayout? layout;
  final List<CanvasElement> elements;
  final List<DrawingStroke> drawings;
  final GridSettings gridSettings;
  final String? originalSnapshotJson;
  /// 1080p | 1440p | device
  final String outputResolution;
  /// Optional note metadata toggles (both OFF by default)
  final bool includeNoteTitle;
  final bool includeCreationDate;
  /// Original note metadata snapshot (read-only reference, never invented)
  final String? sourceNoteTitle;
  final String? sourceNoteCreatedAtIso;

  DateTime? get sourceNoteCreatedAt => sourceNoteCreatedAtIso != null
      ? DateTime.tryParse(sourceNoteCreatedAtIso!)
      : null;

  double resolvedAspectRatio(Size deviceSize) {
    switch (aspectPreset) {
      case '9:16':
        return 9 / 16;
      case '9:19.5':
        return 9 / 19.5;
      case '9:20':
        return 9 / 20;
      case 'device':
        if (deviceSize.height > 0 && deviceSize.width > 0) {
          return (deviceSize.width / deviceSize.height).clamp(0.4, 0.75);
        }
        return 9 / 19.5;
      case 'custom':
        return customAspectRatio.clamp(0.35, 1.0);
      default:
        return 9 / 19.5;
    }
  }

  WallpaperComposition copyWith({
    String? id,
    String? name,
    String? sourceNoteId,
    NoteConversionMode? conversionMode,
    LayoutFitMode? layoutFitMode,
    String? aspectPreset,
    double? customAspectRatio,
    CompositionBackground? background,
    CollageLayout? layout,
    bool clearLayout = false,
    List<CanvasElement>? elements,
    List<DrawingStroke>? drawings,
    GridSettings? gridSettings,
    String? originalSnapshotJson,
    String? outputResolution,
    bool? includeNoteTitle,
    bool? includeCreationDate,
    String? sourceNoteTitle,
    String? sourceNoteCreatedAtIso,
  }) {
    return WallpaperComposition(
      id: id ?? this.id,
      name: name ?? this.name,
      sourceNoteId: sourceNoteId ?? this.sourceNoteId,
      conversionMode: conversionMode ?? this.conversionMode,
      layoutFitMode: layoutFitMode ?? this.layoutFitMode,
      aspectPreset: aspectPreset ?? this.aspectPreset,
      customAspectRatio: customAspectRatio ?? this.customAspectRatio,
      background: background ?? this.background,
      layout: clearLayout ? null : (layout ?? this.layout),
      elements: elements ?? this.elements,
      drawings: drawings ?? this.drawings,
      gridSettings: gridSettings ?? this.gridSettings,
      originalSnapshotJson: originalSnapshotJson ?? this.originalSnapshotJson,
      outputResolution: outputResolution ?? this.outputResolution,
      includeNoteTitle: includeNoteTitle ?? this.includeNoteTitle,
      includeCreationDate: includeCreationDate ?? this.includeCreationDate,
      sourceNoteTitle: sourceNoteTitle ?? this.sourceNoteTitle,
      sourceNoteCreatedAtIso:
          sourceNoteCreatedAtIso ?? this.sourceNoteCreatedAtIso,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'sourceNoteId': sourceNoteId,
        'conversionMode': conversionMode.name,
        'layoutFitMode': layoutFitMode.name,
        'aspectPreset': aspectPreset,
        'customAspectRatio': customAspectRatio,
        'background': background.toJson(),
        'layout': layout?.toJson(),
        'elements': elements.map((e) => e.toJson()).toList(),
        'drawings': drawings.map((d) => d.toJson()).toList(),
        'gridSettings': gridSettings.toJson(),
        'originalSnapshotJson': originalSnapshotJson,
        'outputResolution': outputResolution,
        'includeNoteTitle': includeNoteTitle,
        'includeCreationDate': includeCreationDate,
        'sourceNoteTitle': sourceNoteTitle,
        'sourceNoteCreatedAtIso': sourceNoteCreatedAtIso,
      };

  factory WallpaperComposition.fromJsonString(String raw) =>
      WallpaperComposition.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  factory WallpaperComposition.fromJson(Map<String, dynamic> json) =>
      WallpaperComposition(
        id: json['id'] as String,
        name: (json['name'] as String?) ?? 'Untitled Wallpaper',
        sourceNoteId: json['sourceNoteId'] as String?,
        conversionMode: json['conversionMode'] == 'keepLayout'
            ? NoteConversionMode.preserveAppearance
            : NoteConversionMode.values.firstWhere(
                (m) => m.name == json['conversionMode'],
                orElse: () => NoteConversionMode.scratch,
              ),
        layoutFitMode: LayoutFitMode.values.firstWhere(
          (m) => m.name == json['layoutFitMode'],
          orElse: () => LayoutFitMode.scaleToFit,
        ),
        aspectPreset: (json['aspectPreset'] as String?) ?? '9:19.5',
        customAspectRatio: (json['customAspectRatio'] as num?)?.toDouble() ?? (9 / 19.5),
        background: json['background'] != null
            ? CompositionBackground.fromJson(json['background'] as Map<String, dynamic>)
            : const CompositionBackground(),
        layout: json['layout'] != null
            ? CollageLayout.fromJson(json['layout'] as Map<String, dynamic>)
            : null,
        elements: (json['elements'] as List? ?? const [])
            .map((e) => CanvasElement.fromJson(e as Map<String, dynamic>))
            .toList(),
        drawings: (json['drawings'] as List? ?? const [])
            .map((d) => DrawingStroke.fromJson(d as Map<String, dynamic>))
            .toList(),
        gridSettings: json['gridSettings'] != null
            ? GridSettings.fromJson(json['gridSettings'] as Map<String, dynamic>)
            : const GridSettings(),
        originalSnapshotJson: json['originalSnapshotJson'] as String?,
        outputResolution: (json['outputResolution'] as String?) ?? '1080p',
        includeNoteTitle: (json['includeNoteTitle'] as bool?) ?? false,
        includeCreationDate: (json['includeCreationDate'] as bool?) ?? false,
        sourceNoteTitle: json['sourceNoteTitle'] as String?,
        sourceNoteCreatedAtIso: json['sourceNoteCreatedAtIso'] as String?,
      );
}
