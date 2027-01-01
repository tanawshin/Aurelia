import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/features/echoes/services/local_notification_service.dart';
import 'package:uuid/uuid.dart';

class EchoItem {
  const EchoItem({
    required this.note,
    required this.reason,
    required this.category,
  });

  final Note note;
  final String reason;
  /// on_this_day | forgotten | unfinished | quotation | time_capsule
  final String category;
}

class EchoesRepository {
  EchoesRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  /// Computes local resurfacing echoes across five categories:
  /// 1. Notes written on the same date in previous years
  /// 2. Notes not opened in a long time (>14 days)
  /// 3. Unfinished thoughts (memory fragments)
  /// 4. Old quotations (notes containing `>` or quotation marks)
  /// 5. Due Time Capsules
  Future<List<EchoItem>> computeEchoes() async {
    final now = DateTime.now();
    final allNotes = await (_db.select(_db.notes)
          ..where((t) => t.isArchived.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.lastOpenedAt)]))
        .get();

    final echoes = <EchoItem>[];
    final seenNoteIds = <String>{};

    // 1. Due time capsules first
    final dueCapsules = await (_db.select(_db.echoSchedule)
          ..where(
            (t) =>
                t.isCompleted.equals(false) &
                t.triggerAt.isSmallerOrEqualValue(now),
          ))
        .get();
    for (final c in dueCapsules) {
      final note = allNotes.where((n) => n.id == c.noteId).firstOrNull;
      if (note != null && seenNoteIds.add(note.id)) {
        echoes.add(EchoItem(
          note: note,
          reason: 'Time Capsule: ${c.label}',
          category: 'time_capsule',
        ));
      }
    }

    // 2. On this day in previous years
    for (final n in allNotes) {
      if (n.createdAt.month == now.month &&
          n.createdAt.day == now.day &&
          n.createdAt.year < now.year &&
          seenNoteIds.add(n.id)) {
        final yearsAgo = now.year - n.createdAt.year;
        echoes.add(EchoItem(
          note: n,
          reason: 'Written $yearsAgo ${yearsAgo == 1 ? 'year' : 'years'} ago today',
          category: 'on_this_day',
        ));
      }
    }

    // 3. Unopened for a long time (>14 days)
    final cutoff = now.subtract(const Duration(days: 14));
    for (final n in allNotes) {
      if (n.lastOpenedAt.isBefore(cutoff) && seenNoteIds.add(n.id)) {
        final days = now.difference(n.lastOpenedAt).inDays;
        echoes.add(EchoItem(
          note: n,
          reason: 'Unopened for $days days',
          category: 'forgotten',
        ));
        if (echoes.length >= 6) break;
      }
    }

    // 4. Unfinished memory fragments
    for (final n in allNotes.where((n) => n.isFragment)) {
      if (seenNoteIds.add(n.id)) {
        echoes.add(EchoItem(
          note: n,
          reason: 'Unfinished memory fragment',
          category: 'unfinished',
        ));
        if (echoes.length >= 9) break;
      }
    }

    // 5. Quotations
    for (final n in allNotes) {
      if ((n.content.contains('>') || n.content.contains('"') || n.content.contains('“')) &&
          seenNoteIds.add(n.id)) {
        echoes.add(EchoItem(
          note: n,
          reason: 'Saved quotation',
          category: 'quotation',
        ));
        if (echoes.length >= 12) break;
      }
    }

    // Fallback: if archive is brand new (<14 days old), surface the oldest note
    if (echoes.isEmpty && allNotes.isNotEmpty) {
      echoes.add(EchoItem(
        note: allNotes.first,
        reason: 'From your archive',
        category: 'forgotten',
      ));
    }

    return echoes;
  }

  Stream<List<EchoScheduleData>> watchUpcomingCapsules() {
    return (_db.select(_db.echoSchedule)
          ..where((t) => t.isCompleted.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.triggerAt)]))
        .watch();
  }

  Future<EchoScheduleData> scheduleTimeCapsule({
    required String noteId,
    required DateTime triggerAt,
    required String label,
    String? noteTitle,
  }) async {
    final id = _uuid.v4();
    final notificationId = math.Random().nextInt(1 << 30);

    await _db.into(_db.echoSchedule).insert(
          EchoScheduleCompanion.insert(
            id: id,
            noteId: noteId,
            triggerAt: triggerAt,
            label: Value(label),
            notificationId: Value(notificationId),
            createdAt: DateTime.now(),
          ),
        );

    try {
      await LocalNotificationService.instance.scheduleTimeCapsule(
        notificationId: notificationId,
        title: 'Aurelia Time Capsule',
        body: (noteTitle != null && noteTitle.trim().isNotEmpty)
            ? 'Time to revisit "$noteTitle"'
            : 'A forgotten thought is ready to resurface.',
        triggerAt: triggerAt,
      );
    } catch (_) {
      // Notification scheduling is optional if permission is not granted
    }

    return (_db.select(_db.echoSchedule)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> completeCapsule(String capsuleId, int notificationId) async {
    await (_db.update(_db.echoSchedule)..where((t) => t.id.equals(capsuleId)))
        .write(const EchoScheduleCompanion(isCompleted: Value(true)));
    await LocalNotificationService.instance.cancel(notificationId);
  }

  Future<void> deleteCapsule(String capsuleId, int notificationId) async {
    await (_db.delete(_db.echoSchedule)..where((t) => t.id.equals(capsuleId))).go();
    await LocalNotificationService.instance.cancel(notificationId);
  }
}

final echoesRepositoryProvider = Provider<EchoesRepository>((ref) {
  return EchoesRepository(ref.watch(databaseProvider));
});

final echoesListProvider = FutureProvider<List<EchoItem>>((ref) {
  return ref.watch(echoesRepositoryProvider).computeEchoes();
});

final upcomingCapsulesProvider = StreamProvider<List<EchoScheduleData>>((ref) {
  return ref.watch(echoesRepositoryProvider).watchUpcomingCapsules();
});
