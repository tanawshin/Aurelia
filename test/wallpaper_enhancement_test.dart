import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:marginalia/core/theme/marginalia_theme.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';
import 'package:marginalia/features/wallpaper/data/wallpaper_project_repository.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/grid_alignment_engine.dart';
import 'package:marginalia/features/wallpaper/domain/note_rich_text_parser.dart';
import 'package:marginalia/features/wallpaper/domain/note_to_composition_converter.dart';
import 'package:marginalia/features/wallpaper/domain/studio_controller.dart';
import 'package:marginalia/features/wallpaper/presentation/composition_canvas_widget.dart';
import 'package:marginalia/features/wallpaper/services/wallpaper_autosave_controller.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

void main() {
  late AppDatabase db;
  late Directory tempDir;
  late MarginaliaStorage storage;
  late JournalRepository journalRepo;
  late WallpaperProjectRepository projectRepo;

  setUp(() async {
    db = AppDatabase.inMemory();
    tempDir = await Directory.systemTemp.createTemp('aurelia_wp_enhance_');
    storage = await MarginaliaStorage.initializeAt(tempDir);
    journalRepo = JournalRepository(db);
    projectRepo = WallpaperProjectRepository(db);
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('1. Original appearance preservation retains theme, filters, fonts, cover, attachments, annotations, and restores original', () async {
    final now = DateTime(2027, 1, 1, 9, 30);
    final bgFile = File(p.join(tempDir.path, 'theme_bg.jpg'));
    await bgFile.writeAsBytes([1, 2, 3]);

    final note = Note(
      id: 'note-preserve-1',
      title: 'Forest Evening',
      content: '## Twilight\n\n> Silence settles softly.\n\nWords in **bold**, *italic*, and __underline__.',
      createdAt: now,
      updatedAt: now,
      isPinned: false,
      isArchived: false,
      isFragment: false,
      coverImagePath: '/tmp/cover_forest.jpg',
      cursorOffset: 0,
      scrollOffset: 0.0,
      lastOpenedAt: now,
    );

    final theme = MarginaliaThemeData.darkCottagecore.copyWith(
      backgroundImagePath: bgFile.path,
      backgroundOpacity: 0.28,
    );

    final fullNoteAppearance = NoteAppearance(
      noteId: note.id,
      backgroundImagePath: '/tmp/note_full_bg.webp',
      displayMode: 'contain',
      placementMode: 'full_note',
      opacity: 0.12, // below old 0.2 clamp!
      brightness: -0.15,
      blur: 3.5,
      saturation: 0.72,
      scale: 1.35,
      offsetX: 14.0,
      offsetY: -9.0,
      alignment: 'topCenter',
      overlayColor: 0xFF1A2218,
      overlayOpacity: 0.0, // must NOT be forced to 0.22!
      textColor: 0xFFF2EDE0,
      textSurfaceOpacity: 0.38,
      updatedAt: now,
    );

    final typography = NoteTypography(
      noteId: note.id,
      titleFontId: 'cormorant_garamond',
      bodyFontId: 'lora',
      fontSize: 18.5,
      fontWeight: 700,
      lineSpacing: 1.75,
      letterSpacing: 0.4,
      updatedAt: now,
    );

    final attachments = [
      Attachment(
        id: 'att-1',
        noteId: note.id,
        filePath: '/tmp/fern.png',
        originalName: 'fern.png',
        mimeType: 'image/png',
        sizeBytes: 1200,
        caption: 'Pressed fern',
        createdAt: now,
      ),
      Attachment(
        id: 'att-doc',
        noteId: note.id,
        filePath: '/tmp/notes.pdf',
        originalName: 'notes.pdf',
        mimeType: 'application/pdf',
        sizeBytes: 4000,
        caption: '',
        createdAt: now,
      ),
    ];

    final annotations = [
      Annotation(
        id: 'ann-1',
        noteId: note.id,
        quoteText: 'Silence settles softly.',
        commentText: 'Remember this line from the cabin trip.',
        startOffset: 0,
        endOffset: 23,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    // Full note mode
    final preservedFull = NoteToCompositionConverter.convert(
      note: note,
      appearance: fullNoteAppearance,
      typography: typography,
      theme: theme,
      attachments: attachments,
      annotations: annotations,
      mode: NoteConversionMode.preserveAppearance,
    );

    expect(preservedFull.elements, hasLength(1));
    final pageEl = preservedFull.elements.first;
    expect(pageEl.kind, ElementKind.notePage);
    expect(pageEl.fontId, 'lora');
    expect(pageEl.fontSize, 18.5);
    expect(pageEl.fontWeight, 700);
    expect(pageEl.lineSpacing, 1.75);
    expect(pageEl.letterSpacing, 0.4);
    expect(pageEl.colorValue, 0xFFF2EDE0);
    expect(pageEl.parseRichText, isTrue);

    final bg = preservedFull.background;
    expect(bg.kind, BackgroundKind.image);
    expect(bg.colorValue, theme.primaryBg.toARGB32());
    expect(bg.imagePath, '/tmp/note_full_bg.webp');
    expect(bg.fit, 'contain');
    expect(bg.opacity, closeTo(0.12, 0.0001));
    expect(bg.brightness, closeTo(-0.15, 0.0001));
    expect(bg.blur, closeTo(3.5, 0.0001));
    expect(bg.saturation, closeTo(0.72, 0.0001));
    expect(bg.scale, closeTo(1.35, 0.0001));
    expect(bg.offsetX, closeTo(14.0, 0.0001));
    expect(bg.offsetY, closeTo(-9.0, 0.0001));
    expect(bg.alignment, 'topCenter');
    expect(bg.overlayColorValue, 0xFF1A2218);
    expect(bg.overlayOpacity, closeTo(0.0, 0.0001));
    expect(bg.themeBgImagePath, bgFile.path);
    expect(bg.themeBgOpacity, closeTo(0.28, 0.0001));

    final data = pageEl.notePageData!;
    expect(data.title, '');
    expect(data.showCreatedDate, isFalse);
    expect(preservedFull.sourceNoteTitle, 'Forest Evening');
    expect(data.titleFontId, 'cormorant_garamond');
    expect(data.coverImagePath, '/tmp/cover_forest.jpg');
    expect(data.attachmentImagePaths, ['/tmp/fern.png']); // PDF excluded
    expect(data.annotations, hasLength(1));
    expect(data.annotations.first['comment'], contains('cabin trip'));
    expect(data.placementMode, 'full_note');
    expect(data.journalPageBgImagePath, isNull);
    expect(data.textSurfaceOpacity, closeTo(0.38, 0.0001));
    expect(data.cardBgColorValue, theme.cardBg.toARGB32());

    // Journal page mode keeps bg inside the notePage card
    final journalPageAppearance = fullNoteAppearance.copyWith(
      placementMode: 'journal_page',
      overlayOpacity: 0.42,
    );
    final preservedJournal = NoteToCompositionConverter.convert(
      note: note,
      appearance: journalPageAppearance,
      typography: typography,
      theme: theme,
      mode: NoteConversionMode.preserveAppearance,
    );
    expect(preservedJournal.background.kind, BackgroundKind.solid);
    final jData = preservedJournal.elements.first.notePageData!;
    expect(jData.placementMode, 'journal_page');
    expect(jData.journalPageBgImagePath, '/tmp/note_full_bg.webp');
    expect(jData.journalPageBgOpacity, closeTo(0.12, 0.0001));
    expect(jData.journalPageBgScale, closeTo(1.35, 0.0001));
    expect(jData.journalPageBgBlur, closeTo(3.5, 0.0001));
    expect(jData.journalPageOverlayOpacity, closeTo(0.42, 0.0001));

    // Restore original composition
    final controller = StudioController(preservedFull);
    expect(controller.canRestoreOriginal, isTrue);
    controller.selectElement(pageEl.id);
    controller.setFontSize(34.0);
    controller.updateBackground(const CompositionBackground(colorValue: 0xFFFFFFFF));
    expect(controller.selectedElement?.fontSize, 34.0);

    controller.restoreOriginalComposition();
    expect(controller.selectedElement?.fontSize, 18.5);
    expect(controller.composition.background.imagePath, '/tmp/note_full_bg.webp');
    expect(controller.composition.background.opacity, closeTo(0.12, 0.0001));
    controller.dispose();
  });

  test('2. All three conversion modes work cleanly without truncating Mode B or altering source note', () async {
    final eightParagraphs = List.generate(
      8,
      (i) => 'Paragraph ${i + 1}: Tea steam rising beside the windowsill.',
    ).join('\n\n');
    final created = await journalRepo.createNote(
      title: 'Eight Reflections',
      content: eightParagraphs,
    );
    final note = created.copyWith(coverImagePath: const Value('/tmp/cover.jpg'));
    final now = DateTime.now();
    final attachments = [
      Attachment(
        id: 'img-1',
        noteId: note.id,
        filePath: '/tmp/sketch.jpg',
        originalName: 'sketch.jpg',
        mimeType: 'image/jpeg',
        sizeBytes: 800,
        caption: '',
        createdAt: now,
      ),
    ];

    // Mode A
    final modeA = NoteToCompositionConverter.convert(
      note: note,
      mode: NoteConversionMode.preserveAppearance,
    );
    expect(modeA.elements.single.kind, ElementKind.notePage);

    // Mode B with title + date enabled: title + date + ALL 8 paragraphs + cover image + attachment image = 12 elements
    final modeB = NoteToCompositionConverter.convert(
      note: note,
      attachments: attachments,
      mode: NoteConversionMode.customise,
      includeNoteTitle: true,
      includeCreationDate: true,
    );
    expect(modeB.elements, hasLength(12));
    expect(modeB.elements.where((e) => e.kind == ElementKind.image), hasLength(2));
    expect(modeB.elements.any((e) => e.text.contains('Paragraph 8:')), isTrue);

    // Mode A fit modes & multi-page generation
    final crop = NoteToCompositionConverter.convert(
      note: note,
      mode: NoteConversionMode.preserveAppearance,
      fitMode: LayoutFitMode.crop,
    );
    expect(crop.elements.single.notePageData?.cropHeightFraction, lessThan(1.0));

    final freePos = NoteToCompositionConverter.convert(
      note: note,
      mode: NoteConversionMode.preserveAppearance,
      fitMode: LayoutFitMode.freePosition,
    );
    expect(freePos.elements.single.scale, 1.0);

    final pages = NoteToCompositionConverter.convertAllSections(
      note: note,
      maxChars: 160,
    );
    expect(pages.length, greaterThan(1));
    expect(pages.first.name, contains('Page 1/'));
    expect(pages.last.name, contains('Page ${pages.length}/${pages.length}'));

    // Mutate Mode B and verify original SQLite note is untouched
    final c = StudioController(modeB);
    c.selectElement(modeB.elements[2].id);
    c.deleteSelected();
    c.dispose();

    final persisted = await journalRepo.getNoteById(note.id);
    expect(persisted?.title, 'Eight Reflections');
    expect(persisted?.content, eightParagraphs);
  });

  test('3. Three distinct scaling operations remain strictly independent plus group scaling and reset typography', () {
    final base = WallpaperComposition(
      id: const Uuid().v4(),
      name: 'Scaling Test',
      elements: const [
        CanvasElement(
          id: 't1',
          kind: ElementKind.text,
          text: 'Quiet botanical lines for testing wrapping',
          fontId: 'lora',
          fontSize: 18.0,
          width: 0.60,
          scale: 1.0,
          x: 0.40,
          y: 0.40,
        ),
        CanvasElement(
          id: 't2',
          kind: ElementKind.text,
          text: 'Second line',
          fontId: 'inter',
          fontSize: 14.0,
          width: 0.50,
          scale: 1.0,
          x: 0.60,
          y: 0.60,
        ),
      ],
    );
    final withSnap = base.copyWith(originalSnapshotJson: base.toJsonString());
    final c = StudioController(withSnap);
    c.selectElement('t1');

    // (a) Font scaling changes fontSize ONLY
    c.scaleFontSizeLive('t1', 28.0);
    expect(c.selectedElement!.fontSize, 28.0);
    expect(c.selectedElement!.width, 0.60);
    expect(c.selectedElement!.scale, 1.0);

    // (b) Text-box resizing changes width ONLY
    c.resizeTextBoxWidthLive('t1', 0.85);
    expect(c.selectedElement!.fontSize, 28.0);
    expect(c.selectedElement!.width, 0.85);
    expect(c.selectedElement!.scale, 1.0);

    // (c) Visual element scaling changes scale ONLY
    c.scaleElementLive('t1', 1.5);
    expect(c.selectedElement!.fontSize, 28.0);
    expect(c.selectedElement!.width, 0.85);
    expect(c.selectedElement!.scale, 1.5);

    // Exact numeric font size setter
    c.setFontSize(22.5);
    expect(c.selectedElement!.fontSize, 22.5);

    // Reset typography restores snapshot values
    c.resetSelectedTypography();
    expect(c.selectedElement!.fontSize, 18.0);
    expect(c.selectedElement!.width, 0.60);
    expect(c.selectedElement!.scale, 1.0);

    // Group scaling around centroid (0.5, 0.5)
    final snap = {for (final e in c.composition.elements) e.id: e};
    c.scaleSelectedGroupLive(1.2, snap);
    final t1After = c.composition.elements[0];
    final t2After = c.composition.elements[1];
    expect(t1After.scale, closeTo(1.2, 0.0001));
    expect(t2After.scale, closeTo(1.2, 0.0001));
    expect(t1After.x, closeTo(0.38, 0.0001));
    expect(t2After.x, closeTo(0.62, 0.0001));

    c.dispose();
  });

  test('4. Magnetic grid supports all 6 grid types, intersections, edge snapping, both equal-spacing axes, and sensitivity', () {
    // All 6 grid types & custom division clamping
    expect(GridType.values, hasLength(6));
    expect(const GridSettings(gridType: GridType.square).effectiveDivisions, 8);
    expect(const GridSettings(gridType: GridType.grid3x3).effectiveDivisions, 3);
    expect(const GridSettings(gridType: GridType.grid4x4).effectiveDivisions, 4);
    expect(const GridSettings(gridType: GridType.grid5x5).effectiveDivisions, 5);
    expect(const GridSettings(gridType: GridType.grid6x6).effectiveDivisions, 6);
    expect(
      const GridSettings(gridType: GridType.custom, customDivisions: 10)
          .effectiveDivisions,
      10,
    );

    const shapeA = CanvasElement(
      id: 's1',
      kind: ElementKind.shape,
      x: 0.25,
      y: 0.30,
      width: 0.20,
      height: 0.10,
    );
    const shapeB = CanvasElement(
      id: 's2',
      kind: ElementKind.shape,
      x: 0.50,
      y: 0.30,
      width: 0.20,
      height: 0.10,
    );
    const moving = CanvasElement(
      id: 'm',
      kind: ElementKind.shape,
      x: 0.70,
      y: 0.70,
      width: 0.20,
      height: 0.10,
    );

    // Center snap
    final centerSnap = GridAlignmentEngine.computeSnap(
      moving: moving,
      rawX: 0.51,
      rawY: 0.49,
      allElements: const [moving],
      settings: const GridSettings(
        snapToGrid: false,
        snapToCanvas: false,
        snapToElements: false,
        snapToEqualSpacing: false,
        snapToCenter: true,
      ),
    );
    expect(centerSnap.x, closeTo(0.5, 0.0001));
    expect(centerSnap.y, closeTo(0.5, 0.0001));
    expect(centerSnap.guides.every((g) => g.kind == GuideKind.center), isTrue);

    // Canvas edge / margin snap (left edge at 0.06 => center x = 0.16)
    final edgeSnap = GridAlignmentEngine.computeSnap(
      moving: moving,
      rawX: 0.17,
      rawY: 0.70,
      allElements: const [moving],
      settings: const GridSettings(
        snapToCenter: false,
        snapToGrid: false,
        snapToElements: false,
        snapToEqualSpacing: false,
        snapToCanvas: true,
      ),
    );
    expect(edgeSnap.x, closeTo(0.16, 0.0001));
    expect(edgeSnap.guides.first.kind, GuideKind.canvasEdge);

    // Grid intersection snap (4x4 => 0.25, 0.75)
    final gridSnap = GridAlignmentEngine.computeSnap(
      moving: moving,
      rawX: 0.26,
      rawY: 0.74,
      allElements: const [moving],
      settings: const GridSettings(
        visible: true,
        gridType: GridType.grid4x4,
        snapToCenter: false,
        snapToCanvas: false,
        snapToElements: false,
        snapToEqualSpacing: false,
        snapToGrid: true,
      ),
    );
    expect(gridSnap.x, closeTo(0.25, 0.0001));
    expect(gridSnap.y, closeTo(0.75, 0.0001));
    expect(gridSnap.guides.every((g) => g.kind == GuideKind.grid), isTrue);
    expect(gridSnap.guides.every((g) => g.intersectionOtherAxis != null), isTrue);

    // Object edge-to-edge snap (shapeA.right = 0.35 => moving.left = 0.35 => x = 0.45)
    final objEdgeSnap = GridAlignmentEngine.computeSnap(
      moving: moving,
      rawX: 0.46,
      rawY: 0.31,
      allElements: const [shapeA, moving],
      settings: const GridSettings(
        snapToCenter: false,
        snapToCanvas: false,
        snapToGrid: false,
        snapToEqualSpacing: false,
        snapToElements: true,
      ),
    );
    expect(objEdgeSnap.x, closeTo(0.45, 0.0001));
    expect(objEdgeSnap.y, closeTo(0.30, 0.0001));
    expect(objEdgeSnap.guides.every((g) => g.kind == GuideKind.element), isTrue);

    // Horizontal equal spacing (0.25, 0.50 -> 0.75)
    final hEqual = GridAlignmentEngine.computeSnap(
      moving: moving,
      rawX: 0.74,
      rawY: 0.70,
      allElements: const [shapeA, shapeB, moving],
      settings: const GridSettings(
        snapToCenter: false,
        snapToCanvas: false,
        snapToGrid: false,
        snapToElements: false,
        snapToEqualSpacing: true,
      ),
    );
    expect(hEqual.x, closeTo(0.75, 0.0001));
    expect(hEqual.guides.any((g) => g.isEqualSpacing), isTrue);

    // Lower sensitivity prevents snapping at 0.015 offset
    final tight = GridAlignmentEngine.computeSnap(
      moving: moving,
      rawX: 0.515,
      rawY: 0.42,
      allElements: const [moving],
      settings: const GridSettings(
        snapToGrid: false,
        snapToCanvas: false,
        snapToElements: false,
        snapToEqualSpacing: false,
        snapToCenter: true,
        snapSensitivity: 0.008,
      ),
    );
    expect(tight.x, closeTo(0.515, 0.0001));
    expect(tight.y, closeTo(0.42, 0.0001));
    expect(tight.guides, isEmpty);
  });

  test('5. Alignment, distribution, equalise spacing, multi-selection, and grouping work seamlessly', () {
    final comp = WallpaperComposition(
      id: const Uuid().v4(),
      name: 'Group Test',
      elements: const [
        CanvasElement(id: 'a', kind: ElementKind.shape, x: 0.25, y: 0.20, width: 0.20, height: 0.10),
        CanvasElement(id: 'b', kind: ElementKind.shape, x: 0.45, y: 0.35, width: 0.20, height: 0.16),
        CanvasElement(id: 'c', kind: ElementKind.shape, x: 0.70, y: 0.75, width: 0.20, height: 0.10),
      ],
    );
    final c = StudioController(comp);

    // Equalise vertical spacing
    c.equaliseVerticalSpacing();
    final bA = ElementBounds.estimate(c.composition.elements[0]);
    final bB = ElementBounds.estimate(c.composition.elements[1]);
    final bC = ElementBounds.estimate(c.composition.elements[2]);
    expect(bB.top - bA.bottom, closeTo(bC.top - bB.bottom, 0.002));

    // Equalise horizontal spacing
    c.equaliseHorizontalSpacing();
    final hA = ElementBounds.estimate(c.composition.elements[0]);
    final hB = ElementBounds.estimate(c.composition.elements[1]);
    final hC = ElementBounds.estimate(c.composition.elements[2]);
    expect(hB.left - hA.right, closeTo(hC.left - hB.right, 0.002));

    // Multi-select a & b, then group
    c.toggleMultiSelectMode();
    c.selectElement('a');
    c.selectElement('b');
    expect(c.selectedElementIds, {'a', 'b'});
    c.groupSelected();
    expect(c.isGroupSelected, isTrue);
    expect(c.selectionSummaryLabel, 'Group (2)');

    // Move group together
    final startSnap = {
      for (final e in c.selectedElements) e.id: e,
    };
    final aStartX = c.composition.elements[0].x;
    final bStartX = c.composition.elements[1].x;
    c.moveSelectedGroupLive(
      normalizedDelta: const Offset(0.05, 0.0),
      startSnapshot: startSnap,
      anchorId: 'a',
    );
    expect(c.composition.elements[1].x - c.composition.elements[0].x, closeTo(bStartX - aStartX, 0.001));

    // Auto-select whole group on single tap when multi-select mode is off
    c.toggleMultiSelectMode();
    c.selectElement(null);
    c.selectElement('a');
    expect(c.selectedElementIds, {'a', 'b'});

    // Group align right / top / lock / duplicate / ungroup / delete
    c.alignRight();
    final rA = ElementBounds.estimate(c.composition.elements[0]);
    final rB = ElementBounds.estimate(c.composition.elements[1]);
    expect(rA.right, closeTo(rB.right, 0.001));

    c.toggleLockSelected();
    expect(c.selectedElements.every((e) => e.locked), isTrue);

    c.duplicateSelected();
    expect(c.composition.elements, hasLength(5));

    c.ungroupSelected();
    expect(c.isGroupSelected, isFalse);

    c.deleteSelected();
    expect(c.composition.elements, hasLength(3));

    c.dispose();
  });

  testWidgets('6. Shared canonical canvas renders identically across sizes, hides UI when non-interactive, and parses rich text', (tester) async {
    final comp = WallpaperComposition(
      id: const Uuid().v4(),
      name: 'Canonical Test',
      elements: const [
        CanvasElement(
          id: 'txt-1',
          kind: ElementKind.text,
          text: '## Heading\n> Quoted\n- Bullet\n**Bold** *Italic* __Under__',
          parseRichText: true,
        ),
      ],
    );
    final controller = StudioController(comp);
    controller.selectElement('txt-1');

    // Interactive mode shows handles
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 240,
          height: 520,
          child: CompositionCanvasWidget(
            composition: controller.composition,
            interactive: true,
            controller: controller,
          ),
        ),
      ),
    );
    final sizeSmall = tester.getSize(
      find.descendant(
        of: find.byType(FittedBox),
        matching: find.byType(SizedBox),
      ).first,
    );
    expect(sizeSmall, canonicalCanvasSize(9 / 19.5));
    expect(find.text('Aa'), findsOneWidget);

    // Larger container still uses exact same canonical SizedBox
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 390,
          height: 845,
          child: CompositionCanvasWidget(
            composition: controller.composition,
            interactive: false,
            highRes: true,
            controller: controller,
          ),
        ),
      ),
    );
    final sizeLarge = tester.getSize(
      find.descendant(
        of: find.byType(FittedBox),
        matching: find.byType(SizedBox),
      ).first,
    );
    expect(sizeLarge, sizeSmall);
    expect(find.text('Aa'), findsNothing);

    // Rich-text parser produces styled spans
    final span = NoteRichTextParser.buildTextSpan(
      text: '## Heading\n> Quoted\n- Bullet\n**Bold** *Italic* __Under__',
      baseStyle: const TextStyle(fontSize: 16, color: Colors.black),
      headingStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      quoteAccentColor: Colors.green,
    );
    final allText = span.toPlainText();
    expect(allText, contains('Heading'));
    expect(allText, contains('│ Quoted'));
    expect(allText, contains('• Bullet'));
    expect(allText, contains('Bold Italic Under'));
    expect(allText, isNot(contains('**')));
    expect(allText, isNot(contains('__')));

    final flat = <TextSpan>[];
    void collect(InlineSpan s) {
      if (s is TextSpan) {
        if (s.text != null && s.text!.isNotEmpty) flat.add(s);
        for (final ch in s.children ?? const <InlineSpan>[]) {
          collect(ch);
        }
      }
    }
    collect(span);
    expect(flat.any((s) => s.text == 'Bold' && s.style?.fontWeight == FontWeight.w700), isTrue);
    expect(flat.any((s) => s.text == 'Italic' && s.style?.fontStyle == FontStyle.italic), isTrue);
    expect(flat.any((s) => s.text == 'Under' && s.style?.decoration == TextDecoration.underline), isTrue);

    controller.dispose();
  });

  test('7. WallpaperAutosaveController persists draft, commits to SQLite, cleans draft, recovers newer draft, and groups gestures into 1 undo step', () async {
    final comp = WallpaperComposition(id: const Uuid().v4(), name: 'Autosave Test');
    final studio = StudioController(comp);
    final autosave = WallpaperAutosaveController(
      studioController: studio,
      repository: projectRepo,
      storage: storage,
      debounceDuration: const Duration(milliseconds: 200),
    );

    final el = studio.addTextElement(text: 'Draft Line');
    await Future<void>.delayed(const Duration(milliseconds: 40));
    final draftFile = File(p.join(storage.recoveryDir.path, 'wallpaper_draft_${comp.id}.json'));
    expect(await draftFile.exists(), isTrue);

    // After debounce commits to SQLite and removes draft file
    await Future<void>.delayed(const Duration(milliseconds: 280));
    final persisted = await projectRepo.getProjectById(comp.id);
    expect(persisted, isNotNull);
    expect(await draftFile.exists(), isFalse);
    expect(studio.hasUnsavedChanges, isFalse);

    // Simulate crash recovery draft newer than DB timestamp
    final newerComp = studio.composition.copyWith(name: 'Recovered Crash Name');
    await storage.writeBytesSafely(
      bytes: newerComp.toJsonString().codeUnits,
      targetDir: storage.recoveryDir,
      targetFileName: 'wallpaper_draft_${comp.id}.json',
    );
    final recovered = await WallpaperAutosaveController.recoverDraftIfNewer(
      projectId: comp.id,
      storage: storage,
      persistedUpdatedAt: persisted!.updatedAt.subtract(const Duration(seconds: 5)),
    );
    expect(recovered?.name, 'Recovered Crash Name');

    // Single-action undo per live drag gesture
    final beforeDrag = studio.composition;
    studio.transformElementLive(id: el.id, x: 0.25, y: 0.30, scale: 1.0, rotation: 0.0);
    studio.transformElementLive(id: el.id, x: 0.30, y: 0.35, scale: 1.1, rotation: 0.1);
    studio.transformElementLive(id: el.id, x: 0.35, y: 0.40, scale: 1.2, rotation: 0.2);
    studio.endTransformGesture(beforeDrag);
    expect(studio.selectedElement?.x, closeTo(0.35, 0.001));

    studio.undo();
    expect(studio.selectedElement?.x, closeTo(0.5, 0.001));

    await autosave.flushNow();
    autosave.dispose();
    studio.dispose();
  });
}
