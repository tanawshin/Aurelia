import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/domain/grid_alignment_engine.dart';
import 'package:marginalia/features/wallpaper/domain/note_rich_text_parser.dart';
import 'package:marginalia/features/wallpaper/domain/studio_controller.dart';
import 'package:marginalia/features/wallpaper/domain/text_layout_metrics.dart';
import 'package:marginalia/features/wallpaper/presentation/composition_canvas_widget.dart';
import 'package:marginalia/features/wallpaper/presentation/note_conversion_mode_screen.dart';
import 'package:uuid/uuid.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('1. Dynamic Text Reflow & Shared TextPainter Measurement', () {
    test('Narrowing and widening text box dynamically reflows lines while keeping fontSize and text intact', () {
      const paragraph =
          'Autumn light drifts quietly across the old stone cottage\n'
          'and pressed wildflower pages waiting beside the window.';
      const wideEl = CanvasElement(
        id: 'reflow-1',
        kind: ElementKind.text,
        text: paragraph,
        fontId: 'lora',
        fontSize: 18.0,
        lineSpacing: 1.5,
        textAlign: 'left',
        width: 0.90,
      );

      final canvas = canonicalCanvasSize(9 / 19.5);
      final wideMetrics = TextLayoutMetrics.measureTextElement(
        wideEl,
        containerWidth: wideEl.width * canvas.width,
      );

      final narrowEl = wideEl.copyWith(width: 0.28);
      final narrowMetrics = TextLayoutMetrics.measureTextElement(
        narrowEl,
        containerWidth: narrowEl.width * canvas.width,
      );

      // Narrowing increases wrapped lines and rendered height without altering fontSize or text
      expect(narrowMetrics.lineCount, greaterThan(wideMetrics.lineCount));
      expect(narrowMetrics.contentHeight, greaterThan(wideMetrics.contentHeight));
      expect(narrowEl.fontSize, wideEl.fontSize);
      expect(narrowEl.text, paragraph);
      expect(narrowMetrics.textAlign, TextAlign.left);

      // Widening back reduces lines and height identically
      final restoredWide = TextLayoutMetrics.measureTextElement(
        narrowEl.copyWith(width: 0.90),
        containerWidth: 0.90 * canvas.width,
      );
      expect(restoredWide.lineCount, wideMetrics.lineCount);
      expect(restoredWide.contentHeight, closeTo(wideMetrics.contentHeight, 0.01));
    });
  });

  group('2. Full Text-Boundary Selection Box & Handles', () {
    testWidgets('Selection box dynamically encloses full wrapped text height across width, font size, and line spacing changes', (tester) async {
      const longText =
          'When the morning mist rises above the meadow, every handwritten '
          'marginal note remembers the exact moment it was written down.';
      final comp = WallpaperComposition(
        id: const Uuid().v4(),
        name: 'Boundary Test',
        elements: const [
          CanvasElement(
            id: 'txt-box',
            kind: ElementKind.text,
            text: longText,
            fontId: 'libre_baskerville',
            fontSize: 16.0,
            lineSpacing: 1.4,
            width: 0.86,
          ),
        ],
      );
      final controller = StudioController(comp);
      controller.selectElement('txt-box');

      Future<Size> pumpAndMeasureSelectionBox() async {
        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 360,
              height: 780,
              child: CompositionCanvasWidget(
                composition: controller.composition,
                interactive: true,
                controller: controller,
              ),
            ),
          ),
        );
        await tester.pump();
        return tester.getSize(find.byKey(const ValueKey('selection_box_txt-box')));
      }

      final wideBox = await pumpAndMeasureSelectionBox();
      final wideMetrics = TextLayoutMetrics.measureTextElement(
        controller.selectedElement!,
        containerWidth: 0.86 * kCanonicalCanvasWidth,
      );
      expect(wideBox.width, greaterThanOrEqualTo(wideMetrics.containerWidth));
      expect(wideBox.height, greaterThanOrEqualTo(wideMetrics.contentHeight));

      // Verify all handles exist in interactive mode (left+right reflow, Aa, scale, rotate)
      expect(find.byKey(const ValueKey('resize_left_txt-box')), findsOneWidget);
      expect(find.byKey(const ValueKey('resize_right_txt-box')), findsOneWidget);
      expect(find.byKey(const ValueKey('font_scale_txt-box')), findsOneWidget);
      expect(find.byKey(const ValueKey('element_scale_txt-box')), findsOneWidget);
      expect(find.byKey(const ValueKey('rotate_handle_txt-box')), findsOneWidget);

      // Narrow text box -> selection box must grow taller to enclose all wrapped lines
      controller.resizeTextBoxWidthLive('txt-box', 0.30);
      final narrowBox = await pumpAndMeasureSelectionBox();
      final narrowMetrics = TextLayoutMetrics.measureTextElement(
        controller.selectedElement!,
        containerWidth: 0.30 * kCanonicalCanvasWidth,
      );
      expect(narrowBox.height, greaterThan(wideBox.height));
      expect(narrowBox.height, greaterThanOrEqualTo(narrowMetrics.contentHeight));
      expect(controller.selectedElement!.fontSize, 16.0);

      // Increase font size & line spacing -> selection box grows again to enclose everything
      controller.updateElement(
        controller.selectedElement!.copyWith(fontSize: 24.0, lineSpacing: 2.0),
      );
      final tallBox = await pumpAndMeasureSelectionBox();
      final tallMetrics = TextLayoutMetrics.measureTextElement(
        controller.selectedElement!,
        containerWidth: 0.30 * kCanonicalCanvasWidth,
      );
      expect(tallBox.height, greaterThan(narrowBox.height));
      expect(tallBox.height, greaterThanOrEqualTo(tallMetrics.contentHeight));

      // Non-interactive mode (Preview / Export) hides selection box & all handles
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 360,
            height: 780,
            child: CompositionCanvasWidget(
              composition: controller.composition,
              interactive: false,
              highRes: true,
              controller: controller,
            ),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('selection_box_txt-box')), findsNothing);
      expect(find.byKey(const ValueKey('resize_left_txt-box')), findsNothing);
      expect(find.byKey(const ValueKey('rotate_handle_txt-box')), findsNothing);

      controller.dispose();
    });
  });

  group('3. Magnetic Angle Snapping for Rotation', () {
    test('Snaps accurately at all 8 predefined angles (0°..315°), respects toggle & sensitivity, and isolates position', () {
      const settings = GridSettings(
        snapToRotation: true,
        rotationSnapThresholdDeg: 5.0,
      );

      for (final targetDeg in GridAlignmentEngine.snapAnglesDeg) {
        final nearRadians = (targetDeg + 3.0) * math.pi / 180.0;
        final res = GridAlignmentEngine.computeRotationSnap(
          rawRadians: nearRadians,
          settings: settings,
        );
        expect(res.isSnapped, isTrue, reason: 'Should snap near $targetDeg°');
        expect(res.snappedDegrees, closeTo(targetDeg, 0.001));
        expect(res.radians, closeTo(targetDeg * math.pi / 180.0, 0.001));
      }

      // Wrap-around near 360° -> 0°
      final wrap = GridAlignmentEngine.computeRotationSnap(
        rawRadians: 357.5 * math.pi / 180.0,
        settings: settings,
      );
      expect(wrap.isSnapped, isTrue);
      expect(wrap.snappedDegrees, closeTo(0.0, 0.001));

      // Disabled rotation snapping allows free rotation
      const freeSettings = GridSettings(snapToRotation: false);
      final freeRes = GridAlignmentEngine.computeRotationSnap(
        rawRadians: 46.5 * math.pi / 180.0,
        settings: freeSettings,
      );
      expect(freeRes.isSnapped, isFalse);
      expect(freeRes.normalizedDegrees, closeTo(46.5, 0.01));

      // Tight sensitivity (2°) does not snap at 3.5° offset
      const tightSettings = GridSettings(
        snapToRotation: true,
        rotationSnapThresholdDeg: 2.0,
      );
      final tightRes = GridAlignmentEngine.computeRotationSnap(
        rawRadians: 93.5 * math.pi / 180.0,
        settings: tightSettings,
      );
      expect(tightRes.isSnapped, isFalse);

      // StudioController.rotateElementLive isolates rotation from position/width/fontSize & records 1 undo step
      final comp = WallpaperComposition(
        id: const Uuid().v4(),
        name: 'Rotate Test',
        elements: const [
          CanvasElement(
            id: 'r1',
            kind: ElementKind.text,
            text: 'Tilted line',
            x: 0.42,
            y: 0.63,
            width: 0.65,
            fontSize: 20.0,
          ),
        ],
      );
      final c = StudioController(comp);
      c.selectElement('r1');
      final before = c.composition;

      c.rotateElementLive('r1', 43.0 * math.pi / 180.0);
      expect(c.activeRotationGuide, isNotNull);
      expect(c.activeRotationGuide!.isSnapped, isTrue);
      expect(c.activeRotationGuide!.degrees, closeTo(45.0, 0.01));
      expect(c.selectedElement!.rotation, closeTo(math.pi / 4, 0.001));
      // Position, width, and fontSize untouched
      expect(c.selectedElement!.x, 0.42);
      expect(c.selectedElement!.y, 0.63);
      expect(c.selectedElement!.width, 0.65);
      expect(c.selectedElement!.fontSize, 20.0);

      c.endTransformGesture(before);
      expect(c.activeRotationGuide, isNull);

      c.undo();
      expect(c.selectedElement!.rotation, closeTo(0.0, 0.001));
      c.dispose();
    });
  });

  group('4. Two Conversion Modes & Legacy keepLayout Migration', () {
    test('NoteConversionMode only exposes Preserve Note Appearance and Customise as Wallpaper (plus Blank Canvas), and migrates legacy keepLayout JSON safely', () {
      expect(
        NoteConversionMode.values.map((m) => m.name),
        isNot(contains('keepLayout')),
      );
      expect(
        NoteConversionMode.values,
        containsAll([
          NoteConversionMode.preserveAppearance,
          NoteConversionMode.customise,
        ]),
      );

      final legacyJson = <String, dynamic>{
        'id': 'legacy-project-1',
        'name': 'Old Layout Project',
        'sourceNoteId': 'note-1',
        'conversionMode': 'keepLayout',
        'layoutFitMode': 'scaleToFit',
        'elements': [
          const CanvasElement(
            id: 'e1',
            kind: ElementKind.text,
            text: 'Preserved legacy text',
          ).toJson(),
        ],
      };

      final migrated = WallpaperComposition.fromJson(legacyJson);
      expect(migrated.conversionMode, NoteConversionMode.preserveAppearance);
      expect(migrated.elements.single.text, 'Preserved legacy text');
    });

    testWidgets('NoteConversionModeScreen displays only Preserve Note Appearance and Customise as Wallpaper', (tester) async {
      late AppDatabase db;
      late Directory tempDir;
      late MarginaliaStorage storage;
      late String noteId;

      await tester.runAsync(() async {
        db = AppDatabase.inMemory();
        tempDir = await Directory.systemTemp.createTemp('aurelia_mode_test_');
        storage = await MarginaliaStorage.initializeAt(tempDir);
        final journalRepo = JournalRepository(db);
        final note = await journalRepo.createNote(
          title: 'Garden Entry',
          content: 'Roses and lavender along the wooden fence.',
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

      expect(find.text('Preserve Note Appearance'), findsAtLeastNWidgets(1));
      await tester.scrollUntilVisible(
        find.text('Customise as Wallpaper'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Customise as Wallpaper'), findsOneWidget);
      expect(find.text('Keep Original Note Layout'), findsNothing);
      expect(find.text('Open with Original Layout'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(() async {
        await db.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });
    });
  });
}
