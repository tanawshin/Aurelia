import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:marginalia/core/fonts/font_picker_sheet.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/attachments/data/attachments_repository.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';
import 'package:marginalia/features/journal/data/note_customization_repository.dart';
import 'package:marginalia/features/wallpaper/data/wallpaper_project_repository.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/grid_alignment_engine.dart';
import 'package:marginalia/features/wallpaper/domain/note_to_composition_converter.dart';
import 'package:marginalia/features/wallpaper/domain/studio_controller.dart';
import 'package:marginalia/features/wallpaper/domain/studio_presets.dart';
import 'package:marginalia/features/wallpaper/presentation/composition_canvas_widget.dart';
import 'package:marginalia/features/wallpaper/presentation/wallpaper_preview_screen.dart';
import 'package:uuid/uuid.dart';

/// Full-screen Story-inspired Wallpaper & Visual Composition Studio.
/// Supports three entry modes:
/// 1. [noteId] — converts an existing Aurelia note into independently editable layers.
/// 2. [projectId] — reopens a saved editable wallpaper project.
/// 3. [initialComposition] — opens a blank canvas, photo, collage, or template.
class WallpaperEditorScreen extends ConsumerStatefulWidget {
  const WallpaperEditorScreen({
    super.key,
    this.noteId,
    this.projectId,
    this.initialComposition,
  });

  final String? noteId;
  final String? projectId;
  final WallpaperComposition? initialComposition;

  @override
  ConsumerState<WallpaperEditorScreen> createState() => _WallpaperEditorScreenState();
}

class _WallpaperEditorScreenState extends ConsumerState<WallpaperEditorScreen> {
  final _picker = ImagePicker();
  StudioController? _controller;
  bool _loading = true;

  static const _swatches = <int>[
    0xFFF7F4EA, 0xFFFFFDF6, 0xFFEEEBDD, 0xFF1A201B, 0xFF273028, 0xFF262624,
    0xFF829477, 0xFFA8B79A, 0xFFD9A6A0, 0xFF8B7058, 0xFF7B4B3A, 0xFF403E34,
    0xFFEDE8DC, 0xFFF3EBDC, 0xFF000000, 0xFFFFFFFF,
  ];

  @override
  void initState() {
    super.initState();
    _initStudio();
  }

  Future<void> _initStudio() async {
    WallpaperComposition comp;
    if (widget.initialComposition != null) {
      comp = widget.initialComposition!;
    } else if (widget.projectId != null) {
      final saved = await ref
          .read(wallpaperProjectRepositoryProvider)
          .getProjectById(widget.projectId!);
      comp = saved != null
          ? WallpaperComposition.fromJsonString(saved.compositionJson)
          : WallpaperComposition(id: const Uuid().v4(), name: 'Untitled Wallpaper');
    } else if (widget.noteId != null) {
      final note = await ref.read(journalRepositoryProvider).getNoteById(widget.noteId!);
      final app = await ref
          .read(noteCustomizationRepositoryProvider)
          .getAppearance(widget.noteId!);
      final typo = await ref
          .read(noteCustomizationRepositoryProvider)
          .getTypography(widget.noteId!);
      comp = note != null
          ? NoteToCompositionConverter.convert(
              note: note,
              appearance: app,
              typography: typo,
            )
          : WallpaperComposition(id: const Uuid().v4(), name: 'Untitled Wallpaper');
    } else {
      comp = WallpaperComposition(id: const Uuid().v4(), name: 'Untitled Wallpaper');
    }

    if (mounted) {
      setState(() {
        _controller = StudioController(comp);
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _saveProject() async {
    final c = _controller;
    if (c == null) return;
    await ref.read(wallpaperProjectRepositoryProvider).saveProject(c.composition);
    c.markSaved();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Editable project saved locally')),
      );
    }
  }

  Future<bool> _confirmLeaveIfUnsaved() async {
    final c = _controller;
    if (c == null || !c.hasUnsavedChanges) return true;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Unsaved Wallpaper Changes'),
        content: const Text('Save this composition as an editable project before leaving?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, 'discard'), child: const Text('Discard')),
          FilledButton(onPressed: () => Navigator.pop(ctx, 'save'), child: const Text('Save')),
        ],
      ),
    );
    if (choice == 'save') {
      await _saveProject();
      return true;
    }
    return choice == 'discard';
  }

  Future<void> _editTextDialog(CanvasElement el) async {
    final ctrl = TextEditingController(text: el.text);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Text'),
        content: TextField(
          controller: ctrl,
          maxLines: 5,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Write your text…'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Apply')),
        ],
      ),
    );
    if (ok == true) {
      _controller?.updateElement(el.copyWith(text: ctrl.text));
    }
  }

  Future<void> _addPhotoElement() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (picked == null) return;
    final stored = await ref
        .read(attachmentsRepositoryProvider)
        .storeCustomImage(File(picked.path), prefix: 'studio_el');
    _controller?.addImageElement(stored);
  }

  Future<void> _fillCollageSlot(CollageSlot slot) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (picked == null) return;
    final stored = await ref
        .read(attachmentsRepositoryProvider)
        .storeCustomImage(File(picked.path), prefix: 'collage');
    _controller?.updateLayoutSlotImage(slot.id, stored);
  }

  void _openPreview() {
    final c = _controller;
    if (c == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WallpaperPreviewScreen(composition: c.composition),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).activeTheme;

    if (_loading || _controller == null) {
      return Scaffold(
        backgroundColor: theme.primaryBg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final c = _controller!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final canLeave = await _confirmLeaveIfUnsaved();
        if (canLeave && context.mounted) Navigator.pop(context);
      },
      child: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final sel = c.selectedElement;
          final ratio = c.composition.resolvedAspectRatio(MediaQuery.sizeOf(context));

          return Scaffold(
            backgroundColor: const Color(0xFF151815),
            appBar: AppBar(
              backgroundColor: const Color(0xFF1D221D),
              foregroundColor: const Color(0xFFEDE8DC),
              title: Text(
                c.hasUnsavedChanges ? '${c.composition.name} •' : c.composition.name,
                style: const TextStyle(fontSize: 15),
              ),
              actions: [
                IconButton(
                  tooltip: 'Undo',
                  onPressed: c.canUndo ? c.undo : null,
                  icon: const Icon(Icons.undo_rounded, size: 20),
                ),
                IconButton(
                  tooltip: 'Redo',
                  onPressed: c.canRedo ? c.redo : null,
                  icon: const Icon(Icons.redo_rounded, size: 20),
                ),
                IconButton(
                  tooltip: 'Toggle Safe-Area Guides',
                  onPressed: c.toggleSafeAreaGuides,
                  icon: Icon(
                    Icons.grid_goldenratio_rounded,
                    size: 20,
                    color: c.showSafeAreaGuides ? const Color(0xFFA8B79A) : null,
                  ),
                ),
                IconButton(
                  tooltip: 'Save Project',
                  onPressed: _saveProject,
                  icon: const Icon(Icons.bookmark_add_outlined, size: 20),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilledButton(
                    onPressed: _openPreview,
                    child: const Text('Preview'),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                if (c.showSafeAreaGuides && c.hasSafeAreaWarning)
                  Container(
                    width: double.infinity,
                    color: Colors.amber.shade900,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: const Text(
                      'Tip: Some text sits in the lock-screen clock or dock zone.',
                      style: TextStyle(color: Colors.white, fontSize: 11),
                      textAlign: TextAlign.center,
                    ),
                  ),

                // Central Full-Screen Vertical Canvas
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: AspectRatio(
                        aspectRatio: ratio,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(blurRadius: 20, color: Colors.black54),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: CompositionCanvasWidget(
                            composition: c.composition,
                            interactive: true,
                            controller: c,
                            onTapSlot: _fillCollageSlot,
                            onDoubleTapText: _editTextDialog,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Contextual Selected-Element Bar OR Drawing Bar
                if (c.isDrawingMode)
                  _buildDrawingToolbar(c)
                else if (sel != null)
                  _buildSelectionToolbar(c, sel, theme),

                // Bottom Creative Bar
                Container(
                  height: 64,
                  color: const Color(0xFF1D221D),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    children: [
                      _ToolButton(
                        icon: Icons.text_fields_rounded,
                        label: 'Text',
                        onTap: () => c.addTextElement(),
                      ),
                      _ToolButton(
                        icon: Icons.add_photo_alternate_outlined,
                        label: 'Photo',
                        onTap: _addPhotoElement,
                      ),
                      _ToolButton(
                        icon: Icons.auto_awesome_outlined,
                        label: 'Stickers',
                        onTap: () => _showStickersSheet(c),
                      ),
                      _ToolButton(
                        icon: Icons.category_outlined,
                        label: 'Shapes',
                        onTap: () => _showShapesSheet(c),
                      ),
                      _ToolButton(
                        icon: Icons.brush_outlined,
                        label: 'Draw',
                        active: c.isDrawingMode,
                        onTap: () => c.setDrawingMode(!c.isDrawingMode),
                      ),
                      _ToolButton(
                        icon: Icons.grid_view_rounded,
                        label: 'Layouts',
                        onTap: () => _showLayoutsSheet(c),
                      ),
                      _ToolButton(
                        icon: Icons.style_outlined,
                        label: 'Templates',
                        onTap: () => _showTemplatesSheet(c),
                      ),
                      _ToolButton(
                        icon: Icons.wallpaper_rounded,
                        label: 'Background',
                        onTap: () => _showBackgroundSheet(c),
                      ),
                      _ToolButton(
                        icon: Icons.grid_4x4_rounded,
                        label: 'Grid',
                        active: c.gridSettings.visible,
                        onTap: () => _showGridSheet(c),
                      ),
                      _ToolButton(
                        icon: Icons.align_horizontal_center_rounded,
                        label: 'Align',
                        onTap: () => _showAlignSheet(c),
                      ),
                      _ToolButton(
                        icon: Icons.aspect_ratio_rounded,
                        label: 'Size',
                        onTap: () => _showAspectSheet(c),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDrawingToolbar(StudioController c) {
    return Container(
      height: 50,
      color: const Color(0xFF262D26),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('Pen'),
            selected: !c.isEraserMode && !c.isHighlighterMode,
            onSelected: (_) {
              c.isEraserMode = false;
              c.isHighlighterMode = false;
              setState(() {});
            },
          ),
          const SizedBox(width: 6),
          ChoiceChip(
            label: const Text('Highlight'),
            selected: !c.isEraserMode && c.isHighlighterMode,
            onSelected: (_) {
              c.isEraserMode = false;
              c.isHighlighterMode = true;
              setState(() {});
            },
          ),
          const SizedBox(width: 6),
          ChoiceChip(
            label: const Text('Eraser'),
            selected: c.isEraserMode,
            onSelected: (_) {
              c.isEraserMode = true;
              setState(() {});
            },
          ),
          const Spacer(),
          TextButton(
            onPressed: () => c.setDrawingMode(false),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionToolbar(StudioController c, CanvasElement sel, dynamic theme) {
    return Container(
      height: 52,
      color: const Color(0xFF262D26),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          if (sel.kind == ElementKind.text) ...[
            IconButton(
              tooltip: 'Edit text',
              color: Colors.white,
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: () => _editTextDialog(sel),
            ),
            IconButton(
              tooltip: 'Font',
              color: Colors.white,
              icon: const Icon(Icons.font_download_outlined, size: 20),
              onPressed: () async {
                final picked = await showAureliaFontPicker(
                  context: context,
                  theme: theme,
                  currentFontId: sel.fontId,
                  title: 'Element Font',
                );
                if (picked != null) {
                  c.updateElement(sel.copyWith(fontId: picked.id));
                }
              },
            ),
            IconButton(
              tooltip: 'Text Background Style',
              color: Colors.white,
              icon: const Icon(Icons.format_color_fill_rounded, size: 20),
              onPressed: () {
                final nextIdx =
                    (sel.textBgStyle.index + 1) % TextBgStyle.values.length;
                c.updateElement(
                  sel.copyWith(textBgStyle: TextBgStyle.values[nextIdx]),
                );
              },
            ),
            IconButton(
              tooltip: 'Toggle Shadow',
              color: sel.shadowEnabled ? const Color(0xFFA8B79A) : Colors.white,
              icon: const Icon(Icons.blur_on_rounded, size: 20),
              onPressed: () =>
                  c.updateElement(sel.copyWith(shadowEnabled: !sel.shadowEnabled)),
            ),
          ],
          IconButton(
            tooltip: 'Color',
            color: Colors.white,
            icon: const Icon(Icons.palette_outlined, size: 20),
            onPressed: () => _showColorPicker(
              current: sel.colorValue,
              onSelect: (col) => c.updateElement(sel.copyWith(colorValue: col)),
            ),
          ),
          IconButton(
            tooltip: 'Bring to Front',
            color: Colors.white,
            icon: const Icon(Icons.flip_to_front_rounded, size: 20),
            onPressed: c.bringSelectedToFront,
          ),
          IconButton(
            tooltip: 'Send to Back',
            color: Colors.white,
            icon: const Icon(Icons.flip_to_back_rounded, size: 20),
            onPressed: c.sendSelectedToBack,
          ),
          IconButton(
            tooltip: sel.locked ? 'Unlock' : 'Lock',
            color: sel.locked ? Colors.amber : Colors.white,
            icon: Icon(sel.locked ? Icons.lock_rounded : Icons.lock_open_rounded, size: 20),
            onPressed: c.toggleLockSelected,
          ),
          IconButton(
            tooltip: 'Duplicate',
            color: Colors.white,
            icon: const Icon(Icons.copy_rounded, size: 20),
            onPressed: c.duplicateSelected,
          ),
          IconButton(
            tooltip: 'Delete',
            color: Colors.redAccent.shade100,
            icon: const Icon(Icons.delete_outline_rounded, size: 20),
            onPressed: c.deleteSelected,
          ),
        ],
      ),
    );
  }

  void _showColorPicker({required int current, required ValueChanged<int> onSelect}) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _swatches.map((col) {
              return GestureDetector(
                onTap: () {
                  onSelect(col);
                  Navigator.pop(ctx);
                },
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Color(col),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: col == current ? Colors.teal : Colors.black26,
                      width: col == current ? 3 : 1,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _showStickersSheet(StudioController c) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: GridView.builder(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemCount: StudioPresets.stickers.length,
          itemBuilder: (_, i) {
            final s = StudioPresets.stickers[i];
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                c.addStickerElement(s.id);
                Navigator.pop(ctx);
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(s.symbol, style: const TextStyle(fontSize: 28)),
                  const SizedBox(height: 4),
                  Text(s.label, style: const TextStyle(fontSize: 11)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showShapesSheet(StudioController c) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: ShapeKind.values.map((kind) {
            return Padding(
              padding: const EdgeInsets.all(8),
              child: ActionChip(
                label: Text(kind.name),
                onPressed: () {
                  c.addShapeElement(kind);
                  Navigator.pop(ctx);
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showLayoutsSheet(StudioController c) {
    final layouts = StudioPresets.collageLayouts();
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              title: const Text('No Collage Layout'),
              onTap: () {
                c.setLayout(null);
                Navigator.pop(ctx);
              },
            ),
            ...layouts.map(
              (l) => ListTile(
                leading: const Icon(Icons.grid_view_rounded),
                title: Text(l.name),
                subtitle: Text('${l.slots.length} editable photo slots'),
                onTap: () {
                  c.setLayout(l);
                  Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTemplatesSheet(StudioController c) {
    final templates = StudioPresets.templates();
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: templates.length,
          itemBuilder: (_, i) {
            final t = templates[i];
            return ListTile(
              leading: CircleAvatar(backgroundColor: Color(t.background.colorValue)),
              title: Text(t.name),
              onTap: () {
                c.applyTemplate(t);
                Navigator.pop(ctx);
              },
            );
          },
        ),
      ),
    );
  }

  void _showBackgroundSheet(StudioController c) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        final picked = await _picker.pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 92,
                        );
                        if (picked == null) return;
                        final stored = await ref
                            .read(attachmentsRepositoryProvider)
                            .storeCustomImage(File(picked.path), prefix: 'wp_bg');
                        c.updateBackground(
                          c.composition.background.copyWith(
                            kind: BackgroundKind.image,
                            imagePath: stored,
                          ),
                        );
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Gallery Photo'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _showColorPicker(
                          current: c.composition.background.colorValue,
                          onSelect: (col) => c.updateBackground(
                            c.composition.background.copyWith(
                              kind: BackgroundKind.solid,
                              colorValue: col,
                              clearImage: true,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.color_lens_outlined),
                      label: const Text('Solid Color'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Blur'),
                  Expanded(
                    child: Slider(
                      value: c.composition.background.blur.clamp(0.0, 20.0),
                      min: 0,
                      max: 20,
                      onChanged: (v) => c.updateBackground(
                        c.composition.background.copyWith(blur: v),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Text('Overlay'),
                  Expanded(
                    child: Slider(
                      value: c.composition.background.overlayOpacity.clamp(0.0, 0.8),
                      min: 0,
                      max: 0.8,
                      onChanged: (v) => c.updateBackground(
                        c.composition.background.copyWith(overlayOpacity: v),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showGridSheet(StudioController c) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => ListenableBuilder(
        listenable: c,
        builder: (_, _) {
          final g = c.gridSettings;
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(16),
              children: [
                Text('Grid & Magnetic Snapping',
                    style: Theme.of(context).textTheme.titleMedium),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show Grid Overlay'),
                  subtitle: const Text('Editor only — never exported'),
                  value: g.visible,
                  onChanged: (v) => c.updateGridSettings(g.copyWith(visible: v)),
                ),
                Wrap(
                  spacing: 6,
                  children: GridType.values.map((t) {
                    return ChoiceChip(
                      label: Text(t.label),
                      selected: g.gridType == t,
                      onSelected: (_) =>
                          c.updateGridSettings(g.copyWith(gridType: t, visible: true)),
                    );
                  }).toList(),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Centre Lines'),
                  value: g.showCenterLines,
                  onChanged: (v) =>
                      c.updateGridSettings(g.copyWith(showCenterLines: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Margin Guides'),
                  value: g.showMarginGuides,
                  onChanged: (v) =>
                      c.updateGridSettings(g.copyWith(showMarginGuides: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Safe-Area Guides (Lock/Home)'),
                  value: g.showSafeAreaGuides,
                  onChanged: (v) =>
                      c.updateGridSettings(g.copyWith(showSafeAreaGuides: v)),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Snap to Centre'),
                  value: g.snapToCenter,
                  onChanged: (v) =>
                      c.updateGridSettings(g.copyWith(snapToCenter: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Snap to Elements & Equal Spacing'),
                  value: g.snapToElements,
                  onChanged: (v) =>
                      c.updateGridSettings(g.copyWith(snapToElements: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Snap to Grid'),
                  value: g.snapToGrid,
                  onChanged: (v) =>
                      c.updateGridSettings(g.copyWith(snapToGrid: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Snap to Canvas Edges'),
                  value: g.snapToCanvas,
                  onChanged: (v) =>
                      c.updateGridSettings(g.copyWith(snapToCanvas: v)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAlignSheet(StudioController c) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Precision Alignment',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(label: const Text('Align Left'), onPressed: () { c.alignLeft(); Navigator.pop(ctx); }),
                  ActionChip(label: const Text('Centre H'), onPressed: () { c.alignCenterH(); Navigator.pop(ctx); }),
                  ActionChip(label: const Text('Align Right'), onPressed: () { c.alignRight(); Navigator.pop(ctx); }),
                  ActionChip(label: const Text('Align Top'), onPressed: () { c.alignTop(); Navigator.pop(ctx); }),
                  ActionChip(label: const Text('Middle V'), onPressed: () { c.alignMiddleV(); Navigator.pop(ctx); }),
                  ActionChip(label: const Text('Align Bottom'), onPressed: () { c.alignBottom(); Navigator.pop(ctx); }),
                  ActionChip(label: const Text('Distribute V'), onPressed: () { c.distributeVertically(); Navigator.pop(ctx); }),
                  ActionChip(label: const Text('Distribute H'), onPressed: () { c.distributeHorizontally(); Navigator.pop(ctx); }),
                  ActionChip(label: const Text('Reset Position'), onPressed: () { c.resetSelectedPosition(); Navigator.pop(ctx); }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAspectSheet(StudioController c) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final preset in ['9:16', '9:19.5', '9:20', 'device'])
              ListTile(
                title: Text(preset == 'device' ? 'Device Screen Ratio' : preset),
                trailing: c.composition.aspectPreset == preset
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () {
                  c.setAspectPreset(preset);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? const Color(0xFFA8B79A) : const Color(0xFFEDE8DC);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(color: color, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
