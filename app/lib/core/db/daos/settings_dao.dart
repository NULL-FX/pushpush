import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'settings_dao.g.dart';

/// 键值设置与同步队列。
@DriftAccessor(tables: [AppSettings, SyncOutbox])
class SettingsDao extends DatabaseAccessor<AppDatabase> with _$SettingsDaoMixin {
  SettingsDao(super.db);

  Future<Map<String, String>> readAll() async {
    final rows = await select(appSettings).get();
    return {for (final row in rows) row.key: row.value};
  }

  Future<String?> read(String key) async {
    final row = await (select(appSettings)..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> write(String key, String value, DateTime now) async {
    await into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(
        key: key,
        value: value,
        updatedAt: now.toUtc().toIso8601String(),
      ),
    );
  }

  /// 一次事务写入多组设置，避免设置页保存时连续发起多次独立写事务。
  Future<void> writeAll(Map<String, String> values, DateTime now) async {
    if (values.isEmpty) return;
    final at = now.toUtc().toIso8601String();
    await batch((batch) {
      batch.insertAllOnConflictUpdate(appSettings, [
        for (final entry in values.entries)
          AppSettingsCompanion.insert(
            key: entry.key,
            value: entry.value,
            updatedAt: at,
          ),
      ]);
    });
  }

  Future<void> insertOutbox(SyncOutboxCompanion row) async {
    await into(syncOutbox).insertOnConflictUpdate(row);
  }
}
