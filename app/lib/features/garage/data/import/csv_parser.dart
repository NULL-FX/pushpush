import 'package:csv/csv.dart';

import '../../domain/entities/garage_entities.dart';
import 'parser_support.dart';

/// CSV 导入：表头驱动、行级容错。
class CsvSessionParser implements SessionFileParser {
  const CsvSessionParser();

  static const List<String> requiredColumns = [
    'game',
    'track',
    'car',
    'session_type',
    'started_at',
  ];

  @override
  String get format => 'csv';

  @override
  bool supports(String fileName, String content) {
    if (fileName.toLowerCase().endsWith('.csv')) return true;
    final firstLine = content.split(RegExp(r'\r?\n')).first.toLowerCase();
    return firstLine.contains('game') && firstLine.contains('started_at');
  }

  @override
  ImportPreview parse(
    String content,
    String fileName, {
    DateTime? modifiedAt,
    String? playerName,
    String? gameRoot,
  }) {
    final text = content.startsWith('\uFEFF') ? content.substring(1) : content;
    if (text.trim().isEmpty) {
      return const ImportPreview(
        format: 'csv',
        errors: [ImportIssue(code: 'IMPORT_EMPTY', message: '文件为空')],
      );
    }

    late final List<List<dynamic>> rows;
    try {
      final normalized = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
      rows = const CsvToListConverter(shouldParseNumbers: false, eol: '\n').convert(normalized);
    } catch (error) {
      return ImportPreview(
        format: 'csv',
        errors: [ImportIssue(code: 'IMPORT_PARSE', message: 'CSV 解析失败：$error')],
      );
    }
    if (rows.isEmpty) {
      return const ImportPreview(
        format: 'csv',
        errors: [ImportIssue(code: 'IMPORT_EMPTY', message: '文件没有有效数据行')],
      );
    }

    final header = rows.first.map((cell) => cell.toString().trim().toLowerCase()).toList();
    final missing = requiredColumns.where((column) => !header.contains(column)).toList();
    if (missing.isNotEmpty) {
      return ImportPreview(
        format: 'csv',
        errors: [
          ImportIssue(code: 'IMPORT_PARSE', message: '缺少必需列：${missing.join('、')}'),
        ],
      );
    }

    final drafts = <GameSessionDraft>[];
    final errors = <ImportIssue>[];
    for (var index = 1; index < rows.length; index++) {
      final row = rows[index];
      if (row.every((cell) => cell.toString().trim().isEmpty)) continue;
      final lineNumber = index + 1;
      final map = <String, String>{};
      for (var i = 0; i < header.length && i < row.length; i++) {
        map[header[i]] = row[i].toString().trim();
      }

      final game = map['game']?.toUpperCase();
      final track = map['track'];
      final car = map['car'];
      final sessionType = map['session_type']?.toLowerCase();
      final startedAt = DateTime.tryParse(map['started_at'] ?? '')?.toUtc();

      if (game == null || game.isEmpty) {
        errors.add(ImportIssue(code: 'IMPORT_PARSE', message: 'game 不能为空', row: lineNumber));
        continue;
      }
      if (track == null || track.isEmpty || car == null || car.isEmpty) {
        errors.add(ImportIssue(code: 'IMPORT_PARSE', message: 'track / car 不能为空', row: lineNumber));
        continue;
      }
      if (startedAt == null) {
        errors.add(ImportIssue(code: 'IMPORT_PARSE', message: 'started_at 不是合法时间', row: lineNumber));
        continue;
      }

      final laps = <GameLapDraft>[];
      final lapText = map['lap_times_ms'];
      if (lapText != null && lapText.isNotEmpty) {
        var lapNumber = 1;
        for (final part in lapText.split(';')) {
          final ms = parseTimeToMs(part);
          if (ms == null) continue;
          laps.add(GameLapDraft(lapNumber: lapNumber++, lapTimeMs: ms));
        }
      }

      drafts.add(
        GameSessionDraft(
          game: game,
          trackName: track,
          carName: car,
          sessionType: normalizeSessionType(sessionType ?? ''),
          startedAt: startedAt,
          endedAt: null,
          lapCount: int.tryParse(map['lap_count'] ?? '') ?? (laps.isEmpty ? null : laps.length),
          bestLapMs: parseTimeToMs(map['best_lap_ms']),
          averageLapMs: parseTimeToMs(map['average_lap_ms']),
          position: int.tryParse(map['position'] ?? ''),
          totalTimeMs: parseTimeToMs(map['total_time_ms']),
          notes: (map['notes']?.isEmpty ?? true) ? null : map['notes'],
          source: 'csv',
          sourceHash: computeFileHash(source: 'csv', content: text, index: index - 1),
          sourceFile: fileName,
          laps: laps,
        ),
      );
    }

    if (drafts.isEmpty && errors.isEmpty) {
      errors.add(const ImportIssue(code: 'IMPORT_EMPTY', message: '文件没有有效数据行'));
    }
    return ImportPreview(format: 'csv', sessions: drafts, errors: errors);
  }
}

String normalizeSessionType(String raw) {
  final value = raw.toLowerCase().trim();
  if (value.contains('practice') || value == 'p') return 'practice';
  if (value.contains('qualify') || value.contains('qualifying') || value == 'q') return 'qualifying';
  if (value.contains('race') || value == 'r') return 'race';
  return 'other';
}
