import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/attachments/data/attachments_repository.dart';
import 'package:marginalia/features/connections/data/connections_repository.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';
import 'package:marginalia/features/journal/data/note_customization_repository.dart';
import 'package:marginalia/features/wallpaper/data/wallpaper_project_repository.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/note_to_composition_converter.dart';

/// Lets the user choose how an existing Aurelia note is converted into a wallpaper:
/// 1. Preserve Note Appearance (with proportional fit/crop/section options)
/// 2. Customise as Wallpaper (independent reflowable & rotatable Story layers)
class NoteConversionModeScreen extends ConsumerStatefulWidget {
  const NoteConversionModeScreen({super.key, required this.noteId});

  final String noteId;

  @override
  ConsumerState<NoteConversionModeScreen> createState() =>
      _NoteConversionModeScreenState();
}

class _NoteConversionModeScreenState extends ConsumerState<NoteConversionModeScreen> {
  Note? _note;
  NoteAppearance? _appearance;
  NoteTypography? _typography;
  List<Attachment> _attachments = const [];
  List<Annotation> _annotations = const [];
  bool _loading = true;
  bool _creatingPages = false;

  LayoutFitMode _fitMode = LayoutFitMode.scaleToFit;
  int _sectionIndex = 0;
  bool _includeNoteTitle = false;
  bool _includeCreationDate = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final note = await ref.read(journalRepositoryProvider).getNoteById(widget.noteId);
    final app = await ref
        .read(noteCustomizationRepositoryProvider)
        .getAppearance(widget.noteId);
    final typo = await ref
        .read(noteCustomizationRepositoryProvider)
        .getTypography(widget.noteId);
    final attachments = await ref
        .read(attachmentsRepositoryProvider)
        .watchAttachmentsForNote(widget.noteId)
        .first;
    final annotations = await ref
        .read(connectionsRepositoryProvider)
        .watchAnnotationsForNote(widget.noteId)
        .first;
    if (mounted) {
      setState(() {
        _note = note;
        _appearance = app;
        _typography = typo;
        _attachments = attachments;
        _annotations = annotations;
        _loading = false;
      });
    }
  }

  void _openMode(NoteConversionMode mode) {
    final note = _note;
    if (note == null) return;
    final theme = ref.read(themeProvider).activeTheme;
    final comp = NoteToCompositionConverter.convert(
      note: note,
      appearance: _appearance,
      typography: _typography,
      theme: theme,
      attachments: _attachments,
      annotations: _annotations,
      mode: mode,
      fitMode: _fitMode,
      sectionIndex: _sectionIndex,
      includeNoteTitle: _includeNoteTitle,
      includeCreationDate: _includeCreationDate,
    );
    context.push('/wallpaper-studio/editor', extra: comp);
  }

  Future<void> _createAllSectionPages() async {
    final note = _note;
    if (note == null || _creatingPages) return;
    setState(() => _creatingPages = true);
    try {
      final theme = ref.read(themeProvider).activeTheme;
      final pages = NoteToCompositionConverter.convertAllSections(
        note: note,
        appearance: _appearance,
        typography: _typography,
        theme: theme,
        attachments: _attachments,
        annotations: _annotations,
        includeNoteTitle: _includeNoteTitle,
        includeCreationDate: _includeCreationDate,
      );
      final repo = ref.read(wallpaperProjectRepositoryProvider);
      for (final page in pages) {
        await repo.saveProject(page);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Created ${pages.length} editable wallpaper pages'),
          ),
        );
        context.push('/wallpaper-studio/editor', extra: pages.first);
      }
    } finally {
      if (mounted) setState(() => _creatingPages = false);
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

    final note = _note;
    if (note == null) {
      return Scaffold(
        backgroundColor: theme.primaryBg,
        appBar: AppBar(title: const Text('Create Wallpaper')),
        body: const Center(child: Text('Note not found.')),
      );
    }

    final isLong = NoteToCompositionConverter.isLongNote(note);
    final sections = NoteToCompositionConverter.splitIntoSections(note.content);
    final hasTitle = note.title.trim().isNotEmpty;
    final formattedDate =
        NoteToCompositionConverter.formatCreationDate(note.createdAt);

    return Scaffold(
      backgroundColor: theme.primaryBg,
      appBar: AppBar(title: const Text('Create Wallpaper')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            'How would you like to convert this note?',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Your original note is never modified. Each mode creates a separate editable wallpaper project.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),

          // Compact Optional Note Details (Title & Creation Date — both OFF by default)
          PaperCard(
            theme: theme,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Optional Note Details',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  'Added as independently movable & editable text layers when enabled.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                SwitchListTile(
                  key: const Key('toggle_include_note_title'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include Note Title'),
                  subtitle: Text(
                    hasTitle ? note.title.trim() : 'This note has no title',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  value: hasTitle && _includeNoteTitle,
                  onChanged: hasTitle
                      ? (v) => setState(() => _includeNoteTitle = v)
                      : null,
                ),
                SwitchListTile(
                  key: const Key('toggle_include_creation_date'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include Creation Date'),
                  subtitle: Text(formattedDate),
                  value: _includeCreationDate,
                  onChanged: (v) => setState(() => _includeCreationDate = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Mode A: Preserve Note Appearance (with proportional fit/crop/section controls)
          PaperCard(
            theme: theme,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => _openMode(NoteConversionMode.preserveAppearance),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        backgroundColor: theme.highlightColor,
                        child: Icon(Icons.auto_stories_outlined,
                            color: theme.primaryAccent),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Preserve Note Appearance',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text(
                              'Keep the original look of your note.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Retains your active theme, background image & filters, fonts, sizes, weights, rich text, cover, attachments, and annotations — without any app toolbars.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: LayoutFitMode.values.map((m) {
                    return ChoiceChip(
                      label: Text(m.label),
                      selected: _fitMode == m,
                      onSelected: (_) => setState(() => _fitMode = m),
                    );
                  }).toList(),
                ),
                if (isLong) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.highlightColor.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'This note exceeds a single wallpaper screen (${sections.length} sections). Choose Scale to Fit, Crop, pick a section, or generate all ${sections.length} pages:',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (_fitMode == LayoutFitMode.section) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: List.generate(sections.length, (i) {
                              return ChoiceChip(
                                label: Text('Section ${i + 1}'),
                                selected: _sectionIndex == i,
                                onSelected: (_) => setState(() => _sectionIndex = i),
                              );
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (isLong)
                      OutlinedButton.icon(
                        onPressed: _creatingPages ? null : _createAllSectionPages,
                        icon: const Icon(Icons.collections_bookmark_outlined, size: 16),
                        label: Text('Create All ${sections.length} Pages'),
                      ),
                    FilledButton.tonal(
                      onPressed: () =>
                          _openMode(NoteConversionMode.preserveAppearance),
                      child: const Text('Preserve Note Appearance'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Mode B: Customise as Wallpaper
          _ModeCard(
            theme: theme,
            icon: Icons.auto_awesome_mosaic_outlined,
            title: 'Customise as Wallpaper',
            description: 'Turn your note into a creative composition.',
            detail:
                'Imports title, date, every heading, quotation, paragraph, and photo as independently movable, dynamically reflowable, and rotatable Story layers.',
            onTap: () => _openMode(NoteConversionMode.customise),
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.theme,
    required this.icon,
    required this.title,
    required this.description,
    required this.detail,
    required this.onTap,
  });

  final dynamic theme;
  final IconData icon;
  final String title;
  final String description;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PaperCard(
      theme: theme,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: theme.highlightColor,
            child: Icon(icon, color: theme.primaryAccent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(description, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(detail, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
