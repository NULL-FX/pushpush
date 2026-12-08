import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/app_config.dart';
import 'db/app_database.dart';
import '../features/garage/data/garage_repository_impl.dart';
import '../features/garage/domain/repositories/garage_repository.dart';
import '../features/library/data/library_repository_impl.dart';
import '../features/library/domain/repositories/library_repository.dart';
import '../features/settings/data/settings_repository_impl.dart';
import '../features/settings/domain/settings_repository.dart';

/// 全局依赖装配。测试中可通过 override 替换任意一层。
final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(dao: ref.watch(databaseProvider).settingsDao);
});

final garageRepositoryProvider = Provider<GarageRepository>((ref) {
  return GarageRepositoryImpl(dao: ref.watch(databaseProvider).garageDao);
});

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  return LibraryRepositoryImpl(dao: ref.watch(databaseProvider).libraryDao);
});

const String appName = AppConfig.appName;
