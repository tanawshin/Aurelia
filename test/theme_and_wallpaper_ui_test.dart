import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:marginalia/core/theme/marginalia_theme.dart';
import 'package:marginalia/features/settings/presentation/theme_editor_screen.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/presentation/wallpaper_preview_screen.dart';
import 'package:marginalia/features/wallpaper/services/android_wallpaper_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Theme semantic contrast & inheritance', () {
    test('All built-in themes meet WCAG AA contrast (>= 4.5:1) for primary and secondary text', () {
      for (final t in MarginaliaThemeData.builtInThemes) {
        expect(
          MarginaliaThemeData.contrastRatio(t.primaryText, t.primaryBg),
          greaterThanOrEqualTo(4.5),
          reason: '${t.name} primaryText on primaryBg',
        );
        expect(
          MarginaliaThemeData.contrastRatio(t.secondaryText, t.primaryBg),
          greaterThanOrEqualTo(4.5),
          reason: '${t.name} secondaryText on primaryBg',
        );
        expect(
          MarginaliaThemeData.contrastRatio(t.primaryText, t.cardBg),
          greaterThanOrEqualTo(4.5),
          reason: '${t.name} primaryText on cardBg',
        );
        expect(
          MarginaliaThemeData.contrastRatio(t.secondaryText, t.cardBg),
          greaterThanOrEqualTo(4.5),
          reason: '${t.name} secondaryText on cardBg',
        );
      }
    });

    test('Low-contrast custom theme is auto-protected in toMaterialTheme()', () {
      final broken = MarginaliaThemeData.cottagecore.copyWith(
        id: 'broken_custom',
        name: 'Broken Custom',
        isBuiltIn: false,
        primaryBg: const Color(0xFFF7F4EA),
        cardBg: const Color(0xFFFFFDF6),
        primaryText: const Color(0xFFEDE8DC), // almost invisible ivory on ivory
        secondaryText: const Color(0xFFF3EBDC),
      );
      final material = broken.toMaterialTheme();
      final bodyColor = material.textTheme.bodyMedium!.color!;
      final secondaryColor = material.textTheme.bodySmall!.color!;
      final titleColor = material.appBarTheme.titleTextStyle!.color!;

      expect(
        MarginaliaThemeData.contrastRatio(bodyColor, broken.primaryBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        MarginaliaThemeData.contrastRatio(secondaryColor, broken.primaryBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        MarginaliaThemeData.contrastRatio(titleColor, broken.primaryBg),
        greaterThanOrEqualTo(4.5),
      );
    });

    testWidgets(
      'Theme Studio remains high-contrast even when launched from Dark Mode or editing a low-contrast custom theme',
      (tester) async {
        final lowContrastDraft = MarginaliaThemeData.cottagecore.copyWith(
          id: 'low_contrast',
          name: 'Pale Mist',
          isBuiltIn: false,
          isDark: false,
          primaryBg: const Color(0xFFF7F4EA),
          cardBg: const Color(0xFFFFFDF6),
          primaryText: const Color(0xFFEDE8DC),
          secondaryText: const Color(0xFFF3EBDC),
        );

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              // Simulate user currently in Dark Cottagecore while opening a Light custom theme
              theme: MarginaliaThemeData.darkCottagecore.toMaterialTheme(),
              home: ThemeEditorScreen(initialTheme: lowContrastDraft),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        final bg = scaffold.backgroundColor!;
        expect(bg, MarginaliaThemeData.cottagecore.primaryBg);

        // Verify Theme Studio heading & active labels have >= 4.5:1 contrast
        for (final label in [
          'Theme Studio',
          'Theme Name',
          'Dark Mode',
          'Primary Background',
          'Card Background',
          'Primary Accent',
          'Secondary Accent',
          'Primary Text',
          'Secondary Text',
        ]) {
          final textFinder = find.text(label);
          if (textFinder.evaluate().isEmpty) {
            await tester.scrollUntilVisible(
              textFinder,
              200,
              scrollable: find.byType(Scrollable).first,
            );
          }
          final textWidget = tester.widget<Text>(textFinder);
          final color = textWidget.style?.color ?? Colors.transparent;
          expect(
            MarginaliaThemeData.contrastRatio(color, bg),
            greaterThanOrEqualTo(4.5),
            reason: 'Label "$label" must achieve >= 4.5:1 contrast against Theme Studio background',
          );
        }

        // Low-contrast advisory appears in Preview Card
        await tester.scrollUntilVisible(
          find.textContaining('Low text contrast'),
          -300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.textContaining('Low text contrast'), findsOneWidget);

        // Toggle Dark Mode ON and verify Theme Studio switches cleanly to Dark shell
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();

        final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(darkScaffold.backgroundColor, MarginaliaThemeData.darkCottagecore.primaryBg);
        final darkHeading = tester.widget<Text>(find.text('Theme Studio'));
        expect(
          MarginaliaThemeData.contrastRatio(
            darkHeading.style!.color!,
            darkScaffold.backgroundColor!,
          ),
          greaterThanOrEqualTo(4.5),
        );
      },
    );
  });

  group('Wallpaper Preview UI, Save & Apply', () {
    late Directory tempDir;
    late MarginaliaStorage storage;
    const channel = MethodChannel('com.aurelia/wallpaper');
    final recordedCalls = <MethodCall>[];
    bool failNextSave = false;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('aurelia_wp_ui_test_');
      storage = await MarginaliaStorage.initializeAt(tempDir);
      recordedCalls.clear();
      failNextSave = false;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        recordedCalls.add(call);
        if (call.method == 'saveToGallery') {
          if (failNextSave) {
            throw PlatformException(code: 'SAVE_ERROR', message: 'Disk full');
          }
          final displayName = call.arguments['displayName'] as String;
          return <String, dynamic>{
            'saved': true,
            'location': 'Pictures/Aurelia/$displayName',
            'uri': 'content://media/external/images/media/42',
          };
        }
        if (call.method == 'setWallpaper') {
          return true;
        }
        return null;
      });
    });

    tearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    testWidgets(
      'Bottom toolbar uses icon-only Save and Apply buttons with accessibility labels, preserves preview modes and warning banner',
      (tester) async {
        final comp = WallpaperComposition(
          id: 'preview-ui-1',
          name: 'Morning Quote',
          elements: const [
            CanvasElement(
              id: 'top-text',
              kind: ElementKind.text,
              text: 'Near the clock',
              x: 0.5,
              y: 0.08, // triggers safe-area obstruction warning
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              storageProvider.overrideWithValue(storage),
            ],
            child: MaterialApp(
              home: WallpaperPreviewScreen(composition: comp),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // No visible "Save" or "Apply" text labels beside the icons
        expect(find.text('Save'), findsNothing);
        expect(find.text('Apply'), findsNothing);

        // Icon-only buttons are present with tooltips and icons
        expect(find.byKey(const Key('wallpaper_save_button')), findsOneWidget);
        expect(find.byKey(const Key('wallpaper_apply_button')), findsOneWidget);
        expect(find.byIcon(Icons.download_rounded), findsOneWidget);
        expect(find.byIcon(Icons.wallpaper_rounded), findsOneWidget);
        expect(find.byTooltip('Save wallpaper'), findsOneWidget);
        expect(find.byTooltip('Apply wallpaper'), findsOneWidget);

        // Preview modes: Lock (default shows warning + Adjust), Home, Clean (hides warning)
        expect(find.text('Clean'), findsOneWidget);
        expect(find.text('Lock'), findsOneWidget);
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Adjust'), findsOneWidget);

        await tester.tap(find.text('Clean'));
        await tester.pumpAndSettle();
        expect(find.text('Adjust'), findsNothing);

        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        expect(find.text('Adjust'), findsOneWidget);

        // Tapping Apply opens target selection sheet (Home / Lock / Both)
        await tester.tap(find.byKey(const Key('wallpaper_apply_button')));
        await tester.pumpAndSettle();
        expect(find.text('Set as Android Wallpaper'), findsOneWidget);
        expect(find.text('Home Screen'), findsOneWidget);
        expect(find.text('Lock Screen'), findsOneWidget);
        expect(find.text('Home & Lock Screen'), findsOneWidget);
      },
    );

    test(
      'saveWallpaperToDevice writes PNG/JPEG, invokes MediaStore saveToGallery, surfaces errors, and Apply stays separate',
      () async {
        final key = GlobalKey();
        final samplePng = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 1, 2, 3, 4]);
        final sampleJpg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]);

        // Save PNG via Android MediaStore channel
        final pngRes = await AndroidWallpaperService.saveWallpaperToDevice(
          boundaryKey: key,
          storage: storage,
          targetWidthPx: 1080,
          format: WallpaperExportFormat.png,
          isAndroidOverride: true,
          renderOverride: () async => (bytes: samplePng, widthPx: 1080),
        );
        expect(pngRes.savedToGallery, isTrue);
        expect(pngRes.widthPx, 1080);
        expect(pngRes.displayLocation, startsWith('Pictures/Aurelia/'));
        expect(pngRes.localFile.path, endsWith('.png'));
        expect(await pngRes.localFile.length(), samplePng.length);
        expect(recordedCalls.last.method, 'saveToGallery');
        expect(recordedCalls.last.arguments['mimeType'], 'image/png');

        // Save JPEG via Android MediaStore channel
        final jpgRes = await AndroidWallpaperService.saveWallpaperToDevice(
          boundaryKey: key,
          storage: storage,
          targetWidthPx: 1440,
          format: WallpaperExportFormat.jpeg,
          isAndroidOverride: true,
          renderOverride: () async => (bytes: sampleJpg, widthPx: 1440),
        );
        expect(jpgRes.widthPx, 1440);
        expect(jpgRes.localFile.path, endsWith('.jpg'));
        expect(recordedCalls.last.arguments['mimeType'], 'image/jpeg');

        // Error from native saveToGallery is NOT swallowed
        failNextSave = true;
        await expectLater(
          AndroidWallpaperService.saveWallpaperToDevice(
            boundaryKey: key,
            storage: storage,
            targetWidthPx: 1080,
            format: WallpaperExportFormat.png,
            isAndroidOverride: true,
            renderOverride: () async => (bytes: samplePng, widthPx: 1080),
          ),
          throwsA(isA<PlatformException>()),
        );

        // Apply uses temp file in recoveryDir (does NOT add another file to wallpapersDir)
        final countBeforeApply = await storage.wallpapersDir.list().length;
        final tempFile = await AndroidWallpaperService.exportTempWallpaperForApply(
          boundaryKey: key,
          storage: storage,
          targetWidthPx: 1080,
          renderOverride: () async => (bytes: samplePng, widthPx: 1080),
        );
        final ok = await AndroidWallpaperService.setAsAndroidWallpaper(
          file: tempFile,
          target: WallpaperTarget.lock,
        );
        if (await tempFile.exists()) await tempFile.delete();
        expect(ok, isTrue);
        expect(recordedCalls.last.method, 'setWallpaper');
        expect(recordedCalls.last.arguments['target'], 'lock');
        expect(await storage.wallpapersDir.list().length, countBeforeApply);
      },
    );
  });
}
