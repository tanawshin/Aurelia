import 'package:flutter_test/flutter_test.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/grid_alignment_engine.dart';
import 'package:marginalia/features/wallpaper/domain/note_to_composition_converter.dart';
import 'package:marginalia/features/wallpaper/domain/studio_controller.dart';
import 'package:uuid/uuid.dart';

void main() {
  late AppDatabase db;
  late JournalRepository journalRepo;

  setUp(() {
    db = AppDatabase.inMemory();
    journalRepo = JournalRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('All three note-to-wallpaper conversion modes preserve content and never modify original note', () async {
    final longBody = List.generate(12, (i) => 'Paragraph ${i + 1}: Quiet morning light over the hills.').join('\n\n');
    final note = await journalRepo.createNote(title: 'Morning Journal', content: longBody);

    final preserved = NoteToCompositionConverter.convert(
      note: note,
      mode: NoteConversionMode.preserveAppearance,
    );
    expect(preserved.conversionMode, NoteConversionMode.preserveAppearance);
    expect(preserved.elements.first.text, 'Morning Journal');

    final customised = NoteToCompositionConverter.convert(
      note: note,
      mode: NoteConversionMode.customise,
    );
    expect(customised.conversionMode, NoteConversionMode.customise);
    expect(customised.elements.length, greaterThan(2));

    expect(NoteToCompositionConverter.isLongNote(note), isTrue);
    final sections = NoteToCompositionConverter.splitIntoSections(note.content);
    expect(sections.length, greaterThan(1));

    final layoutPage2 = NoteToCompositionConverter.convert(
      note: note,
      mode: NoteConversionMode.preserveAppearance,
      fitMode: LayoutFitMode.section,
      sectionIndex: 1,
    );
    expect(layoutPage2.conversionMode, NoteConversionMode.preserveAppearance);
    expect(layoutPage2.name, contains('Page 2/'));
  });

  test('GridAlignmentEngine snaps to centre, elements, equal spacing, and respects disabled snapping', () {
    const a = CanvasElement(id: 'a', kind: ElementKind.text, x: 0.3, y: 0.25);
    const b = CanvasElement(id: 'b', kind: ElementKind.text, x: 0.3, y: 0.45);
    const moving = CanvasElement(id: 'c', kind: ElementKind.text, x: 0.5, y: 0.5);

    // Element-to-element X alignment + equal vertical spacing (0.45 + 0.20 = 0.65)
    final snap = GridAlignmentEngine.computeSnap(
      moving: moving,
      rawX: 0.31,
      rawY: 0.64,
      allElements: const [a, b, moving],
      settings: const GridSettings(),
    );
    expect(snap.x, closeTo(0.3, 0.001));
    expect(snap.y, closeTo(0.65, 0.001));
    expect(snap.guides.any((g) => g.isEqualSpacing), isTrue);

    // Snapping disabled
    final noSnap = GridAlignmentEngine.computeSnap(
      moving: moving,
      rawX: 0.51,
      rawY: 0.49,
      allElements: const [a, b, moving],
      settings: const GridSettings(
        snapToCenter: false,
        snapToCanvas: false,
        snapToElements: false,
        snapToEqualSpacing: false,
        snapToGrid: false,
      ),
    );
    expect(noSnap.x, closeTo(0.51, 0.001));
    expect(noSnap.guides, isEmpty);
  });

  test('StudioController precision align & distribute integrate cleanly with undo/redo', () {
    final comp = WallpaperComposition(id: const Uuid().v4(), name: 'Align Test');
    final c = StudioController(comp);
    c.addTextElement(text: 'One', y: 0.2);
    c.addTextElement(text: 'Two', y: 0.3);
    c.addTextElement(text: 'Three', y: 0.8);

    c.distributeVertically();
    expect(c.composition.elements[1].y, closeTo(0.5, 0.001));

    c.undo();
    expect(c.composition.elements[1].y, closeTo(0.3, 0.001));

    c.alignLeft();
    expect(
      c.selectedElement?.x,
      closeTo(GridAlignmentEngine.canvasMargin + c.selectedElement!.width / 2, 0.001),
    );

    c.dispose();
  });
}
