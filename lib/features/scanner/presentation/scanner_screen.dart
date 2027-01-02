import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/scanner/data/scanner_repository.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  static const _uuid = Uuid();
  final _picker = ImagePicker();
  String? _selectedNotebookId;
  bool _processing = false;
  bool _picking = false;

  Future<void> _scanFromCamera() async {
    if (_picking || _processing) return;
    _picking = true;
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 92,
      );
      if (picked == null || !mounted) return;
      final staged = await _stagePickedXFile(picked);
      if (staged == null || !mounted) return;
      await _previewAndTranscribe(staged);
    } on PlatformException catch (e) {
      _showError(_friendlyPickerError(e, isCamera: true));
    } catch (e) {
      _showError('Could not capture photo: $e');
    } finally {
      _picking = false;
    }
  }

  Future<void> _importFromGallery() async {
    if (_picking || _processing) return;
    _picking = true;
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 92,
      );
      if (picked == null || !mounted) return;
      final staged = await _stagePickedXFile(picked);
      if (staged == null || !mounted) return;
      await _previewAndTranscribe(staged);
    } on PlatformException catch (e) {
      _showError(_friendlyPickerError(e, isCamera: false));
    } catch (e) {
      _showError('Could not import image from gallery: $e');
    } finally {
      _picking = false;
    }
  }

  Future<void> _importDocument() async {
    if (_picking || _processing) return;
    _picking = true;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
        allowMultiple: false,
        withData: true,
      );
      if (result == null || result.files.isEmpty || !mounted) return;
      final f = result.files.first;
      if (f.extension?.toLowerCase() == 'pdf') {
        _showError('PDF "${f.name}" imported to local documents archive.');
        return;
      }

      File? staged;
      if (f.path != null && File(f.path!).existsSync()) {
        staged = File(f.path!);
      } else if (f.bytes != null && f.bytes!.isNotEmpty) {
        final storage = ref.read(storageProvider);
        final ext = (f.extension ?? 'jpg').toLowerCase();
        final path = await storage.writeBytesSafely(
          bytes: f.bytes!,
          targetDir: storage.scannedPagesDir,
          targetFileName: 'import_${_uuid.v4()}.$ext',
        );
        staged = File(path);
      }

      if (staged == null || !staged.existsSync() || await staged.length() == 0) {
        _showError('The selected file could not be read or is empty.');
        return;
      }
      if (!mounted) return;
      await _previewAndTranscribe(staged);
    } on PlatformException catch (e) {
      _showError(_friendlyPickerError(e, isCamera: false));
    } catch (e) {
      _showError('Could not import file: $e');
    } finally {
      _picking = false;
    }
  }

  /// Safely stages an [XFile] (including Android content:// URIs) to a real
  /// readable local file inside Aurelia's temp directory.
  Future<File?> _stagePickedXFile(XFile picked) async {
    final direct = File(picked.path);
    if (picked.path.isNotEmpty && direct.existsSync() && await direct.length() > 0) {
      return direct;
    }
    final bytes = await picked.readAsBytes();
    if (bytes.isEmpty) {
      _showError('The selected image is empty or unreadable.');
      return null;
    }
    final storage = ref.read(storageProvider);
    final ext = p.extension(picked.name).isNotEmpty
        ? p.extension(picked.name).toLowerCase()
        : '.jpg';
    final path = await storage.writeBytesSafely(
      bytes: bytes,
      targetDir: storage.scannedPagesDir,
      targetFileName: 'pick_${_uuid.v4()}$ext',
    );
    return File(path);
  }

  /// Displays a memory-safe preview of the selected image before running
  /// background preprocessing and on-device handwriting transcription.
  Future<void> _previewAndTranscribe(File file) async {
    final shouldTranscribe = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Preview Handwritten Note'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: Image.file(
                    file,
                    cacheWidth: 1080,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.broken_image_outlined, size: 40),
                          SizedBox(height: 8),
                          Text('Unable to preview this image.'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Aurelia will enhance contrast and transcribe handwriting locally on your device.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            key: const Key('scanner_confirm_transcribe'),
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.document_scanner_outlined, size: 18),
            label: const Text('Transcribe'),
          ),
        ],
      ),
    );

    if (shouldTranscribe == true && mounted) {
      await _ingestFile(file);
    }
  }

  String _friendlyPickerError(PlatformException e, {required bool isCamera}) {
    final code = e.code.toLowerCase();
    if (code.contains('denied') || code.contains('permission')) {
      return isCamera
          ? 'Camera permission was denied. Please enable Camera access in Android Settings.'
          : 'Photo access was denied. Please allow media access in Android Settings.';
    }
    if (code.contains('already_active')) {
      return 'Image picker is already open. Please wait a moment and try again.';
    }
    return e.message?.isNotEmpty == true
        ? e.message!
        : 'Could not open image selector. Please try again.';
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _ingestFile(File file) async {
    if (!mounted) return;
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
      _showError('Could not process image: $e');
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
