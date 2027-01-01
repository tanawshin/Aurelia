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
    Color(0xFFEDE8DC),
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
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _draft.primaryBg,
      appBar: AppBar(
        backgroundColor: _draft.primaryBg,
        foregroundColor: _draft.primaryText,
        title: const Text('Theme Studio'),
        actions: [
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(backgroundColor: _draft.primaryAccent),
            child: const Text('Save'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ThemedBackgroundSurface(
        theme: _draft,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Live Preview Card
            PaperCard(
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
                ],
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _nameController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Theme Name'),
            ),
            const SizedBox(height: 12),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Dark Mode'),
              value: _draft.isDark,
              onChanged: (v) => setState(() => _draft = _draft.copyWith(isDark: v)),
            ),

            _ColorRow(
              label: 'Primary Background',
              current: _draft.primaryBg,
              swatches: _paletteSwatches,
              onPick: (c) => setState(() => _draft = _draft.copyWith(primaryBg: c)),
            ),
            _ColorRow(
              label: 'Card Background',
              current: _draft.cardBg,
              swatches: _paletteSwatches,
              onPick: (c) => setState(() => _draft = _draft.copyWith(cardBg: c)),
            ),
            _ColorRow(
              label: 'Primary Accent',
              current: _draft.primaryAccent,
              swatches: _paletteSwatches,
              onPick: (c) => setState(() => _draft = _draft.copyWith(primaryAccent: c)),
            ),
            _ColorRow(
              label: 'Secondary Accent',
              current: _draft.secondaryAccent,
              swatches: _paletteSwatches,
              onPick: (c) => setState(() => _draft = _draft.copyWith(secondaryAccent: c)),
            ),
            _ColorRow(
              label: 'Primary Text',
              current: _draft.primaryText,
              swatches: _paletteSwatches,
              onPick: (c) => setState(() => _draft = _draft.copyWith(primaryText: c)),
            ),

            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _draft.fontFamilyHeading,
              decoration: const InputDecoration(labelText: 'Heading Typography'),
              items: const [
                DropdownMenuItem(value: 'serif', child: Text('Serif (Editorial)')),
                DropdownMenuItem(value: 'sans-serif', child: Text('Sans-Serif (Clean)')),
                DropdownMenuItem(value: 'cursive', child: Text('Handwritten (Journal)')),
              ],
              onChanged: (v) {
                if (v != null) {
                  setState(() => _draft = _draft.copyWith(fontFamilyHeading: v));
                }
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _draft.fontFamilyBody,
              decoration: const InputDecoration(labelText: 'Body Typography'),
              items: const [
                DropdownMenuItem(value: 'sans-serif', child: Text('Sans-Serif (Readable)')),
                DropdownMenuItem(value: 'serif', child: Text('Serif (Bookish)')),
              ],
              onChanged: (v) {
                if (v != null) {
                  setState(() => _draft = _draft.copyWith(fontFamilyBody: v));
                }
              },
            ),

            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickBackgroundImage,
                    icon: const Icon(Icons.wallpaper_rounded, size: 18),
                    label: const Text('Background Image'),
                  ),
                ),
                if (_draft.backgroundImagePath != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Remove background image',
                    onPressed: () => setState(
                      () => _draft = _draft.copyWith(clearBackgroundImage: true),
                    ),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ],
            ),
            if (_draft.backgroundImagePath != null) ...[
              const SizedBox(height: 8),
              Text(
                'Background Opacity (${(_draft.backgroundOpacity * 100).round()}%)',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              Slider(
                value: _draft.backgroundOpacity.clamp(0.05, 0.85),
                min: 0.05,
                max: 0.85,
                onChanged: (v) =>
                    setState(() => _draft = _draft.copyWith(backgroundOpacity: v)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ColorRow extends StatelessWidget {
  const _ColorRow({
    required this.label,
    required this.current,
    required this.swatches,
    required this.onPick,
  });

  final String label;
  final Color current;
  final List<Color> swatches;
  final ValueChanged<Color> onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          SizedBox(
            height: 34,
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
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? Colors.black87 : Colors.black26,
                        width: selected ? 2.5 : 1,
                      ),
                    ),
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
