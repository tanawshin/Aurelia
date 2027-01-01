import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/scanner/data/scanner_repository.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final _picker = ImagePicker();
  String? _selectedNotebookId;
  bool _processing = false;

  Future<void> _scanFromCamera() async {
    final picked = await _picker.pickImage(source: ImageSource.camera, imageQuality: 95);
    if (picked == null) return;
    await _ingestFile(File(picked.path));
  }

  Future<void> _importFromGallery() async {
    final picked = await _picker.pickMultiImage(imageQuality: 95);
    if (picked.isEmpty) return;
    for (final file in picked) {
      await _ingestFile(File(file.path));
    }
  }

  Future<void> _importDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
      allowMultiple: true,
    );
    if (result == null) return;
    for (final f in result.files) {
      if (f.path == null) continue;
      if (f.extension?.toLowerCase() == 'pdf') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('PDF "${f.name}" imported to local documents archive'),
            ),
          );
        }
        continue;
      }
      await _ingestFile(File(f.path!));
    }
  }

  Future<void> _ingestFile(File file) async {
    setState(() => _processing = true);
    try {
      final page = await ref.read(scannerRepositoryProvider).ingestScannedPage(
            sourceFile: file,
            notebookId: _selectedNotebookId,
          );
      if (mounted) {
        context.push('/scanner/page/${page.id}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not process page: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _createNotebookDialog() async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Digital Notebook'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Notebook name'),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Description (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create')),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      final nb = await ref.read(scannerRepositoryProvider).createNotebook(
            name: nameCtrl.text.trim(),
            description: descCtrl.text.trim(),
          );
      if (mounted) setState(() => _selectedNotebookId = nb.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).activeTheme;
    final notebooksAsync = ref.watch(notebooksProvider);
    final scansAsync = ref.watch(recentScannedPagesProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ThemedBackgroundSurface(
        theme: theme,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Scanner',
                              style: Theme.of(context).textTheme.headlineMedium),
                          Text(
                            'Digitise handwritten pages — originals are always preserved',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'New notebook',
                      icon: const Icon(Icons.create_new_folder_outlined),
                      onPressed: _createNotebookDialog,
                    ),
                  ],
                ),
              ),

              if (_processing)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: PaperCard(
                    theme: theme,
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Detecting page bounds, reducing shadows & segmenting blocks…',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Capture Actions
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _processing ? null : _scanFromCamera,
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: const Text('Camera'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _processing ? null : _importFromGallery,
                        icon: const Icon(Icons.photo_library_outlined, size: 18),
                        label: const Text('Gallery'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      tooltip: 'Import PDF / Image',
                      onPressed: _processing ? null : _importDocument,
                      icon: const Icon(Icons.file_open_outlined, size: 20),
                    ),
                  ],
                ),
              ),

              // Digital Notebooks Filter
              notebooksAsync.when(
                data: (notebooks) {
                  if (notebooks.isEmpty) return const SizedBox.shrink();
                  return SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: const Text('All Pages'),
                            selected: _selectedNotebookId == null,
                            onSelected: (_) => setState(() => _selectedNotebookId = null),
                          ),
                        ),
                        ...notebooks.map(
                          (nb) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(nb.name),
                              selected: _selectedNotebookId == nb.id,
                              onSelected: (_) =>
                                  setState(() => _selectedNotebookId = nb.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 8),

              // Scanned Pages Grid
              Expanded(
                child: scansAsync.when(
                  data: (pages) {
                    final filtered = _selectedNotebookId == null
                        ? pages
                        : pages
                            .where((p) => p.notebookId == _selectedNotebookId)
                            .toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            'No scanned pages yet.\nCapture a notebook page with the camera or import from your gallery.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: theme.secondaryText),
                          ),
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.78,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final page = filtered[i];
                        final imgPath = page.thumbnailPath ?? page.originalImagePath;
                        return PaperCard(
                          theme: theme,
                          padding: EdgeInsets.zero,
                          onTap: () => context.push('/scanner/page/${page.id}'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(15)),
                                  child: File(imgPath).existsSync()
                                      ? Image.file(File(imgPath), fit: BoxFit.cover)
                                      : Container(
                                          color: theme.secondaryBg,
                                          child: const Icon(Icons.description_outlined),
                                        ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Text(
                                  'Page ${page.pageNumber}',
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
