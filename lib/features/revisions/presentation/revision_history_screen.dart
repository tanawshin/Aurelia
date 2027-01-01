import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';

class RevisionHistoryScreen extends ConsumerWidget {
  const RevisionHistoryScreen({super.key, required this.noteId});

  final String noteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider).activeTheme;
    final repo = ref.watch(journalRepositoryProvider);

    return Scaffold(
      backgroundColor: theme.primaryBg,
      appBar: AppBar(title: const Text('Thought Evolution')),
      body: StreamBuilder<List<NoteVersion>>(
        stream: repo.watchRevisions(noteId),
        builder: (context, snap) {
          final versions = snap.data ?? const [];
          if (versions.isEmpty) {
            return Center(
              child: Text(
                'No revision checkpoints recorded yet.',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: theme.secondaryText),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: versions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final v = versions[i];
              return PaperCard(
                theme: theme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            DateFormat.yMMMd().add_jm().format(v.createdAt),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                        if (i == 0)
                          Chip(
                            label: const Text('Latest'),
                            visualDensity: VisualDensity.compact,
                          )
                        else
                          TextButton(
                            onPressed: () async {
                              await repo.restoreRevision(noteId, v);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Revision restored')),
                                );
                                context.pop();
                              }
                            },
                            child: const Text('Restore'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      v.title.isEmpty ? 'Untitled' : v.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      v.content,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: theme.secondaryText),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
