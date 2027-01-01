import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/connections/data/connections_repository.dart';
import 'package:marginalia/features/echoes/data/echoes_repository.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';
import 'package:marginalia/features/scanner/data/scanner_repository.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _fragmentController = TextEditingController();
  bool _savingFragment = false;

  @override
  void dispose() {
    _fragmentController.dispose();
    super.dispose();
  }

  Future<void> _captureFragment() async {
    final text = _fragmentController.text.trim();
    if (text.isEmpty || _savingFragment) return;
    setState(() => _savingFragment = true);
    try {
      await ref.read(journalRepositoryProvider).createNote(
            content: text,
            isFragment: true,
          );
      _fragmentController.clear();
      ref.invalidate(echoesListProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Memory fragment preserved'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _savingFragment = false);
    }
  }

  Future<void> _createNewNote() async {
    final note = await ref.read(journalRepositoryProvider).createNote();
    if (mounted) {
      context.push('/note/${note.id}');
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).activeTheme;
    final recentNotesAsync = ref.watch(recentNotesProvider);
    final recentScansAsync = ref.watch(recentScannedPagesProvider);
    final echoesAsync = ref.watch(echoesListProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ThemedBackgroundSurface(
        theme: theme,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Aurelia',
                              style: Theme.of(context).textTheme.displaySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_greeting()} — A little world of your own thoughts.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Wallpaper Studio',
                        icon: Icon(Icons.auto_awesome_mosaic_outlined,
                            color: theme.primaryText),
                        onPressed: () => context.push('/wallpaper-studio'),
                      ),
                      IconButton(
                        tooltip: 'Search archive',
                        icon: Icon(Icons.search_rounded, color: theme.primaryText),
                        onPressed: () => context.push('/search'),
                      ),
                      IconButton(
                        tooltip: 'Settings & Themes',
                        icon: Icon(Icons.tune_rounded, color: theme.primaryText),
                        onPressed: () => context.push('/settings'),
                      ),
                    ],
                  ),
                ),
              ),

              // Quick Memory Fragment Capture
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                sliver: SliverToBoxAdapter(
                  child: PaperCard(
                    theme: theme,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.auto_awesome_outlined,
                                size: 16, color: theme.primaryAccent),
                            const SizedBox(width: 6),
                            Text(
                              'Quick Memory Fragment',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _fragmentController,
                          maxLines: 2,
                          minLines: 1,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _captureFragment(),
                          decoration: InputDecoration(
                            hintText: 'A fleeting thought, quotation, or observation…',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: _createNewNote,
                              icon: const Icon(Icons.edit_note_rounded, size: 18),
                              label: const Text('Full Note'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: _savingFragment ? null : _captureFragment,
                              style: FilledButton.styleFrom(
                                backgroundColor: theme.primaryAccent,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                              ),
                              child: const Text('Preserve'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Featured Echo
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                sliver: SliverToBoxAdapter(
                  child: echoesAsync.when(
                    data: (echoes) {
                      if (echoes.isEmpty) return const SizedBox.shrink();
                      final featured = echoes.first;
                      return PaperCard(
                        theme: theme,
                        backgroundColor: theme.highlightColor.withValues(alpha: 0.65),
                        onTap: () => context.push('/note/${featured.note.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.history_edu_rounded,
                                    size: 16, color: theme.warmBrown),
                                const SizedBox(width: 6),
                                Text(
                                  'Echo • ${featured.reason}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: theme.warmBrown),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              featured.note.title.isEmpty
                                  ? 'Memory Fragment'
                                  : featured.note.title,
                              style: Theme.of(context).textTheme.titleLarge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (featured.note.content.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                featured.note.content,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(child: BotanicalDivider(theme: theme)),
              ),

              // Recent Notes
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Recent Notes',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              recentNotesAsync.when(
                data: (notes) {
                  if (notes.isEmpty) {
                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverToBoxAdapter(
                        child: PaperCard(
                          theme: theme,
                          child: Text(
                            'Your archive is quiet. Tap the pen below or preserve a memory fragment above to begin.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: theme.secondaryText,
                                ),
                          ),
                        ),
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList.separated(
                      itemCount: notes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final note = notes[index];
                        return PaperCard(
                          theme: theme,
                          onTap: () => context.push('/note/${note.id}'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (note.isFragment)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        color: theme.mutedPink.withValues(alpha: 0.25),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Fragment',
                                        style: Theme.of(context).textTheme.labelSmall,
                                      ),
                                    ),
                                  Expanded(
                                    child: Text(
                                      note.title.isEmpty ? 'Untitled' : note.title,
                                      style: Theme.of(context).textTheme.titleMedium,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    DateFormat.MMMd().format(note.updatedAt),
                                    style: Theme.of(context).textTheme.labelSmall,
                                  ),
                                ],
                              ),
                              if (note.content.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  note.content,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: theme.secondaryText),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
                error: (_, _) => const SliverToBoxAdapter(child: SizedBox.shrink()),
              ),

              // Recently Scanned Pages
              recentScansAsync.when(
                data: (scans) {
                  if (scans.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
                  final recent = scans.take(5).toList();
                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Recently Scanned Pages',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 112,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: recent.length,
                              separatorBuilder: (_, _) => const SizedBox(width: 10),
                              itemBuilder: (context, i) {
                                final page = recent[i];
                                final thumb = page.thumbnailPath ?? page.originalImagePath;
                                return GestureDetector(
                                  onTap: () => context.push('/scanner/page/${page.id}'),
                                  child: Container(
                                    width: 86,
                                    decoration: BoxDecoration(
                                      color: theme.cardBg,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: theme.borderColor),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: File(thumb).existsSync()
                                        ? Image.file(File(thumb), fit: BoxFit.cover)
                                        : Center(
                                            child: Icon(Icons.description_outlined,
                                                color: theme.secondaryText),
                                          ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
                error: (_, _) => const SliverToBoxAdapter(child: SizedBox.shrink()),
              ),

              // Suggested Connections
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
                sliver: SliverToBoxAdapter(
                  child: FutureBuilder(
                    future: ref
                        .read(connectionsRepositoryProvider)
                        .computeLocalSuggestions(limit: 3),
                    builder: (context, snapshot) {
                      final suggestions = snapshot.data ?? const [];
                      if (suggestions.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Suggested Connections',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          ...suggestions.map(
                            (s) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: PaperCard(
                                theme: theme,
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${s.a.title.isEmpty ? 'Untitled' : s.a.title} ↔ ${s.b.title.isEmpty ? 'Untitled' : s.b.title}',
                                            style: Theme.of(context).textTheme.titleMedium,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Shared: ${s.sharedTerms.join(', ')}',
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () async {
                                        await ref
                                            .read(connectionsRepositoryProvider)
                                            .linkNotes(
                                              sourceNoteId: s.a.id,
                                              targetNoteId: s.b.id,
                                              label: s.sharedTerms.first,
                                            );
                                        if (mounted) setState(() {});
                                      },
                                      child: const Text('Connect'),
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
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createNewNote,
        icon: const Icon(Icons.edit_outlined),
        label: const Text('New Note'),
      ),
    );
  }
}
