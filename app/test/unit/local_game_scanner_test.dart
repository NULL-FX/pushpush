import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/garage/data/import/local_game_scanner.dart';

const _acJson = '''
{
  "track": "monza",
  "players": [{"name": "YONGL", "car": "ks_ferrari_488_gt3", "skin": "1"}],
  "sessions": [
    {
      "name": "Race",
      "type": 3,
      "laps": [
        {"lap": 0, "car": 0, "sectors": [40000, 30000, 35200], "time": 105200, "cuts": 0, "tyre": "H"},
        {"lap": 1, "car": 0, "sectors": [40000, 30000, 34200], "time": 104200, "cuts": 0, "tyre": "H"}
      ]
    }
  ]
}
''';

const _accJson = '''
{
  "sessionDef": {"sessionType": 10},
  "snapShot": {
    "bestlap": 147015,
    "type": 1,
    "leaderBoardLines": [
      {
        "car": {"carId": 7, "raceNumber": 66, "teamName": "Player Team"},
        "currentDriver": {"firstName": "YONGL", "lastName": "L"},
        "timing": {"lastLap": 147900, "bestLap": 147015, "totalTime": 600000, "lapCount": 3}
      }
    ]
  },
  "laps": [
    {"carId": 7, "driverId": 1, "lapTime": 147015, "splits": [48000, 48000, 51015], "flags": 0},
    {"carId": 7, "driverId": 1, "lapTime": 148200, "splits": [48000, 49000, 51200], "flags": 0},
    {"carId": 7, "driverId": 1, "lapTime": 149000, "splits": [48500, 49000, 51500], "flags": 0}
  ]
}
''';

void _writeUtf16Le(File file, String content) {
  final bytes = <int>[0xFF, 0xFE];
  for (final unit in content.codeUnits) {
    bytes
      ..add(unit & 0xFF)
      ..add((unit >> 8) & 0xFF);
  }
  file.writeAsBytesSync(bytes);
}

LocalGameScanner _scanner() => LocalGameScanner(
  documentsDirsOverride: const [],
  steamLibrariesOverride: const [],
);

void main() {
  test('自定义目录被扫描并解析出成绩', () async {
    final dir = Directory.systemTemp.createTempSync('pp_scan_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    File('${dir.path}${Platform.pathSeparator}race_out.json')
        .writeAsStringSync(_acJson);

    final scan = await _scanner().scan(extraDirectories: [dir.path]);

    final custom = scan.sources
        .where((source) => source.game == '自定义')
        .toList();
    expect(custom, hasLength(1));
    expect(custom.single.exists, isTrue);
    expect(custom.single.fileCount, 1);

    expect(scan.hasSessions, isTrue);
    final session = scan.preview.sessions.first;
    expect(session.trackName.toLowerCase(), 'monza');
    expect(session.carName, 'Ferrari 488 Gt3');
    expect(session.sessionType, 'race');
    expect(session.lapCount, 2);
    expect(session.bestLapMs, 104200);
  });

  test('选择游戏根目录时自动识别 AC 并读取 out 目录', () async {
    final root = Directory.systemTemp.createTempSync('assettocorsa_');
    addTearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
    final out = Directory('${root.path}${Platform.pathSeparator}out')
      ..createSync();
    File('${out.path}${Platform.pathSeparator}race_out.json')
        .writeAsStringSync(_acJson);

    final scan = await _scanner().scan(extraDirectories: [root.path]);

    final detected = scan.sources.last;
    expect(detected.game, 'AC');
    expect(detected.fileCount, 1);
    expect(scan.hasSessions, isTrue);
  });

  test('inspectRoot 统计比赛、圈数、里程与车辆使用', () async {
    final root = Directory.systemTemp.createTempSync('assettocorsa_');
    addTearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
    final out = Directory('${root.path}${Platform.pathSeparator}out')
      ..createSync();
    File('${out.path}${Platform.pathSeparator}race_out.json')
        .writeAsStringSync(_acJson);

    // AC 安装目录里的赛道元数据：长度 5.793km、显示名。
    final trackDir = Directory(
      '${root.path}${Platform.pathSeparator}content'
      '${Platform.pathSeparator}tracks'
      '${Platform.pathSeparator}monza'
      '${Platform.pathSeparator}ui',
    )..createSync(recursive: true);
    File('${trackDir.path}${Platform.pathSeparator}ui_track.json')
        .writeAsStringSync(
          jsonEncode({'name': 'Autodromo Nazionale Monza', 'length': '5.793km'}),
        );

    final report = await _scanner().inspectRoot(root.path);

    expect(report.game, 'AC');
    expect(report.gameLabel, '神力科莎（Assetto Corsa）');
    expect(report.sessionCount, 1);
    expect(report.raceCount, 1);
    expect(report.totalLaps, 2);
    expect(report.bestLapMs, 104200);
    expect(report.playerName, isNull);
    expect(report.dataDirectory, endsWith('out'));
    expect(report.recentSessions, hasLength(1));
    expect(report.recentSessions.first.trackName, 'Autodromo Nazionale Monza');
    expect(report.recentSessions.first.laps, 2);
    expect(report.cars.any((car) => car.car == 'Ferrari 488 Gt3'), isTrue);
    expect(report.distanceKm, closeTo(11.586, 0.01));
    expect(report.unknownTracks, isEmpty);
    expect(report.trackStats, hasLength(1));
    expect(report.trackStats.first.track, 'Autodromo Nazionale Monza');
    expect(report.trackStats.first.sessions, 1);
    expect(report.trackStats.first.laps, 2);
    expect(report.trackStats.first.distanceKm, closeTo(11.586, 0.01));
    expect(report.trackStats.first.bestLapMs, 104200);
  });

  test('ACC UTF-16 成绩可解析，并用菜单配置补赛道名', () async {
    final root = Directory.systemTemp.createTempSync('acc_root_');
    final docs = Directory.systemTemp.createTempSync('acc_docs_');
    addTearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
      if (docs.existsSync()) docs.deleteSync(recursive: true);
    });

    final results = Directory(
      '${docs.path}${Platform.pathSeparator}Assetto Corsa Competizione'
      '${Platform.pathSeparator}Results',
    )..createSync(recursive: true);
    _writeUtf16Le(
      File('${results.path}${Platform.pathSeparator}Race.json'),
      _accJson,
    );

    final config = Directory(
      '${docs.path}${Platform.pathSeparator}Assetto Corsa Competizione'
      '${Platform.pathSeparator}Config',
    )..createSync(recursive: true);
    File('${config.path}${Platform.pathSeparator}menuSettings.json')
        .writeAsStringSync(
          jsonEncode({
            'singlePlayerSeason': 'BP_2019',
            'globalSeasonTrackName': {'BP_2019': 'spa'},
          }),
        );
    File('${config.path}${Platform.pathSeparator}account.json')
        .writeAsStringSync(
          jsonEncode({'firstName': 'YONGL', 'lastName': 'L'}),
        );

    final scanner = LocalGameScanner(
      documentsDirsOverride: [docs.path],
      steamLibrariesOverride: const [],
    );
    final report = await scanner.inspectRoot(root.path, gameHint: 'ACC');

    expect(report.game, 'ACC');
    expect(report.sessionCount, 1);
    expect(report.totalLaps, 3);
    expect(report.bestLapMs, 147015);
    expect(report.playerName, 'YONGL L');
    expect(report.recentSessions.first.trackName, 'spa');
    expect(report.recentSessions.first.carName, 'Player Team #66');
    expect(report.distanceKm, greaterThan(20));
  });

  test('玩家指定游戏类型时，不可识别的目录名也能按该游戏读取', () async {
    final root = Directory.systemTemp.createTempSync('custom_install_');
    addTearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
    final out = Directory('${root.path}${Platform.pathSeparator}out')
      ..createSync();
    File('${out.path}${Platform.pathSeparator}race_out.json')
        .writeAsStringSync(_acJson);

    final report = await _scanner().inspectRoot(root.path, gameHint: 'AC');

    expect(report.game, 'AC');
    expect(report.sessionCount, greaterThanOrEqualTo(1));
  });
}
