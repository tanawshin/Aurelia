import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/fonts/aurelia_fonts.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';
import 'package:marginalia/features/journal/data/note_customization_repository.dart';

void main() {
  late AppDatabase db;
  late Directory tempDir;
  late MarginaliaStorage storage;
  late JournalRepository journalRepo;
  late NoteCustomizationRepository customRepo;

  setUp(() async {
    db = AppDatabase.inMemory();
    tempDir = await Directory.systemTemp.createTemp('aurelia_v2_test_');
    storage = await MarginaliaStorage.initializeAt(tempDir);
    journalRepo = JournalRepository(db);
    customRepo = NoteCustomizationRepository(db, storage);
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('Expanded AureliaFonts includes Liberation Serif, Retro Horror, and only OFL/Apache fonts', () {
    final ids = AureliaFonts.all.map((f) => f.id).toSet();
    expect(ids, contains('liberation_serif'));
    expect(ids, contains('libre_baskerville'));
    expect(ids, contains('inter'));
    expect(ids, contains('caveat'));
    expect(ids, contains('special_elite'));
    expect(ids, contains('retro_horror'));
    for (final f in AureliaFonts.all) {
      expect(
        f.license == 'SIL OFL 1.1' || f.license == 'Apache 2.0',
        isTrue,
        reason: '${f.displayName} must use OFL or Apache 2.0 license',
      );
    }
  });

  test('Per-note background appearance persists independently per note', () async {
    final noteA = await journalRepo.createNote(title: 'Note A', content: 'First');
    final noteB = await journalRepo.createNote(title: 'Note B', content: 'Second');

    await customRepo.saveAppearance(
      NoteAppearancesCompanion.insert(
        noteId: noteA.id,
        backgroundImagePath: const Value('/tmp/flower.jpg'),
        displayMode: const Value('contain'),
        placementMode: const Value('journal_page'),
        opacity: const Value(0.6),
        blur: const Value(4.5),
        textColor: const Value(0xFFFDFBF5),
        updatedAt: DateTime.now(),
      ),
    );

    final loadedA = await customRepo.getAppearance(noteA.id);
    final loadedB = await customRepo.getAppearance(noteB.id);

    expect(loadedA?.backgroundImagePath, '/tmp/flower.jpg');
    expect(loadedA?.placementMode, 'journal_page');
    expect(loadedA?.textColor, 0xFFFDFBF5);
    expect(loadedB, isNull);
  });

  test('Per-note typography persists title and body fonts independently', () async {
    final note = await journalRepo.createNote(title: 'Retro Note', content: 'Body');

    await customRepo.saveTypography(
      NoteTypographiesCompanion.insert(
        noteId: note.id,
        titleFontId: const Value('retro_horror'),
        bodyFontId: const Value('liberation_serif'),
        fontSize: const Value(19.0),
        lineSpacing: const Value(1.8),
        letterSpacing: const Value(0.5),
        updatedAt: DateTime.now(),
      ),
    );

    final loaded = await customRepo.getTypography(note.id);
    expect(loaded?.titleFontId, 'retro_horror');
    expect(loaded?.bodyFontId, 'liberation_serif');
    expect(loaded?.fontSize, 19.0);
  });
}
