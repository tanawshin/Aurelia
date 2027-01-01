import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:marginalia/core/theme/theme_provider.dart';
import 'package:marginalia/features/echoes/services/local_notification_service.dart';
import 'package:marginalia/routing/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await MarginaliaStorage.initialize();
  final database = AppDatabase.fromFile(storage.databaseFile);
  await LocalNotificationService.instance.initialize();

  runApp(
    ProviderScope(
      overrides: [
        storageProvider.overrideWithValue(storage),
        databaseProvider.overrideWithValue(database),
      ],
      child: const MarginaliaApp(),
    ),
  );
}

class MarginaliaApp extends ConsumerWidget {
  const MarginaliaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTheme = ref.watch(themeProvider).activeTheme;

    return MaterialApp.router(
      title: 'Aurelia',
      debugShowCheckedModeBanner: false,
      theme: activeTheme.toMaterialTheme(),
      routerConfig: appRouter,
    );
  }
}
