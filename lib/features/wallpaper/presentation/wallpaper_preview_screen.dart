import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/grid_alignment_engine.dart';
import 'package:marginalia/features/wallpaper/presentation/composition_canvas_widget.dart';
import 'package:marginalia/features/wallpaper/services/android_wallpaper_service.dart';

enum _PreviewOverlayMode { none, lockScreen, homeScreen }

/// Realistic full-screen phone preview with optional visual-only Android
/// Lock-Screen clock/notifications and Home-Screen icon/dock overlays
/// (never rendered into exported wallpapers), plus safe-area warning banner
/// and exact output resolution selector (1080p / 1440p / Device Native).
class WallpaperPreviewScreen extends ConsumerStatefulWidget {
  const WallpaperPreviewScreen({super.key, required this.composition});

  final WallpaperComposition composition;

  @override
  ConsumerState<WallpaperPreviewScreen> createState() =>
      _WallpaperPreviewScreenState();
}

class _WallpaperPreviewScreenState
    extends ConsumerState<WallpaperPreviewScreen> {
  final _exportKey = GlobalKey();
  _PreviewOverlayMode _overlay = _PreviewOverlayMode.lockScreen;
  WallpaperExportFormat _format = WallpaperExportFormat.png;
  late WallpaperResolution _resolution;
  bool _saving = false;
  bool _applying = false;

  bool get _busy => _saving || _applying;

  @override
  void initState() {
    super.initState();
    _resolution =
        WallpaperResolution.fromKey(widget.composition.outputResolution);
  }

  int _resolvedTargetWidthPx(BuildContext context) {
    if (_resolution == WallpaperResolution.device) {
      final mq = MediaQuery.of(context);
      return (mq.size.width * mq.devicePixelRatio).round().clamp(720, 2160);
    }
    return _resolution.widthPx;
  }

  bool _hasSafeAreaObstruction(double aspectRatio) {
    return widget.composition.elements.any((e) {
      if (e.kind != ElementKind.text && e.kind != ElementKind.notePage) {
        return false;
      }
      final b = ElementBounds.estimate(e, aspectRatio: aspectRatio);
      return b.top < 0.16 || b.bottom > 0.88;
    });
  }

  Future<void> _saveToDevice() async {
    if (_busy) return;
    setState(() => _saving = true);
    try {
      final targetW = _resolvedTargetWidthPx(context);
      final saved = await AndroidWallpaperService.saveWallpaperToDevice(
        boundaryKey: _exportKey,
        storage: ref.read(storageProvider),
        targetWidthPx: targetW,
        format: _format,
      );
      if (mounted) {
        final destination = saved.savedToGallery
            ? 'Pictures/Aurelia'
            : saved.localFile.uri.pathSegments.last;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Saved ${_format.name.toUpperCase()} (${saved.widthPx}px) to $destination',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save wallpaper: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _applyWallpaper(WallpaperTarget target) async {
    if (_busy) return;
    setState(() => _applying = true);
    try {
      final targetW = _resolvedTargetWidthPx(context);
      final tempFile = await AndroidWallpaperService.exportTempWallpaperForApply(
        boundaryKey: _exportKey,
        storage: ref.read(storageProvider),
        targetWidthPx: targetW,
      );
      try {
        final ok = await AndroidWallpaperService.setAsAndroidWallpaper(
          file: tempFile,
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
      } finally {
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not apply wallpaper: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  void _showApplySheet() {
    if (_busy) return;
    final preferredTarget = switch (_overlay) {
      _PreviewOverlayMode.lockScreen => WallpaperTarget.lock,
      _PreviewOverlayMode.homeScreen => WallpaperTarget.home,
      _PreviewOverlayMode.none => WallpaperTarget.both,
    };

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Set as Android Wallpaper'),
              subtitle:
                  Text('Only your composition is applied — no overlays or UI'),
            ),
            for (final t in WallpaperTarget.values)
              ListTile(
                leading: Icon(
                  t == WallpaperTarget.lock
                      ? Icons.lock_outline_rounded
                      : t == WallpaperTarget.home
                          ? Icons.home_outlined
                          : Icons.wallpaper_rounded,
                ),
                title: Text(t.label),
                trailing: t == preferredTarget
                    ? const Icon(Icons.check_circle_outline_rounded, size: 18)
                    : null,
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
    final showWarning =
        _overlay != _PreviewOverlayMode.none && _hasSafeAreaObstruction(ratio);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Centered realistic rounded phone frame
            Center(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 56, 12, 92),
                child: AspectRatio(
                  aspectRatio: ratio,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 2.5,
                      ),
                      boxShadow: const [
                        BoxShadow(blurRadius: 28, color: Colors.black87),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Pure exportable composition (zero Aurelia UI or fake clock)
                        RepaintBoundary(
                          key: _exportKey,
                          child: CompositionCanvasWidget(
                            composition: widget.composition,
                            interactive: false,
                            highRes: true,
                            aspectRatio: ratio,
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
                    tooltip: 'Back to editor',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const Spacer(),
                  SegmentedButton<_PreviewOverlayMode>(
                    segments: const [
                      ButtonSegment(
                          value: _PreviewOverlayMode.none, label: Text('Clean')),
                      ButtonSegment(
                          value: _PreviewOverlayMode.lockScreen,
                          label: Text('Lock')),
                      ButtonSegment(
                          value: _PreviewOverlayMode.homeScreen,
                          label: Text('Home')),
                    ],
                    selected: {_overlay},
                    onSelectionChanged: (s) => setState(() => _overlay = s.first),
                  ),
                ],
              ),
            ),

            // Safe-area warning banner (visual only)
            if (showWarning)
              Positioned(
                top: 62,
                left: 20,
                right: 20,
                child: Material(
                  color: Colors.amber.shade900.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: Colors.white, size: 16),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Some text may sit behind the clock or dock.',
                            style: TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.amber.shade100,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: Size.zero,
                          ),
                          child:
                              const Text('Adjust', style: TextStyle(fontSize: 11)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Bottom export controls: compact selectors + icon-only Save & Apply
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.80),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: DropdownButton<WallpaperResolution>(
                        value: _resolution,
                        isDense: true,
                        dropdownColor: Colors.grey.shade900,
                        iconEnabledColor: Colors.white70,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                        underline: const SizedBox.shrink(),
                        items: WallpaperResolution.values
                            .map((r) => DropdownMenuItem(
                                  value: r,
                                  child: Text(r.label),
                                ))
                            .toList(),
                        onChanged: _busy
                            ? null
                            : (v) {
                                if (v != null) setState(() => _resolution = v);
                              },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: DropdownButton<WallpaperExportFormat>(
                        value: _format,
                        isDense: true,
                        dropdownColor: Colors.grey.shade900,
                        iconEnabledColor: Colors.white70,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(
                            value: WallpaperExportFormat.png,
                            child: Text('PNG'),
                          ),
                          DropdownMenuItem(
                            value: WallpaperExportFormat.jpeg,
                            child: Text('JPEG'),
                          ),
                        ],
                        onChanged: _busy
                            ? null
                            : (v) {
                                if (v != null) setState(() => _format = v);
                              },
                      ),
                    ),
                    const Spacer(),
                    Semantics(
                      button: true,
                      label: 'Save wallpaper',
                      child: Tooltip(
                        message: 'Save wallpaper',
                        child: SizedBox(
                          width: 48,
                          height: 44,
                          child: OutlinedButton(
                            key: const Key('wallpaper_save_button'),
                            onPressed: _busy ? null : _saveToDevice,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.08),
                              side: const BorderSide(color: Colors.white30),
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _saving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.download_rounded, size: 22),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Semantics(
                      button: true,
                      label: 'Apply wallpaper',
                      child: Tooltip(
                        message: 'Apply wallpaper',
                        child: SizedBox(
                          width: 48,
                          height: 44,
                          child: FilledButton(
                            key: const Key('wallpaper_apply_button'),
                            onPressed: _busy ? null : _showApplySheet,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF5F7255),
                              foregroundColor: const Color(0xFFFFFDF6),
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _applying
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFFFFFDF6),
                                    ),
                                  )
                                : const Icon(Icons.wallpaper_rounded, size: 22),
                          ),
                        ),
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
          const SizedBox(height: 36),
          Text(
            '9:41',
            style: TextStyle(
              fontSize: 52,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.85),
              shadows: const [Shadow(blurRadius: 10, color: Colors.black45)],
            ),
          ),
          Text(
            'Friday, January 1',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.82),
              shadows: const [Shadow(blurRadius: 8, color: Colors.black45)],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              children: [
                Icon(Icons.notifications_none_rounded,
                    color: Colors.white.withValues(alpha: 0.72), size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Notification preview area',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(bottom: 22),
            child: Icon(Icons.lock_outline_rounded,
                color: Colors.white.withValues(alpha: 0.65), size: 20),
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final iconSize = (constraints.maxWidth * 0.16).clamp(22.0, 38.0);
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '9:41',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.wifi_rounded,
                            size: 12,
                            color: Colors.white.withValues(alpha: 0.75)),
                        const SizedBox(width: 4),
                        Icon(Icons.battery_full_rounded,
                            size: 12,
                            color: Colors.white.withValues(alpha: 0.75)),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                // Subtle app icon row preview
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    4,
                    (_) => Container(
                      width: iconSize,
                      height: iconSize,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white24),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Dock row
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      4,
                      (_) => Container(
                        width: iconSize,
                        height: iconSize,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
