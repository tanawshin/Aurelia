import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/storage/backup_service.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final theme = themeState.activeTheme;

    return Scaffold(
      backgroundColor: theme.primaryBg,
      appBar: AppBar(title: const Text('Settings & Themes')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Themes', style: Theme.of(context).textTheme.titleLarge),
              ),
              FilledButton.tonalIcon(
                onPressed: () => context.push('/settings/theme-editor'),
                icon: const Icon(Icons.palette_outlined, size: 18),
                label: const Text('Create Theme'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ...themeState.allThemes.map((t) {
            final selected = t.id == theme.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PaperCard(
                theme: theme,
                onTap: () => ref.read(themeProvider.notifier).selectTheme(t.id),
                child: Row(
                  children: [
                    // Palette preview dots
                    Row(
                      children: [
                        _SwatchDot(color: t.primaryBg, border: t.borderColor),
                        _SwatchDot(color: t.primaryAccent, border: t.borderColor),
                        _SwatchDot(color: t.mutedPink, border: t.borderColor),
                        _SwatchDot(color: t.warmBrown, border: t.borderColor),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.name, style: Theme.of(context).textTheme.titleMedium),
                          Text(
                            t.isBuiltIn ? 'Built-in theme' : 'Custom theme',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      Icon(Icons.check_circle_rounded, color: theme.primaryAccent),
                    PopupMenuButton<String>(
                      onSelected: (action) async {
                        final notifier = ref.read(themeProvider.notifier);
                        if (action == 'duplicate') {
                          await notifier.duplicateTheme(t);
                        } else if (action == 'edit') {
                          if (context.mounted) {
                            context.push('/settings/theme-editor', extra: t);
                          }
                        } else if (action == 'delete' && !t.isBuiltIn) {
                          await notifier.deleteTheme(t.id);
                        }
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                        if (!t.isBuiltIn)
                          const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        if (!t.isBuiltIn)
                          const PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),

          BotanicalDivider(theme: theme),

          Text('Privacy & Local Archive', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          PaperCard(
            theme: theme,
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.verified_user_outlined, color: theme.primaryAccent),
                  title: const Text('Check Database Integrity'),
                  subtitle: const Text('Runs SQLite PRAGMA integrity_check locally'),
                  onTap: () async {
                    final ok = await ref.read(databaseProvider).checkIntegrity();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ok
                              ? 'SQLite database integrity verified (OK)'
                              : 'Integrity check reported an issue'),
                        ),
                      );
                    }
                  },
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.manage_search_rounded, color: theme.primaryAccent),
                  title: const Text('Rebuild Search Index'),
                  subtitle: const Text('Re-index all notes, annotations, and scans in FTS5'),
                  onTap: () async {
                    await ref.read(databaseProvider).rebuildFtsIndex();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('FTS5 search index rebuilt')),
                      );
                    }
                  },
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.lock_outline_rounded, color: theme.primaryAccent),
                  title: const Text('Create Encrypted Local Backup'),
                  subtitle: const Text('Saves an encrypted archive to local backups/'),
                  onTap: () => _createBackupDialog(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Aurelia is 100% local-first. No accounts, no cloud sync, no telemetry, and full airplane-mode support.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Future<void> _createBackupDialog(BuildContext context, WidgetRef ref) async {
    final passCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Encrypted Local Backup'),
        content: TextField(
          controller: passCtrl,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Backup passphrase',
            hintText: 'Enter a passphrase to encrypt this backup',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Backup')),
        ],
      ),
    );
    if (ok == true && passCtrl.text.trim().isNotEmpty) {
      final service = LocalBackupService(ref.read(storageProvider));
      final file = await service.createEncryptedBackup(passCtrl.text.trim());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Encrypted backup saved: ${file.uri.pathSegments.last}')),
        );
      }
    }
  }
}

class _SwatchDot extends StatelessWidget {
  const _SwatchDot({required this.color, required this.border});

  final Color color;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: border),
      ),
    );
  }
}
