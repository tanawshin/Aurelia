import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/theme/botanical_decorations.dart';
import 'package:marginalia/core/theme/marginalia_theme.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/connections/data/connections_repository.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';

class ConnectionsScreen extends ConsumerStatefulWidget {
  const ConnectionsScreen({super.key});

  @override
  ConsumerState<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends ConsumerState<ConnectionsScreen> {
  String? _selectedNoteId;

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).activeTheme;
    final notesAsync = ref.watch(allNotesProvider);
    final linksAsync = ref.watch(allConfirmedLinksProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ThemedBackgroundSurface(
        theme: theme,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Connections',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          Text(
                            'Pinch to zoom, drag to pan, tap a node to explore',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _showConnectDialog(context),
                      icon: const Icon(Icons.add_link_rounded, size: 18),
                      label: const Text('Link'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: notesAsync.when(
                  data: (notes) => linksAsync.when(
                    data: (links) {
                      if (notes.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Text(
                              'Your knowledge graph will bloom here as you write and connect notes.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: theme.secondaryText),
                            ),
                          ),
                        );
                      }

                      final positions = _computeCircularClusterLayout(notes, links);
                      final selectedNote = notes
                          .where((n) => n.id == _selectedNoteId)
                          .firstOrNull;

                      return Stack(
                        children: [
                          InteractiveViewer(
                            minScale: 0.4,
                            maxScale: 2.5,
                            boundaryMargin: const EdgeInsets.all(400),
                            child: SizedBox(
                              width: 1000,
                              height: 1000,
                              child: Stack(
                                children: [
                                  CustomPaint(
                                    size: const Size(1000, 1000),
                                    painter: _GraphEdgesPainter(
                                      links: links,
                                      positions: positions,
                                      selectedNoteId: _selectedNoteId,
                                      theme: theme,
                                    ),
                                  ),
                                  ...notes.map((note) {
                                    final pos = positions[note.id]!;
                                    final isSelected = note.id == _selectedNoteId;
                                    final degree = links
                                        .where((l) =>
                                            l.sourceNoteId == note.id ||
                                            l.targetNoteId == note.id)
                                        .length;
                                    final radius = (18 + degree * 3).clamp(18, 34).toDouble();

                                    return Positioned(
                                      left: pos.dx - radius - 36,
                                      top: pos.dy - radius,
                                      width: (radius + 36) * 2,
                                      child: GestureDetector(
                                        onTap: () =>
                                            setState(() => _selectedNoteId = note.id),
                                        onDoubleTap: () =>
                                            context.push('/note/${note.id}'),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            AnimatedContainer(
                                              duration: const Duration(milliseconds: 180),
                                              width: radius * 2,
                                              height: radius * 2,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: isSelected
                                                    ? theme.primaryAccent
                                                    : (note.isFragment
                                                        ? theme.mutedPink
                                                        : theme.cardBg),
                                                border: Border.all(
                                                  color: isSelected
                                                      ? theme.warmBrown
                                                      : theme.primaryAccent,
                                                  width: isSelected ? 2.5 : 1.5,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: theme.warmBrown
                                                        .withValues(alpha: 0.14),
                                                    blurRadius: 6,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: Center(
                                                child: Text(
                                                  '${degree > 0 ? degree : '•'}',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: isSelected
                                                        ? theme.cardBg
                                                        : theme.primaryText,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: theme.cardBg.withValues(alpha: 0.9),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                note.title.isEmpty
                                                    ? (note.isFragment
                                                        ? 'Fragment'
                                                        : 'Untitled')
                                                    : note.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(color: theme.primaryText),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                          if (selectedNote != null)
                            Positioned(
                              left: 16,
                              right: 16,
                              bottom: 16,
                              child: PaperCard(
                                theme: theme,
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            selectedNote.title.isEmpty
                                                ? 'Untitled'
                                                : selectedNote.title,
                                            style: Theme.of(context).textTheme.titleMedium,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (selectedNote.content.isNotEmpty)
                                            Text(
                                              selectedNote.content,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context).textTheme.bodySmall,
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    FilledButton(
                                      onPressed: () =>
                                          context.push('/note/${selectedNote.id}'),
                                      child: const Text('Open'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('Error: $e')),
                  ),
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

  Map<String, Offset> _computeCircularClusterLayout(
    List<Note> notes,
    List<NoteLink> links,
  ) {
    final map = <String, Offset>{};
    const center = Offset(500, 420);
    final n = notes.length;
    if (n == 1) {
      map[notes.first.id] = center;
      return map;
    }

    final radius = (130.0 + n * 16.0).clamp(140.0, 380.0);
    for (var i = 0; i < n; i++) {
      final angle = (2 * math.pi * i) / n - math.pi / 2;
      map[notes[i].id] = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
    }
    return map;
  }

  Future<void> _showConnectDialog(BuildContext context) async {
    final notes = await ref.read(journalRepositoryProvider).watchAllNotes().first;
    if (notes.length < 2) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Create at least two notes to connect them.')),
        );
      }
      return;
    }

    String sourceId = notes.first.id;
    String targetId = notes[1].id;
    final labelCtrl = TextEditingController();

    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Connect Two Notes'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: sourceId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'From note'),
                items: notes
                    .map((n) => DropdownMenuItem(
                          value: n.id,
                          child: Text(n.title.isEmpty ? 'Untitled' : n.title),
                        ))
                    .toList(),
                onChanged: (v) => setLocal(() => sourceId = v ?? sourceId),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: targetId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'To note'),
                items: notes
                    .map((n) => DropdownMenuItem(
                          value: n.id,
                          child: Text(n.title.isEmpty ? 'Untitled' : n.title),
                        ))
                    .toList(),
                onChanged: (v) => setLocal(() => targetId = v ?? targetId),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: labelCtrl,
                decoration: const InputDecoration(
                  labelText: 'Relationship label (optional)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Connect')),
          ],
        ),
      ),
    );

    if (ok == true && sourceId != targetId) {
      await ref.read(connectionsRepositoryProvider).linkNotes(
            sourceNoteId: sourceId,
            targetNoteId: targetId,
            label: labelCtrl.text.trim(),
          );
    }
  }
}

class _GraphEdgesPainter extends CustomPainter {
  _GraphEdgesPainter({
    required this.links,
    required this.positions,
    required this.selectedNoteId,
    required this.theme,
  });

  final List<NoteLink> links;
  final Map<String, Offset> positions;
  final String? selectedNoteId;
  final MarginaliaThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    for (final link in links) {
      final a = positions[link.sourceNoteId];
      final b = positions[link.targetNoteId];
      if (a == null || b == null) continue;

      final highlighted =
          link.sourceNoteId == selectedNoteId || link.targetNoteId == selectedNoteId;
      final paint = Paint()
        ..color = highlighted
            ? theme.primaryAccent
            : theme.warmBrown.withValues(alpha: 0.35)
        ..strokeWidth = highlighted ? 2.4 : 1.4
        ..style = PaintingStyle.stroke;

      canvas.drawLine(a, b, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GraphEdgesPainter oldDelegate) =>
      oldDelegate.links != links || oldDelegate.selectedNoteId != selectedNoteId;
}
