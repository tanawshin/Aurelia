import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:marginalia/core/fonts/aurelia_fonts.dart';
import 'package:marginalia/core/fonts/font_picker_sheet.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/richtext/rich_text_document.dart';
import 'package:marginalia/core/richtext/rich_text_editing_controller.dart';
import 'package:marginalia/core/richtext/rich_text_format_bar.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/attachments/data/attachments_repository.dart';
import 'package:marginalia/features/connections/data/connections_repository.dart';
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
import 'package:marginalia/features/wallpaper/services/wallpaper_autosave_controller.dart';
import 'package:uuid/uuid.dart';

/// Full-screen Story-inspired Wallpaper & Visual Composition Studio with
/// faithful note preservation, 3-way scaling (font size, box width, element
/// scale), magnetic grid/snapping, multi-select & grouping, autosave & crash
/// recovery, and resolution-independent preview/export.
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
  ConsumerState<WallpaperEditorScreen> createState() =>
      _WallpaperEditorScreenState();
}

class _WallpaperEditorScreenState extends ConsumerState<WallpaperEditorScreen> {
  final _picker = ImagePicker();
  StudioController? _controller;
  WallpaperAutosaveController? _autosave;
  bool _loading = true;
  bool _recoveredDraft = false;

  static const _swatches = <int>[
    0xFFF7F4EA, 0xFFFFFDF6, 0xFFEEEBDD, 0xFF1A201B, 0xFF273028, 0xFF262624,
    0xFF829477, 0xFFA8B79A, 0xFFD9A6A0, 0xFF8B7058, 0xFF7B4B3A, 0xFF403E34,
    0xFFEDE8DC, 0xFFF3EBDC, 0xFF000000, 0xFFFFFFFF,
  ];

  static const _gradientPresets = <({String label, List<int> colors})>[
    (label: 'Ivory Parchment', colors: [0xFFF7F4EA, 0xFFE9E2CB]),
    (label: 'Botanical Sage', colors: [0xFFF7F4EA, 0xFFDCE5D3]),
    (label: 'Blush Cream', colors: [0xFFF7F4EA, 0xFFEED7D4]),
    (label: 'Forest Night', colors: [0xFF1A201B, 0xFF2E3B30]),
    (label: 'Vintage Library', colors: [0xFFF3EBDC, 0xFFD5C4A8]),
    (label: 'Midnight Sepia', colors: [0xFF1E1B18, 0xFF3E332B]),
  ];

  @override
  void initState() {
    super.initState();
    _initStudio();
  }

  Future<void> _initStudio() async {
    final storage = ref.read(storageProvider);
    final projectRepo = ref.read(wallpaperProjectRepositoryProvider);
    final activeTheme = ref.read(themeProvider).activeTheme;

    WallpaperComposition comp;
    bool recovered = false;

    if (widget.initialComposition != null) {
      comp = widget.initialComposition!;
    } else if (widget.projectId != null) {
      final saved = await projectRepo.getProjectById(widget.projectId!);
      final draft = await WallpaperAutosaveController.recoverDraftIfNewer(
        projectId: widget.projectId!,
        storage: storage,
        persistedUpdatedAt: saved?.updatedAt,
      );
      if (draft != null) {
        comp = draft;
        recovered = true;
      } else {
        comp = saved != null
            ? WallpaperComposition.fromJsonString(saved.compositionJson)
            : WallpaperComposition(id: const Uuid().v4(), name: 'Untitled Wallpaper');
      }
    } else if (widget.noteId != null) {
      final note =
          await ref.read(journalRepositoryProvider).getNoteById(widget.noteId!);
      final app = await ref
          .read(noteCustomizationRepositoryProvider)
          .getAppearance(widget.noteId!);
      final typo = await ref
          .read(noteCustomizationRepositoryProvider)
          .getTypography(widget.noteId!);
      final attachments = await ref
          .read(attachmentsRepositoryProvider)
          .watchAttachmentsForNote(widget.noteId!)
          .first;
      final annotations = await ref
          .read(connectionsRepositoryProvider)
          .watchAnnotationsForNote(widget.noteId!)
          .first;
      comp = note != null
          ? NoteToCompositionConverter.convert(
              note: note,
              appearance: app,
              typography: typo,
              theme: activeTheme,
              attachments: attachments,
              annotations: annotations,
            )
          : WallpaperComposition(id: const Uuid().v4(), name: 'Untitled Wallpaper');
    } else {
      comp = WallpaperComposition(id: const Uuid().v4(), name: 'Untitled Wallpaper');
    }

    if (comp.sourceNoteId != null &&
        comp.sourceNoteTitle == null &&
        comp.sourceNoteCreatedAtIso == null) {
      final src = await ref
          .read(journalRepositoryProvider)
          .getNoteById(comp.sourceNoteId!);
      if (src != null) {
        comp = comp.copyWith(
          sourceNoteTitle: src.title.trim(),
          sourceNoteCreatedAtIso: src.createdAt.toIso8601String(),
        );
      }
    }

    final studioCtrl = StudioController(comp);
    final autosaveCtrl = WallpaperAutosaveController(
      studioController: studioCtrl,
      repository: projectRepo,
      storage: storage,
    );

    if (mounted) {
      setState(() {
        _controller = studioCtrl;
        _autosave = autosaveCtrl;
        _recoveredDraft = recovered;
        _loading = false;
      });
      if (recovered) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Recovered unsaved wallpaper draft'),
                duration: Duration(seconds: 3),
              ),
            );
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _autosave?.dispose();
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
        const SnackBar(
          content: Text('Editable project saved locally'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _editTextDialog(CanvasElement el) async {
    final isNotePage = el.kind == ElementKind.notePage;
    final theme = ref.read(themeProvider).activeTheme;
    final font = AureliaFonts.byId(el.fontId);

    final RichTextDocument initialDoc;
    if (isNotePage) {
      final data = el.notePageData;
      if (data != null && data.richSpans.isNotEmpty) {
        initialDoc = RichTextDocument(
          plainText: data.body,
          spans: data.richSpans,
        );
      } else {
        initialDoc = RichTextDocument.fromMarkup(data?.body ?? el.text);
      }
    } else if (el.richSpans.isNotEmpty) {
      initialDoc = RichTextDocument(plainText: el.text, spans: el.richSpans);
    } else if (el.parseRichText) {
      initialDoc = RichTextDocument.fromMarkup(el.text);
    } else {
      initialDoc = RichTextDocument(plainText: el.text);
    }

    final ctrl = RichTextEditingController(initialDocument: initialDoc);
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            isNotePage ? 'Edit & Format Note Body' : 'Edit & Format Text',
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 40,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: theme.secondaryBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: theme.borderColor),
                  ),
                  child: ListenableBuilder(
                    listenable: ctrl,
                    builder: (_, _) => Row(
                      children: [
                        RichFormatToggleButton(
                          key: const Key('wp_rich_bold'),
                          icon: Icons.format_bold_rounded,
                          tooltip: 'Bold',
                          state: ctrl.boldState,
                          activeColor: theme.primaryAccent,
                          activeIconColor: theme.cardBg,
                          inactiveIconColor: theme.primaryText,
                          onTap: ctrl.toggleBold,
                        ),
                        RichFormatToggleButton(
                          key: const Key('wp_rich_italic'),
                          icon: Icons.format_italic_rounded,
                          tooltip: 'Italic',
                          state: ctrl.italicState,
                          activeColor: theme.primaryAccent,
                          activeIconColor: theme.cardBg,
                          inactiveIconColor: theme.primaryText,
                          onTap: ctrl.toggleItalic,
                        ),
                        const VerticalDivider(indent: 8, endIndent: 8),
                        Tooltip(
                          message: 'Undo',
                          child: InkWell(
                            key: const Key('wp_rich_undo'),
                            canRequestFocus: false,
                            borderRadius: BorderRadius.circular(8),
                            onTap: ctrl.canUndo ? ctrl.undo : null,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: Icon(
                                Icons.undo_rounded,
                                size: 19,
                                color: ctrl.canUndo
                                    ? theme.primaryText
                                    : theme.secondaryText
                                        .withValues(alpha: 0.35),
                              ),
                            ),
                          ),
                        ),
                        Tooltip(
                          message: 'Redo',
                          child: InkWell(
                            key: const Key('wp_rich_redo'),
                            canRequestFocus: false,
                            borderRadius: BorderRadius.circular(8),
                            onTap: ctrl.canRedo ? ctrl.redo : null,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: Icon(
                                Icons.redo_rounded,
                                size: 19,
                                color: ctrl.canRedo
                                    ? theme.primaryText
                                    : theme.secondaryText
                                        .withValues(alpha: 0.35),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                TextField(
                  key: const Key('wp_rich_text_field'),
                  controller: ctrl,
                  maxLines: 6,
                  minLines: 3,
                  autofocus: true,
                  style: font.apply(
                    fontSize: 16.0,
                    color: theme.primaryText,
                    height: 1.45,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Select words to apply Bold or Italic…',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('wp_rich_apply'),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Apply'),
            ),
          ],
        ),
      );
      if (ok == true) {
        if (isNotePage && el.notePageData != null) {
          _controller?.updateElement(
            el.copyWith(
              notePageData: el.notePageData!.copyWith(
                body: ctrl.document.plainText,
                richSpans: ctrl.document.spans,
              ),
            ),
          );
        } else {
          _controller?.updateElement(
            el.copyWith(
              text: ctrl.document.plainText,
              richSpans: ctrl.document.spans,
              parseRichText: false,
            ),
          );
        }
      }
    } finally {
      ctrl.dispose();
    }
  }

  Future<void> _enterExactFontSize(StudioController c, CanvasElement sel) async {
    final ctrl = TextEditingController(text: sel.fontSize.toStringAsFixed(0));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Exact Font Size (pt)'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Font size (8 – 96 pt)',
            suffixText: 'pt',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final parsed = double.tryParse(ctrl.text.trim());
      if (parsed != null) {
        c.setFontSize(parsed);
      }
    }
  }

  Future<void> _addPhotoElement({ImageSource source = ImageSource.gallery}) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 90);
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

  Future<void> _openPreview() async {
    final c = _controller;
    if (c == null) return;
    await _autosave?.flushNow();
    if (!mounted) return;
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
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _autosave?.flushNow();
        }
      },
      child: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final sel = c.selectedElement;
          final selIds = c.selectedElementIds;
          final ratio =
              c.composition.resolvedAspectRatio(MediaQuery.sizeOf(context));

          return Scaffold(
            backgroundColor: const Color(0xFF151815),
            appBar: AppBar(
              backgroundColor: const Color(0xFF1D221D),
              foregroundColor: const Color(0xFFEDE8DC),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    c.composition.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14),
                  ),
                  if (_autosave != null)
                    ListenableBuilder(
                      listenable: _autosave!,
                      builder: (_, _) {
                        final statusText = _autosave!.statusLabel.isNotEmpty
                            ? _autosave!.statusLabel
                            : (_recoveredDraft ? 'Draft recovered' : '');
                        if (statusText.isEmpty) return const SizedBox.shrink();
                        return Text(
                          statusText,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFFA8B79A),
                          ),
                        );
                      },
                    ),
                ],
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
                  tooltip: c.isMultiSelectMode
                      ? 'Exit Multi-Select'
                      : 'Multi-Select Elements',
                  onPressed: c.toggleMultiSelectMode,
                  icon: Icon(
                    Icons.select_all_rounded,
                    size: 20,
                    color: c.isMultiSelectMode ? const Color(0xFFD9A6A0) : null,
                  ),
                ),
                if (c.composition.sourceNoteId != null)
                  IconButton(
                    key: const Key('editor_note_metadata_button'),
                    tooltip: 'Note Title & Date',
                    onPressed: () => _showNoteMetadataSheet(c),
                    icon: Icon(
                      Icons.article_outlined,
                      size: 20,
                      color: (c.composition.includeNoteTitle ||
                              c.composition.includeCreationDate)
                          ? const Color(0xFFA8B79A)
                          : null,
                    ),
                  ),
                if (c.canRestoreOriginal)
                  IconButton(
                    tooltip: 'Restore Original Note Appearance',
                    onPressed: c.restoreOriginalComposition,
                    icon: const Icon(Icons.settings_backup_restore_rounded,
                        size: 20),
                  ),
                IconButton(
                  tooltip: 'Save Project Now',
                  onPressed: _saveProject,
                  icon: const Icon(Icons.bookmark_add_outlined, size: 20),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF829477),
                    ),
                    onPressed: _openPreview,
                    child: const Text('Preview'),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                if (c.showSafeAreaGuides &&
                    c.hasSafeAreaWarningForRatio(ratio))
                  Container(
                    width: double.infinity,
                    color: Colors.amber.shade900,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: const Text(
                      'Tip: Some text sits in the lock-screen clock or dock zone.',
                      style: TextStyle(color: Colors.white, fontSize: 11),
                      textAlign: TextAlign.center,
                    ),
                  ),

                // Central Full-Screen Vertical Canvas (Canonical Coordinate Space)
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
                            aspectRatio: ratio,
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
                else if (selIds.isNotEmpty)
                  _buildSelectionToolbar(c, sel, selIds.length, theme, ratio),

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
                        onTap: () => _addPhotoElement(),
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
                        onTap: () => _showAlignSheet(c, ratio),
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

  Widget _buildSelectionToolbar(
    StudioController c,
    CanvasElement? sel,
    int selectedCount,
    dynamic theme,
    double ratio,
  ) {
    final isMulti = selectedCount >= 2;
    final isTextLike = sel != null &&
        (sel.kind == ElementKind.text || sel.kind == ElementKind.notePage);

    return Container(
      height: 54,
      color: const Color(0xFF262D26),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: c.isGroupSelected
                    ? const Color(0xFFD9A6A0).withValues(alpha: 0.25)
                    : const Color(0xFF829477).withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                c.selectionSummaryLabel,
                style: const TextStyle(
                  color: Color(0xFFEDE8DC),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (isMulti) ...[
            if (!c.isGroupSelected)
              IconButton(
                tooltip: 'Group Selected',
                color: const Color(0xFFD9A6A0),
                icon: const Icon(Icons.group_work_outlined, size: 20),
                onPressed: c.groupSelected,
              )
            else
              IconButton(
                tooltip: 'Ungroup',
                color: const Color(0xFFD9A6A0),
                icon: const Icon(Icons.workspaces_outline, size: 20),
                onPressed: c.ungroupSelected,
              ),
            IconButton(
              tooltip: 'Scale Group',
              color: Colors.white,
              icon: const Icon(Icons.zoom_out_map_rounded, size: 20),
              onPressed: () => _showGroupScaleSheet(c),
            ),
          ],
          if (!isMulti && isTextLike) ...[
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
              tooltip: 'Typography & Scaling',
              color: const Color(0xFFA8B79A),
              icon: const Icon(Icons.format_size_rounded, size: 20),
              onPressed: () => _showTypographyScalingSheet(c, sel),
            ),
            IconButton(
              tooltip: 'Color',
              color: Colors.white,
              icon: const Icon(Icons.palette_outlined, size: 20),
              onPressed: () => _showColorPicker(
                current: sel.colorValue,
                onSelect: (col) => c.updateElement(sel.copyWith(colorValue: col)),
              ),
            ),
          ],
          if (!isMulti && sel != null && sel.kind == ElementKind.notePage)
            IconButton(
              tooltip: 'Crop Page',
              color: Colors.white,
              icon: const Icon(Icons.crop_rounded, size: 20),
              onPressed: () => _showNoteCropSheet(c, sel),
            ),
          if (!isMulti && sel != null && sel.kind == ElementKind.image)
            IconButton(
              tooltip: 'Image Controls',
              color: Colors.white,
              icon: const Icon(Icons.tune_rounded, size: 20),
              onPressed: () => _showImageControlsSheet(c, sel),
            ),
          if (!isMulti && sel != null && !isTextLike)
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
            tooltip: 'Align & Distribute',
            color: Colors.white,
            icon: const Icon(Icons.align_horizontal_center_rounded, size: 20),
            onPressed: () => _showAlignSheet(c, ratio),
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
            tooltip: (sel?.locked ?? false) ? 'Unlock' : 'Lock',
            color: (sel?.locked ?? false) ? Colors.amber : Colors.white,
            icon: Icon(
              (sel?.locked ?? false) ? Icons.lock_rounded : Icons.lock_open_rounded,
              size: 20,
            ),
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

  /// Dedicated sheet separating the 3 scaling operations:
  /// 1. Font Size (`fontSize`) + exact numeric pt input
  /// 2. Text-Box Width (`width`) — changes line wrapping only
  /// 3. Visual Element Scale (`scale`)
  void _showTypographyScalingSheet(StudioController c, CanvasElement initial) {
    final before = c.composition;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => ListenableBuilder(
        listenable: c,
        builder: (_, _) {
          final el = c.selectedElement ?? initial;
          final font = AureliaFonts.byId(el.fontId);
          return SafeArea(
            child: DraggableScrollableSheet(
              initialChildSize: 0.68,
              maxChildSize: 0.9,
              minChildSize: 0.4,
              expand: false,
              builder: (_, scroll) => ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Typography & Scaling',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: c.resetSelectedTypography,
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // 1. Font Size Scaling + Exact numeric entry
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '1. Font Size (${el.fontSize.toStringAsFixed(0)} pt)',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.edit_rounded, size: 14),
                        label: Text('${el.fontSize.toStringAsFixed(0)} pt'),
                        onPressed: () => _enterExactFontSize(c, el),
                      ),
                    ],
                  ),
                  Slider(
                    value: el.fontSize.clamp(8.0, 96.0),
                    min: 8,
                    max: 96,
                    onChanged: (v) => c.scaleFontSizeLive(el.id, v),
                  ),

                  // 2. Text-Box Resizing (changes wrapping only)
                  Text(
                    '2. Text-Box Width (${(el.width * 100).round()}%) — wraps lines only',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Slider(
                    value: el.width.clamp(0.14, 0.96),
                    min: 0.14,
                    max: 0.96,
                    onChanged: (v) => c.resizeTextBoxWidthLive(el.id, v),
                  ),

                  // 3. Visual Element Scale
                  Text(
                    '3. Element Scale (${el.scale.toStringAsFixed(2)}×) — scales entire box',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Slider(
                    value: el.scale.clamp(0.30, 3.0),
                    min: 0.30,
                    max: 3.0,
                    onChanged: (v) => c.scaleElementLive(el.id, v),
                  ),

                  const Divider(height: 20),

                  // Font style, weight & alignment
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        label: Text('Font: ${font.displayName}'),
                        onPressed: () async {
                          final picked = await showAureliaFontPicker(
                            context: context,
                            theme: ref.read(themeProvider).activeTheme,
                            currentFontId: el.fontId,
                          );
                          if (picked != null) {
                            c.updateElement(el.copyWith(fontId: picked.id));
                          }
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Bold'),
                        selected: el.fontWeight >= 600,
                        onSelected: (v) =>
                            c.updateElement(el.copyWith(fontWeight: v ? 700 : 400)),
                      ),
                      ChoiceChip(
                        label: const Text('Italic'),
                        selected: el.italic,
                        onSelected: (v) =>
                            c.updateElement(el.copyWith(italic: v)),
                      ),
                      ChoiceChip(
                        label: const Text('Underline'),
                        selected: el.underline,
                        onSelected: (v) =>
                            c.updateElement(el.copyWith(underline: v)),
                      ),
                      ChoiceChip(
                        label: const Text('Shadow'),
                        selected: el.shadowEnabled,
                        onSelected: (v) =>
                            c.updateElement(el.copyWith(shadowEnabled: v)),
                      ),
                      ActionChip(
                        key: const Key('wp_format_selection_chip'),
                        avatar: const Icon(Icons.format_bold_rounded, size: 16),
                        label: const Text('Format Selection'),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _editTextDialog(el);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final a in ['left', 'center', 'right'])
                        ChoiceChip(
                          label: Text(a[0].toUpperCase() + a.substring(1)),
                          selected: el.textAlign == a,
                          onSelected: (_) =>
                              c.updateElement(el.copyWith(textAlign: a)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('Line Spacing (${el.lineSpacing.toStringAsFixed(2)})'),
                  Slider(
                    value: el.lineSpacing.clamp(1.0, 2.5),
                    min: 1.0,
                    max: 2.5,
                    onChanged: (v) => c.updateElement(
                      el.copyWith(lineSpacing: v),
                      recordHistory: false,
                    ),
                  ),
                  Text('Letter Spacing (${el.letterSpacing.toStringAsFixed(1)})'),
                  Slider(
                    value: el.letterSpacing.clamp(-1.0, 6.0),
                    min: -1.0,
                    max: 6.0,
                    onChanged: (v) => c.updateElement(
                      el.copyWith(letterSpacing: v),
                      recordHistory: false,
                    ),
                  ),
                  if (el.kind == ElementKind.text) ...[
                    Text('Outline Stroke (${el.strokeWidth.toStringAsFixed(1)})'),
                    Slider(
                      value: el.strokeWidth.clamp(0.0, 5.0),
                      min: 0.0,
                      max: 5.0,
                      onChanged: (v) => c.updateElement(
                        el.copyWith(strokeWidth: v),
                        recordHistory: false,
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      children: TextBgStyle.values.map((st) {
                        return ChoiceChip(
                          label: Text('BG: ${st.name}'),
                          selected: el.textBgStyle == st,
                          onSelected: (_) =>
                              c.updateElement(el.copyWith(textBgStyle: st)),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    ).whenComplete(() => c.endTransformGesture(before));
  }

  void _showGroupScaleSheet(StudioController c) {
    final before = c.composition;
    final snapshot = {for (final e in c.selectedElements) e.id: e};
    double factor = 1.0;

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, setLocal) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Scale ${c.selectionSummaryLabel} (${factor.toStringAsFixed(2)}×)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Slider(
                  value: factor,
                  min: 0.4,
                  max: 2.2,
                  onChanged: (v) {
                    setLocal(() => factor = v);
                    c.scaleSelectedGroupLive(v, snapshot);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() => c.endTransformGesture(before));
  }

  void _showNoteCropSheet(StudioController c, CanvasElement initial) {
    final before = c.composition;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => ListenableBuilder(
        listenable: c,
        builder: (_, _) {
          final el = c.selectedElement ?? initial;
          final data = el.notePageData ?? const NotePageElementData();
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Crop Original Note',
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      TextButton(
                        onPressed: () => c.updateElement(
                          el.copyWith(
                            notePageData: data.copyWith(
                              cropTopFraction: 0.0,
                              cropHeightFraction: 1.0,
                            ),
                          ),
                        ),
                        child: const Text('Full Page'),
                      ),
                    ],
                  ),
                  Text('Visible Height (${(data.cropHeightFraction * 100).round()}%)'),
                  Slider(
                    value: data.cropHeightFraction.clamp(0.2, 1.0),
                    min: 0.2,
                    max: 1.0,
                    onChanged: (v) => c.updateElement(
                      el.copyWith(
                        notePageData: data.copyWith(cropHeightFraction: v),
                      ),
                      recordHistory: false,
                    ),
                  ),
                  Text('Vertical Window Position (${(data.cropTopFraction * 100).round()}%)'),
                  Slider(
                    value: data.cropTopFraction.clamp(0.0, 1.0),
                    min: 0.0,
                    max: 1.0,
                    onChanged: (v) => c.updateElement(
                      el.copyWith(
                        notePageData: data.copyWith(cropTopFraction: v),
                      ),
                      recordHistory: false,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ).whenComplete(() => c.endTransformGesture(before));
  }

  void _showImageControlsSheet(StudioController c, CanvasElement initial) {
    final before = c.composition;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => ListenableBuilder(
        listenable: c,
        builder: (_, _) {
          final el = c.selectedElement ?? initial;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Image Controls',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text('Opacity (${(el.opacity * 100).round()}%)'),
                  Slider(
                    value: el.opacity.clamp(0.05, 1.0),
                    min: 0.05,
                    max: 1.0,
                    onChanged: (v) => c.updateElement(
                      el.copyWith(opacity: v),
                      recordHistory: false,
                    ),
                  ),
                  Text('Corner Radius (${el.borderRadius.round()})'),
                  Slider(
                    value: el.borderRadius.clamp(0.0, 60.0),
                    min: 0.0,
                    max: 60.0,
                    onChanged: (v) => c.updateElement(
                      el.copyWith(borderRadius: v),
                      recordHistory: false,
                    ),
                  ),
                  Text('Scale (${el.scale.toStringAsFixed(2)}×)'),
                  Slider(
                    value: el.scale.clamp(0.3, 3.0),
                    min: 0.3,
                    max: 3.0,
                    onChanged: (v) => c.scaleElementLive(el.id, v),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ).whenComplete(() => c.endTransformGesture(before));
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
              leading:
                  CircleAvatar(backgroundColor: Color(t.background.colorValue)),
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
      isScrollControlled: true,
      builder: (ctx) => ListenableBuilder(
        listenable: c,
        builder: (_, _) {
          final bg = c.composition.background;
          return SafeArea(
            child: DraggableScrollableSheet(
              initialChildSize: 0.62,
              maxChildSize: 0.9,
              minChildSize: 0.4,
              expand: false,
              builder: (_, scroll) => ListView(
                controller: scroll,
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Canvas Background',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: () async {
                            final picked = await _picker.pickImage(
                              source: ImageSource.gallery,
                              imageQuality: 92,
                            );
                            if (picked == null) return;
                            final stored = await ref
                                .read(attachmentsRepositoryProvider)
                                .storeCustomImage(File(picked.path),
                                    prefix: 'wp_bg');
                            c.updateBackground(bg.copyWith(
                              kind: BackgroundKind.image,
                              imagePath: stored,
                            ));
                          },
                          icon: const Icon(Icons.photo_library_outlined, size: 18),
                          label: const Text('Gallery'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await _picker.pickImage(
                              source: ImageSource.camera,
                              imageQuality: 92,
                            );
                            if (picked == null) return;
                            final stored = await ref
                                .read(attachmentsRepositoryProvider)
                                .storeCustomImage(File(picked.path),
                                    prefix: 'wp_bg');
                            c.updateBackground(bg.copyWith(
                              kind: BackgroundKind.image,
                              imagePath: stored,
                            ));
                          },
                          icon: const Icon(Icons.camera_alt_outlined, size: 18),
                          label: const Text('Camera'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        tooltip: 'Solid Color',
                        onPressed: () => _showColorPicker(
                          current: bg.colorValue,
                          onSelect: (col) => c.updateBackground(bg.copyWith(
                            kind: BackgroundKind.solid,
                            colorValue: col,
                            clearImage: true,
                          )),
                        ),
                        icon: const Icon(Icons.color_lens_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _gradientPresets.map((g) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            label: Text(g.label, style: const TextStyle(fontSize: 11)),
                            onPressed: () => c.updateBackground(bg.copyWith(
                              kind: BackgroundKind.gradient,
                              gradientColors: g.colors,
                              clearImage: true,
                            )),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  if (bg.kind == BackgroundKind.image) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      children: ['cover', 'contain', 'stretch', 'original']
                          .map((fit) => ChoiceChip(
                                label: Text(fit[0].toUpperCase() + fit.substring(1)),
                                selected: bg.fit == fit,
                                onSelected: (_) =>
                                    c.updateBackground(bg.copyWith(fit: fit)),
                              ))
                          .toList(),
                    ),
                    Text('Image Opacity (${(bg.opacity * 100).round()}%)'),
                    Slider(
                      value: bg.opacity.clamp(0.05, 1.0),
                      min: 0.05,
                      max: 1.0,
                      onChanged: (v) =>
                          c.updateBackground(bg.copyWith(opacity: v)),
                    ),
                    Text('Brightness'),
                    Slider(
                      value: bg.brightness.clamp(-0.4, 0.4),
                      min: -0.4,
                      max: 0.4,
                      onChanged: (v) =>
                          c.updateBackground(bg.copyWith(brightness: v)),
                    ),
                    Text('Contrast (${bg.contrast.toStringAsFixed(2)})'),
                    Slider(
                      value: bg.contrast.clamp(0.5, 1.8),
                      min: 0.5,
                      max: 1.8,
                      onChanged: (v) =>
                          c.updateBackground(bg.copyWith(contrast: v)),
                    ),
                    Text('Saturation (${bg.saturation.toStringAsFixed(2)})'),
                    Slider(
                      value: bg.saturation.clamp(0.0, 2.0),
                      min: 0.0,
                      max: 2.0,
                      onChanged: (v) =>
                          c.updateBackground(bg.copyWith(saturation: v)),
                    ),
                    Text('Blur (${bg.blur.toStringAsFixed(1)})'),
                    Slider(
                      value: bg.blur.clamp(0.0, 20.0),
                      min: 0.0,
                      max: 20.0,
                      onChanged: (v) =>
                          c.updateBackground(bg.copyWith(blur: v)),
                    ),
                    Text('Image Scale (${bg.scale.toStringAsFixed(2)}×)'),
                    Slider(
                      value: bg.scale.clamp(0.5, 2.5),
                      min: 0.5,
                      max: 2.5,
                      onChanged: (v) =>
                          c.updateBackground(bg.copyWith(scale: v)),
                    ),
                  ],
                  Text('Overlay Opacity (${(bg.overlayOpacity * 100).round()}%)'),
                  Slider(
                    value: bg.overlayOpacity.clamp(0.0, 0.8),
                    min: 0.0,
                    max: 0.8,
                    onChanged: (v) =>
                        c.updateBackground(bg.copyWith(overlayOpacity: v)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showGridSheet(StudioController c) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => ListenableBuilder(
        listenable: c,
        builder: (_, _) {
          final g = c.gridSettings;
          return SafeArea(
            child: DraggableScrollableSheet(
              initialChildSize: 0.72,
              maxChildSize: 0.92,
              minChildSize: 0.45,
              expand: false,
              builder: (_, scroll) => ListView(
                controller: scroll,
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
                    runSpacing: 6,
                    children: GridType.values.map((t) {
                      return ChoiceChip(
                        label: Text(t.label),
                        selected: g.gridType == t,
                        onSelected: (_) => c.updateGridSettings(
                          g.copyWith(gridType: t, visible: true),
                        ),
                      );
                    }).toList(),
                  ),
                  if (g.gridType == GridType.custom) ...[
                    const SizedBox(height: 8),
                    Text('Custom Divisions (${g.customDivisions}×${g.customDivisions})'),
                    Slider(
                      value: g.customDivisions.toDouble(),
                      min: 2,
                      max: 12,
                      divisions: 10,
                      onChanged: (v) => c.updateGridSettings(
                        g.copyWith(customDivisions: v.round(), visible: true),
                      ),
                    ),
                  ],
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Centre Lines'),
                    value: g.showCenterLines,
                    onChanged: (v) =>
                        c.updateGridSettings(g.copyWith(showCenterLines: v)),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Canvas Boundary Guides'),
                    value: g.showCanvasBoundaries,
                    onChanged: (v) => c.updateGridSettings(
                      g.copyWith(showCanvasBoundaries: v),
                    ),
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
                    title: const Text('Snap to Other Elements & Edges'),
                    value: g.snapToElements,
                    onChanged: (v) =>
                        c.updateGridSettings(g.copyWith(snapToElements: v)),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Snap to Equal Spacing'),
                    value: g.snapToEqualSpacing,
                    onChanged: (v) =>
                        c.updateGridSettings(g.copyWith(snapToEqualSpacing: v)),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Snap to Grid & Intersections'),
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
                  const SizedBox(height: 6),
                  Text(
                    'Position Snap Sensitivity (${(g.snapSensitivity * 1000).round()}‰)',
                  ),
                  Slider(
                    value: g.snapSensitivity.clamp(0.008, 0.045),
                    min: 0.008,
                    max: 0.045,
                    onChanged: (v) =>
                        c.updateGridSettings(g.copyWith(snapSensitivity: v)),
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Magnetic Rotation Snapping'),
                    subtitle: const Text('Snap to 0°, 45°, 90°, 135°, 180°…'),
                    value: g.snapToRotation,
                    onChanged: (v) =>
                        c.updateGridSettings(g.copyWith(snapToRotation: v)),
                  ),
                  if (g.snapToRotation) ...[
                    Text(
                      'Rotation Snap Sensitivity (±${g.rotationSnapThresholdDeg.round()}°)',
                    ),
                    Slider(
                      value: g.rotationSnapThresholdDeg.clamp(2.0, 12.0),
                      min: 2.0,
                      max: 12.0,
                      divisions: 10,
                      onChanged: (v) => c.updateGridSettings(
                        g.copyWith(rotationSnapThresholdDeg: v),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showNoteMetadataSheet(StudioController c) {
    final activeTheme = ref.read(themeProvider).activeTheme;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => ListenableBuilder(
        listenable: c,
        builder: (_, _) {
          final comp = c.composition;
          final hasTitle = c.hasSourceNoteTitle;
          final createdAt = comp.sourceNoteCreatedAt;
          final hasDate = createdAt != null;
          final formattedDate = hasDate
              ? NoteToCompositionConverter.formatCreationDate(createdAt)
              : 'Original creation date could not be retrieved';

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Optional Note Details',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Title and creation date are added as separate, independently editable text objects.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    key: const Key('editor_toggle_note_title'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Include Note Title'),
                    subtitle: Text(
                      hasTitle
                          ? comp.sourceNoteTitle!.trim()
                          : (comp.sourceNoteTitle == null
                              ? 'Original note title could not be retrieved'
                              : 'This note has no title'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    value: comp.includeNoteTitle,
                    onChanged: hasTitle
                        ? (v) {
                            c.setIncludeNoteTitle(
                              v,
                              colorValue: activeTheme.primaryText.toARGB32(),
                            );
                          }
                        : null,
                  ),
                  SwitchListTile(
                    key: const Key('editor_toggle_creation_date'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Include Creation Date'),
                    subtitle: Text(formattedDate),
                    value: comp.includeCreationDate,
                    onChanged: hasDate
                        ? (v) {
                            c.setIncludeCreationDate(
                              v,
                              colorValue: activeTheme.secondaryText.toARGB32(),
                            );
                          }
                        : null,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAlignSheet(StudioController c, double ratio) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Precision Alignment & Distribution',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    label: const Text('Align Left'),
                    onPressed: () {
                      c.alignLeft(aspectRatio: ratio);
                      Navigator.pop(ctx);
                    },
                  ),
                  ActionChip(
                    label: const Text('Centre H'),
                    onPressed: () {
                      c.alignCenterH();
                      Navigator.pop(ctx);
                    },
                  ),
                  ActionChip(
                    label: const Text('Align Right'),
                    onPressed: () {
                      c.alignRight(aspectRatio: ratio);
                      Navigator.pop(ctx);
                    },
                  ),
                  ActionChip(
                    label: const Text('Align Top'),
                    onPressed: () {
                      c.alignTop(aspectRatio: ratio);
                      Navigator.pop(ctx);
                    },
                  ),
                  ActionChip(
                    label: const Text('Middle V'),
                    onPressed: () {
                      c.alignMiddleV();
                      Navigator.pop(ctx);
                    },
                  ),
                  ActionChip(
                    label: const Text('Align Bottom'),
                    onPressed: () {
                      c.alignBottom(aspectRatio: ratio);
                      Navigator.pop(ctx);
                    },
                  ),
                  ActionChip(
                    label: const Text('Distribute V'),
                    onPressed: () {
                      c.distributeVertically();
                      Navigator.pop(ctx);
                    },
                  ),
                  ActionChip(
                    label: const Text('Distribute H'),
                    onPressed: () {
                      c.distributeHorizontally();
                      Navigator.pop(ctx);
                    },
                  ),
                  ActionChip(
                    label: const Text('Equalise Gap V'),
                    onPressed: () {
                      c.equaliseVerticalSpacing(aspectRatio: ratio);
                      Navigator.pop(ctx);
                    },
                  ),
                  ActionChip(
                    label: const Text('Equalise Gap H'),
                    onPressed: () {
                      c.equaliseHorizontalSpacing(aspectRatio: ratio);
                      Navigator.pop(ctx);
                    },
                  ),
                  if (c.selectedElementIds.length >= 2 && !c.isGroupSelected)
                    ActionChip(
                      label: const Text('Group'),
                      onPressed: () {
                        c.groupSelected();
                        Navigator.pop(ctx);
                      },
                    ),
                  if (c.isGroupSelected)
                    ActionChip(
                      label: const Text('Ungroup'),
                      onPressed: () {
                        c.ungroupSelected();
                        Navigator.pop(ctx);
                      },
                    ),
                  ActionChip(
                    label: const Text('Reset Position'),
                    onPressed: () {
                      c.resetSelectedPosition();
                      Navigator.pop(ctx);
                    },
                  ),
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
