import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:marginalia/core/autosave/autosave_controller.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/storage/backup_service.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:marginalia/features/connections/data/connections_repository.dart';
import 'package:marginalia/features/echoes/data/echoes_repository.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';

void main() {
  late AppDatabase db;
  late JournalRepository journalRepo;
  late ConnectionsRepository connectionsRepo;
  late EchoesRepository echoesRepo;

  setUp(() {
    db = AppDatabase.inMemory();
    journalRepo = JournalRepository(db);
    connectionsRepo = ConnectionsRepository(db);
    echoesRepo = EchoesRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('SQLite database passes PRAGMA integrity_check', () async {
    final healthy = await db.checkIntegrity();
    expect(healthy, isTrue);
  });

  test('Autosave persists changes transactionally and recovers crash drafts', () async {
    final note = await journalRepo.createNote(title: 'Initial', content: 'Hello');

    // Simulate crash: write recovery draft newer than note.updatedAt
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await journalRepo.writeDraftRecovery(
      noteId: note.id,
      title: 'Recovered Title',
      content: 'Recovered body text after unexpected termination.',
      cursorOffset: 15,
      scrollOffset: 42.0,
    );

    final autosave = AutosaveController(
      noteId: note.id,
      repository: journalRepo,
      debounceDuration: const Duration(milliseconds: 50),
    );

    final restored = await autosave.initialize(
      persistedTitle: note.title,
      persistedContent: note.content,
      persistedCursor: note.cursorOffset,
      persistedScroll: note.scrollOffset,
      persistedUpdatedAt: note.updatedAt,
    );

    expect(restored.recovered, isTrue);
    expect(restored.title, 'Recovered Title');
    expect(restored.cursor, 15);
    expect(autosave.status, AutosaveStatus.saved);

    final persisted = await journalRepo.getNoteById(note.id);
    expect(persisted?.title, 'Recovered Title');
    expect(await journalRepo.getDraftRecovery(note.id), isNull);

    autosave.dispose();
  });

  test('FTS5 full-text search finds notes and fragments locally', () async {
    await journalRepo.createNote(
      title: 'Botanical Herbarium',
      content: 'Pressed lavender and dried rosemary from the countryside garden.',
    );
    await journalRepo.createNote(
      content: 'A fleeting thought about autumn rain.',
      isFragment: true,
    );

    final hits = await db.searchFts('lavender');
    expect(hits, hasLength(1));
    expect(hits.first.title, 'Botanical Herbarium');

    final fragmentHits = await db.searchFts('autumn');
    expect(fragmentHits, hasLength(1));
    expect(fragmentHits.first.entityType, 'fragment');
  });

  test('Connections link notes, expose backlinks, and convert annotations to notes', () async {
    final a = await journalRepo.createNote(
      title: 'Cottage Architecture',
      content: 'Stone walls, thatched roofs, and timber beams.',
    );
    final b = await journalRepo.createNote(
      title: 'Garden Pathways',
      content: 'Flagstone paths bordered by thyme and lavender.',
    );

    await connectionsRepo.linkNotes(sourceNoteId: a.id, targetNoteId: b.id);

    final backlinksForB = await connectionsRepo.watchConnectionsForNote(b.id).first;
    expect(backlinksForB, hasLength(1));
    expect(backlinksForB.first.isBacklink, isTrue);
    expect(backlinksForB.first.note.id, a.id);

    final annotation = await connectionsRepo.addAnnotation(
      noteId: a.id,
      quoteText: 'timber beams',
      commentText: 'Oak beams age into a warm silver-grey.',
    );
    final converted = await connectionsRepo.convertAnnotationToNote(annotation);
    expect(converted.content, contains('Oak beams'));
  });

  test('Echoes resurfaces quotations and unfinished fragments', () async {
    await journalRepo.createNote(
      title: 'Book Quote',
      content: '> We write to taste life twice, in the moment and in retrospect.',
    );
    final echoes = await echoesRepo.computeEchoes();
    expect(echoes, isNotEmpty);
  });

  test('LocalBackupService creates and verifies encrypted local backup', () async {
    final tempDir = await Directory.systemTemp.createTemp('marginalia_test_');
    try {
      final storage = await MarginaliaStorage.initializeAt(tempDir);
      await storage.databaseFile.writeAsString('mock-sqlite-payload');

      final backupService = LocalBackupService(storage);
      final backupFile = await backupService.createEncryptedBackup('secret-passphrase');
      expect(await backupFile.exists(), isTrue);
      expect(await backupService.verifyBackup(backupFile, 'secret-passphrase'), isTrue);
      expect(await backupService.verifyBackup(backupFile, 'wrong-passphrase'), isFalse);
    } finally {
      await tempDir.delete(recursive: true);
    }
  });
}
