import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:marginalia/core/fonts/aurelia_fonts.dart';
import 'package:marginalia/core/fonts/font_picker_sheet.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/attachments/data/attachments_repository.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';
import 'package:marginalia/features/wallpaper/services/android_wallpaper_service.dart';

enum _WallpaperPreset {
  minimal('Minimal'),
  journal('Journal'),
  typography('Typography'),
  cottagecore('Cottagecore'),
  photograph('Photograph'),
  custom('Custom');

  const _WallpaperPreset(this.label);
  final String label;
}

enum _AspectPreset {
  ratio9x16('9:16', 9 / 16),
  ratio9x195('9:19.5', 9 / 19.5),
  ratio9x20('9:20', 9 / 20);

  const _AspectPreset(this.label, this.ratio);
  final String label;
  final double ratio;
}

class WallpaperEditorScreen extends ConsumerStatefulWidget {
  const WallpaperEditorScreen({super.key, required this.noteId});

  final String noteId;

  @override
  ConsumerState<WallpaperEditorScreen> createState() => _WallpaperEditorScreenState();
}

class _WallpaperEditorScreenState extends ConsumerState<WallpaperEditorScreen> {
  final _boundaryKey = GlobalKey();
  final _picker = ImagePicker();

  String _title = '';
  String _content = '';
  bool _loading = true;
  bool _exporting = false;

  _WallpaperPreset _preset = _WallpaperPreset.cottagecore;
  _AspectPreset _aspect = _AspectPreset.ratio9x195;

  Color _bgColor = const Color(0xFFF7F4EA);
  Color _textColor = const Color(0xFF403E34);
  String? _bgImagePath;
  double _imageOpacity = 0.55;
  double _blur = 0.0;
  double _overlayOpacity = 0.15;
  String _fontId = 'libre_baskerville';
  double _fontSize = 18.0;
  double _lineSpacing = 1.6;
  double _letterSpacing = 0.0;
  TextAlign _textAlign = TextAlign.center;
  bool _textShadow = false;

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  Future<void> _loadNote() async {
    final note = await ref.read(journalRepositoryProvider).getNoteById(widget.noteId);
    if (mounted) {
      setState(() {
        _title = note?.title ?? '';
        _content = note?.content ?? '';
        _loading = false;
      });
    }
  }

  void _applyPreset(_WallpaperPreset preset) {
    setState(() {
      _preset = preset;
      switch (preset) {
        case _WallpaperPreset.minimal:
          _bgColor = const Color(0xFFFAF9F6);
          _textColor = const Color(0xFF262624);
          _fontId = 'inter';
          _textAlign = TextAlign.left;
          _textShadow = false;
        case _WallpaperPreset.journal:
          _bgColor = const Color(0xFFF3EBDC);
          _textColor = const Color(0xFF33271E);
          _fontId = 'libre_baskerville';
          _textAlign = TextAlign.left;
          _textShadow = false;
        case _WallpaperPreset.typography:
          _bgColor = const Color(0xFF1A201B);
          _textColor = const Color(0xFFEDE8DC);
          _fontId = 'playfair_display';
          _fontSize = 22;
          _textAlign = TextAlign.center;
          _textShadow = true;
        case _WallpaperPreset.cottagecore:
          _bgColor = const Color(0xFFF7F4EA);
          _textColor = const Color(0xFF403E34);
          _fontId = 'cormorant_garamond';
          _textAlign = TextAlign.center;
          _textShadow = false;
        case _WallpaperPreset.photograph:
          _bgColor = const Color(0xFF1E241E);
          _textColor = const Color(0xFFFFFDF6);
          _imageOpacity = 0.85;
          _overlayOpacity = 0.35;
          _textShadow = true;
        case _WallpaperPreset.custom:
          break;
      }
    });
  }

  Future<void> _pickBackground() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 92);
    if (picked == null) return;
    final stored = await ref
        .read(attachmentsRepositoryProvider)
        .storeCustomImage(File(picked.path), prefix: 'wp_bg');
    setState(() => _bgImagePath = stored);
  }

  Future<void> _saveWallpaper() async {
    setState(() => _exporting = true);
    try {
      final file = await AndroidWallpaperService.exportBoundaryToPng(
        boundaryKey: _boundaryKey,
        storage: ref.read(storageProvider),
        pixelRatio: 3.0,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Wallpaper saved: ${file.uri.pathSegments.last}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not export wallpaper: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _setAsWallpaper() async {
    final target = await showModalBottomSheet<WallpaperTarget>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Set as Android Wallpaper'),
              subtitle: Text('Choose where to apply your Aurelia wallpaper'),
            ),
            for (final t in WallpaperTarget.values)
              ListTile(
                leading: const Icon(Icons.wallpaper_rounded),
                title: Text(t.label),
                onTap: () => Navigator.pop(ctx, t),
              ),
          ],
        ),
      ),
    );
    if (target == null) return;

    setState(() => _exporting = true);
    try {
      final file = await AndroidWallpaperService.exportBoundaryToPng(
        boundaryKey: _boundaryKey,
        storage: ref.read(storageProvider),
        pixelRatio: 3.0,
      );
      await AndroidWallpaperService.setAsAndroidWallpaper(file: file, target: target);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Applied to ${target.label}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not apply wallpaper: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).activeTheme;
    final font = AureliaFonts.byId(_fontId);

    return Scaffold(
      backgroundColor: theme.primaryBg,
      appBar: AppBar(
        title: const Text('Create Wallpaper'),
        actions: [
          IconButton(
            tooltip: 'Save Wallpaper to Device',
            onPressed: _exporting ? null : _saveWallpaper,
            icon: const Icon(Icons.download_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _exporting ? null : _setAsWallpaper,
              child: const Text('Set Wallpaper'),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Live Wallpaper Preview
                Expanded(
                  flex: 6,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: AspectRatio(
                        aspectRatio: _aspect.ratio,
                        child: RepaintBoundary(
                          key: _boundaryKey,
                          child: Container(
                            decoration: BoxDecoration(
                              color: _bgColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: theme.borderColor),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (_bgImagePath != null &&
                                    File(_bgImagePath!).existsSync())
                                  Opacity(
                                    opacity: _imageOpacity,
                                    child: Image.file(
                                      File(_bgImagePath!),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                if (_blur > 0.2)
                                  BackdropFilter(
                                    filter: ImageFilter.blur(
                                        sigmaX: _blur, sigmaY: _blur),
                                    child: const SizedBox.expand(),
                                  ),
                                if (_overlayOpacity > 0.01)
                                  ColoredBox(
                                    color: _bgColor.withValues(alpha: _overlayOpacity),
                                  ),
                                Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        _textAlign == TextAlign.center
                                            ? CrossAxisAlignment.center
                                            : CrossAxisAlignment.start,
                                    children: [
                                      if (_title.isNotEmpty) ...[
                                        Text(
                                          font.isDisplayCaps
                                              ? _title.toUpperCase()
                                              : _title,
                                          textAlign: _textAlign,
                                          style: font
                                              .apply(
                                                fontSize: _fontSize + 4,
                                                fontWeight: FontWeight.w600,
                                                color: _textColor,
                                                letterSpacing: _letterSpacing,
                                              )
                                              .copyWith(
                                                shadows: _textShadow
                                                    ? [
                                                        const Shadow(
                                                          blurRadius: 8,
                                                          color: Colors.black54,
                                                        ),
                                                      ]
                                                    : null,
                                              ),
                                        ),
                                        const SizedBox(height: 12),
                                      ],
                                      Text(
                                        _content.isEmpty
                                            ? 'A little world of your own thoughts.'
                                            : _content,
                                        textAlign: _textAlign,
                                        maxLines: 14,
                                        overflow: TextOverflow.ellipsis,
                                        style: font
                                            .apply(
                                              fontSize: _fontSize,
                                              color: _textColor,
                                              height: _lineSpacing,
                                              letterSpacing: _letterSpacing,
                                            )
                                            .copyWith(
                                              shadows: _textShadow
                                                  ? [
                                                      const Shadow(
                                                        blurRadius: 6,
                                                        color: Colors.black45,
                                                      ),
                                                    ]
                                                  : null,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Controls Panel
                Expanded(
                  flex: 5,
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.cardBg,
                      border: Border(top: BorderSide(color: theme.borderColor)),
                    ),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      children: [
                        // Design Presets
                        SizedBox(
                          height: 38,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: _WallpaperPreset.values.map((p) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(p.label),
                                  selected: _preset == p,
                                  onSelected: (_) => _applyPreset(p),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Quick Action Row
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _pickBackground,
                              icon: const Icon(Icons.image_outlined, size: 18),
                              label: const Text('Photo'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final picked = await showAureliaFontPicker(
                                  context: context,
                                  theme: theme,
                                  currentFontId: _fontId,
                                  title: 'Wallpaper Font',
                                );
                                if (picked != null) {
                                  setState(() => _fontId = picked.id);
                                }
                              },
                              icon: const Icon(Icons.font_download_outlined, size: 18),
                              label: Text(font.displayName),
                            ),
                            for (final a in _AspectPreset.values)
                              ChoiceChip(
                                label: Text(a.label),
                                selected: _aspect == a,
                                onSelected: (_) => setState(() => _aspect = a),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text('Size'),
                            Expanded(
                              child: Slider(
                                value: _fontSize,
                                min: 12,
                                max: 32,
                                onChanged: (v) => setState(() => _fontSize = v),
                              ),
                            ),
                            const Text('Blur'),
                            Expanded(
                              child: Slider(
                                value: _blur,
                                min: 0,
                                max: 16,
                                onChanged: (v) => setState(() => _blur = v),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
