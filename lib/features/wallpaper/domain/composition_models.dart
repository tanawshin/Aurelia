import 'dart:convert';
import 'dart:ui';

import 'package:marginalia/features/wallpaper/domain/grid_alignment_engine.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

enum NoteConversionMode {
  preserveAppearance('Preserve Note Appearance'),
  customise('Customise as Wallpaper'),
  keepLayout('Keep Original Note Layout'),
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

enum ElementKind { text, image, sticker, shape }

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
    this.overlayColorValue = 0xFF000000,
    this.overlayOpacity = 0.0,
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
  final int overlayColorValue;
  final double overlayOpacity;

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
    int? overlayColorValue,
    double? overlayOpacity,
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
      overlayColorValue: overlayColorValue ?? this.overlayColorValue,
      overlayOpacity: overlayOpacity ?? this.overlayOpacity,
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
        'overlayColorValue': overlayColorValue,
        'overlayOpacity': overlayOpacity,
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
      overlayColorValue: (json['overlayColorValue'] as int?) ?? 0xFF000000,
      overlayOpacity: (json['overlayOpacity'] as num?)?.toDouble() ?? 0.0,
    );
  }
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
    this.fontId = 'libre_baskerville',
    this.fontSize = 20.0,
    this.fontWeight = 400,
    this.italic = false,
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
  final String fontId;
  final double fontSize;
  final int fontWeight;
  final bool italic;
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

  CanvasElement duplicate() => copyWith(
        id: _uuid.v4(),
        x: (x + 0.04).clamp(0.1, 0.9),
        y: (y + 0.04).clamp(0.1, 0.9),
        locked: false,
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
    String? fontId,
    double? fontSize,
    int? fontWeight,
    bool? italic,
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
      fontId: fontId ?? this.fontId,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      italic: italic ?? this.italic,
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
        'fontId': fontId,
        'fontSize': fontSize,
        'fontWeight': fontWeight,
        'italic': italic,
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
        fontId: (json['fontId'] as String?) ?? 'libre_baskerville',
        fontSize: (json['fontSize'] as num?)?.toDouble() ?? 20.0,
        fontWeight: (json['fontWeight'] as int?) ?? 400,
        italic: (json['italic'] as bool?) ?? false,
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
      };

  factory WallpaperComposition.fromJsonString(String raw) =>
      WallpaperComposition.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  factory WallpaperComposition.fromJson(Map<String, dynamic> json) =>
      WallpaperComposition(
        id: json['id'] as String,
        name: (json['name'] as String?) ?? 'Untitled Wallpaper',
        sourceNoteId: json['sourceNoteId'] as String?,
        conversionMode: NoteConversionMode.values.firstWhere(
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
      );
}
