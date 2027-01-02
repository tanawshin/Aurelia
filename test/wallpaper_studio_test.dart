import 'package:flutter_test/flutter_test.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';
import 'package:marginalia/features/wallpaper/data/wallpaper_project_repository.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/note_to_composition_converter.dart';
import 'package:marginalia/features/wallpaper/domain/studio_controller.dart';
import 'package:marginalia/features/wallpaper/domain/studio_presets.dart';
import 'package:uuid/uuid.dart';

void main() {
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

  test('NoteToCompositionConverter splits title, date, quote, and paragraph into independent layers without modifying note', () async {
    final note = await journalRepo.createNote(
      title: 'By the Coast',
      content: '> The sea remembers every footprint.\n\nPine trees leaned over the sand.',
    );

    final comp = NoteToCompositionConverter.convert(
      note: note,
      includeNoteTitle: true,
      includeCreationDate: true,
    );
    expect(comp.sourceNoteId, note.id);
    // Title + Date + Quote + Paragraph = 4 independent elements
    expect(comp.elements.length, 4);
    expect(comp.elements[0].text, 'By the Coast');
    expect(comp.elements[2].italic, isTrue);

    // Mutating composition does not alter original note
    final controller = StudioController(comp);
    controller.selectElement(comp.elements[1].id);
    controller.deleteSelected(); // remove creation date
    expect(controller.composition.elements.length, 3);

    final original = await journalRepo.getNoteById(note.id);
    expect(original?.title, 'By the Coast');
    expect(original?.content, contains('Pine trees'));
    controller.dispose();
  });

  test('StudioController supports undo, redo, snapping, locking, duplication, and drawing', () {
    final comp = WallpaperComposition(id: const Uuid().v4(), name: 'Studio Test');
    final c = StudioController(comp);

    final el = c.addTextElement(text: 'Hello Aurelia');
    expect(c.composition.elements, hasLength(1));
    expect(c.canUndo, isTrue);

    // Snapping to vertical & horizontal center
    c.transformElementLive(id: el.id, x: 0.51, y: 0.49, scale: 1.2, rotation: 0.1);
    expect(c.selectedElement?.x, 0.5);
    expect(c.selectedElement?.y, 0.5);

    // Duplicate & undo/redo
    c.duplicateSelected();
    expect(c.composition.elements, hasLength(2));
    c.undo();
    expect(c.composition.elements, hasLength(1));
    c.redo();
    expect(c.composition.elements, hasLength(2));

    // Freehand drawing
    c.startStroke(const Offset(0.1, 0.2));
    c.appendStrokePoint(const Offset(0.4, 0.5));
    c.endStroke();
    expect(c.composition.drawings, hasLength(1));

    c.dispose();
  });

  test('WallpaperProjectRepository saves, reopens, duplicates, renames, and deletes editable projects', () async {
    final comp = WallpaperComposition(
      id: const Uuid().v4(),
      name: 'Cottage Morning',
      elements: [
        CanvasElement(
          id: const Uuid().v4(),
          kind: ElementKind.text,
          text: 'Quiet light',
          fontId: 'retro_horror',
        ),
      ],
    );

    await projectRepo.saveProject(comp);
    final loaded = await projectRepo.getProjectById(comp.id);
    expect(loaded, isNotNull);
    final restored = WallpaperComposition.fromJsonString(loaded!.compositionJson);
    expect(restored.elements.first.fontId, 'retro_horror');

    final dup = await projectRepo.duplicateProject(loaded);
    expect(dup.name, 'Cottage Morning Copy');

    await projectRepo.renameProject(comp.id, 'Autumn Morning');
    expect((await projectRepo.getProjectById(comp.id))?.name, 'Autumn Morning');

    await projectRepo.deleteProject(dup.id);
    expect(await projectRepo.getProjectById(dup.id), isNull);
  });

  test('StudioPresets provides 8 collage layouts, 12 templates, and 12 local stickers', () {
    expect(StudioPresets.collageLayouts(), hasLength(8));
    expect(StudioPresets.templates(), hasLength(12));
    expect(StudioPresets.stickers, hasLength(12));
  });
}
