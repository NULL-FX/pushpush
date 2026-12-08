import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'garage_dao.g.dart';

/// 我的比赛记录与圈速。
@DriftAccessor(tables: [GameSessions, GameLaps, SessionParticipants])
class GarageDao extends DatabaseAccessor<AppDatabase> with _$GarageDaoMixin {
  GarageDao(super.db);

  Future<List<GameSessionRow>> listSessions({
    String? game,
    String? trackName,
    String? carName,
    DateTime? from,
    DateTime? to,
    String sort = 'recent',
    int limit = 50,
    int offset = 0,
  }) {
    final query = select(gameSessions)..where((t) => t.deletedAt.isNull());
    if (game != null) {
      query.where((t) => t.game.equals(game));
    }
    if (trackName != null) {
      query.where((t) => t.trackName.equals(trackName));
    }
    if (carName != null) {
      query.where((t) => t.carName.equals(carName));
    }
    if (from != null) {
      query.where((t) => t.startedAt.isBiggerOrEqualValue(from.toUtc().toIso8601String()));
    }
    if (to != null) {
      query.where((t) => t.startedAt.isSmallerOrEqualValue(to.toUtc().toIso8601String()));
    }
    switch (sort) {
      case 'bestLap':
        query.orderBy([(t) => OrderingTerm.asc(t.bestLapMs)]);
      case 'position':
        query.orderBy([(t) => OrderingTerm.asc(t.position)]);
      default:
        query.orderBy([(t) => OrderingTerm.desc(t.startedAt)]);
    }
    query.limit(limit, offset: offset);
    return query.get();
  }

  Future<GameSessionRow?> sessionById(String id) {
    return (select(gameSessions)..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// 每个场次实际入库的圈数（场次 lapCount 缺失时兜底）。
  Future<Map<String, int>> lapCountsBySession() async {
    final rows = await customSelect(
      'SELECT session_id, COUNT(*) AS c FROM game_laps GROUP BY session_id',
      readsFrom: {gameLaps},
    ).get();
    return {
      for (final row in rows) row.read<String>('session_id'): row.read<int>('c'),
    };
  }

  /// 已出现过的车辆名（数据页车辆筛选）。
  Future<List<String>> distinctCars() async {
    final rows = await (selectOnly(gameSessions)
          ..addColumns([gameSessions.carName])
          ..where(gameSessions.deletedAt.isNull())
          ..groupBy([gameSessions.carName])
          ..orderBy([OrderingTerm.asc(gameSessions.carName)]))
        .get();
    return rows
        .map((row) => row.read(gameSessions.carName))
        .whereType<String>()
        .where((name) => name.trim().isNotEmpty)
        .toList();
  }

  /// 删除指定来源的全部场次（如 CM 统计可用时清理重复的历史录制）。
  Future<void> deleteBySource(String game, String source) async {
    await transaction(() async {
      final rows = await (select(gameSessions)
            ..where((t) => t.game.equals(game) & t.source.equals(source)))
          .get();
      for (final row in rows) {
        await hardDelete(row.id);
      }
    });
  }

  /// 写入单场实际里程（Content Manager 统计），不触碰已有圈速。
  Future<void> updateDistance(String id, double? distanceM) async {
    await (update(gameSessions)..where((t) => t.id.equals(id))).write(
      GameSessionsCompanion(
        distanceM: Value(distanceM),
        updatedAt: Value(DateTime.now().toUtc().toIso8601String()),
        syncState: const Value('pending'),
      ),
    );
  }

  Future<GameSessionRow?> sessionByHash(String hash) {
    return (select(gameSessions)..where((t) => t.sourceHash.equals(hash) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// 同一游戏、开始时间落在窗口内的场次（用于文件/历史录制交叉校验）。
  Future<List<GameSessionRow>> sessionsInWindow({
    required String game,
    required DateTime startedAt,
    Duration window = const Duration(minutes: 10),
  }) {
    final from = startedAt.subtract(window).toUtc().toIso8601String();
    final to = startedAt.add(window).toUtc().toIso8601String();
    return (select(gameSessions)
          ..where(
            (t) =>
                t.deletedAt.isNull() &
                t.game.equals(game) &
                t.startedAt.isBiggerOrEqualValue(from) &
                t.startedAt.isSmallerOrEqualValue(to),
          ))
        .get();
  }

  Future<List<GameLapRow>> lapsOf(String sessionId) {
    return (select(gameLaps)
          ..where((t) => t.sessionId.equals(sessionId))
          ..orderBy([(t) => OrderingTerm.asc(t.lapNumber)]))
        .get();
  }

  Future<List<SessionParticipantRow>> participantsOf(String sessionId) {
    return (select(sessionParticipants)
          ..where((t) => t.sessionId.equals(sessionId))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
  }

  Future<void> saveSession(
    GameSessionsCompanion session,
    List<GameLapsCompanion> laps,
    List<SessionParticipantsCompanion> participants,
  ) async {
    await transaction(() async {
      await into(gameSessions).insertOnConflictUpdate(session);
      final id = session.id.value;
      await (delete(gameLaps)..where((t) => t.sessionId.equals(id))).go();
      await (delete(sessionParticipants)..where((t) => t.sessionId.equals(id))).go();
      if (laps.isNotEmpty) {
        await batch((Batch b) => b.insertAll(gameLaps, laps));
      }
      if (participants.isNotEmpty) {
        await batch((Batch b) => b.insertAll(sessionParticipants, participants));
      }
    });
  }

  Future<void> softDelete(String id, DateTime now) async {
    await (update(gameSessions)..where((t) => t.id.equals(id))).write(
      GameSessionsCompanion(
        deletedAt: Value(now.toUtc().toIso8601String()),
        updatedAt: Value(now.toUtc().toIso8601String()),
        syncState: const Value('pending'),
      ),
    );
  }

  /// 物理删除（导入覆盖同名 source_hash 时使用）。
  Future<void> hardDelete(String id) async {
    await transaction(() async {
      await (delete(gameLaps)..where((t) => t.sessionId.equals(id))).go();
      await (delete(sessionParticipants)..where((t) => t.sessionId.equals(id))).go();
      await (delete(gameSessions)..where((t) => t.id.equals(id))).go();
    });
  }

  Future<int> countSessions({String? game}) async {
    final count = countAll();
    final query = selectOnly(gameSessions)
      ..addColumns([count])
      ..where(gameSessions.deletedAt.isNull());
    if (game != null) {
      query.where(gameSessions.game.equals(game));
    }
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  Future<int> totalLaps({String? game}) async {
    final sum = gameSessions.lapCount.sum();
    final query = selectOnly(gameSessions)
      ..addColumns([sum])
      ..where(gameSessions.deletedAt.isNull());
    if (game != null) {
      query.where(gameSessions.game.equals(game));
    }
    final row = await query.getSingle();
    return row.read(sum) ?? 0;
  }

  Future<int?> bestLap({String? game}) async {
    final best = gameSessions.bestLapMs.min();
    final query = selectOnly(gameSessions)
      ..addColumns([best])
      ..where(gameSessions.deletedAt.isNull() & gameSessions.bestLapMs.isNotNull());
    if (game != null) {
      query.where(gameSessions.game.equals(game));
    }
    final row = await query.getSingle();
    return row.read(best);
  }

  Future<List<GameSessionRow>> recentSessions({int limit = 5}) {
    return (select(gameSessions)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
          ..limit(limit))
        .get();
  }

  Future<List<String>> distinctTracks() async {
    final query = selectOnly(gameSessions, distinct: true)
      ..addColumns([gameSessions.trackName])
      ..where(gameSessions.deletedAt.isNull())
      ..orderBy([OrderingTerm.asc(gameSessions.trackName)]);
    final rows = await query.get();
    return rows.map((row) => row.read(gameSessions.trackName)!).toList();
  }

  Future<List<GameSessionRow>> allSessions() {
    return (select(gameSessions)..where((t) => t.deletedAt.isNull())).get();
  }

  Future<List<GameLapRow>> allLaps() => select(gameLaps).get();

  /// 清空本地战绩（保留 F1 缓存）。
  Future<void> clearUserData() async {
    await transaction(() async {
      await delete(gameLaps).go();
      await delete(sessionParticipants).go();
      await delete(gameSessions).go();
    });
  }
}
