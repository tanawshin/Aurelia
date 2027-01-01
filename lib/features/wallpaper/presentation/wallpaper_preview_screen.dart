import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/presentation/composition_canvas_widget.dart';
import 'package:marginalia/features/wallpaper/services/android_wallpaper_service.dart';

enum _PreviewOverlayMode { none, lockScreen, homeScreen }

/// Realistic full-screen phone preview with optional visual-only Android
/// Lock-Screen clock / Home-Screen icon overlays (never rendered into exports).
class WallpaperPreviewScreen extends ConsumerStatefulWidget {
  const WallpaperPreviewScreen({super.key, required this.composition});

  final WallpaperComposition composition;

  @override
  ConsumerState<WallpaperPreviewScreen> createState() => _WallpaperPreviewScreenState();
}

class _WallpaperPreviewScreenState extends ConsumerState<WallpaperPreviewScreen> {
  final _exportKey = GlobalKey();
  _PreviewOverlayMode _overlay = _PreviewOverlayMode.lockScreen;
  WallpaperExportFormat _format = WallpaperExportFormat.png;
  bool _busy = false;

  Future<void> _saveToDevice() async {
    setState(() => _busy = true);
    try {
      final file = await AndroidWallpaperService.exportBoundaryToFile(
        boundaryKey: _exportKey,
        storage: ref.read(storageProvider),
        pixelRatio: 3.0,
        format: _format,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved ${_format.name.toUpperCase()}: ${file.uri.pathSegments.last}'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _applyWallpaper(WallpaperTarget target) async {
    setState(() => _busy = true);
    try {
      final file = await AndroidWallpaperService.exportBoundaryToFile(
        boundaryKey: _exportKey,
        storage: ref.read(storageProvider),
        pixelRatio: 3.0,
        format: WallpaperExportFormat.png,
      );
      final ok = await AndroidWallpaperService.setAsAndroidWallpaper(
        file: file,
        target: target,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'Wallpaper applied to ${target.label}'
                  : 'Android did not confirm wallpaper application',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not apply wallpaper: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showApplySheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Set as Android Wallpaper'),
              subtitle: Text('Only your composition is applied — no overlays or UI'),
            ),
            for (final t in WallpaperTarget.values)
              ListTile(
                leading: const Icon(Icons.wallpaper_rounded),
                title: Text(t.label),
                onTap: () {
                  Navigator.pop(ctx);
                  _applyWallpaper(t);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final ratio = widget.composition.resolvedAspectRatio(screenSize);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Centered realistic phone canvas
            Center(
              child: AspectRatio(
                aspectRatio: ratio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Pure exportable composition (zero Aurelia UI or fake clock)
                    RepaintBoundary(
                      key: _exportKey,
                      child: CompositionCanvasWidget(
                        composition: widget.composition,
                        interactive: false,
                      ),
                    ),

                    // Optional visual-only Android Lock/Home preview overlay
                    if (_overlay == _PreviewOverlayMode.lockScreen)
                      const _LockScreenGuide(),
                    if (_overlay == _PreviewOverlayMode.homeScreen)
                      const _HomeScreenGuide(),
                  ],
                ),
              ),
            ),

            // Top bar
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const Spacer(),
                  SegmentedButton<_PreviewOverlayMode>(
                    segments: const [
                      ButtonSegment(value: _PreviewOverlayMode.none, label: Text('Clean')),
                      ButtonSegment(value: _PreviewOverlayMode.lockScreen, label: Text('Lock')),
                      ButtonSegment(value: _PreviewOverlayMode.homeScreen, label: Text('Home')),
                    ],
                    selected: {_overlay},
                    onSelectionChanged: (s) => setState(() => _overlay = s.first),
                  ),
                ],
              ),
            ),

            // Bottom export controls
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    DropdownButton<WallpaperExportFormat>(
                      value: _format,
                      dropdownColor: Colors.grey.shade900,
                      style: const TextStyle(color: Colors.white),
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(value: WallpaperExportFormat.png, child: Text('PNG')),
                        DropdownMenuItem(value: WallpaperExportFormat.jpeg, child: Text('JPEG')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _format = v);
                      },
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _saveToDevice,
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: const Text('Save'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _busy ? null : _showApplySheet,
                        icon: const Icon(Icons.wallpaper_rounded, size: 18),
                        label: const Text('Set Wallpaper'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LockScreenGuide extends StatelessWidget {
  const _LockScreenGuide();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Column(
        children: [
          const SizedBox(height: 44),
          Text(
            '9:41',
            style: TextStyle(
              fontSize: 54,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.85),
              shadows: const [Shadow(blurRadius: 10, color: Colors.black45)],
            ),
          ),
          Text(
            'Friday, January 1',
            style: TextStyle(
              fontSize: 15,
              color: Colors.white.withValues(alpha: 0.8),
              shadows: const [Shadow(blurRadius: 8, color: Colors.black45)],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Icon(Icons.lock_outline_rounded,
                color: Colors.white.withValues(alpha: 0.65), size: 22),
          ),
        ],
      ),
    );
  }
}

class _HomeScreenGuide extends StatelessWidget {
  const _HomeScreenGuide();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 40, 22, 24),
        child: Column(
          children: [
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                4,
                (_) => Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white38),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
