import 'dart:convert';

import '../../domain/entities/garage_entities.dart';
import 'csv_parser.dart';
import 'parser_support.dart';

/// Assetto Corsa（初代）本地成绩解析器。
///
/// 读取 `<文档>/Assetto Corsa/out/race_out.json` 的真实结构：
/// `players[]` 描述参赛者，`sessions[].laps[]` 中 `car` 是 players 下标、
/// `time` 与 `sectors` 均为毫秒。比赛时间不在文件内，使用文件修改时间。
class AcJsonParser implements SessionFileParser {
  const AcJsonParser();

  @override
  String get format => 'ac_json';

  @override
  bool supports(String fileName, String content) {
    if (!fileName.toLowerCase().endsWith('.json')) return false;
    if (!content.trimLeft().startsWith('{')) return false;
    final lower = content.toLowerCase();
    if (!lower.contains('"sessions"')) return false;
    return lower.contains('"players"') || lower.contains('"track"');
  }

  @override
  ImportPreview parse(
    String content,
    String fileName, {
    DateTime? modifiedAt,
    String? playerName,
    String? gameRoot,
  }) {
    dynamic decoded;
    try {
      decoded = jsonDecode(content);
    } catch (error) {
      return ImportPreview(
        format: 'ac_json',
        errors: [ImportIssue(code: 'IMPORT_PARSE', message: 'JSON 解析失败：$error')],
      );
    }
    if (decoded is! Map) {
      return const ImportPreview(
        format: 'ac_json',
        errors: [ImportIssue(code: 'IMPORT_PARSE', message: '文件内容不是 JSON 对象')],
      );
    }

    final root = Map<String, dynamic>.from(decoded);
    final warnings = <String>[];
    final errors = <ImportIssue>[];

    final players = root['players'] is List
        ? (root['players'] as List).whereType<Map>().toList()
        : const <Map>[];
    final playerIndex = _findPlayerIndex(players, playerName);
    final playerCar = playerIndex < players.length
        ? _text(players[playerIndex]['car'])
        : null;

    final trackName = _text(root['track']) ?? '未知赛道';
    final carName = playerCar == null ? '未知车型' : prettyAcCarName(playerCar);
    if (playerCar == null) {
      warnings.add('未能从 players 中识别玩家车型，已使用默认值');
    }

    final sessions = root['sessions'] is List
        ? (root['sessions'] as List).whereType<Map>().toList()
        : const <Map>[];
    final drafts = <GameSessionDraft>[];
    for (var index = 0; index < sessions.length; index++) {
      final session = Map<String, dynamic>.from(sessions[index]);
      final laps = <GameLapDraft>[];
      final rawLaps = session['laps'];
      if (rawLaps is List) {
        for (final item in rawLaps) {
          if (item is! Map) continue;
          final lap = Map<String, dynamic>.from(item);
          final car = _asInt(lap['car']);
          if (car != null && car != playerIndex) continue;
          final time = _asMs(lap['time']);
          if (time == null || time <= 0) continue;
          final cuts = _asInt(lap['cuts']) ?? 0;
          final sectors = lap['sectors'] is List
              ? (lap['sectors'] as List).map(_asMs).toList()
              : const <int?>[];
          laps.add(
            GameLapDraft(
              lapNumber: (_asInt(lap['lap']) ?? laps.length) + 1,
              lapTimeMs: time,
              isValid: cuts == 0,
              tyreCompound: _text(lap['tyre']),
              sector1Ms: sectors.isNotEmpty ? sectors[0] : null,
              sector2Ms: sectors.length > 1 ? sectors[1] : null,
              sector3Ms: sectors.length > 2 ? sectors[2] : null,
            ),
          );
        }
      }

      final best = _bestLap(laps);
      drafts.add(
        GameSessionDraft(
          game: 'AC',
          trackName: trackName,
          carName: carName,
          sessionType: _sessionType(session['name'], session['type']),
          startedAt: modifiedAt ?? DateTime.now().toUtc(),
          lapCount: laps.isEmpty ? null : laps.length,
          bestLapMs: best,
          averageLapMs: _averageLap(laps),
          source: 'ac_json',
          sourceHash: computeFileHash(
            source: 'ac_json',
            content: content,
            index: index,
          ),
          sourceFile: fileName,
          laps: laps,
        ),
      );
    }

    if (drafts.isEmpty) {
      errors.add(
        const ImportIssue(code: 'IMPORT_PARSE', message: '未找到可识别的 AC 成绩数据'),
      );
    }
    return ImportPreview(
      format: 'ac_json',
      sessions: drafts,
      warnings: warnings,
      errors: errors,
    );
  }

  /// 玩家名宽松匹配 players[].name，找不到时使用第一位参赛者。
  static int _findPlayerIndex(List<Map> players, String? playerName) {
    if (playerName == null || playerName.trim().isEmpty) return 0;
    for (var i = 0; i < players.length; i++) {
      if (looseNameMatch(players[i]['name']?.toString(), playerName)) return i;
    }
    return 0;
  }

  static String _sessionType(Object? name, Object? type) {
    final normalized = normalizeSessionType(name?.toString() ?? '');
    if (normalized != 'other') return normalized;
    final number = _asInt(type);
    return switch (number) {
      1 => 'practice',
      2 => 'qualifying',
      3 => 'race',
      _ => 'other',
    };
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

  /// AC 的圈速/扇区均为毫秒整数，兼容少量以秒表示的数据。
  static int? _asMs(Object? value) {
    if (value is int) return value > 0 ? value : null;
    if (value is double) {
      if (value <= 0) return null;
      return value > 10000 ? value.round() : (value * 1000).round();
    }
    return parseTimeToMs(value);
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static String? _text(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
