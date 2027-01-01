import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/marginalia_theme.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/attachments/data/attachments_repository.dart';
import 'package:uuid/uuid.dart';

class ThemeEditorScreen extends ConsumerStatefulWidget {
  const ThemeEditorScreen({super.key, this.initialTheme});

  final MarginaliaThemeData? initialTheme;

  @override
  ConsumerState<ThemeEditorScreen> createState() => _ThemeEditorScreenState();
}

class _ThemeEditorScreenState extends ConsumerState<ThemeEditorScreen> {
  late MarginaliaThemeData _draft;
  late TextEditingController _nameController;
  final _picker = ImagePicker();

  static const _paletteSwatches = <Color>[
    Color(0xFFF7F4EA),
    Color(0xFFFFFDF6),
    Color(0xFFEEEBDD),
    Color(0xFF1A201B),
    Color(0xFF273028),
    Color(0xFFF3EBDC),
    Color(0xFF829477),
    Color(0xFFA8B79A),
    Color(0xFF5A6558),
    Color(0xFF7B4B3A),
    Color(0xFFD9A6A0),
    Color(0xFF8B7058),
    Color(0xFF403E34),
    Color(0xFF6B675B),
    Color(0xFFEDE8DC),
    Color(0xFFB5B0A3),
    Color(0xFF33271E),
    Color(0xFF6B8062),
  ];

  @override
  void initState() {
    super.initState();
    final base = widget.initialTheme ?? MarginaliaThemeData.cottagecore;
    _draft = base.isBuiltIn
        ? base.copyWith(
            id: const Uuid().v4(),
            name: 'My Custom Theme',
            isBuiltIn: false,
          )
        : base;
    _nameController = TextEditingController(text: _draft.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickBackgroundImage() async {
    final picked =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    final stored = await ref
        .read(attachmentsRepositoryProvider)
        .storeCustomImage(File(picked.path), prefix: 'theme_bg');
    setState(() => _draft = _draft.copyWith(backgroundImagePath: stored));
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final toSave = _draft.copyWith(name: name.isEmpty ? 'Custom Theme' : name);
    await ref.read(themeProvider.notifier).saveCustomTheme(toSave);
    if (mounted) context.pop();
  }

  void _toggleDarkMode(bool isDark) {
    setState(() {
      var next = _draft.copyWith(isDark: isDark);
      // If user hasn't customized away from the opposite built-in default surface/text,
      // adapt those defaults so switching Light <-> Dark immediately stays readable.
      if (isDark &&
          _draft.primaryBg == MarginaliaThemeData.cottagecore.primaryBg &&
          _draft.primaryText == MarginaliaThemeData.cottagecore.primaryText) {
        next = next.copyWith(
          primaryBg: MarginaliaThemeData.darkCottagecore.primaryBg,
          secondaryBg: MarginaliaThemeData.darkCottagecore.secondaryBg,
          cardBg: MarginaliaThemeData.darkCottagecore.cardBg,
          primaryText: MarginaliaThemeData.darkCottagecore.primaryText,
          secondaryText: MarginaliaThemeData.darkCottagecore.secondaryText,
          borderColor: MarginaliaThemeData.darkCottagecore.borderColor,
          highlightColor: MarginaliaThemeData.darkCottagecore.highlightColor,
        );
      } else if (!isDark &&
          _draft.primaryBg == MarginaliaThemeData.darkCottagecore.primaryBg &&
          _draft.primaryText == MarginaliaThemeData.darkCottagecore.primaryText) {
        next = next.copyWith(
          primaryBg: MarginaliaThemeData.cottagecore.primaryBg,
          secondaryBg: MarginaliaThemeData.cottagecore.secondaryBg,
          cardBg: MarginaliaThemeData.cottagecore.cardBg,
          primaryText: MarginaliaThemeData.cottagecore.primaryText,
          secondaryText: MarginaliaThemeData.cottagecore.secondaryText,
          borderColor: MarginaliaThemeData.cottagecore.borderColor,
          highlightColor: MarginaliaThemeData.cottagecore.highlightColor,
        );
      }
      _draft = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Separate Theme Studio's own UI chrome from the custom palette being edited
    // so an incomplete or low-contrast draft NEVER makes Theme Studio unreadable.
    final shellTheme = _draft.isDark
        ? MarginaliaThemeData.darkCottagecore
        : MarginaliaThemeData.cottagecore;
    final shellMaterial = shellTheme.toMaterialTheme();

    // High-contrast sage Save button (WCAG AA >= 4.5:1 in both Light and Dark mode)
    final saveBg = _draft.isDark
        ? const Color(0xFF8FA683)
        : const Color(0xFF5F7255);
    final saveFg = _draft.isDark
        ? const Color(0xFF1A201B)
        : const Color(0xFFFFFDF6);

    final previewHeadingContrast =
        MarginaliaThemeData.contrastRatio(_draft.primaryText, _draft.cardBg);
    final previewTaglineContrast =
        MarginaliaThemeData.contrastRatio(_draft.secondaryText, _draft.cardBg);
    final lowPreviewContrast =
        previewHeadingContrast < 4.5 || previewTaglineContrast < 4.5;

    return Theme(
      data: shellMaterial,
      child: Builder(
        builder: (context) {
          final textTheme = Theme.of(context).textTheme;
          return Scaffold(
            backgroundColor: shellTheme.primaryBg,
            appBar: AppBar(
              backgroundColor: shellTheme.primaryBg,
              foregroundColor: shellTheme.primaryText,
              iconTheme: IconThemeData(color: shellTheme.primaryText),
              title: Text(
                'Theme Studio',
                style: textTheme.headlineSmall?.copyWith(
                  color: shellTheme.primaryText,
                ),
              ),
              actions: [
                FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: saveBg,
                    foregroundColor: saveFg,
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Live Preview Card (renders the user's actual _draft theme faithfully)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: ThemedBackgroundSurface(
                    theme: _draft,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: PaperCard(
                        theme: _draft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Preview — ${_nameController.text.isEmpty ? 'Custom Theme' : _nameController.text}',
                              style: TextStyle(
                                fontFamily: _draft.fontFamilyHeading,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: _draft.primaryText,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Write first. Organise later. Rediscover always.',
                              style: TextStyle(
                                fontFamily: _draft.fontFamilyBody,
                                fontSize: 14,
                                color: _draft.secondaryText,
                              ),
                            ),
                            if (lowPreviewContrast) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: shellTheme.secondaryBg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: shellTheme.borderColor,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.contrast_rounded,
                                      size: 14,
                                      color: shellTheme.warmBrown,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'Low text contrast — Aurelia will auto-adjust readability when applied.',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: shellTheme.primaryText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Theme Name field with dedicated non-colliding label above the input
                Text(
                  'Theme Name',
                  style: textTheme.labelLarge?.copyWith(
                    color: shellTheme.primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameController,
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(
                    color: shellTheme.primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  cursorColor: shellTheme.primaryAccent,
                  decoration: InputDecoration(
                    hintText: 'Enter theme name',
                    hintStyle: TextStyle(color: shellTheme.secondaryText),
                    filled: true,
                    fillColor: shellTheme.cardBg,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: shellTheme.borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: shellTheme.borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: saveBg,
                        width: 1.6,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Dark Mode',
                    style: textTheme.titleMedium?.copyWith(
                      color: shellTheme.primaryText,
                    ),
                  ),
                  subtitle: Text(
                    'Use dark surface styling for this theme',
                    style: textTheme.bodySmall?.copyWith(
                      color: shellTheme.secondaryText,
                    ),
                  ),
                  value: _draft.isDark,
                  onChanged: _toggleDarkMode,
                ),

                _ColorRow(
                  label: 'Primary Background',
                  labelColor: shellTheme.primaryText,
                  selectedRingColor: shellTheme.primaryText,
                  unselectedRingColor: shellTheme.borderColor,
                  current: _draft.primaryBg,
                  swatches: _paletteSwatches,
                  onPick: (c) =>
                      setState(() => _draft = _draft.copyWith(primaryBg: c)),
                ),
                _ColorRow(
                  label: 'Card Background',
                  labelColor: shellTheme.primaryText,
                  selectedRingColor: shellTheme.primaryText,
                  unselectedRingColor: shellTheme.borderColor,
                  current: _draft.cardBg,
                  swatches: _paletteSwatches,
                  onPick: (c) =>
                      setState(() => _draft = _draft.copyWith(cardBg: c)),
                ),
                _ColorRow(
                  label: 'Primary Accent',
                  labelColor: shellTheme.primaryText,
                  selectedRingColor: shellTheme.primaryText,
                  unselectedRingColor: shellTheme.borderColor,
                  current: _draft.primaryAccent,
                  swatches: _paletteSwatches,
                  onPick: (c) => setState(
                      () => _draft = _draft.copyWith(primaryAccent: c)),
                ),
                _ColorRow(
                  label: 'Secondary Accent',
                  labelColor: shellTheme.primaryText,
                  selectedRingColor: shellTheme.primaryText,
                  unselectedRingColor: shellTheme.borderColor,
                  current: _draft.secondaryAccent,
                  swatches: _paletteSwatches,
                  onPick: (c) => setState(
                      () => _draft = _draft.copyWith(secondaryAccent: c)),
                ),
                _ColorRow(
                  label: 'Primary Text',
                  labelColor: shellTheme.primaryText,
                  selectedRingColor: shellTheme.primaryText,
                  unselectedRingColor: shellTheme.borderColor,
                  current: _draft.primaryText,
                  swatches: _paletteSwatches,
                  onPick: (c) =>
                      setState(() => _draft = _draft.copyWith(primaryText: c)),
                ),
                _ColorRow(
                  label: 'Secondary Text',
                  labelColor: shellTheme.primaryText,
                  selectedRingColor: shellTheme.primaryText,
                  unselectedRingColor: shellTheme.borderColor,
                  current: _draft.secondaryText,
                  swatches: _paletteSwatches,
                  onPick: (c) => setState(
                      () => _draft = _draft.copyWith(secondaryText: c)),
                ),

                const SizedBox(height: 16),
                Text(
                  'Heading Typography',
                  style: textTheme.labelLarge?.copyWith(
                    color: shellTheme.primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _draft.fontFamilyHeading,
                  dropdownColor: shellTheme.cardBg,
                  style: TextStyle(color: shellTheme.primaryText, fontSize: 15),
                  iconEnabledColor: shellTheme.primaryText,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: shellTheme.cardBg,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'serif', child: Text('Serif (Editorial)')),
                    DropdownMenuItem(
                        value: 'sans-serif',
                        child: Text('Sans-Serif (Clean)')),
                    DropdownMenuItem(
                        value: 'cursive',
                        child: Text('Handwritten (Journal)')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(
                          () => _draft = _draft.copyWith(fontFamilyHeading: v));
                    }
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  'Body Typography',
                  style: textTheme.labelLarge?.copyWith(
                    color: shellTheme.primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _draft.fontFamilyBody,
                  dropdownColor: shellTheme.cardBg,
                  style: TextStyle(color: shellTheme.primaryText, fontSize: 15),
                  iconEnabledColor: shellTheme.primaryText,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: shellTheme.cardBg,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'sans-serif',
                        child: Text('Sans-Serif (Readable)')),
                    DropdownMenuItem(
                        value: 'serif', child: Text('Serif (Bookish)')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(
                          () => _draft = _draft.copyWith(fontFamilyBody: v));
                    }
                  },
                ),

                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickBackgroundImage,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: shellTheme.primaryText,
                          side: BorderSide(color: shellTheme.borderColor),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.wallpaper_rounded, size: 18),
                        label: const Text('Background Image'),
                      ),
                    ),
                    if (_draft.backgroundImagePath != null) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Remove background image',
                        color: shellTheme.primaryText,
                        onPressed: () => setState(
                          () => _draft =
                              _draft.copyWith(clearBackgroundImage: true),
                        ),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ],
                ),
                if (_draft.backgroundImagePath != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Background Opacity (${(_draft.backgroundOpacity * 100).round()}%)',
                    style: textTheme.labelLarge?.copyWith(
                      color: shellTheme.primaryText,
                    ),
                  ),
                  Slider(
                    value: _draft.backgroundOpacity.clamp(0.05, 0.85),
                    min: 0.05,
                    max: 0.85,
                    activeColor: saveBg,
                    onChanged: (v) => setState(
                        () => _draft = _draft.copyWith(backgroundOpacity: v)),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ColorRow extends StatelessWidget {
  const _ColorRow({
    required this.label,
    required this.labelColor,
    required this.selectedRingColor,
    required this.unselectedRingColor,
    required this.current,
    required this.swatches,
    required this.onPick,
  });

  final String label;
  final Color labelColor;
  final Color selectedRingColor;
  final Color unselectedRingColor;
  final Color current;
  final List<Color> swatches;
  final ValueChanged<Color> onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: labelColor,
                ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: swatches.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = swatches[i];
                final selected = c.toARGB32() == current.toARGB32();
                return GestureDetector(
                  onTap: () => onPick(c),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color:
                            selected ? selectedRingColor : unselectedRingColor,
                        width: selected ? 2.5 : 1.2,
                      ),
                    ),
                    child: selected
                        ? Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: MarginaliaThemeData.bestInkFor(c),
                          )
                        : null,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
