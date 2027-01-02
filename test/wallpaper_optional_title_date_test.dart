import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';
import 'package:marginalia/features/wallpaper/data/wallpaper_project_repository.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/note_rich_text_parser.dart';
import 'package:marginalia/features/wallpaper/domain/note_to_composition_converter.dart';
import 'package:marginalia/features/wallpaper/domain/studio_controller.dart';
import 'package:marginalia/features/wallpaper/domain/text_layout_metrics.dart';
import 'package:marginalia/features/wallpaper/presentation/note_conversion_mode_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late JournalRepository journalRepo;
  late WallpaperProjectRepository projectRepo;

  setUp(() {
    db = AppDatabase.inMemory();
    journalRepo = JournalRepository(db);
    projectRepo = WallpaperProjectRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Note makeNote({
    String id = 'n1',
    String title = 'Autumn Letters',
    String content = 'First paragraph of quiet morning reflections.\n\nSecond paragraph by the window.',
    DateTime? createdAt,
  }) {
    final dt = createdAt ?? DateTime(2024, 10, 14, 8, 15);
    return Note(
      id: id,
      title: title,
      content: content,
      isFragment: false,
      isPinned: false,
      isArchived: false,
      cursorOffset: 0,
      scrollOffset: 0.0,
      createdAt: dt,
      updatedAt: DateTime(2026, 12, 30, 19, 0), // deliberately different from createdAt
      lastOpenedAt: DateTime(2027, 1, 1, 10, 0),
    );
  }

  group('All 4 combinations across both conversion modes', () {
    test('1. Neither title nor creation date enabled (DEFAULT OFF)', () {
      final note = makeNote();

      // Mode A: Preserve Note Appearance
      final preserved = NoteToCompositionConverter.convert(
        note: note,
        mode: NoteConversionMode.preserveAppearance,
      );
      expect(preserved.includeNoteTitle, isFalse);
      expect(preserved.includeCreationDate, isFalse);
      expect(preserved.elements, hasLength(1));
      expect(preserved.elements.single.kind, ElementKind.notePage);
      expect(preserved.elements.single.notePageData?.title, isEmpty);
      expect(preserved.elements.single.notePageData?.showCreatedDate, isFalse);
      expect(preserved.elements.any((e) => e.metadataRole == 'note_title'), isFalse);
      expect(preserved.elements.any((e) => e.metadataRole == 'note_date'), isFalse);

      // Mode B: Customise as Wallpaper
      final custom = NoteToCompositionConverter.convert(
        note: note,
        mode: NoteConversionMode.customise,
      );
      expect(custom.includeNoteTitle, isFalse);
      expect(custom.includeCreationDate, isFalse);
      expect(custom.elements, hasLength(2)); // 2 body paragraphs only
      expect(custom.elements.any((e) => e.text == 'Autumn Letters'), isFalse);
      expect(custom.elements.any((e) => e.text.contains('2024')), isFalse);
    });

    test('2. Title enabled only (Mode A & Mode B)', () {
      final note = makeNote();

      final preserved = NoteToCompositionConverter.convert(
        note: note,
        mode: NoteConversionMode.preserveAppearance,
        includeNoteTitle: true,
        includeCreationDate: false,
      );
      expect(preserved.includeNoteTitle, isTrue);
      expect(preserved.includeCreationDate, isFalse);
      expect(preserved.elements, hasLength(2)); // notePage + independent title
      final titleEl = preserved.elements.firstWhere((e) => e.metadataRole == 'note_title');
      expect(titleEl.kind, ElementKind.text);
      expect(titleEl.text, 'Autumn Letters');
      expect(preserved.elements.any((e) => e.metadataRole == 'note_date'), isFalse);

      final custom = NoteToCompositionConverter.convert(
        note: note,
        mode: NoteConversionMode.customise,
        includeNoteTitle: true,
        includeCreationDate: false,
      );
      expect(custom.elements, hasLength(3)); // title + 2 paragraphs
      expect(custom.elements.first.metadataRole, 'note_title');
      expect(custom.elements.first.text, 'Autumn Letters');
      expect(custom.elements.any((e) => e.metadataRole == 'note_date'), isFalse);
    });

    test('3. Creation date enabled only — uses exact original note.createdAt (not updatedAt or now)', () {
      final historical = DateTime(2021, 3, 7, 16, 45);
      final note = makeNote(createdAt: historical);

      final preserved = NoteToCompositionConverter.convert(
        note: note,
        mode: NoteConversionMode.preserveAppearance,
        includeNoteTitle: false,
        includeCreationDate: true,
      );
      expect(preserved.includeNoteTitle, isFalse);
      expect(preserved.includeCreationDate, isTrue);
      expect(preserved.elements, hasLength(2)); // notePage + independent date
      final dateEl = preserved.elements.firstWhere((e) => e.metadataRole == 'note_date');
      expect(dateEl.kind, ElementKind.text);
      expect(dateEl.text, 'March 7, 2021');
      expect(dateEl.text, isNot(contains('16:45'))); // clean date without time clutter

      final custom = NoteToCompositionConverter.convert(
        note: note,
        mode: NoteConversionMode.customise,
        includeNoteTitle: false,
        includeCreationDate: true,
      );
      expect(custom.elements, hasLength(3)); // date + 2 paragraphs
      expect(custom.elements.first.metadataRole, 'note_date');
      expect(custom.elements.first.text, 'March 7, 2021');
    });

    test('4. Both title and creation date enabled — separate independently editable elements', () {
      final note = makeNote(createdAt: DateTime(2023, 11, 22));

      final comp = NoteToCompositionConverter.convert(
        note: note,
        mode: NoteConversionMode.customise,
        includeNoteTitle: true,
        includeCreationDate: true,
      );
      expect(comp.includeNoteTitle, isTrue);
      expect(comp.includeCreationDate, isTrue);

      final titleEl = comp.elements.singleWhere((e) => e.metadataRole == 'note_title');
      final dateEl = comp.elements.singleWhere((e) => e.metadataRole == 'note_date');
      expect(titleEl.id, isNot(dateEl.id));
      expect(titleEl.text, 'Autumn Letters');
      expect(dateEl.text, 'November 22, 2023');
    });
  });

  group('Edge cases: untitled notes, long titles, editing, persistence, undo/redo', () {
    test('Note with no title never invents a placeholder when title is requested', () {
      final untitled = makeNote(title: '   ');
      final comp = NoteToCompositionConverter.convert(
        note: untitled,
        mode: NoteConversionMode.preserveAppearance,
        includeNoteTitle: true,
        includeCreationDate: true,
      );
      expect(comp.includeNoteTitle, isFalse);
      expect(comp.elements.any((e) => e.metadataRole == 'note_title'), isFalse);
      expect(comp.includeCreationDate, isTrue);

      final c = StudioController(comp);
      expect(c.hasSourceNoteTitle, isFalse);
      expect(c.setIncludeNoteTitle(true), isFalse);
      expect(c.composition.includeNoteTitle, isFalse);
      c.dispose();
    });

    test('Long title is never truncated and wraps dynamically with TextLayoutMetrics', () {
      const longTitle =
          'A Very Long Reflections Entry About Walking Through Misty Botanical Gardens Before Sunrise';
      final note = makeNote(title: longTitle);
      final comp = NoteToCompositionConverter.convert(
        note: note,
        mode: NoteConversionMode.customise,
        includeNoteTitle: true,
      );
      final titleEl = comp.elements.singleWhere((e) => e.metadataRole == 'note_title');
      expect(titleEl.text, longTitle);

      final canvas = canonicalCanvasSize(9 / 19.5);
      final wide = TextLayoutMetrics.measureTextElement(
        titleEl,
        containerWidth: titleEl.width * canvas.width,
      );
      final narrow = TextLayoutMetrics.measureTextElement(
        titleEl.copyWith(width: 0.35),
        containerWidth: 0.35 * canvas.width,
      );
      expect(narrow.lineCount, greaterThan(wide.lineCount));
      expect(narrow.contentHeight, greaterThan(wide.contentHeight));
    });

    test('Live toggling, independent editing, undo/redo, persistence & original note immutability', () async {
      final original = await journalRepo.createNote(
        title: 'Winter Tea',
        content: 'Steam curling above the teacup.',
      );
      final comp = NoteToCompositionConverter.convert(
        note: original,
        mode: NoteConversionMode.preserveAppearance,
      );
      final c = StudioController(comp);

      // Enable both live in editor
      expect(c.setIncludeNoteTitle(true), isTrue);
      expect(c.setIncludeCreationDate(true), isTrue);
      expect(c.composition.includeNoteTitle, isTrue);
      expect(c.composition.includeCreationDate, isTrue);

      // Independently edit title (move, font, rotate, resize, edit text) without affecting date
      final titleEl = c.composition.elements.singleWhere((e) => e.metadataRole == 'note_title');
      final dateEl = c.composition.elements.singleWhere((e) => e.metadataRole == 'note_date');
      c.selectElement(titleEl.id);
      c.updateElement(
        titleEl.copyWith(
          text: 'Winter Tea — Wallpaper Edition',
          fontId: 'cormorant_garamond',
          fontSize: 30.0,
          x: 0.35,
          y: 0.22,
          rotation: math.pi / 4,
        ),
      );
      expect(
        c.composition.elements.singleWhere((e) => e.id == dateEl.id).text,
        NoteToCompositionConverter.formatCreationDate(original.createdAt),
      );

      // Save & reopen project from Drift SQLite
      await projectRepo.saveProject(c.composition);
      final savedRow = await projectRepo.getProjectById(c.composition.id);
      expect(savedRow, isNotNull);
      final reopened = WallpaperComposition.fromJsonString(savedRow!.compositionJson);
      expect(reopened.includeNoteTitle, isTrue);
      expect(reopened.includeCreationDate, isTrue);
      final reopenedTitle = reopened.elements.singleWhere((e) => e.metadataRole == 'note_title');
      expect(reopenedTitle.text, 'Winter Tea — Wallpaper Edition');
      expect(reopenedTitle.fontId, 'cormorant_garamond');
      expect(reopenedTitle.rotation, closeTo(math.pi / 4, 0.001));

      // Deleting date on canvas syncs includeCreationDate off, and undo brings it back
      c.selectElement(dateEl.id);
      c.deleteSelected();
      expect(c.composition.includeCreationDate, isFalse);
      c.undo();
      expect(c.composition.includeCreationDate, isTrue);

      // Original note in SQLite is completely untouched
      final dbNote = await journalRepo.getNoteById(original.id);
      expect(dbNote?.title, 'Winter Tea');
      expect(dbNote?.createdAt, original.createdAt);

      c.dispose();
    });

    testWidgets('NoteConversionModeScreen renders both switches OFF by default and toggles independently', (tester) async {
      late Directory tempDir;
      late MarginaliaStorage storage;
      late String noteId;

      await tester.runAsync(() async {
        tempDir = await Directory.systemTemp.createTemp('aurelia_opt_meta_');
        storage = await MarginaliaStorage.initializeAt(tempDir);
        final note = await journalRepo.createNote(
          title: 'Pressed Violets',
          content: 'Found between pages 42 and 43.',
        );
        noteId = note.id;
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            storageProvider.overrideWithValue(storage),
          ],
          child: MaterialApp(
            home: NoteConversionModeScreen(noteId: noteId),
          ),
        ),
      );
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await tester.pump();
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
      }

      final titleTile = tester.widget<SwitchListTile>(
        find.byKey(const Key('toggle_include_note_title')),
      );
      final dateTile = tester.widget<SwitchListTile>(
        find.byKey(const Key('toggle_include_creation_date')),
      );
      expect(titleTile.value, isFalse);
      expect(dateTile.value, isFalse);

      // Toggle only Include Creation Date ON
      await tester.tap(find.byKey(const Key('toggle_include_creation_date')));
      await tester.pump();

      expect(
        tester.widget<SwitchListTile>(find.byKey(const Key('toggle_include_note_title'))).value,
        isFalse,
      );
      expect(
        tester.widget<SwitchListTile>(find.byKey(const Key('toggle_include_creation_date'))).value,
        isTrue,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(() async {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });
    });
  });
}
