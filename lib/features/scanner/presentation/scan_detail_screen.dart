import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  bool _attachOriginalImage = true;
  bool _retranscribing = false;
  int _rotationDegrees = 0;
  String? _transcriptionError;
  ScannedPage? _page;
  bool _loading = true;
  final _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPage();
  }

  Future<void> _loadPage() async {
    final page =
        await ref.read(scannerRepositoryProvider).getScannedPage(widget.pageId);
    if (!mounted) return;
    setState(() {
      _page = page;
      _loading = false;
      if (page != null) {
        _textController.text = page.extractedText;
        if (page.extractedText.trim().isEmpty) {
          _transcriptionError =
              'No readable handwriting or text was detected. Try rotating the image or retrying transcription.';
        } else {
          _transcriptionError = null;
        }
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _retryTranscription({int rotateDelta = 0}) async {
    if (_retranscribing || _page == null) return;
    setState(() {
      _retranscribing = true;
      _transcriptionError = null;
      _rotationDegrees = (_rotationDegrees + rotateDelta) % 360;
    });

    final result = await ref.read(scannerRepositoryProvider).retranscribePage(
          _page!.id,
          rotationDegrees: _rotationDegrees,
          useOriginalImage: _showOriginal && _rotationDegrees == 0,
        );
    final refreshed =
        await ref.read(scannerRepositoryProvider).getScannedPage(_page!.id);

    if (!mounted) return;
    setState(() {
      _retranscribing = false;
      if (refreshed != null) _page = refreshed;
      if (result.hasText) {
        _textController.text = result.fullText;
        _transcriptionError = null;
      } else {
        _transcriptionError = result.errorMessage ??
            'Could not detect readable text. Try rotating or improving lighting.';
      }
    });
  }

  Future<void> _copyTranscription() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No transcribed text to copy.')),
      );
      return;
    }
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transcription copied to clipboard.')),
      );
    }
  }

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
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == true) {
      await ref
          .read(scannerRepositoryProvider)
          .updateBlockText(block.id, ctrl.text.trim());
      await _loadPage();
    }
    ctrl.dispose();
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
            icon: Icon(
              _showOriginal ? Icons.auto_fix_high : Icons.photo_outlined,
              size: 18,
            ),
            label: Text(_showOriginal ? 'Processed' : 'Original'),
          ),
        ],
      ),
      body: _loading || _page == null
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(context, theme, repo, _page!),
    );
  }

  Widget _buildBody(
    BuildContext context,
    dynamic theme,
    ScannerRepository repo,
    ScannedPage page,
  ) {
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
            height: 280,
            color: theme.secondaryBg,
            child: File(imagePath).existsSync()
                ? InteractiveViewer(
                    child: Image.file(
                      File(imagePath),
                      key: ValueKey('$imagePath-$_rotationDegrees'),
                      fit: BoxFit.contain,
                    ),
                  )
                : const Center(child: Icon(Icons.broken_image_outlined)),
          ),
        ),
        const SizedBox(height: 12),

        // Quick transcription controls: Retry, Rotate 90°, Copy
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              key: const Key('scan_retry_btn'),
              onPressed: _retranscribing ? null : () => _retryTranscription(),
              icon: _retranscribing
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded, size: 18),
              label: Text(_retranscribing ? 'Transcribing…' : 'Retry OCR'),
            ),
            OutlinedButton.icon(
              key: const Key('scan_rotate_retry_btn'),
              onPressed: _retranscribing
                  ? null
                  : () => _retryTranscription(rotateDelta: 90),
              icon: const Icon(Icons.rotate_right_rounded, size: 18),
              label: const Text('Rotate 90°'),
            ),
            OutlinedButton.icon(
              key: const Key('scan_copy_btn'),
              onPressed: _copyTranscription,
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copy'),
            ),
          ],
        ),

        if (_transcriptionError != null) ...[
          const SizedBox(height: 12),
          Container(
            key: const Key('scan_error_banner'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.mutedPink.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.mutedPink),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 20, color: theme.primaryText),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _transcriptionError!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 14),
        Text(
          'Transcribed Text',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        TextField(
          key: const Key('scan_transcription_field'),
          controller: _textController,
          maxLines: 10,
          minLines: 4,
          onChanged: (val) => repo.updateExtractedText(page.id, val),
          decoration: const InputDecoration(
            hintText: 'Extracted handwriting appears here. You can review and edit freely…',
          ),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          key: const Key('scan_attach_original_toggle'),
          contentPadding: EdgeInsets.zero,
          dense: true,
          value: _attachOriginalImage,
          onChanged: (v) => setState(() => _attachOriginalImage = v ?? true),
          title: const Text('Preserve original scanned image in note'),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('scan_save_as_note_btn'),
                onPressed: () async {
                  final edited = _textController.text.trim();
                  await repo.updateExtractedText(page.id, edited);
                  final note = await repo.convertFullPageToNote(
                    page,
                    editedContent: edited,
                    attachOriginalImage: _attachOriginalImage,
                  );
                  if (context.mounted) context.push('/note/${note.id}');
                },
                icon: const Icon(Icons.note_add_outlined, size: 18),
                label: const Text('Save as Aurelia Note'),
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
              return const Text('No text blocks detected yet.');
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
                                  final note =
                                      await repo.convertBlockToNote(block);
                                  if (context.mounted) {
                                    context.push('/note/${note.id}');
                                  }
                                },
                                child: const Text('To Note'),
                              )
                            else
                              TextButton(
                                onPressed: () => context
                                    .push('/note/${block.convertedNoteId}'),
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
  }
}
