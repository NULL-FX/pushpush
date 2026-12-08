import 'package:xml/xml.dart';

import '../../domain/entities/garage_entities.dart';
import 'csv_parser.dart';
import 'parser_support.dart';

/// LMU / rFactor2 Results XML 解析器。
///
/// 真实文件结构：`<rFactorXML><RaceResults>`，根节点带 `TrackVenue`、
/// `TrackLength`（米）、`TimeString`；会话节点为 `Practice1` / `Qualifying`
/// / `Qualify` / `Race` / `Race1` / `Warmup`；每个 `<Driver>` 下
/// `<Lap ...>144.5059</Lap>` 的**文本是单圈秒数**（`et` 是累计时间）。
class LmuXmlParser implements SessionFileParser {
  const LmuXmlParser();

  static final RegExp _sessionPattern = RegExp(
    r'^(practice|qualifying|qualify|race|warmup|testday)\d*$',
    caseSensitive: false,
  );

  @override
  String get format => 'lmu_xml';

  @override
  bool supports(String fileName, String content) {
    if (!fileName.toLowerCase().endsWith('.xml')) return false;
    return content.contains('RaceResults') ||
        content.contains('rFactorXML') ||
        content.contains('rFactor');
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

    XmlDocument document;
    try {
      document = XmlDocument.parse(content);
    } catch (error) {
      return ImportPreview(
        format: 'lmu_xml',
        errors: [ImportIssue(code: 'IMPORT_PARSE', message: 'XML 解析失败：$error')],
      );
    }

    final root = document.rootElement;
    final results = _firstChild(root, 'RaceResults') ?? root;
    final track =
        _childText(results, 'TrackVenue') ??
        _childText(results, 'TrackCourse') ??
        '未知赛道';
    final trackLengthM = _toDouble(_childText(results, 'TrackLength'));

    final sessionNodes = results.childElements
        .where((element) => _sessionPattern.hasMatch(element.name.local))
        .toList();
    final nodes = sessionNodes.isEmpty ? [results] : sessionNodes;

    final drafts = <GameSessionDraft>[];
    for (var index = 0; index < nodes.length; index++) {
      final node = nodes[index];
      final drivers = node.childElements
          .where((element) => element.name.local.toLowerCase() == 'driver')
          .toList();
      if (drivers.isEmpty) continue;

      final driver = _pickDriver(drivers, playerName);
      final laps = _readLaps(driver);
      final declaredLaps = int.tryParse(_childText(driver, 'Laps') ?? '') ?? 0;
      final lapCount = laps.length > declaredLaps ? laps.length : declaredLaps;

      drafts.add(
        GameSessionDraft(
          game: 'LMU',
          trackName: track,
          carName:
              _childText(driver, 'CarType') ??
              _childText(driver, 'VehName') ??
              '未知车型',
          sessionType: _sessionType(node.name.local),
          startedAt:
              _parseTimeString(_childText(node, 'TimeString')) ??
              _parseUnix(_childText(node, 'DateTime')) ??
              modifiedAt ??
              DateTime.now().toUtc(),
          lapCount: lapCount > 0 ? lapCount : null,
          bestLapMs: _bestLap(laps),
          averageLapMs: _averageLap(laps),
          position: int.tryParse(_childText(driver, 'Position') ?? ''),
          source: 'lmu_xml',
          sourceHash: computeFileHash(
            source: 'lmu_xml',
            content: content,
            index: index,
          ),
          sourceFile: fileName,
          trackLengthM: trackLengthM,
          laps: laps,
        ),
      );
    }

    if (drafts.isEmpty) {
      errors.add(
        const ImportIssue(code: 'IMPORT_PARSE', message: '未找到可识别的比赛数据'),
      );
    }
    if (drafts.any((draft) => draft.laps.isEmpty)) {
      warnings.add('部分记录没有圈速明细，仅导入汇总数据');
    }
    return ImportPreview(
      format: 'lmu_xml',
      sessions: drafts,
      warnings: warnings,
      errors: errors,
    );
  }

  static XmlElement _pickDriver(
    List<XmlElement> drivers,
    String? playerName,
  ) {
    if (playerName != null && playerName.trim().isNotEmpty) {
      for (final driver in drivers) {
        if (looseNameMatch(_childText(driver, 'Name'), playerName)) return driver;
      }
    }
    return drivers.first;
  }

  static List<GameLapDraft> _readLaps(XmlElement driver) {
    final laps = <GameLapDraft>[];
    for (final element in driver.childElements) {
      if (element.name.local.toLowerCase() != 'lap') continue;
      final ms = _secondsToMs(element.innerText);
      if (ms == null) continue;
      laps.add(
        GameLapDraft(
          lapNumber:
              int.tryParse(element.getAttribute('num') ?? '') ?? laps.length + 1,
          lapTimeMs: ms,
          sector1Ms: _secondsToMs(element.getAttribute('s1')),
          sector2Ms: _secondsToMs(element.getAttribute('s2')),
          sector3Ms: _secondsToMs(element.getAttribute('s3')),
        ),
      );
    }
    return laps;
  }

  static String _sessionType(String nodeName) {
    final name = nodeName.toLowerCase();
    if (name.startsWith('practice')) return 'practice';
    if (name.startsWith('qualif')) return 'qualifying';
    if (name.startsWith('race')) return 'race';
    return normalizeSessionType(name);
  }

  /// rFactor 的圈速/扇区以秒为单位，未完成圈写作 `--.----`。
  static int? _secondsToMs(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty || text.contains('--')) return null;
    if (text.contains(':')) return parseTimeToMs(text);
    final seconds = double.tryParse(text.replaceAll(',', '.'));
    if (seconds == null || seconds <= 0) return null;
    return (seconds * 1000).round();
  }

  static DateTime? _parseTimeString(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return null;
    final match = RegExp(
      r'^(\d{4})[/-](\d{1,2})[/-](\d{1,2})[ T](\d{1,2}):(\d{2})(?::(\d{2}))?',
    ).firstMatch(text);
    if (match == null) return null;
    return DateTime(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
      int.parse(match.group(4)!),
      int.parse(match.group(5)!),
      int.tryParse(match.group(6) ?? '') ?? 0,
    ).toUtc();
  }

  static DateTime? _parseUnix(String? raw) {
    final seconds = int.tryParse(raw?.trim() ?? '');
    if (seconds == null || seconds <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(
      seconds * 1000,
      isUtc: true,
    );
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

  static XmlElement? _firstChild(XmlElement parent, String name) {
    for (final element in parent.childElements) {
      if (element.name.local.toLowerCase() == name.toLowerCase()) return element;
    }
    return null;
  }

  static String? _childText(XmlElement parent, String name) {
    final element = _firstChild(parent, name);
    if (element == null) return null;
    final text = element.innerText.trim();
    return text.isEmpty ? null : text;
  }

  static double? _toDouble(String? raw) {
    final value = double.tryParse((raw ?? '').replaceAll(',', '.'));
    if (value == null || value <= 0) return null;
    return value;
  }
}
