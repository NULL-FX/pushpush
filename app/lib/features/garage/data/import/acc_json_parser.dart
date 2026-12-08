import 'dart:convert';

import '../../domain/entities/garage_entities.dart';
import 'csv_parser.dart';
import 'parser_support.dart';

/// ACC `Results/*.json` 解析器。
///
/// 真实文件为 **UTF-16LE（BOM）**，由扫描器按 BOM 解码后传入。结构要点：
/// - `snapShot.leaderBoardLines[]`：`car.carId`、`car.teamName`、
///   `currentDriver`、`timing.lapCount/bestLap/totalTime`；
/// - `laps[]`：`{carId, driverId, lapTime(ms), splits, flags, timestampMS}`；
/// - 文件内没有赛道名与绝对时间，分别用菜单配置/文件名与文件修改时间兜底。
class AccJsonParser implements SessionFileParser {
  const AccJsonParser();

  /// 超过 1 小时的「圈速」视为无效应答（ACC 常见 2147483647 哨兵值）。
  static const _maxLapMs = 3600000;

  @override
  String get format => 'acc_json';

  @override
  bool supports(String fileName, String content) {
    if (!fileName.toLowerCase().endsWith('.json')) return false;
    final trimmed = content.replaceFirst('\uFEFF', '').trimLeft();
    if (!trimmed.startsWith('{')) return false;
    return content.contains('"sessionDef"') ||
        (content.contains('"snapShot"') &&
            content.contains('"leaderBoardLines"')) ||
        (content.contains('"laps"') && content.contains('"carId"'));
  }

  @override
  ImportPreview parse(
    String content,
    String fileName, {
    DateTime? modifiedAt,
    String? playerName,
    String? gameRoot,
  }) {
    final warnings = <String>[];
    final errors = <ImportIssue>[];

    dynamic decoded;
    try {
      decoded = jsonDecode(content.replaceFirst('\uFEFF', ''));
    } catch (error) {
      return ImportPreview(
        format: 'acc_json',
        errors: [ImportIssue(code: 'IMPORT_PARSE', message: 'JSON 解析失败：$error')],
      );
    }
    if (decoded is! Map) {
      return const ImportPreview(
        format: 'acc_json',
        errors: [ImportIssue(code: 'IMPORT_PARSE', message: '文件内容不是 JSON 对象')],
      );
    }

    final root = Map<String, dynamic>.from(decoded);
    final snapshot = root['snapShot'] is Map
        ? Map<String, dynamic>.from(root['snapShot'] as Map)
        : const <String, dynamic>{};
    final entries = snapshot['leaderBoardLines'] is List
        ? (snapshot['leaderBoardLines'] as List).whereType<Map>().toList()
        : const <Map>[];

    final playerIndex = _findPlayerIndex(entries, playerName);
    final playerEntry = playerIndex >= 0 && playerIndex < entries.length
        ? entries[playerIndex]
        : null;
    final car = playerEntry?['car'] is Map
        ? Map<String, dynamic>.from(playerEntry!['car'] as Map)
        : const <String, dynamic>{};
    final carId = _asInt(car['carId']);
    final timing = playerEntry?['timing'] is Map
        ? Map<String, dynamic>.from(playerEntry!['timing'] as Map)
        : const <String, dynamic>{};

    final laps = <GameLapDraft>[];
    final rawLaps = root['laps'];
    // 无法确定玩家车辆时不做圈速归属，避免把 AI 的圈记到玩家头上。
    if (rawLaps is List && carId != null) {
      for (final item in rawLaps) {
        if (item is! Map) continue;
        final lap = Map<String, dynamic>.from(item);
        final lapCar = _asInt(lap['carId']);
        if (lapCar != null && lapCar != carId) continue;
        final ms = parseTimeToMs(lap['lapTime']);
        // ACC 用 int.max 表示「没有有效圈速」，需要过滤掉。
        if (ms == null || ms <= 0 || ms >= _maxLapMs) continue;
        final flags = _asInt(lap['flags']) ?? 0;
        final splits = lap['splits'] is List
            ? (lap['splits'] as List).map(_asInt).toList()
            : const <int?>[];
        laps.add(
          GameLapDraft(
            lapNumber: laps.length + 1,
            lapTimeMs: ms,
            isValid: (flags & 1) == 0,
            fuelLiters: (lap['fuel'] is num)
                ? (lap['fuel'] as num).toDouble()
                : null,
            sector1Ms: splits.isNotEmpty ? splits[0] : null,
            sector2Ms: splits.length > 1 ? splits[1] : null,
            sector3Ms: splits.length > 2 ? splits[2] : null,
          ),
        );
      }
    }

    final bestInLaps = _bestLap(laps);
    // 只使用玩家自己的最佳圈；snapshot.bestlap 是全场最快圈，不能算到玩家头上。
    final bestLapMs = bestInLaps ?? _validLap(timing['bestLap']);

    final trackName =
        readName(firstValue(root, const ['trackName', 'track', 'trackId'])) ??
        '未知赛道';
    if (trackName == '未知赛道') {
      warnings.add('ACC 成绩文件不含赛道名，已记录为未知赛道（不计入里程）');
    }

    final carName = _carName(car);
    final sessionType = _sessionType(fileName, root, snapshot);
    final participants = _participants(entries, rawLaps, playerIndex);

    final draft = GameSessionDraft(
      game: 'ACC',
      trackName: trackName,
      carName: carName,
      sessionType: sessionType,
      startedAt: modifiedAt ?? DateTime.now().toUtc(),
      lapCount: _asInt(timing['lapCount']) ?? (laps.isEmpty ? null : laps.length),
      bestLapMs: bestLapMs,
      averageLapMs: _averageLap(laps),
      position: playerEntry == null ? null : playerIndex + 1,
      totalTimeMs: parseTimeToMs(timing['totalTime']),
      source: 'acc_json',
      sourceHash: computeFileHash(
        source: 'acc_json',
        content: content,
        index: 0,
      ),
      sourceFile: fileName,
      laps: laps,
      participants: participants,
    );

    if (laps.isEmpty && bestLapMs == null) {
      errors.add(
        const ImportIssue(code: 'IMPORT_PARSE', message: '未找到可识别的 ACC 圈速数据'),
      );
      return ImportPreview(
        format: 'acc_json',
        warnings: warnings,
        errors: errors,
      );
    }

    return ImportPreview(
      format: 'acc_json',
      sessions: [draft],
      warnings: warnings,
      errors: errors,
    );
  }

  /// 从 leaderBoardLines 生成同场车手列表，并用 laps 补全每位车手的最佳分段。
  static List<GameParticipantDraft> _participants(
    List<Map> entries,
    Object? rawLaps,
    int playerIndex,
  ) {
    if (entries.length < 2) return const [];

    final bestSectors = <int, List<int?>>{};
    final lapCounts = <int, int>{};
    if (rawLaps is List) {
      for (final item in rawLaps) {
        if (item is! Map) continue;
        final lap = Map<String, dynamic>.from(item);
        final carId = _asInt(lap['carId']);
        if (carId == null) continue;
        final ms = parseTimeToMs(lap['lapTime']);
        if (ms == null || ms <= 0 || ms >= _maxLapMs) continue;
        lapCounts[carId] = (lapCounts[carId] ?? 0) + 1;
        final splits = lap['splits'] is List ? (lap['splits'] as List).map(_asInt).toList() : const <int?>[];
        final best = bestSectors.putIfAbsent(carId, () => List<int?>.filled(3, null));
        for (var i = 0; i < 3 && i < splits.length; i++) {
          final split = splits[i];
          if (split == null || split <= 0) continue;
          if (best[i] == null || split < best[i]!) best[i] = split;
        }
      }
    }

    final result = <GameParticipantDraft>[];
    for (var index = 0; index < entries.length; index++) {
      final entry = entries[index];
      final car = entry['car'] is Map
          ? Map<String, dynamic>.from(entry['car'] as Map)
          : const <String, dynamic>{};
      final timing = entry['timing'] is Map
          ? Map<String, dynamic>.from(entry['timing'] as Map)
          : const <String, dynamic>{};
      final driver = entry['currentDriver'] is Map
          ? Map<String, dynamic>.from(entry['currentDriver'] as Map)
          : const <String, dynamic>{};
      final carId = _asInt(car['carId']);
      final sectors = carId == null ? null : bestSectors[carId];
      final driverName = _driverName(driver);
      result.add(
        GameParticipantDraft(
          name: driverName != null && driverName.isNotEmpty ? driverName : _carName(car),
          carName: _carName(car),
          position: index + 1,
          lapCount: _asInt(timing['lapCount']) ?? (carId == null ? null : lapCounts[carId]),
          bestLapMs: _validLap(timing['bestLap']),
          averageLapMs: null,
          sector1Ms: sectors != null && sectors.isNotEmpty ? sectors[0] : null,
          sector2Ms: sectors != null && sectors.length > 1 ? sectors[1] : null,
          sector3Ms: sectors != null && sectors.length > 2 ? sectors[2] : null,
          isPlayer: index == playerIndex,
        ),
      );
    }
    return result;
  }

  /// 玩家识别：优先 `playerId`（AI 为 "0"，真人多为 Steam ID），其次按玩家名匹配。
  static int _findPlayerIndex(List<Map> entries, String? playerName) {
    for (var i = 0; i < entries.length; i++) {
      if (_hasPlayerId(entries[i])) return i;
    }
    if (playerName == null || playerName.trim().isEmpty) return -1;
    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final driver = entry['currentDriver'] is Map
          ? Map<String, dynamic>.from(entry['currentDriver'] as Map)
          : const <String, dynamic>{};
      if (looseNameMatch(_driverName(driver), playerName)) return i;

      final car = entry['car'] is Map
          ? Map<String, dynamic>.from(entry['car'] as Map)
          : const <String, dynamic>{};
      final drivers = car['drivers'];
      if (drivers is List) {
        for (final item in drivers.whereType<Map>()) {
          if (looseNameMatch(
            _driverName(Map<String, dynamic>.from(item)),
            playerName,
          )) {
            return i;
          }
        }
      }
    }
    return -1;
  }

  static bool _isHumanPlayerId(Object? raw) {
    final id = raw?.toString().trim() ?? '';
    if (id.isEmpty || id == '0' || id.toLowerCase() == 'none') return false;
    return true;
  }

  static bool _hasPlayerId(Map entry) {
    final driver = entry['currentDriver'] is Map
        ? Map<String, dynamic>.from(entry['currentDriver'] as Map)
        : const <String, dynamic>{};
    if (_isHumanPlayerId(driver['playerId'])) return true;
    final car = entry['car'] is Map
        ? Map<String, dynamic>.from(entry['car'] as Map)
        : const <String, dynamic>{};
    final drivers = car['drivers'];
    if (drivers is List) {
      for (final item in drivers.whereType<Map>()) {
        if (_isHumanPlayerId(item['playerId'])) return true;
      }
    }
    return false;
  }

  static String? _driverName(Map<String, dynamic> driver) {
    final parts = [
      driver['firstName']?.toString().trim() ?? '',
      driver['lastName']?.toString().trim() ?? '',
    ].where((part) => part.isNotEmpty).toList();
    if (parts.isNotEmpty) return parts.join(' ');
    return driver['shortName']?.toString().trim();
  }

  static String _carName(Map<String, dynamic> car) {
    final model = car['carName']?.toString().trim() ?? '';
    if (model.isNotEmpty) return model;
    final team = car['teamName']?.toString().trim() ?? '';
    final number = _asInt(car['raceNumber']);
    if (team.isNotEmpty) {
      return number != null && number > 0 ? '$team #$number' : team;
    }
    final modelId = _asInt(car['carModel']);
    if (modelId != null) return 'ACC 车型 #$modelId';
    if (number != null && number > 0) return 'ACC #$number';
    return '未知车型';
  }

  static String _sessionType(
    String fileName,
    Map<String, dynamic> root,
    Map<String, dynamic> snapshot,
  ) {
    final base = fileName.split(RegExp(r'[\\/]')).last.toLowerCase();
    if (base.contains('race')) return 'race';
    if (base.contains('qualif')) return 'qualifying';
    if (base.contains('practice') ||
        base.contains('hotlap') ||
        base.contains('hotstint') ||
        base.contains('timeattack')) {
      return 'practice';
    }

    final def = root['sessionDef'] is Map
        ? Map<String, dynamic>.from(root['sessionDef'] as Map)
        : const <String, dynamic>{};
    final raw = _asInt(def['sessionType']) ?? _asInt(snapshot['type']);
    return switch (raw) {
      1 || 4 || 5 || 8 => 'practice',
      2 || 9 => 'qualifying',
      3 || 10 => 'race',
      _ => normalizeSessionType(raw?.toString() ?? ''),
    };
  }

  static int? _validLap(Object? raw) {
    final ms = parseTimeToMs(raw);
    if (ms == null || ms <= 0 || ms >= _maxLapMs) return null;
    return ms;
  }

  static int? _bestLap(List<GameLapDraft> laps) {
    final values = laps
        .where((lap) => lap.isValid)
        .map((lap) => lap.lapTimeMs)
        .toList()
      ..sort();
    return values.isEmpty ? null : values.first;
  }

  static int? _averageLap(List<GameLapDraft> laps) {
    final values = laps
        .where((lap) => lap.isValid)
        .map((lap) => lap.lapTimeMs)
        .toList();
    if (values.isEmpty) return null;
    return (values.reduce((a, b) => a + b) / values.length).round();
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}
