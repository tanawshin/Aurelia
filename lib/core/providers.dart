import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';

/// Must be overridden in [ProviderScope] at app startup.
final storageProvider = Provider<MarginaliaStorage>((ref) {
  throw UnimplementedError('storageProvider must be overridden at startup');
});

/// Must be overridden in [ProviderScope] at app startup.
final databaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('databaseProvider must be overridden at startup');
});
