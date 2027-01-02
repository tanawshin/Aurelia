import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:marginalia/core/autosave/autosave_controller.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/fonts/aurelia_fonts.dart';
import 'package:marginalia/core/richtext/rich_text_editing_controller.dart';
import 'package:marginalia/core/richtext/rich_text_format_bar.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/attachments/data/attachments_repository.dart';
import 'package:marginalia/features/connections/data/connections_repository.dart';
import 'package:marginalia/features/echoes/data/echoes_repository.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';
import 'package:marginalia/features/journal/data/note_customization_repository.dart';
import 'package:marginalia/features/journal/presentation/note_background_widgets.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key, required this.noteId});

  final String noteId;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = RichTextEditingController();
  final _scrollController = ScrollController();
  final _imagePicker = ImagePicker();

  AutosaveController? _autosave;
  Note? _note;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  Future<void> _loadNote() async {
    final repo = ref.read(journalRepositoryProvider);
    final note = await repo.getNoteById(widget.noteId);
    if (note == null) {
      if (mounted) context.pop();
      return;
    }

    await repo.markOpened(note.id);

    final controller = AutosaveController(
      noteId: note.id,
      repository: repo,
    );

    final initial = await controller.initialize(
      persistedTitle: note.title,
      persistedContent: note.content,
      persistedCursor: note.cursorOffset,
      persistedScroll: note.scrollOffset,
      persistedUpdatedAt: note.updatedAt,
    );

    _titleController.text = initial.title;
    _contentController.loadFromMarkup(
      initial.content,
      cursorOffset: initial.cursor,
    );

    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);

    if (mounted) {
      setState(() {
        _note = note;
        _autosave = controller;
        _loading = false;
      });
      if (initial.scroll > 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.jumpTo(
              initial.scroll.clamp(0.0, _scrollController.position.maxScrollExtent),
            );
          }
        });
      }
    }
  }

  void _onTextChanged() {
    final cursor = _contentController.selection.baseOffset;
    final scroll = _scrollController.hasClients ? _scrollController.offset : 0.0;
    _autosave?.onChanged(
      title: _titleController.text,
      content: _contentController.toStorageMarkup(),
      cursorOffset: cursor < 0 ? 0 : cursor,
      scrollOffset: scroll,
    );
  }

  @override
  void dispose() {
    _titleController.removeListener(_onTextChanged);
    _contentController.removeListener(_onTextChanged);
    _autosave?.dispose();
    _titleController.dispose();
    _contentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _insertFormatting(String prefix) {
    _contentController.insertBlockPrefix(prefix);
  }

  Future<void> _attachImage(ImageSource source) async {
    final picked = await _imagePicker.pickImage(source: source, imageQuality: 90);
    if (picked == null) return;
    await ref.read(attachmentsRepositoryProvider).attachFileToNote(
          noteId: widget.noteId,
          sourceFile: File(picked.path),
        );
  }

  Future<void> _pickCoverImage() async {
    final picked = await _imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    final storedPath = await ref
        .read(attachmentsRepositoryProvider)
        .storeCustomImage(File(picked.path), prefix: 'cover');
    await ref.read(journalRepositoryProvider).updateCoverImage(widget.noteId, storedPath);
    final refreshed = await ref.read(journalRepositoryProvider).getNoteById(widget.noteId);
    if (mounted) setState(() => _note = refreshed);
  }

  Future<void> _showAddAnnotationDialog() async {
    final quoteCtrl = TextEditingController();
    final commentCtrl = TextEditingController();
    final sel = _contentController.selection;
    if (sel.isValid && !sel.isCollapsed) {
      quoteCtrl.text = _contentController.text.substring(sel.start, sel.end);
    }

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Marginal Annotation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: quoteCtrl,
              decoration: const InputDecoration(
                labelText: 'Quoted passage (optional)',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: commentCtrl,
              decoration: const InputDecoration(labelText: 'Annotation'),
              maxLines: 3,
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
        ],
      ),
    );

    if (saved == true && commentCtrl.text.trim().isNotEmpty) {
      await ref.read(connectionsRepositoryProvider).addAnnotation(
            noteId: widget.noteId,
            quoteText: quoteCtrl.text.trim(),
            commentText: commentCtrl.text.trim(),
          );
    }
  }

  Future<void> _showLinkNoteDialog() async {
    final allNotes = await ref.read(journalRepositoryProvider).watchAllNotes().first;
    final candidates = allNotes.where((n) => n.id != widget.noteId).toList();
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Connect to another note'),
              subtitle: Text('Creates a bidirectional link in your knowledge graph'),
            ),
            if (candidates.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Create another note first to link them together.'),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: candidates.length,
                  itemBuilder: (_, i) {
                    final target = candidates[i];
                    return ListTile(
                      leading: const Icon(Icons.link_rounded),
                      title: Text(target.title.isEmpty ? 'Untitled' : target.title),
                      subtitle: Text(
                        target.content,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () async {
                        await ref.read(connectionsRepositoryProvider).linkNotes(
                              sourceNoteId: widget.noteId,
                              targetNoteId: target.id,
                            );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showScheduleTimeCapsuleSheet() async {
    final now = DateTime.now();
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              leading: Icon(Icons.hourglass_bottom_rounded),
              title: Text('Seal as Time Capsule'),
              subtitle: Text('Resurface this thought on a future date'),
            ),
            ListTile(
              title: const Text('In 30 days'),
              onTap: () async {
                await _sealCapsule(now.add(const Duration(days: 30)), '30-day revisit');
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('In 6 months'),
              onTap: () async {
                await _sealCapsule(now.add(const Duration(days: 180)), '6-month revisit');
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('In 1 year'),
              onTap: () async {
                await _sealCapsule(now.add(const Duration(days: 365)), '1-year revisit');
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('Choose custom date…'),
              onTap: () async {
                Navigator.pop(ctx);
                final picked = await showDatePicker(
                  context: context,
                  initialDate: now.add(const Duration(days: 7)),
                  firstDate: now.add(const Duration(days: 1)),
                  lastDate: now.add(const Duration(days: 3650)),
                );
                if (picked != null) {
                  await _sealCapsule(picked, 'Custom Time Capsule');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sealCapsule(DateTime date, String label) async {
    await ref.read(echoesRepositoryProvider).scheduleTimeCapsule(
          noteId: widget.noteId,
          triggerAt: date,
          label: label,
          noteTitle: _titleController.text,
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Time Capsule sealed for ${DateFormat.yMMMd().format(date)}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).activeTheme;

    if (_loading) {
      return Scaffold(
        backgroundColor: theme.primaryBg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final note = _note!;
    final attachmentsStream =
        ref.watch(attachmentsRepositoryProvider).watchAttachmentsForNote(note.id);
    final annotationsStream =
        ref.watch(connectionsRepositoryProvider).watchAnnotationsForNote(note.id);
    final connectionsStream =
        ref.watch(connectionsRepositoryProvider).watchConnectionsForNote(note.id);

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _autosave?.flushNow();
        }
      },
      child: Scaffold(
        backgroundColor: theme.primaryBg,
        appBar: AppBar(
          title: ListenableBuilder(
            listenable: _autosave!,
            builder: (_, _) {
              final label = _autosave!.statusLabel;
              return Row(
                children: [
                  if (label.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.secondaryBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: theme.primaryAccent,
                            ),
                      ),
                    ),
                ],
              );
            },
          ),
          actions: [
            IconButton(
              tooltip: 'Link note',
              icon: const Icon(Icons.link_rounded),
              onPressed: _showLinkNoteDialog,
            ),
            IconButton(
              tooltip: 'Add annotation',
              icon: const Icon(Icons.rate_review_outlined),
              onPressed: _showAddAnnotationDialog,
            ),
            PopupMenuButton<String>(
              onSelected: (value) async {
                switch (value) {
                  case 'wallpaper':
                    await _autosave?.flushNow();
                    if (context.mounted) context.push('/note/${note.id}/wallpaper');
                  case 'revisions':
                    await _autosave?.flushNow();
                    if (context.mounted) context.push('/note/${note.id}/revisions');
                  case 'capsule':
                    await _showScheduleTimeCapsuleSheet();
                  case 'cover':
                    await _pickCoverImage();
                  case 'camera':
                    await _attachImage(ImageSource.camera);
                  case 'gallery':
                    await _attachImage(ImageSource.gallery);
                  case 'delete':
                    await ref.read(journalRepositoryProvider).deleteNote(note.id);
                    if (context.mounted) context.pop();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'wallpaper', child: Text('Create Wallpaper')),
                PopupMenuItem(value: 'revisions', child: Text('Revision history')),
                PopupMenuItem(value: 'capsule', child: Text('Seal Time Capsule')),
                PopupMenuItem(value: 'cover', child: Text('Set cover image')),
                PopupMenuItem(value: 'gallery', child: Text('Attach image from gallery')),
                PopupMenuItem(value: 'camera', child: Text('Capture photo attachment')),
                PopupMenuItem(value: 'delete', child: Text('Delete note')),
              ],
            ),
          ],
        ),
        body: StreamBuilder<NoteAppearance?>(
          stream: ref.watch(noteCustomizationRepositoryProvider).watchAppearance(note.id),
          builder: (context, appSnap) {
            final appearance = appSnap.data;
            return StreamBuilder<NoteTypography?>(
              stream: ref.watch(noteCustomizationRepositoryProvider).watchTypography(note.id),
              builder: (context, typoSnap) {
                final typo = typoSnap.data;
                final titleFont = AureliaFonts.byId(typo?.titleFontId ?? 'libre_baskerville');
                final bodyFont = AureliaFonts.byId(typo?.bodyFontId ?? 'inter');
                final effectiveTextColor = appearance?.textColor != null
                    ? Color(appearance!.textColor!)
                    : theme.primaryText;
                final isFullBg = (appearance?.placementMode ?? 'full_note') == 'full_note';
                final surfaceAlpha = appearance?.textSurfaceOpacity ?? 0.0;

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    if (isFullBg)
                      NoteBackgroundLayer(
                        appearance: appearance,
                        fallbackColor: theme.primaryBg,
                      ),
                    Column(
                      children: [
                        // Compact formatting + customisation toolbar
                        Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: theme.cardBg.withValues(alpha: 0.94),
                            border: Border(
                              top: BorderSide(color: theme.borderColor),
                              bottom: BorderSide(color: theme.borderColor),
                            ),
                          ),
                          child: ListenableBuilder(
                            listenable: _contentController,
                            builder: (context, _) {
                              return ListView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                children: [
                                  _FormatBtn(
                                    icon: Icons.title_rounded,
                                    tooltip: 'Heading',
                                    onTap: () => _insertFormatting('\n## '),
                                  ),
                                  RichFormatToggleButton(
                                    key: const Key('note_format_bold'),
                                    icon: Icons.format_bold_rounded,
                                    tooltip: 'Bold',
                                    state: _contentController.boldState,
                                    activeColor: theme.primaryAccent,
                                    activeIconColor: theme.cardBg,
                                    inactiveIconColor: theme.primaryText,
                                    onTap: _contentController.toggleBold,
                                  ),
                                  RichFormatToggleButton(
                                    key: const Key('note_format_italic'),
                                    icon: Icons.format_italic_rounded,
                                    tooltip: 'Italic',
                                    state: _contentController.italicState,
                                    activeColor: theme.primaryAccent,
                                    activeIconColor: theme.cardBg,
                                    inactiveIconColor: theme.primaryText,
                                    onTap: _contentController.toggleItalic,
                                  ),
                                  Tooltip(
                                    message: 'Undo',
                                    child: InkWell(
                                      key: const Key('note_format_undo'),
                                      canRequestFocus: false,
                                      borderRadius: BorderRadius.circular(8),
                                      onTap: _contentController.canUndo
                                          ? _contentController.undo
                                          : null,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8),
                                        child: Icon(
                                          Icons.undo_rounded,
                                          size: 19,
                                          color: _contentController.canUndo
                                              ? theme.primaryText
                                              : theme.secondaryText.withValues(alpha: 0.35),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Tooltip(
                                    message: 'Redo',
                                    child: InkWell(
                                      key: const Key('note_format_redo'),
                                      canRequestFocus: false,
                                      borderRadius: BorderRadius.circular(8),
                                      onTap: _contentController.canRedo
                                          ? _contentController.redo
                                          : null,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8),
                                        child: Icon(
                                          Icons.redo_rounded,
                                          size: 19,
                                          color: _contentController.canRedo
                                              ? theme.primaryText
                                              : theme.secondaryText.withValues(alpha: 0.35),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _FormatBtn(
                                    icon: Icons.format_quote_rounded,
                                    tooltip: 'Quotation',
                                    onTap: () => _insertFormatting('\n> '),
                                  ),
                                  _FormatBtn(
                                    icon: Icons.format_list_bulleted_rounded,
                                    tooltip: 'List',
                                    onTap: () => _insertFormatting('\n- '),
                                  ),
                                  _FormatBtn(
                                    icon: Icons.image_outlined,
                                    tooltip: 'Attach image',
                                    onTap: () => _attachImage(ImageSource.gallery),
                                  ),
                                  const VerticalDivider(indent: 10, endIndent: 10),
                                  _FormatBtn(
                                    icon: Icons.wallpaper_rounded,
                                    tooltip: 'Note Background',
                                    onTap: () => showNoteBackgroundSheet(
                                      context: context,
                                      ref: ref,
                                      noteId: note.id,
                                      theme: theme,
                                      current: appearance,
                                    ),
                                  ),
                                  _FormatBtn(
                                    icon: Icons.font_download_outlined,
                                    tooltip: 'Note Typography',
                                    onTap: () => showNoteTypographySheet(
                                      context: context,
                                      ref: ref,
                                      noteId: note.id,
                                      theme: theme,
                                      current: typo,
                                    ),
                                  ),
                                  _FormatBtn(
                                    icon: Icons.auto_awesome_mosaic_outlined,
                                    tooltip: 'Create Wallpaper',
                                    onTap: () async {
                                      await _autosave?.flushNow();
                                      if (context.mounted) {
                                        context.push('/note/${note.id}/wallpaper');
                                      }
                                    },
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                        Expanded(
                          child: ListView(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 48),
                            children: [
                              if (note.coverImagePath != null &&
                                  File(note.coverImagePath!).existsSync()) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.file(
                                    File(note.coverImagePath!),
                                    height: 160,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ],

                              Container(
                                decoration: BoxDecoration(
                                  color: surfaceAlpha > 0.01
                                      ? theme.cardBg.withValues(alpha: surfaceAlpha)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Stack(
                                  children: [
                                    if (!isFullBg && appearance?.backgroundImagePath != null)
                                      Positioned.fill(
                                        child: NoteBackgroundLayer(
                                          appearance: appearance,
                                          fallbackColor: theme.cardBg,
                                        ),
                                      ),
                                    Padding(
                                      padding: EdgeInsets.all(
                                        surfaceAlpha > 0.01 || !isFullBg ? 14 : 0,
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          TextField(
                                            controller: _titleController,
                                            style: titleFont.apply(
                                              fontSize: 24,
                                              fontWeight: FontWeight.w600,
                                              color: effectiveTextColor,
                                            ),
                                            decoration: const InputDecoration(
                                              hintText: 'Title…',
                                              border: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                              filled: false,
                                              contentPadding: EdgeInsets.zero,
                                            ),
                                            maxLines: null,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Created ${DateFormat.yMMMd().format(note.createdAt)}',
                                            style: Theme.of(context).textTheme.labelSmall,
                                          ),
                                          const SizedBox(height: 12),
                                          TextField(
                                            controller: _contentController,
                                            style: bodyFont.apply(
                                              fontSize: typo?.fontSize ?? 16.0,
                                              color: effectiveTextColor,
                                              height: typo?.lineSpacing ?? 1.6,
                                              letterSpacing: typo?.letterSpacing ?? 0.0,
                                            ),
                                            decoration: const InputDecoration(
                                              hintText: 'Begin writing… your words save automatically.',
                                              border: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                              filled: false,
                                              contentPadding: EdgeInsets.zero,
                                            ),
                                            maxLines: null,
                                            minLines: 8,
                                            keyboardType: TextInputType.multiline,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                  // Attachments
                  StreamBuilder<List<Attachment>>(
                    stream: attachmentsStream,
                    builder: (context, snap) {
                      final items = snap.data ?? const [];
                      if (items.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BotanicalDivider(theme: theme),
                          Text('Attachments', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 110,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: items.length,
                              separatorBuilder: (_, _) => const SizedBox(width: 10),
                              itemBuilder: (context, i) {
                                final att = items[i];
                                return Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: File(att.filePath).existsSync()
                                          ? Image.file(
                                              File(att.filePath),
                                              width: 110,
                                              height: 110,
                                              fit: BoxFit.cover,
                                            )
                                          : Container(
                                              width: 110,
                                              height: 110,
                                              color: theme.secondaryBg,
                                              child: const Icon(Icons.insert_drive_file_outlined),
                                            ),
                                    ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: InkWell(
                                        onTap: () => ref
                                            .read(attachmentsRepositoryProvider)
                                            .removeAttachment(att.id),
                                        child: CircleAvatar(
                                          radius: 12,
                                          backgroundColor: Colors.black54,
                                          child: const Icon(Icons.close,
                                              size: 14, color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  // Marginal Annotations
                  StreamBuilder<List<Annotation>>(
                    stream: annotationsStream,
                    builder: (context, snap) {
                      final items = snap.data ?? const [];
                      if (items.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BotanicalDivider(theme: theme),
                          Text('Marginal Annotations',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          ...items.map(
                            (a) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: PaperCard(
                                theme: theme,
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (a.quoteText.isNotEmpty) ...[
                                      Text(
                                        '“${a.quoteText}”',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(fontStyle: FontStyle.italic),
                                      ),
                                      const SizedBox(height: 4),
                                    ],
                                    Text(a.commentText,
                                        style: Theme.of(context).textTheme.bodyMedium),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        if (a.convertedNoteId == null)
                                          TextButton(
                                            onPressed: () async {
                                              final newNote = await ref
                                                  .read(connectionsRepositoryProvider)
                                                  .convertAnnotationToNote(a);
                                              if (context.mounted) {
                                                context.push('/note/${newNote.id}');
                                              }
                                            },
                                            child: const Text('Convert to Note'),
                                          )
                                        else
                                          TextButton(
                                            onPressed: () =>
                                                context.push('/note/${a.convertedNoteId}'),
                                            child: const Text('Open Note'),
                                          ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, size: 18),
                                          onPressed: () => ref
                                              .read(connectionsRepositoryProvider)
                                              .deleteAnnotation(a.id),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  // Connections & Backlinks
                  StreamBuilder<List<LinkedNoteEntry>>(
                    stream: connectionsStream,
                    builder: (context, snap) {
                      final entries = snap.data ?? const [];
                      if (entries.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BotanicalDivider(theme: theme),
                          Text('Connected Notes & Backlinks',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          ...entries.map(
                            (entry) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: PaperCard(
                                theme: theme,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                onTap: () => context.push('/note/${entry.note.id}'),
                                child: Row(
                                  children: [
                                    Icon(
                                      entry.isBacklink
                                          ? Icons.subdirectory_arrow_left_rounded
                                          : Icons.arrow_forward_rounded,
                                      size: 18,
                                      color: theme.primaryAccent,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        entry.note.title.isEmpty
                                            ? 'Untitled'
                                            : entry.note.title,
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.link_off_rounded, size: 18),
                                      onPressed: () => ref
                                          .read(connectionsRepositoryProvider)
                                          .deleteLink(entry.link.id),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    ),
      ),
    );
  }
}

class _FormatBtn extends StatelessWidget {
  const _FormatBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon, size: 20),
      onPressed: onTap,
    );
  }
}
