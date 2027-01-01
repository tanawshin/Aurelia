import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/echoes/data/echoes_repository.dart';

class EchoesScreen extends ConsumerWidget {
  const EchoesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider).activeTheme;
    final echoesAsync = ref.watch(echoesListProvider);
    final capsulesAsync = ref.watch(upcomingCapsulesProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ThemedBackgroundSurface(
        theme: theme,
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(echoesListProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                Text('Echoes', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'Forgotten thoughts, anniversaries, and sealed time capsules',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),

                // Resurfaced Echoes
                echoesAsync.when(
                  data: (echoes) {
                    if (echoes.isEmpty) {
                      return PaperCard(
                        theme: theme,
                        child: Text(
                          'As your archive grows, Aurelia will gently resurface forgotten notes, quotations, and memories here.',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: theme.secondaryText),
                        ),
                      );
                    }
                    return Column(
                      children: echoes.map((echo) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: PaperCard(
                            theme: theme,
                            onTap: () => context.push('/note/${echo.note.id}'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.auto_stories_outlined,
                                        size: 16, color: theme.warmBrown),
                                    const SizedBox(width: 6),
                                    Text(
                                      echo.reason,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(color: theme.warmBrown),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  echo.note.title.isEmpty
                                      ? 'Memory Fragment'
                                      : echo.note.title,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                if (echo.note.content.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    echo.note.content,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text('Error: $e'),
                ),

                BotanicalDivider(theme: theme),

                Text('Sealed Time Capsules',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Open any note and choose “Seal Time Capsule” from its menu to schedule a future revisit.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),

                capsulesAsync.when(
                  data: (capsules) {
                    if (capsules.isEmpty) {
                      return PaperCard(
                        theme: theme,
                        child: Text(
                          'No time capsules scheduled yet.',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: theme.secondaryText),
                        ),
                      );
                    }
                    return Column(
                      children: capsules.map((c) {
                        final isDue = !c.triggerAt.isAfter(DateTime.now());
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: PaperCard(
                            theme: theme,
                            onTap: () => context.push('/note/${c.noteId}'),
                            child: Row(
                              children: [
                                Icon(
                                  isDue
                                      ? Icons.lock_open_rounded
                                      : Icons.hourglass_top_rounded,
                                  color: isDue ? theme.primaryAccent : theme.warmBrown,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(c.label,
                                          style: Theme.of(context).textTheme.titleMedium),
                                      Text(
                                        isDue
                                            ? 'Ready to open'
                                            : 'Opens ${DateFormat.yMMMd().format(c.triggerAt)}',
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Mark complete',
                                  icon: const Icon(Icons.check_circle_outline),
                                  onPressed: () => ref
                                      .read(echoesRepositoryProvider)
                                      .completeCapsule(c.id, c.notificationId),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
