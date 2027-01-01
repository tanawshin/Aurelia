import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';

enum _JournalFilter { all, notes, fragments }

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  _JournalFilter _filter = _JournalFilter.all;

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).activeTheme;
    final notesAsync = ref.watch(allNotesProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ThemedBackgroundSurface(
        theme: theme,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Journal',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Search notes',
                      icon: Icon(Icons.search_rounded, color: theme.primaryText),
                      onPressed: () => context.push('/search'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _filter == _JournalFilter.all,
                      onSelected: (_) => setState(() => _filter = _JournalFilter.all),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Notes'),
                      selected: _filter == _JournalFilter.notes,
                      onSelected: (_) => setState(() => _filter = _JournalFilter.notes),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Fragments'),
                      selected: _filter == _JournalFilter.fragments,
                      onSelected: (_) => setState(() => _filter = _JournalFilter.fragments),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: notesAsync.when(
                  data: (allNotes) {
                    final filtered = allNotes.where((n) {
                      switch (_filter) {
                        case _JournalFilter.all:
                          return true;
                        case _JournalFilter.notes:
                          return !n.isFragment;
                        case _JournalFilter.fragments:
                          return n.isFragment;
                      }
                    }).toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            'No entries here yet.\nTap + to write a new note or fragment.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: theme.secondaryText),
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final note = filtered[i];
                        return PaperCard(
                          theme: theme,
                          onTap: () => context.push('/note/${note.id}'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (note.isPinned)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: Icon(Icons.push_pin_rounded,
                                          size: 15, color: theme.primaryAccent),
                                    ),
                                  Expanded(
                                    child: Text(
                                      note.title.isEmpty
                                          ? (note.isFragment ? 'Memory Fragment' : 'Untitled')
                                          : note.title,
                                      style: Theme.of(context).textTheme.titleMedium,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    icon: Icon(Icons.more_horiz,
                                        size: 20, color: theme.secondaryText),
                                    onSelected: (action) async {
                                      final repo = ref.read(journalRepositoryProvider);
                                      if (action == 'pin') {
                                        await repo.togglePin(note.id, !note.isPinned);
                                      } else if (action == 'delete') {
                                        await repo.deleteNote(note.id);
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      PopupMenuItem(
                                        value: 'pin',
                                        child: Text(note.isPinned ? 'Unpin' : 'Pin'),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (note.content.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  note.content,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: theme.secondaryText,
                                      ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  if (note.isFragment)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        color: theme.mutedPink.withValues(alpha: 0.25),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text('Fragment',
                                          style: Theme.of(context).textTheme.labelSmall),
                                    ),
                                  Text(
                                    'Edited ${DateFormat.yMMMd().add_jm().format(note.updatedAt)}',
                                    style: Theme.of(context).textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error loading journal: $e')),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final note = await ref.read(journalRepositoryProvider).createNote(
                isFragment: _filter == _JournalFilter.fragments,
              );
          if (context.mounted) {
            context.push('/note/${note.id}');
          }
        },
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
