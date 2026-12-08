import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/db/daos/garage_dao.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/app_logger.dart';
import '../domain/entities/garage_entities.dart';
import '../domain/repositories/garage_repository.dart';
import 'import/import_router.dart';
import 'import/parser_support.dart';
import 'import/session_matcher.dart';

class GarageRepositoryImpl implements GarageRepository {
  GarageRepositoryImpl({
    required GarageDao dao,
    Uuid? uuid,
    ImportRouter? importRouter,
  })  : _dao = dao,
        _uuid = uuid ?? const Uuid(),
        _router = importRouter ?? ImportRouter();

  final GarageDao _dao;
  final Uuid _uuid;
  final ImportRouter _router;

  @override
  Future<List<GameSession>> listSessions(SessionFilter filter) async {
    final rows = await _dao.listSessions(
      game: filter.game,
      trackName: filter.trackName,
      carName: filter.carName,
      from: filter.from,
      to: filter.to,
      sort: filter.sortKey,
      limit: filter.limit,
      offset: filter.offset,
    );
    return rows.map(_toEntity).toList();
  }

  @override
  Future<GameSessionDetail?> getSession(String id) async {
    final row = await _dao.sessionById(id);
    if (row == null) return null;
    final laps = await _dao.lapsOf(id);
    final participants = await _dao.participantsOf(id);
    return GameSessionDetail(
      session: _toEntity(row),
      laps: laps.map(_toLap).toList(),
      participants: participants.map(_toParticipant).toList(),
    );
  }

  @override
  Future<void> saveDraft(GameSessionDraft draft, {String? id}) async {
    final existing = id == null ? null : await _dao.sessionById(id);
    final bestLap = draft.effectiveBestLapMs;
    _validate(draft, bestLap);

    final now = DateTime.now().toUtc().toIso8601String();
    final sessionId = id ?? _uuid.v4();
    final laps = draft.laps.isEmpty
        ? const <GameLapDraft>[]
        : (draft.laps.toList()..sort((a, b) => a.lapNumber.compareTo(b.lapNumber)));

    final companion = GameSessionsCompanion(
      id: Value(sessionId),
      game: Value(draft.game.trim().toUpperCase()),
      trackName: Value(draft.trackName.trim()),
      trackId: Value(draft.trackId),
      carName: Value(draft.carName.trim()),
      carId: Value(draft.carId),
      sessionType: Value(draft.sessionType),
      startedAt: Value(draft.startedAt.toUtc().toIso8601String()),
      endedAt: Value(draft.endedAt?.toUtc().toIso8601String()),
      lapCount: Value(draft.lapCount ?? (laps.isEmpty ? null : laps.length)),
      bestLapMs: Value(bestLap),
      averageLapMs: Value(draft.averageLapMs ?? _averageOf(laps)),
      position: Value(draft.position),
      totalTimeMs: Value(draft.totalTimeMs),
      trackLengthM: Value(draft.trackLengthM?.round()),
      // 不用空值覆盖已有的真实里程（CM 统计先写入时）。
      distanceM: Value(draft.distanceM ?? existing?.distanceM),
      maxSpeedKph: Value(draft.maxSpeedKph),
      avgSpeedKph: Value(draft.avgSpeedKph),
      notes: Value(_trimToNull(draft.notes)),
      source: Value(draft.source),
      sourceHash: Value(draft.sourceHash ?? existing?.sourceHash),
      sourceFile: Value(draft.sourceFile ?? existing?.sourceFile),
      createdAt: Value(existing?.createdAt ?? now),
      updatedAt: Value(now),
      syncState: Value(existing == null ? 'local' : 'pending'),
    );

    final lapCompanions = <GameLapsCompanion>[
      for (final lap in laps)
        GameLapsCompanion(
          id: Value(_uuid.v4()),
          sessionId: Value(sessionId),
          lapNumber: Value(lap.lapNumber),
          lapTimeMs: Value(lap.lapTimeMs),
          isValid: Value(lap.isValid),
          fuelLiters: Value(lap.fuelLiters),
          tyreCompound: Value(lap.tyreCompound),
          sector1Ms: Value(lap.sector1Ms),
          sector2Ms: Value(lap.sector2Ms),
          sector3Ms: Value(lap.sector3Ms),
          maxSpeedKph: Value(lap.maxSpeedKph),
          avgSpeedKph: Value(lap.avgSpeedKph),
          sector1MaxSpeedKph: Value(lap.sector1MaxSpeedKph),
          sector2MaxSpeedKph: Value(lap.sector2MaxSpeedKph),
          sector3MaxSpeedKph: Value(lap.sector3MaxSpeedKph),
          createdAt: Value(now),
          updatedAt: Value(now),
        ),
    ];

    final participantCompanions = <SessionParticipantsCompanion>[
      for (final participant in draft.participants)
        SessionParticipantsCompanion(
          id: Value(_uuid.v4()),
          sessionId: Value(sessionId),
          name: Value(participant.name),
          carName: Value(participant.carName),
          position: Value(participant.position),
          lapCount: Value(participant.lapCount),
          bestLapMs: Value(participant.bestLapMs),
          averageLapMs: Value(participant.averageLapMs),
          maxSpeedKph: Value(participant.maxSpeedKph),
          avgSpeedKph: Value(participant.avgSpeedKph),
          sector1Ms: Value(participant.sector1Ms),
          sector2Ms: Value(participant.sector2Ms),
          sector3Ms: Value(participant.sector3Ms),
          isPlayer: Value(participant.isPlayer),
          createdAt: Value(now),
        ),
    ];

    await _dao.saveSession(companion, lapCompanions, participantCompanions);
  }

  @override
  Future<void> deleteSession(String id) => _dao.softDelete(id, DateTime.now());

  @override
  Future<GarageSummary> summary({String? game}) async {
    final count = await _dao.countSessions(game: game);
    final laps = await _dao.totalLaps(game: game);
    final best = await _dao.bestLap(game: game);
    final recent = await _dao.recentSessions(limit: 1);
    return GarageSummary(
      sessionCount: count,
      lapCount: laps,
      bestLapMs: best,
      recent: recent.isEmpty ? null : _toEntity(recent.first),
    );
  }

  @override
  Future<List<String>> knownTracks() => _dao.distinctTracks();

  @override
  Future<List<String>> knownCars() => _dao.distinctCars();

  @override
  Future<List<GameSession>> allSessions() async {
    final rows = await _dao.allSessions();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<Map<String, int>> lapCountsBySession() => _dao.lapCountsBySession();

  @override
  Future<void> removeSessionsBySource({
    required String game,
    required String source,
  }) => _dao.deleteBySource(game.toUpperCase(), source);

  @override
  Future<ImportPreview> previewFile(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw const ValidationException(userMessage: '文件不存在，请重新选择');
    }
    final size = await file.length();
    if (size > AppConfig.maxImportFileBytes) {
      throw const ValidationException(userMessage: '文件超过 20MB，请拆分后再导入');
    }
    String content;
    try {
      // ACC 的部分 Results 文件是 UTF-16（含无 BOM），需先按字节探测编码。
      content = decodeTextBytes(await file.readAsBytes());
    } catch (error) {
      AppLogger.error('读取导入文件失败', error);
      throw const ValidationException(userMessage: '无法读取文件，请确认文件未被占用');
    }
    final fileName = path.split(RegExp(r'[\\/]')).last;
    return _router.parse(fileName, content);
  }

  @override
  Future<ImportPreview> previewCsv(String content, {String fileName = 'pasted.csv'}) async {
    return _router.parse(fileName, content);
  }

  @override
  Future<ImportResult> importSessions(
    List<GameSessionDraft> drafts, {
    ConflictPolicy policy = ConflictPolicy.skip,
  }) async {
    final issues = <ImportIssue>[];
    var success = 0;
    var skipped = 0;
    var failed = 0;

    for (var index = 0; index < drafts.length; index++) {
      final draft = drafts[index];
      try {
        _validate(draft, draft.effectiveBestLapMs);
        final hash = draft.sourceHash;
        if (hash != null) {
          final existing = await _dao.sessionByHash(hash);
          if (existing != null) {
            if (policy == ConflictPolicy.skip) {
              skipped++;
              issues.add(ImportIssue(code: 'IMPORT_DUPLICATE', message: '重复记录已跳过：${draft.trackName}', row: index + 1));
              continue;
            }
            await _dao.hardDelete(existing.id);
          }
        }
        await saveDraft(draft);
        success++;
      } on ValidationException catch (error) {
        failed++;
        issues.add(ImportIssue(code: 'IMPORT_PARSE', message: error.userMessage, row: index + 1));
      } catch (error, stackTrace) {
        failed++;
        AppLogger.error('导入记录失败', error, stackTrace);
        issues.add(ImportIssue(code: 'IMPORT_PARSE', message: '写入失败：$error', row: index + 1));
      }
    }

    return ImportResult(success: success, skipped: skipped, failed: failed, issues: issues);
  }

  @override
  Future<ImportResult> importVerified(List<GameSessionDraft> drafts) async {
    final issues = <ImportIssue>[];
    final seenHashes = <String>{};
    var success = 0;
    var merged = 0;
    var skipped = 0;
    var failed = 0;

    for (var index = 0; index < drafts.length; index++) {
      final draft = drafts[index];
      try {
        _validate(draft, draft.effectiveBestLapMs);

        final hash = draft.sourceHash;
        if (hash != null && !seenHashes.add(hash)) {
          skipped++;
          continue;
        }
        if (hash != null) {
          final existing = await _dao.sessionByHash(hash);
          if (existing != null) {
            // 同一份成绩再次导入：解析规则升级后（车名/赛道/圈数）就地刷新。
            if (_draftDiffers(existing, draft)) {
              await saveDraft(draft, id: existing.id);
              merged++;
            } else {
              skipped++;
            }
            continue;
          }
        }

        // Content Manager 统计：每条记录都是独立场次（短间隔的多次练习也算），
        // 只把里程补给已有的非 CM 场次；否则直接入库，不参与通用场次匹配。
        if (draft.source == 'ac_cm') {
          if (await _mergeContentManager(draft)) {
            merged++;
          } else {
            await saveDraft(draft);
            success++;
          }
          continue;
        }

        final game = draft.game.trim().toUpperCase();
        final candidates = await _dao.sessionsInWindow(
          game: game,
          startedAt: draft.startedAt,
        );

        GameSessionRow? match;
        for (final row in candidates) {
          if (SessionMatcher.sameSession(
            gameA: row.game,
            trackA: row.trackName,
            typeA: row.sessionType,
            startedA: DateTime.parse(row.startedAt),
            gameB: game,
            trackB: draft.trackName,
            typeB: draft.sessionType,
            startedB: draft.startedAt,
          )) {
            match = row;
            break;
          }
        }

        if (match == null) {
          await saveDraft(draft);
          success++;
          continue;
        }

        if (SessionMatcher.shouldReplace(
          existingSource: match.source,
          incomingSource: draft.source,
        )) {
          // 文件成绩比历史录制更完整：覆盖同一场次，保留原 id。
          await saveDraft(draft, id: match.id);
          merged++;
          issues.add(
            ImportIssue(
              code: 'IMPORT_MERGED',
              message: '已用文件成绩覆盖历史录制：${draft.trackName}',
              row: index + 1,
            ),
          );
        } else {
          skipped++;
        }
      } on ValidationException catch (error) {
        failed++;
        issues.add(ImportIssue(code: 'IMPORT_PARSE', message: error.userMessage, row: index + 1));
      } catch (error, stackTrace) {
        failed++;
        AppLogger.error('交叉校验导入失败', error, stackTrace);
        issues.add(ImportIssue(code: 'IMPORT_PARSE', message: '写入失败：$error', row: index + 1));
      }
    }

    return ImportResult(
      success: success,
      merged: merged,
      skipped: skipped,
      failed: failed,
      issues: issues,
    );
  }

  @override
  Future<Map<String, Object?>> exportBackup() async {
    final sessions = await _dao.allSessions();
    final laps = await _dao.allLaps();
    return {
      'app': 'pushpush',
      'version': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'sessions': [
        for (final row in sessions)
          {
            'id': row.id,
            'game': row.game,
            'trackName': row.trackName,
            'carName': row.carName,
            'sessionType': row.sessionType,
            'startedAt': row.startedAt,
            'endedAt': row.endedAt,
            'lapCount': row.lapCount,
            'bestLapMs': row.bestLapMs,
            'averageLapMs': row.averageLapMs,
            'position': row.position,
            'totalTimeMs': row.totalTimeMs,
            'notes': row.notes,
            'source': row.source,
            'sourceHash': row.sourceHash,
          },
      ],
      'laps': [
        for (final row in laps)
          {
            'sessionId': row.sessionId,
            'lapNumber': row.lapNumber,
            'lapTimeMs': row.lapTimeMs,
            'isValid': row.isValid,
          },
      ],
    };
  }

  @override
  Future<int> restoreBackup(String json) async {
    dynamic decoded;
    try {
      decoded = jsonDecode(json);
    } catch (error) {
      throw const ValidationException(userMessage: '备份文件格式不正确');
    }
    if (decoded is! Map || decoded['sessions'] is! List) {
      throw const ValidationException(userMessage: '备份文件缺少 sessions 字段');
    }
    final sessions = decoded['sessions'] as List;
    final lapsBySession = <String, List<Map<String, dynamic>>>{};
    final lapList = decoded['laps'];
    if (lapList is List) {
      for (final item in lapList) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final id = map['sessionId']?.toString();
        if (id == null) continue;
        lapsBySession.putIfAbsent(id, () => []).add(map);
      }
    }

    var restored = 0;
    for (final item in sessions) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final id = map['id']?.toString();
      if (id == null) continue;
      final startedAt = DateTime.tryParse(map['startedAt']?.toString() ?? '');
      if (startedAt == null) continue;
      final draft = GameSessionDraft(
        game: map['game']?.toString() ?? 'UNKNOWN',
        trackName: map['trackName']?.toString() ?? '未知赛道',
        carName: map['carName']?.toString() ?? '未知车型',
        sessionType: map['sessionType']?.toString() ?? 'other',
        startedAt: startedAt,
        endedAt: DateTime.tryParse(map['endedAt']?.toString() ?? ''),
        lapCount: _asInt(map['lapCount']),
        bestLapMs: _asInt(map['bestLapMs']),
        averageLapMs: _asInt(map['averageLapMs']),
        position: _asInt(map['position']),
        totalTimeMs: _asInt(map['totalTimeMs']),
        notes: map['notes']?.toString(),
        source: map['source']?.toString() ?? 'manual',
        sourceHash: map['sourceHash']?.toString(),
        laps: [
          for (final lap in lapsBySession[id] ?? const <Map<String, dynamic>>[])
            if (_asInt(lap['lapTimeMs']) != null)
              GameLapDraft(
                lapNumber: _asInt(lap['lapNumber']) ?? 1,
                lapTimeMs: _asInt(lap['lapTimeMs'])!,
                isValid: lap['isValid'] != false,
              ),
        ],
      );
      try {
        await saveDraft(draft, id: id);
        restored++;
      } on ValidationException catch (error) {
        AppLogger.error('恢复备份记录失败：$id', error);
      }
    }
    return restored;
  }

  @override
  Future<void> clearAll() => _dao.clearUserData();

  // ---- 校验 ----

  /// 同一份成绩重新解析后，关键字段是否变化（用于就地刷新）。
  bool _draftDiffers(GameSessionRow row, GameSessionDraft draft) {
    return row.trackName != draft.trackName ||
        row.carName != draft.carName ||
        row.sessionType != draft.sessionType ||
        row.lapCount != draft.lapCount ||
        row.bestLapMs != draft.bestLapMs ||
        row.position != draft.position ||
        row.totalTimeMs != draft.totalTimeMs ||
        row.distanceM != draft.distanceM;
  }

  /// CM 统计与既有场次按「同赛道 + 15 分钟内」匹配，命中后只补写真实里程。
  Future<bool> _mergeContentManager(GameSessionDraft draft) async {
    final distance = draft.distanceM;
    if (distance == null || distance <= 0) return false;
    final candidates = await _dao.sessionsInWindow(
      game: 'AC',
      startedAt: draft.startedAt,
      window: const Duration(minutes: 15),
    );
    for (final row in candidates) {
      // 不与其它 CM 记录互相合并：同一赛道 15 分钟内可能是两场不同的练习。
      if (row.source == 'ac_cm') continue;
      if (!SessionMatcher.trackMatches(row.trackName, draft.trackName)) {
        continue;
      }
      // 同一行已经有别的真实里程时不再覆盖（窗口内可能是两场不同练习）。
      if (row.distanceM != null) {
        if ((row.distanceM! - distance).abs() < 1) return true;
        continue;
      }
      await _dao.updateDistance(row.id, distance);
      return true;
    }
    return false;
  }

  void _validate(GameSessionDraft draft, int? bestLap) {
    if (draft.game.trim().isEmpty) {
      throw const ValidationException(userMessage: 'game 不能为空');
    }
    if (draft.trackName.trim().isEmpty || draft.trackName.trim().length > 60) {
      throw const ValidationException(userMessage: '赛道名需为 1–60 个字符');
    }
    if (draft.carName.trim().isEmpty || draft.carName.trim().length > 60) {
      throw const ValidationException(userMessage: '车型需为 1–60 个字符');
    }
    if (draft.startedAt.isAfter(DateTime.now().add(const Duration(minutes: 5)))) {
      throw const ValidationException(userMessage: '开始时间不能晚于当前时间');
    }
    final lapCount = draft.lapCount;
    if (lapCount != null && (lapCount < 1 || lapCount > 9999)) {
      throw const ValidationException(userMessage: '圈数需在 1–9999 之间');
    }
    if (bestLap != null && (bestLap < 5000 || bestLap > 1800000)) {
      throw const ValidationException(userMessage: '圈速需在 5 秒到 30 分钟之间');
    }
    final average = draft.averageLapMs;
    if (average != null && bestLap != null && average < bestLap) {
      throw const ValidationException(userMessage: '平均圈速不能快于最快圈');
    }
    final total = draft.totalTimeMs;
    if (total != null && bestLap != null && total < bestLap) {
      throw const ValidationException(userMessage: '总时长不能小于最快圈');
    }
    final position = draft.position;
    if (position != null && (position < 1 || position > 99)) {
      throw const ValidationException(userMessage: '名次需在 1–99 之间');
    }
    if ((draft.notes ?? '').trim().length > 500) {
      throw const ValidationException(userMessage: '备注不能超过 500 个字符');
    }
  }

  // ---- 映射 ----

  GameSession _toEntity(GameSessionRow row) => GameSession(
        id: row.id,
        game: row.game,
        trackName: row.trackName,
        trackId: row.trackId,
        carName: row.carName,
        carId: row.carId,
        sessionType: row.sessionType,
        startedAt: DateTime.parse(row.startedAt),
        endedAt: row.endedAt == null ? null : DateTime.tryParse(row.endedAt!),
        lapCount: row.lapCount,
        bestLapMs: row.bestLapMs,
        averageLapMs: row.averageLapMs,
        position: row.position,
        totalTimeMs: row.totalTimeMs,
        trackLengthM: row.trackLengthM,
        distanceM: row.distanceM,
        maxSpeedKph: row.maxSpeedKph,
        avgSpeedKph: row.avgSpeedKph,
        notes: row.notes,
        source: row.source,
        sourceHash: row.sourceHash,
        sourceFile: row.sourceFile,
        createdAt: DateTime.parse(row.createdAt),
        updatedAt: DateTime.parse(row.updatedAt),
      );

  GameLap _toLap(GameLapRow row) => GameLap(
        id: row.id,
        lapNumber: row.lapNumber,
        lapTimeMs: row.lapTimeMs,
        isValid: row.isValid,
        fuelLiters: row.fuelLiters,
        tyreCompound: row.tyreCompound,
        sector1Ms: row.sector1Ms,
        sector2Ms: row.sector2Ms,
        sector3Ms: row.sector3Ms,
        maxSpeedKph: row.maxSpeedKph,
        avgSpeedKph: row.avgSpeedKph,
        sector1MaxSpeedKph: row.sector1MaxSpeedKph,
        sector2MaxSpeedKph: row.sector2MaxSpeedKph,
        sector3MaxSpeedKph: row.sector3MaxSpeedKph,
      );

  GameParticipant _toParticipant(SessionParticipantRow row) => GameParticipant(
        id: row.id,
        name: row.name,
        carName: row.carName,
        position: row.position,
        lapCount: row.lapCount,
        bestLapMs: row.bestLapMs,
        averageLapMs: row.averageLapMs,
        maxSpeedKph: row.maxSpeedKph,
        avgSpeedKph: row.avgSpeedKph,
        sector1Ms: row.sector1Ms,
        sector2Ms: row.sector2Ms,
        sector3Ms: row.sector3Ms,
        isPlayer: row.isPlayer,
      );

  static int? _averageOf(List<GameLapDraft> laps) {
    final valid = laps.where((lap) => lap.isValid).map((lap) => lap.lapTimeMs).toList();
    if (valid.isEmpty) return null;
    return (valid.reduce((a, b) => a + b) / valid.length).round();
  }

  static String? _trimToNull(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
