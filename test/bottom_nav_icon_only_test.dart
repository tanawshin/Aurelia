import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:marginalia/core/theme/marginalia_theme.dart';
import 'package:marginalia/routing/app_router.dart';

void main() {
  testWidgets('Bottom NavigationBar is icon-only, preserves all 5 icons, semantics, and tab navigation on compact screens', (tester) async {
    late AppDatabase db;
    late Directory tempDir;
    late MarginaliaStorage storage;

    await tester.runAsync(() async {
      db = AppDatabase.inMemory();
      tempDir = await Directory.systemTemp.createTemp('aurelia_nav_');
      storage = await MarginaliaStorage.initializeAt(tempDir);
    });

    // Standard Android viewport (412x915)
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          storageProvider.overrideWithValue(storage),
        ],
        child: MaterialApp.router(
          theme: MarginaliaThemeData.cottagecore.toMaterialTheme(),
          routerConfig: appRouter,
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    final navFinder = find.byType(NavigationBar);
    expect(navFinder, findsOneWidget);

    final navBar = tester.widget<NavigationBar>(navFinder);
    expect(navBar.labelBehavior, NavigationDestinationLabelBehavior.alwaysHide);
    expect(navBar.destinations.length, 5);

    // Every label inside NavigationBar is hidden (opacity 0.0) while preserving
    // accessible Semantics for screen readers.
    for (final label in ['Home', 'Journal', 'Connections', 'Scanner', 'Echoes']) {
      final textInNav = find.descendant(of: navFinder, matching: find.text(label));
      if (textInNav.evaluate().isNotEmpty) {
        final fade = tester.widget<FadeTransition>(
          find.ancestor(of: textInNav, matching: find.byType(FadeTransition)).first,
        );
        expect(fade.opacity.value, 0.0);
      }
      expect(find.bySemanticsLabel(RegExp(label)), findsWidgets);
    }

    // All 5 original icons are present
    expect(find.descendant(of: navFinder, matching: find.byIcon(Icons.cottage_rounded)), findsOneWidget);
    expect(find.descendant(of: navFinder, matching: find.byIcon(Icons.menu_book_outlined)), findsOneWidget);
    expect(find.descendant(of: navFinder, matching: find.byIcon(Icons.hub_outlined)), findsOneWidget);
    expect(find.descendant(of: navFinder, matching: find.byIcon(Icons.document_scanner_outlined)), findsOneWidget);
    expect(find.descendant(of: navFinder, matching: find.byIcon(Icons.hourglass_empty_rounded)), findsOneWidget);

    // Equal horizontal spacing across all 5 destinations
    final navRect = tester.getRect(navFinder);
    final centers = [
      tester.getCenter(find.descendant(of: navFinder, matching: find.byIcon(Icons.cottage_rounded))).dx,
      tester.getCenter(find.descendant(of: navFinder, matching: find.byIcon(Icons.menu_book_outlined))).dx,
      tester.getCenter(find.descendant(of: navFinder, matching: find.byIcon(Icons.hub_outlined))).dx,
      tester.getCenter(find.descendant(of: navFinder, matching: find.byIcon(Icons.document_scanner_outlined))).dx,
      tester.getCenter(find.descendant(of: navFinder, matching: find.byIcon(Icons.hourglass_empty_rounded))).dx,
    ];
    final expectedStep = navRect.width / 5;
    for (int i = 0; i < 4; i++) {
      expect((centers[i + 1] - centers[i] - expectedStep).abs(), lessThan(1.5));
    }

    // Tapping Journal switches to index 1 and activates its selected icon
    await tester.tap(find.descendant(of: navFinder, matching: find.byIcon(Icons.menu_book_outlined)));
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationBar>(navFinder).selectedIndex, 1);
    expect(find.descendant(of: navFinder, matching: find.byIcon(Icons.menu_book_rounded)), findsOneWidget);

    // Switch back to Home for clean router state
    await tester.tap(find.descendant(of: navFinder, matching: find.byIcon(Icons.cottage_outlined)));
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationBar>(navFinder).selectedIndex, 0);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() async {
      await db.close();
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });
  });
}
