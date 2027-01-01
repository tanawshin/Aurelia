import 'dart:io';
import 'dart:ui';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/fonts/aurelia_fonts.dart';
import 'package:marginalia/core/fonts/font_picker_sheet.dart';
import 'package:marginalia/core/theme/marginalia_theme.dart';
import 'package:marginalia/features/attachments/data/attachments_repository.dart';
import 'package:marginalia/features/journal/data/note_customization_repository.dart';

/// Renders a note's custom background image with display mode, opacity,
/// brightness, saturation, blur, scale/offset, and optional color overlay.
class NoteBackgroundLayer extends StatelessWidget {
  const NoteBackgroundLayer({
    super.key,
    required this.appearance,
    required this.fallbackColor,
  });

  final NoteAppearance? appearance;
  final Color fallbackColor;

  @override
  Widget build(BuildContext context) {
    final app = appearance;
    final path = app?.backgroundImagePath;
    if (app == null || path == null || path.isEmpty || !File(path).existsSync()) {
      return ColoredBox(color: fallbackColor);
    }

    final fit = switch (app.displayMode) {
      'contain' => BoxFit.contain,
      'stretch' => BoxFit.fill,
      'original' => BoxFit.none,
      _ => BoxFit.cover,
    };

    final alignment = switch (app.alignment) {
      'top' => Alignment.topCenter,
      'bottom' => Alignment.bottomCenter,
      'left' => Alignment.centerLeft,
      'right' => Alignment.centerRight,
      _ => Alignment.center,
    };

    Widget imageWidget = Image.file(
      File(path),
      fit: fit,
      alignment: alignment,
      cacheWidth: 1440,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );

    // Apply brightness & saturation matrix
    imageWidget = ColorFiltered(
      colorFilter: ColorFilter.matrix(
        _brightnessSaturationMatrix(app.brightness, app.saturation),
      ),
      child: imageWidget,
    );

    if (app.scale != 1.0 || app.offsetX != 0.0 || app.offsetY != 0.0) {
      imageWidget = Transform.translate(
        offset: Offset(app.offsetX, app.offsetY),
        child: Transform.scale(
          scale: app.scale.clamp(0.5, 3.0),
          child: imageWidget,
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: fallbackColor),
        ClipRect(
          child: Opacity(
            opacity: app.opacity.clamp(0.05, 1.0),
            child: imageWidget,
          ),
        ),
        if (app.blur > 0.2)
          ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: app.blur.clamp(0.0, 24.0),
                sigmaY: app.blur.clamp(0.0, 24.0),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        if (app.overlayColor != null && app.overlayOpacity > 0.01)
          ColoredBox(
            color: Color(app.overlayColor!).withValues(
              alpha: app.overlayOpacity.clamp(0.0, 0.85),
            ),
          ),
      ],
    );
  }

  List<double> _brightnessSaturationMatrix(double brightness, double saturation) {
    final b = brightness * 255.0;
    final s = saturation.clamp(0.0, 2.0);
    const rw = 0.2126;
    const gw = 0.7152;
    const bw = 0.0722;
    final invS = 1.0 - s;
    final r = invS * rw;
    final g = invS * gw;
    final bl = invS * bw;
    return [
      r + s, g, bl, 0, b,
      r, g + s, bl, 0, b,
      r, g, bl + s, 0, b,
      0, 0, 0, 1, 0,
    ];
  }
}

/// Bottom sheet to configure individual note background, display mode, filters,
/// placement mode (Full Note vs Journal Page), overlay, and text readability.
Future<void> showNoteBackgroundSheet({
  required BuildContext context,
  required WidgetRef ref,
  required String noteId,
  required MarginaliaThemeData theme,
  required NoteAppearance? current,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: theme.primaryBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.78,
      maxChildSize: 0.94,
      minChildSize: 0.45,
      expand: false,
      builder: (_, scrollCtrl) => _NoteBackgroundSheetBody(
        ref: ref,
        noteId: noteId,
        theme: theme,
        initial: current,
        scrollController: scrollCtrl,
      ),
    ),
  );
}

class _NoteBackgroundSheetBody extends StatefulWidget {
  const _NoteBackgroundSheetBody({
    required this.ref,
    required this.noteId,
    required this.theme,
    required this.initial,
    required this.scrollController,
  });

  final WidgetRef ref;
  final String noteId;
  final MarginaliaThemeData theme;
  final NoteAppearance? initial;
  final ScrollController scrollController;

  @override
  State<_NoteBackgroundSheetBody> createState() => _NoteBackgroundSheetBodyState();
}

class _NoteBackgroundSheetBodyState extends State<_NoteBackgroundSheetBody> {
  final _picker = ImagePicker();
  String? _imagePath;
  String _displayMode = 'cover';
  String _placementMode = 'full_note';
  double _opacity = 0.35;
  double _brightness = 0.0;
  double _blur = 0.0;
  double _saturation = 1.0;
  double _scale = 1.0;
  int? _overlayColor;
  double _overlayOpacity = 0.0;
  int? _textColor;
  double _textSurfaceOpacity = 0.0;

  @override
  void initState() {
    super.initState();
    final a = widget.initial;
    if (a != null) {
      _imagePath = a.backgroundImagePath;
      _displayMode = a.displayMode;
      _placementMode = a.placementMode;
      _opacity = a.opacity;
      _brightness = a.brightness;
      _blur = a.blur;
      _saturation = a.saturation;
      _scale = a.scale;
      _overlayColor = a.overlayColor;
      _overlayOpacity = a.overlayOpacity;
      _textColor = a.textColor;
      _textSurfaceOpacity = a.textSurfaceOpacity;
    }
  }

  Future<void> _autosave() async {
    await widget.ref.read(noteCustomizationRepositoryProvider).saveAppearance(
          NoteAppearancesCompanion.insert(
            noteId: widget.noteId,
            backgroundImagePath: Value(_imagePath),
            displayMode: Value(_displayMode),
            placementMode: Value(_placementMode),
            opacity: Value(_opacity),
            brightness: Value(_brightness),
            blur: Value(_blur),
            saturation: Value(_saturation),
            scale: Value(_scale),
            overlayColor: Value(_overlayColor),
            overlayOpacity: Value(_overlayOpacity),
            textColor: Value(_textColor),
            textSurfaceOpacity: Value(_textSurfaceOpacity),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 90);
    if (picked == null) return;
    final stored = await widget.ref
        .read(attachmentsRepositoryProvider)
        .storeCustomImage(File(picked.path), prefix: 'note_bg');
    setState(() => _imagePath = stored);
    await _autosave();
  }

  @override
  Widget build(BuildContext context) {
    final localImages =
        widget.ref.read(noteCustomizationRepositoryProvider).listLocalImages();

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Note Background',
                  style: Theme.of(context).textTheme.headlineSmall),
            ),
            if (_imagePath != null)
              TextButton(
                onPressed: () async {
                  setState(() => _imagePath = null);
                  await _autosave();
                },
                child: const Text('Remove'),
              ),
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Source buttons
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: const Text('Gallery'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined, size: 18),
                label: const Text('Camera'),
              ),
            ),
          ],
        ),

        // Reuse previously imported local images
        if (localImages.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Aurelia Image Collection',
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          SizedBox(
            height: 68,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: localImages.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final f = localImages[i];
                final selected = f.path == _imagePath;
                return GestureDetector(
                  onTap: () async {
                    setState(() => _imagePath = f.path);
                    await _autosave();
                  },
                  child: Container(
                    width: 68,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected
                            ? widget.theme.primaryAccent
                            : widget.theme.borderColor,
                        width: selected ? 2.5 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.file(f, fit: BoxFit.cover, cacheWidth: 160),
                  ),
                );
              },
            ),
          ),
        ],

        const SizedBox(height: 16),
        Text('Placement Mode', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Full Note Background'),
              selected: _placementMode == 'full_note',
              onSelected: (_) {
                setState(() => _placementMode = 'full_note');
                _autosave();
              },
            ),
            ChoiceChip(
              label: const Text('Journal Page'),
              selected: _placementMode == 'journal_page',
              onSelected: (_) {
                setState(() => _placementMode = 'journal_page');
                _autosave();
              },
            ),
          ],
        ),

        const SizedBox(height: 12),
        Text('Display Mode', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            for (final mode in ['cover', 'contain', 'stretch', 'original'])
              ChoiceChip(
                label: Text(mode[0].toUpperCase() + mode.substring(1)),
                selected: _displayMode == mode,
                onSelected: (_) {
                  setState(() => _displayMode = mode);
                  _autosave();
                },
              ),
          ],
        ),

        const SizedBox(height: 12),
        _SliderControl(
          label: 'Image Opacity (${(_opacity * 100).round()}%)',
          value: _opacity,
          min: 0.05,
          max: 1.0,
          onChanged: (v) {
            setState(() => _opacity = v);
            _autosave();
          },
        ),
        _SliderControl(
          label: 'Blur (${_blur.toStringAsFixed(1)})',
          value: _blur,
          min: 0.0,
          max: 20.0,
          onChanged: (v) {
            setState(() => _blur = v);
            _autosave();
          },
        ),
        _SliderControl(
          label: 'Brightness',
          value: _brightness,
          min: -0.4,
          max: 0.4,
          onChanged: (v) {
            setState(() => _brightness = v);
            _autosave();
          },
        ),
        _SliderControl(
          label: 'Saturation',
          value: _saturation,
          min: 0.0,
          max: 2.0,
          onChanged: (v) {
            setState(() => _saturation = v);
            _autosave();
          },
        ),
        _SliderControl(
          label: 'Scale (${_scale.toStringAsFixed(2)}x)',
          value: _scale,
          min: 0.7,
          max: 2.5,
          onChanged: (v) {
            setState(() => _scale = v);
            _autosave();
          },
        ),
        _SliderControl(
          label: 'Text Surface Readability Veil (${(_textSurfaceOpacity * 100).round()}%)',
          value: _textSurfaceOpacity,
          min: 0.0,
          max: 0.9,
          onChanged: (v) {
            setState(() => _textSurfaceOpacity = v);
            _autosave();
          },
        ),

        const SizedBox(height: 8),
        Text('Text Colour (manual override)',
            style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Theme Default'),
              selected: _textColor == null,
              onSelected: (_) {
                setState(() => _textColor = null);
                _autosave();
              },
            ),
            ChoiceChip(
              label: const Text('Dark Ink'),
              selected: _textColor == 0xFF2B2923,
              onSelected: (_) {
                setState(() => _textColor = 0xFF2B2923);
                _autosave();
              },
            ),
            ChoiceChip(
              label: const Text('Light Ivory'),
              selected: _textColor == 0xFFFDFBF5,
              onSelected: (_) {
                setState(() => _textColor = 0xFFFDFBF5);
                _autosave();
              },
            ),
          ],
        ),
      ],
    );
  }
}

/// Bottom sheet for per-note independent typography settings (title font, body font,
/// font size, weight, line spacing, letter spacing).
Future<void> showNoteTypographySheet({
  required BuildContext context,
  required WidgetRef ref,
  required String noteId,
  required MarginaliaThemeData theme,
  required NoteTypography? current,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: theme.primaryBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => _NoteTypographySheetBody(
      ref: ref,
      noteId: noteId,
      theme: theme,
      initial: current,
    ),
  );
}

class _NoteTypographySheetBody extends StatefulWidget {
  const _NoteTypographySheetBody({
    required this.ref,
    required this.noteId,
    required this.theme,
    required this.initial,
  });

  final WidgetRef ref;
  final String noteId;
  final MarginaliaThemeData theme;
  final NoteTypography? initial;

  @override
  State<_NoteTypographySheetBody> createState() => _NoteTypographySheetBodyState();
}

class _NoteTypographySheetBodyState extends State<_NoteTypographySheetBody> {
  String _titleFontId = 'libre_baskerville';
  String _bodyFontId = 'inter';
  double _fontSize = 16.0;
  int _fontWeight = 400;
  double _lineSpacing = 1.6;
  double _letterSpacing = 0.0;

  @override
  void initState() {
    super.initState();
    final t = widget.initial;
    if (t != null) {
      _titleFontId = t.titleFontId;
      _bodyFontId = t.bodyFontId;
      _fontSize = t.fontSize;
      _fontWeight = t.fontWeight;
      _lineSpacing = t.lineSpacing;
      _letterSpacing = t.letterSpacing;
    }
  }

  Future<void> _autosave() async {
    await widget.ref.read(noteCustomizationRepositoryProvider).saveTypography(
          NoteTypographiesCompanion.insert(
            noteId: widget.noteId,
            titleFontId: Value(_titleFontId),
            bodyFontId: Value(_bodyFontId),
            fontSize: Value(_fontSize),
            fontWeight: Value(_fontWeight),
            lineSpacing: Value(_lineSpacing),
            letterSpacing: Value(_letterSpacing),
            updatedAt: DateTime.now(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final titleFont = AureliaFonts.byId(_titleFontId);
    final bodyFont = AureliaFonts.byId(_bodyFontId);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Note Typography',
                      style: Theme.of(context).textTheme.headlineSmall),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Title Font'),
              subtitle: Text(titleFont.displayName),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                final picked = await showAureliaFontPicker(
                  context: context,
                  theme: widget.theme,
                  currentFontId: _titleFontId,
                  title: 'Choose Title Font',
                );
                if (picked != null) {
                  setState(() => _titleFontId = picked.id);
                  await _autosave();
                }
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Body Font'),
              subtitle: Text(bodyFont.displayName),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                final picked = await showAureliaFontPicker(
                  context: context,
                  theme: widget.theme,
                  currentFontId: _bodyFontId,
                  title: 'Choose Body Font',
                );
                if (picked != null) {
                  setState(() => _bodyFontId = picked.id);
                  await _autosave();
                }
              },
            ),
            _SliderControl(
              label: 'Font Size (${_fontSize.round()} pt)',
              value: _fontSize,
              min: 12,
              max: 26,
              onChanged: (v) {
                setState(() => _fontSize = v);
                _autosave();
              },
            ),
            _SliderControl(
              label: 'Line Spacing (${_lineSpacing.toStringAsFixed(2)})',
              value: _lineSpacing,
              min: 1.1,
              max: 2.2,
              onChanged: (v) {
                setState(() => _lineSpacing = v);
                _autosave();
              },
            ),
            _SliderControl(
              label: 'Letter Spacing (${_letterSpacing.toStringAsFixed(1)})',
              value: _letterSpacing,
              min: -0.5,
              max: 3.0,
              onChanged: (v) {
                setState(() => _letterSpacing = v);
                _autosave();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderControl extends StatelessWidget {
  const _SliderControl({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
