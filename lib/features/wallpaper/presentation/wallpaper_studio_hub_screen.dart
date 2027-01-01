import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/attachments/data/attachments_repository.dart';
import 'package:marginalia/features/wallpaper/data/wallpaper_project_repository.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/studio_presets.dart';
import 'package:uuid/uuid.dart';

/// Dedicated Wallpaper Studio entry point: start from scratch (blank, photo,
/// collage, or template) and manage saved editable wallpaper projects.
class WallpaperStudioHubScreen extends ConsumerWidget {
  const WallpaperStudioHubScreen({super.key});

  static const _uuid = Uuid();

  Future<void> _startFromGallery(BuildContext context, WidgetRef ref) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 92,
    );
    if (picked == null) return;
    final stored = await ref
        .read(attachmentsRepositoryProvider)
        .storeCustomImage(File(picked.path), prefix: 'studio_bg');
    final comp = WallpaperComposition(
      id: _uuid.v4(),
      name: 'Photo Wallpaper',
      background: CompositionBackground(
        kind: BackgroundKind.image,
        imagePath: stored,
        overlayOpacity: 0.15,
      ),
    );
    if (context.mounted) {
      context.push('/wallpaper-studio/editor', extra: comp);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider).activeTheme;
    final projectsAsync = ref.watch(allWallpaperProjectsProvider);
    final templates = StudioPresets.templates();

    return Scaffold(
      backgroundColor: theme.primaryBg,
      appBar: AppBar(title: const Text('Wallpaper Studio')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text('Start Creating', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: PaperCard(
                  theme: theme,
                  onTap: () => context.push(
                    '/wallpaper-studio/editor',
                    extra: WallpaperComposition(
                      id: _uuid.v4(),
                      name: 'Untitled Wallpaper',
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.crop_portrait_rounded,
                          color: theme.primaryAccent, size: 28),
                      const SizedBox(height: 6),
                      Text('Blank Canvas',
                          style: Theme.of(context).textTheme.labelLarge),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PaperCard(
                  theme: theme,
                  onTap: () => _startFromGallery(context, ref),
                  child: Column(
                    children: [
                      Icon(Icons.photo_library_outlined,
                          color: theme.primaryAccent, size: 28),
                      const SizedBox(height: 6),
                      Text('From Photo',
                          style: Theme.of(context).textTheme.labelLarge),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PaperCard(
                  theme: theme,
                  onTap: () => context.push(
                    '/wallpaper-studio/editor',
                    extra: WallpaperComposition(
                      id: _uuid.v4(),
                      name: 'Photo Collage',
                      layout: StudioPresets.collageLayouts()[5],
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.grid_view_rounded,
                          color: theme.primaryAccent, size: 28),
                      const SizedBox(height: 6),
                      Text('Collage',
                          style: Theme.of(context).textTheme.labelLarge),
                    ],
                  ),
                ),
              ),
            ],
          ),

          BotanicalDivider(theme: theme),

          Text('Editable Templates', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          SizedBox(
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: templates.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final tpl = templates[i];
                return GestureDetector(
                  onTap: () => context.push('/wallpaper-studio/editor', extra: tpl),
                  child: Container(
                    width: 92,
                    decoration: BoxDecoration(
                      color: Color(tpl.background.colorValue),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.borderColor),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tpl.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          BotanicalDivider(theme: theme),

          Text('Your Saved Projects', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          projectsAsync.when(
            data: (projects) {
              if (projects.isEmpty) {
                return PaperCard(
                  theme: theme,
                  child: Text(
                    'Saved wallpaper projects will appear here so you can reopen, duplicate, or re-export them anytime.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: theme.secondaryText),
                  ),
                );
              }
              return Column(
                children: projects.map((p) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PaperCard(
                      theme: theme,
                      onTap: () => context.push('/wallpaper-studio/project/${p.id}'),
                      child: Row(
                        children: [
                          Icon(Icons.auto_awesome_mosaic_outlined,
                              color: theme.primaryAccent),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    style: Theme.of(context).textTheme.titleMedium),
                                Text(
                                  '${p.aspectPreset} • Edited ${DateFormat.MMMd().add_jm().format(p.updatedAt)}',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (action) async {
                              final repo = ref.read(wallpaperProjectRepositoryProvider);
                              if (action == 'duplicate') {
                                await repo.duplicateProject(p);
                              } else if (action == 'delete') {
                                await repo.deleteProject(p.id);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                              PopupMenuItem(value: 'delete', child: Text('Delete')),
                            ],
                          ),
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
        ],
      ),
    );
  }
}
