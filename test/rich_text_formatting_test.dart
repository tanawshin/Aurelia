import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/richtext/rich_text_document.dart';
import 'package:marginalia/core/richtext/rich_text_editing_controller.dart';
import 'package:marginalia/core/richtext/rich_text_format_bar.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';
import 'package:marginalia/features/journal/presentation/note_editor_screen.dart';
import 'package:marginalia/features/wallpaper/data/wallpaper_project_repository.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/note_to_composition_converter.dart';
import 'package:marginalia/features/wallpaper/domain/studio_controller.dart';
import 'package:marginalia/features/wallpaper/domain/text_layout_metrics.dart';
import 'package:marginalia/features/wallpaper/presentation/composition_canvas_widget.dart';

void main() {
  group('RichTextDocument & RichTextEditingController', () {
    test('supports mixed formatting within a single sentence and independent removal', () {
      const sentence =
          'First three words next two both styles here and remaining normal words.';
      var doc = RichTextDocument(plainText: sentence);

      // First 3 words: Bold ("First three words" = 0..17)
      doc = doc.toggleBold(0, 17);
      // Next 2 words: Italic ("next two" = 18..26)
      doc = doc.toggleItalic(18, 26);
      // Next phrase: Bold + Italic ("both styles here" = 27..43)
      doc = doc.toggleBold(27, 43);
      doc = doc.toggleItalic(27, 43);

      expect(doc.styleAt(0), const RichTextStyleFlags(bold: true));
      expect(doc.styleAt(16), const RichTextStyleFlags(bold: true));
      expect(doc.styleAt(17), RichTextStyleFlags.none);
      expect(doc.styleAt(18), const RichTextStyleFlags(italic: true));
      expect(doc.styleAt(25), const RichTextStyleFlags(italic: true));
      expect(
        doc.styleAt(27),
        const RichTextStyleFlags(bold: true, italic: true),
      );
      expect(
        doc.styleAt(42),
        const RichTextStyleFlags(bold: true, italic: true),
      );
      expect(doc.styleAt(45), RichTextStyleFlags.none);

      // Independent removal: removing Bold on 27..43 must retain Italic
      final withoutBold = doc.toggleBold(27, 43);
      expect(
        withoutBold.styleAt(27),
        const RichTextStyleFlags(bold: false, italic: true),
      );
      // Surrounding spans untouched
      expect(withoutBold.styleAt(0), const RichTextStyleFlags(bold: true));
      expect(withoutBold.styleAt(18), const RichTextStyleFlags(italic: true));

      // Lossless markup round-trip
      final markup = doc.toMarkup();
      expect(markup, contains('**First three words**'));
      expect(markup, contains('*next two*'));
      expect(markup, contains('***both styles here***'));
      final reparsed = RichTextDocument.fromMarkup(markup);
      expect(reparsed.plainText, sentence);
      expect(reparsed.spans, doc.spans);
    });

    test('typing continuation applies active Bold/Italic and survives text edits', () {
      final ctrl = RichTextEditingController(
        initialDocument: RichTextDocument(plainText: 'Hello '),
      );
      ctrl.selection = const TextSelection.collapsed(offset: 6);

      // Turn on Bold + Italic with collapsed cursor
      ctrl.toggleBold();
      ctrl.toggleItalic();
      expect(ctrl.boldState, FormatToggleState.on);
      expect(ctrl.italicState, FormatToggleState.on);

      // Type "world"
      ctrl.value = const TextEditingValue(
        text: 'Hello world',
        selection: TextSelection.collapsed(offset: 11),
      );

      expect(ctrl.document.styleAt(0), RichTextStyleFlags.none);
      expect(
        ctrl.document.styleAt(6),
        const RichTextStyleFlags(bold: true, italic: true),
      );
      expect(
        ctrl.document.styleAt(10),
        const RichTextStyleFlags(bold: true, italic: true),
      );

      // Turn off Bold while keeping Italic, then type "!"
      ctrl.toggleBold();
      expect(ctrl.boldState, FormatToggleState.off);
      expect(ctrl.italicState, FormatToggleState.on);
      ctrl.value = const TextEditingValue(
        text: 'Hello world!',
        selection: TextSelection.collapsed(offset: 12),
      );
      expect(ctrl.document.styleAt(11), const RichTextStyleFlags(italic: true));
      // Earlier "world" remains Bold+Italic
      expect(
        ctrl.document.styleAt(8),
        const RichTextStyleFlags(bold: true, italic: true),
      );

      ctrl.dispose();
    });

    test('accurately reports on, off, and mixed toolbar states on cursor & selection moves', () {
      final ctrl = RichTextEditingController();
      ctrl.loadFromMarkup('Normal **bold** *italic* ***both***');
      // Plain text: "Normal bold italic both"
      //              01234567890123456789012
      expect(ctrl.text, 'Normal bold italic both');

      // Cursor inside "Normal"
      ctrl.selection = const TextSelection.collapsed(offset: 3);
      expect(ctrl.boldState, FormatToggleState.off);
      expect(ctrl.italicState, FormatToggleState.off);

      // Cursor inside "bold"
      ctrl.selection = const TextSelection.collapsed(offset: 9);
      expect(ctrl.boldState, FormatToggleState.on);
      expect(ctrl.italicState, FormatToggleState.off);

      // Cursor inside "italic"
      ctrl.selection = const TextSelection.collapsed(offset: 14);
      expect(ctrl.boldState, FormatToggleState.off);
      expect(ctrl.italicState, FormatToggleState.on);

      // Cursor inside "both"
      ctrl.selection = const TextSelection.collapsed(offset: 21);
      expect(ctrl.boldState, FormatToggleState.on);
      expect(ctrl.italicState, FormatToggleState.on);

      // Selection spanning "Normal bold" -> Bold is mixed, Italic is off
      ctrl.selection = const TextSelection(baseOffset: 0, extentOffset: 11);
      expect(ctrl.boldState, FormatToggleState.mixed);
      expect(ctrl.italicState, FormatToggleState.off);

      // Selection spanning "bold italic" -> both Bold and Italic are mixed
      ctrl.selection = const TextSelection(baseOffset: 7, extentOffset: 18);
      expect(ctrl.boldState, FormatToggleState.mixed);
      expect(ctrl.italicState, FormatToggleState.mixed);

      ctrl.dispose();
    });

    test('exact Undo/Redo sequence for Bold then Italic formatting', () {
      final ctrl = RichTextEditingController(
        initialDocument: RichTextDocument(plainText: 'Quiet autumn morning'),
      );
      // Select "autumn" (6..12)
      ctrl.selection = const TextSelection(baseOffset: 6, extentOffset: 12);

      // 1. Apply Bold
      ctrl.toggleBold();
      expect(ctrl.document.styleAt(7), const RichTextStyleFlags(bold: true));

      // 2. Apply Italic to same phrase
      ctrl.toggleItalic();
      expect(
        ctrl.document.styleAt(7),
        const RichTextStyleFlags(bold: true, italic: true),
      );

      // 3. Undo removes Italic while retaining Bold
      ctrl.undo();
      expect(
        ctrl.document.styleAt(7),
        const RichTextStyleFlags(bold: true, italic: false),
      );

      // 4. Undo again removes Bold
      ctrl.undo();
      expect(ctrl.document.styleAt(7), RichTextStyleFlags.none);

      // 5. Redo restores Bold
      ctrl.redo();
      expect(
        ctrl.document.styleAt(7),
        const RichTextStyleFlags(bold: true, italic: false),
      );

      // 6. Redo again restores Bold + Italic
      ctrl.redo();
      expect(
        ctrl.document.styleAt(7),
        const RichTextStyleFlags(bold: true, italic: true),
      );

      ctrl.dispose();
    });

    test('preserves toggled Bold when focusing an empty field and escalates weight on semi-bold fonts', () {
      final ctrl = RichTextEditingController();
      // Initially unfocused (invalid selection -1)
      ctrl.toggleBold();
      expect(ctrl.boldState, FormatToggleState.on);

      // Focus moves selection from invalid (-1) to collapsed (0)
      ctrl.value = const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
      expect(ctrl.boldState, FormatToggleState.on);

      // Typing now applies Bold
      ctrl.value = const TextEditingValue(
        text: 'Aurelia',
        selection: TextSelection.collapsed(offset: 7),
      );
      expect(ctrl.document.styleAt(0), const RichTextStyleFlags(bold: true));
      expect(ctrl.document.styleAt(6), const RichTextStyleFlags(bold: true));

      // Semi-bold base style (w600) escalates bold span to w800 for clear contrast
      final span = ctrl.document.buildTextSpan(
        baseStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      );
      final child = span.children!.first as TextSpan;
      expect(child.style?.fontWeight, FontWeight.w800);

      ctrl.dispose();
    });
  });

  group('NoteEditorScreen Bold & Italic Persistence', () {
    testWidgets('applies Bold & Italic on selection, updates toolbar state, and persists on reopen', (tester) async {
      late AppDatabase db;
      late Directory tempDir;
      late MarginaliaStorage storage;
      late JournalRepository repo;
      late Note note;

      await tester.runAsync(() async {
        db = AppDatabase.inMemory();
        tempDir = await Directory.systemTemp.createTemp('aurelia_richtext_');
        storage = await MarginaliaStorage.initializeAt(tempDir);
        repo = JournalRepository(db);
        note = await repo.createNote(
          title: 'Autumn Reflections',
          content: 'Sunlight through the quiet pine trees.',
        );
      });

      Future<void> pumpEditor() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              storageProvider.overrideWithValue(storage),
            ],
            child: MaterialApp(home: NoteEditorScreen(noteId: note.id)),
          ),
        );
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
        await tester.pumpAndSettle();
      }

      await pumpEditor();

      // Find body TextField (uses RichTextEditingController)
      final textFields = tester.widgetList<TextField>(find.byType(TextField)).toList();
      final bodyField = textFields.firstWhere(
        (tf) => tf.controller is RichTextEditingController,
      );
      final richCtrl = bodyField.controller! as RichTextEditingController;

      // Select "Sunlight" (0..8) and tap Bold
      richCtrl.selection = const TextSelection(baseOffset: 0, extentOffset: 8);
      await tester.pump();
      await tester.tap(find.byKey(const Key('note_format_bold')));
      await tester.pump();

      final boldBtn = tester.widget<RichFormatToggleButton>(
        find.byKey(const Key('note_format_bold')),
      );
      expect(boldBtn.state, FormatToggleState.on);

      // Select "quiet" (21..26) and tap Bold + Italic
      richCtrl.selection = const TextSelection(baseOffset: 21, extentOffset: 26);
      await tester.pump();
      await tester.tap(find.byKey(const Key('note_format_bold')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('note_format_italic')));
      await tester.pump();

      // Wait for autosave debounce (650ms) and flush
      await tester.pump(const Duration(milliseconds: 800));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));

      // Unmount and verify stored content in SQLite
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 100));

      final saved = await tester.runAsync(() => repo.getNoteById(note.id));
      expect(saved!.content, contains('**Sunlight**'));
      expect(saved.content, contains('***quiet***'));

      // Reopen NoteEditorScreen and verify WYSIWYG spans are restored
      await pumpEditor();
      final reopenedFields =
          tester.widgetList<TextField>(find.byType(TextField)).toList();
      final reopenedCtrl = reopenedFields
          .firstWhere((tf) => tf.controller is RichTextEditingController)
          .controller! as RichTextEditingController;

      expect(reopenedCtrl.text, 'Sunlight through the quiet pine trees.');
      expect(reopenedCtrl.document.styleAt(0), const RichTextStyleFlags(bold: true));
      expect(
        reopenedCtrl.document.styleAt(22),
        const RichTextStyleFlags(bold: true, italic: true),
      );
      expect(reopenedCtrl.document.styleAt(12), RichTextStyleFlags.none);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(() async {
        await db.close();
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      });
    });
  });

  group('Wallpaper Studio Rich-Text Preservation & Rendering', () {
    test('preserves mixed Bold/Italic across conversion, manipulation, save/reopen, and export layout', () async {
      final db = AppDatabase.inMemory();
      final wpRepo = WallpaperProjectRepository(db);
      final now = DateTime(2026, 10, 14);
      final note = Note(
        id: 'rich-note-1',
        title: 'Botanical Study',
        content: 'First **three words** *next two* ***both styles*** plain end.',
        isFragment: false,
        isPinned: false,
        isArchived: false,
        createdAt: now,
        updatedAt: now,
        lastOpenedAt: now,
        cursorOffset: 0,
        scrollOffset: 0,
      );

      // 1. Mode A (Preserve Note Appearance) parses into clean body + richSpans
      final modeA = NoteToCompositionConverter.convert(
        note: note,
        mode: NoteConversionMode.preserveAppearance,
      );
      final pageData = modeA.elements.first.notePageData!;
      expect(pageData.body, 'First three words next two both styles plain end.');
      expect(pageData.richSpans.length, 3);
      expect(pageData.richSpans[0].bold, isTrue);
      expect(pageData.richSpans[1].italic, isTrue);
      expect(pageData.richSpans[2].bold, isTrue);
      expect(pageData.richSpans[2].italic, isTrue);

      // 2. Mode B (Customise as Wallpaper) parses into clean text + richSpans
      final modeB = NoteToCompositionConverter.convert(
        note: note,
        mode: NoteConversionMode.customise,
      );
      final textEl = modeB.elements.firstWhere((e) => e.kind == ElementKind.text);
      expect(textEl.text, 'First three words next two both styles plain end.');
      expect(textEl.richSpans.length, 3);

      // 3. Manipulate element in StudioController (move, resize/reflow, rotate,
      //    font family, font size, color, alignment, text background, aspect ratio)
      final studio = StudioController(modeB);
      studio.selectElement(textEl.id);
      studio.transformElementLive(
        id: textEl.id,
        x: 0.42,
        y: 0.61,
        scale: 1.15,
        rotation: 0.0,
        aspectRatio: 9 / 19.5,
      );
      studio.resizeTextBoxWidthLive(textEl.id, 0.52);
      studio.rotateElementLive(textEl.id, 0.7854); // ~45 deg snap
      studio.setFontSize(22.0);
      studio.updateElement(
        studio.selectedElement!.copyWith(
          fontId: 'playfair_display',
          colorValue: 0xFF2B2A24,
          textAlign: 'left',
          textBgStyle: TextBgStyle.rounded,
        ),
      );
      studio.setAspectPreset('9:20');

      final manipulated = studio.composition.elements
          .firstWhere((e) => e.id == textEl.id);
      expect(manipulated.richSpans, textEl.richSpans);
      expect(manipulated.fontId, 'playfair_display');
      expect(manipulated.fontSize, 22.0);
      expect(manipulated.textAlign, 'left');

      // 4. Save & reopen from SQLite WallpaperProjectRepository
      await wpRepo.saveProject(studio.composition);
      final savedRow = await wpRepo.getProjectById(studio.composition.id);
      expect(savedRow, isNotNull);
      final reopened = WallpaperComposition.fromJsonString(savedRow!.compositionJson);
      final reopenedEl =
          reopened.elements.firstWhere((e) => e.id == textEl.id);
      expect(reopenedEl.text, textEl.text);
      expect(reopenedEl.richSpans, textEl.richSpans);

      // 5. TextLayoutMetrics produces individual styled TextSpans for export
      final layout = TextLayoutMetrics.measureTextElement(
        reopenedEl,
        containerWidth: 260,
      );
      final children = layout.textSpan.children!.cast<TextSpan>();
      expect(
        children.any(
          (s) =>
              s.text == 'three words' &&
              s.style?.fontWeight == FontWeight.w700 &&
              s.style?.fontStyle != FontStyle.italic,
        ),
        isTrue,
      );
      expect(
        children.any(
          (s) =>
              s.text == 'next two' &&
              s.style?.fontStyle == FontStyle.italic &&
              s.style?.fontWeight != FontWeight.w700,
        ),
        isTrue,
      );
      expect(
        children.any(
          (s) =>
              s.text == 'both styles' &&
              s.style?.fontWeight == FontWeight.w700 &&
              s.style?.fontStyle == FontStyle.italic,
        ),
        isTrue,
      );

      // 6. Legacy backward compatibility: parseRichText: true with empty richSpans
      const legacyEl = CanvasElement(
        id: 'legacy-1',
        kind: ElementKind.text,
        text: 'Legacy **bold** and *italic*',
        parseRichText: true,
      );
      final legacyLayout = TextLayoutMetrics.measureTextElement(
        legacyEl,
        containerWidth: 280,
      );
      expect(legacyLayout.textSpan.toPlainText(), 'Legacy bold and italic');

      await db.close();
    });

    testWidgets('CompositionCanvasWidget renders richSpans cleanly in export mode', (tester) async {
      final comp = WallpaperComposition(
        id: 'export-rich-1',
        name: 'Export Rich',
        elements: const [
          CanvasElement(
            id: 't1',
            kind: ElementKind.text,
            text: 'Bold Italic Both Plain',
            richSpans: [
              InlineFormatSpan(start: 0, end: 4, bold: true),
              InlineFormatSpan(start: 5, end: 11, italic: true),
              InlineFormatSpan(start: 12, end: 16, bold: true, italic: true),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                height: 600,
                child: CompositionCanvasWidget(
                  composition: comp,
                  aspectRatio: 9 / 19.5,
                  interactive: false,
                  highRes: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final richText = tester.widget<RichText>(find.byType(RichText).first);
      final span = richText.text as TextSpan;
      expect(span.toPlainText(), 'Bold Italic Both Plain');
      final children = span.children!.cast<TextSpan>();
      expect(children.any((s) => s.text == 'Bold' && s.style?.fontWeight == FontWeight.w700), isTrue);
      expect(children.any((s) => s.text == 'Italic' && s.style?.fontStyle == FontStyle.italic), isTrue);
      expect(
        children.any(
          (s) =>
              s.text == 'Both' &&
              s.style?.fontWeight == FontWeight.w700 &&
              s.style?.fontStyle == FontStyle.italic,
        ),
        isTrue,
      );
    });
  });
}
