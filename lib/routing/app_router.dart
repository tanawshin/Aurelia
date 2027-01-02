import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:marginalia/core/search/search_screen.dart';
import 'package:marginalia/core/theme/marginalia_theme.dart';
import 'package:marginalia/features/connections/presentation/connections_screen.dart';
import 'package:marginalia/features/echoes/presentation/echoes_screen.dart';
import 'package:marginalia/features/home/presentation/home_screen.dart';
import 'package:marginalia/features/journal/presentation/journal_screen.dart';
import 'package:marginalia/features/journal/presentation/note_editor_screen.dart';
import 'package:marginalia/features/revisions/presentation/revision_history_screen.dart';
import 'package:marginalia/features/scanner/presentation/scan_detail_screen.dart';
import 'package:marginalia/features/scanner/presentation/scanner_screen.dart';
import 'package:marginalia/features/settings/presentation/settings_screen.dart';
import 'package:marginalia/features/settings/presentation/theme_editor_screen.dart';
import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:marginalia/features/wallpaper/presentation/note_conversion_mode_screen.dart';
import 'package:marginalia/features/wallpaper/presentation/wallpaper_editor_screen.dart';
import 'package:marginalia/features/wallpaper/presentation/wallpaper_studio_hub_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return _MarginaliaShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (_, _) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/journal',
              builder: (_, _) => const JournalScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/connections',
              builder: (_, _) => const ConnectionsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/scanner',
              builder: (_, _) => const ScannerScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/echoes',
              builder: (_, _) => const EchoesScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/note/:id',
      builder: (_, state) => NoteEditorScreen(noteId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/note/:id/revisions',
      builder: (_, state) =>
          RevisionHistoryScreen(noteId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/note/:id/wallpaper',
      builder: (_, state) =>
          NoteConversionModeScreen(noteId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/wallpaper-studio',
      builder: (_, _) => const WallpaperStudioHubScreen(),
    ),
    GoRoute(
      path: '/wallpaper-studio/editor',
      builder: (_, state) => WallpaperEditorScreen(
        initialComposition: state.extra as WallpaperComposition?,
      ),
    ),
    GoRoute(
      path: '/wallpaper-studio/project/:id',
      builder: (_, state) =>
          WallpaperEditorScreen(projectId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/scanner/page/:id',
      builder: (_, state) => ScanDetailScreen(pageId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/search',
      builder: (_, _) => const SearchScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (_, _) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/settings/theme-editor',
      builder: (_, state) => ThemeEditorScreen(
        initialTheme: state.extra as MarginaliaThemeData?,
      ),
    ),
  ],
);

class _MarginaliaShell extends StatelessWidget {
  const _MarginaliaShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        height: 64,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.cottage_outlined),
            selectedIcon: Icon(Icons.cottage_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Journal',
          ),
          NavigationDestination(
            icon: Icon(Icons.hub_outlined),
            selectedIcon: Icon(Icons.hub_rounded),
            label: 'Connections',
          ),
          NavigationDestination(
            icon: Icon(Icons.document_scanner_outlined),
            selectedIcon: Icon(Icons.document_scanner_rounded),
            label: 'Scanner',
          ),
          NavigationDestination(
            icon: Icon(Icons.hourglass_empty_rounded),
            selectedIcon: Icon(Icons.hourglass_full_rounded),
            label: 'Echoes',
          ),
        ],
      ),
    );
  }
}
