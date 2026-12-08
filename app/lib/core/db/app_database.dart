import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'daos/garage_dao.dart';
import 'daos/library_dao.dart';
import 'daos/settings_dao.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    GameSessions,
    GameLaps,
    SessionParticipants,
    LibraryTracks,
    AppSettings,
    SyncOutbox,
    LocalAccounts,
  ],
  daos: [GarageDao, LibraryDao, SettingsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            // v2：速度字段 + 同场次其他车手。
            await m.addColumn(gameSessions, gameSessions.trackLengthM);
            await m.addColumn(gameSessions, gameSessions.maxSpeedKph);
            await m.addColumn(gameSessions, gameSessions.avgSpeedKph);
            await m.addColumn(gameLaps, gameLaps.maxSpeedKph);
            await m.addColumn(gameLaps, gameLaps.avgSpeedKph);
            await m.addColumn(gameLaps, gameLaps.sector1MaxSpeedKph);
            await m.addColumn(gameLaps, gameLaps.sector2MaxSpeedKph);
            await m.addColumn(gameLaps, gameLaps.sector3MaxSpeedKph);
            await m.createTable(sessionParticipants);
            await m.createTable(localAccounts);
          }
          if (from < 3) {
            // v3：单场实际里程（Content Manager 统计）。
            await m.addColumn(gameSessions, gameSessions.distanceM);
          }
          if (from < 4) {
            // v4：移除 F1 模块，清理对应的缓存表与车手/车队表。
            for (final table in const [
              'f1_meetings',
              'f1_sessions',
              'f1_drivers',
              'f1_session_results',
              'f1_standings',
              'api_cache',
              'library_drivers',
              'library_teams',
            ]) {
              await customStatement('DROP TABLE IF EXISTS $table');
            }
          }
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

QueryExecutor _openConnection() => driftDatabase(
      name: 'pushpush',
      native: const DriftNativeOptions(
        databaseDirectory: _databaseDirectory,
      ),
    );

/// 沿用旧版 `racehub.sqlite` 的数据：首次启动时改名到新库文件。
Future<Object> _databaseDirectory() async {
  final directory = await getApplicationSupportDirectory();
  final legacy = File('${directory.path}${Platform.pathSeparator}racehub.sqlite');
  final current = File('${directory.path}${Platform.pathSeparator}pushpush.sqlite');
  if (await legacy.exists() && !await current.exists()) {
    await legacy.rename(current.path);
  }
  return directory;
}
