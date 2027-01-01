import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/scanner/data/scanner_repository.dart';

class ScanDetailScreen extends ConsumerStatefulWidget {
  const ScanDetailScreen({super.key, required this.pageId});

  final String pageId;

  @override
  ConsumerState<ScanDetailScreen> createState() => _ScanDetailScreenState();
}

class _ScanDetailScreenState extends ConsumerState<ScanDetailScreen> {
  bool _showOriginal = false;

  Future<void> _editBlock(TextBlock block) async {
    final ctrl = TextEditingController(text: block.content);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit ${block.blockType.replaceAll('_', ' ')}'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Correct or transcribe handwritten text…',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (saved == true) {
      await ref
          .read(scannerRepositoryProvider)
          .updateBlockText(block.id, ctrl.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).activeTheme;
    final repo = ref.watch(scannerRepositoryProvider);

    return Scaffold(
      backgroundColor: theme.primaryBg,
      appBar: AppBar(
        title: const Text('Scanned Page'),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _showOriginal = !_showOriginal),
            icon: Icon(_showOriginal ? Icons.auto_fix_high : Icons.photo_outlined, size: 18),
            label: Text(_showOriginal ? 'Processed' : 'Original'),
          ),
        ],
      ),
      body: FutureBuilder<ScannedPage?>(
        future: repo.getScannedPage(widget.pageId),
        builder: (context, pageSnap) {
          final page = pageSnap.data;
          if (page == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final imagePath = _showOriginal
              ? page.originalImagePath
              : (page.processedImagePath ?? page.originalImagePath);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Original / Processed Image Viewer
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 300,
                  color: theme.secondaryBg,
                  child: File(imagePath).existsSync()
                      ? InteractiveViewer(
                          child: Image.file(File(imagePath), fit: BoxFit.contain),
                        )
                      : const Center(child: Icon(Icons.broken_image_outlined)),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        final note = await repo.convertFullPageToNote(page);
                        if (context.mounted) context.push('/note/${note.id}');
                      },
                      icon: const Icon(Icons.note_add_outlined, size: 18),
                      label: const Text('Save Full Page as Note'),
                    ),
                  ),
                ],
              ),
              BotanicalDivider(theme: theme),
              Text(
                'Detected Content Blocks',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Tap any block to correct recognition or convert it into an independent note.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              StreamBuilder<List<TextBlock>>(
                stream: repo.watchBlocksForPage(page.id),
                builder: (context, blocksSnap) {
                  final blocks = blocksSnap.data ?? const [];
                  if (blocks.isEmpty) {
                    return const Text('No blocks detected.');
                  }
                  return Column(
                    children: blocks.map((block) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: PaperCard(
                          theme: theme,
                          onTap: () => _editBlock(block),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Chip(
                                    label: Text(block.blockType.replaceAll('_', ' ')),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  const Spacer(),
                                  if (block.convertedNoteId == null)
                                    TextButton(
                                      onPressed: () async {
                                        final note = await repo.convertBlockToNote(block);
                                        if (context.mounted) {
                                          context.push('/note/${note.id}');
                                        }
                                      },
                                      child: const Text('To Note'),
                                    )
                                  else
                                    TextButton(
                                      onPressed: () =>
                                          context.push('/note/${block.convertedNoteId}'),
                                      child: const Text('Open Note'),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                block.content,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
