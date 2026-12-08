import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/garage/data/import/ac_json_parser.dart';
import 'package:pushpush/features/garage/data/import/acc_json_parser.dart';
import 'package:pushpush/features/garage/data/import/lmu_xml_parser.dart';

const _acContent = '''
{
  "track": "lasvegas23",
  "players": [
    {"name": "YONGL", "car": "cadillac_formula1_mac_26", "skin": "12"}
  ],
  "sessions": [
    {
      "name": "Race",
      "type": 3,
      "laps": [
        {"lap": 0, "car": 0, "sectors": [61440, 38430, 42106], "time": 141976, "cuts": 0, "tyre": "H"},
        {"lap": 1, "car": 0, "sectors": [30000, 30000, 35297], "time": 95297, "cuts": 0, "tyre": "H"},
        {"lap": 2, "car": 0, "sectors": [10000, 10000, 10000], "time": 30000, "cuts": 2, "tyre": "H"},
        {"lap": 3, "car": 1, "sectors": [10000, 10000, 10000], "time": 20000, "cuts": 0, "tyre": "H"}
      ]
    }
  ]
}
''';

const _accContent = '''
{
  "sessionDef": {"sessionType": 10},
  "snapShot": {
    "bestlap": 147015,
    "type": 1,
    "leaderBoardLines": [
      {
        "car": {"carId": 1, "raceNumber": 2, "teamName": "Other Team"},
        "currentDriver": {"firstName": "OTHER", "lastName": "GUY", "playerId": "0"},
        "timing": {"lastLap": 148000, "bestLap": 147500, "totalTime": 900000, "lapCount": 2}
      },
      {
        "car": {"carId": 7, "raceNumber": 66, "teamName": "Player Team"},
        "currentDriver": {"firstName": "YONGL", "lastName": "L", "playerId": "S76561199135773140"},
        "timing": {"lastLap": 147900, "bestLap": 147015, "totalTime": 600000, "lapCount": 3}
      }
    ]
  },
  "laps": [
    {"carId": 1, "driverId": 0, "lapTime": 148000, "splits": [48000, 49000, 51000], "flags": 0},
    {"carId": 7, "driverId": 1, "lapTime": 147015, "splits": [48000, 48000, 51015], "flags": 0},
    {"carId": 7, "driverId": 1, "lapTime": 999999, "splits": [300000, 300000, 399999], "flags": 1},
    {"carId": 7, "driverId": 1, "lapTime": 148200, "splits": [48000, 49000, 51200], "flags": 0}
  ]
}
''';

const _lmuContent = '''
<?xml version="1.0" encoding="UTF-8"?>
<rFactorXML>
  <RaceResults>
    <TimeString>2026/11/05 22:09:35</TimeString>
    <TrackVenue>Circuit de la Sarthe</TrackVenue>
    <TrackLength>13624.0</TrackLength>
    <Practice1>
      <TimeString>2026/11/05 22:00:00</TimeString>
      <Driver>
        <Name>AI One</Name>
        <CarType>Other Car</CarType>
        <Position>1</Position>
        <Laps>1</Laps>
        <Lap num="1" s1="42.9" s2="63.1" s3="39.4">145.4</Lap>
      </Driver>
      <Driver>
        <Name>YONG L</Name>
        <CarType>McLaren 720S LMGT3 Evo</CarType>
        <isPlayer>1</isPlayer>
        <Position>3</Position>
        <Laps>3</Laps>
        <Lap num="1" s1="41.93" s2="63.17" s3="39.40">144.5059</Lap>
        <Lap num="2" s1="41.90" s2="63.10" s3="39.40">144.4</Lap>
        <Lap num="3">--.----</Lap>
      </Driver>
    </Practice1>
    <Race>
      <TimeString>2026/11/05 22:10:00</TimeString>
      <Driver>
        <Name>YONG L</Name>
        <CarType>McLaren 720S LMGT3 Evo</CarType>
        <Position>2</Position>
        <Laps>1</Laps>
        <Lap num="1">145.0</Lap>
      </Driver>
    </Race>
  </RaceResults>
</rFactorXML>
''';

void main() {
  group('AcJsonParser', () {
    const parser = AcJsonParser();

    test('按 players 下标过滤玩家圈速并标记 cuts', () {
      final preview = parser.parse(_acContent, 'race_out.json');
      expect(preview.errors, isEmpty);
      expect(preview.sessions, hasLength(1));

      final draft = preview.sessions.first;
      expect(draft.game, 'AC');
      expect(draft.trackName, 'lasvegas23');
      expect(draft.carName, 'Cadillac Formula1 Mac 26');
      expect(draft.sessionType, 'race');
      // 只保留 car=0 的 3 圈（第 4 圈属于另一位车手）。
      expect(draft.laps, hasLength(3));
      expect(draft.lapCount, 3);
      expect(draft.bestLapMs, 95297);
      expect(draft.laps[1].sector1Ms, 30000);
      expect(draft.laps[2].isValid, isFalse);
      expect(draft.laps[1].tyreCompound, 'H');
    });

    test('玩家名不匹配时使用第一位参赛者', () {
      final preview = parser.parse(
        _acContent,
        'race_out.json',
        playerName: 'SOMEONE ELSE',
      );
      expect(preview.sessions.first.carName, 'Cadillac Formula1 Mac 26');
    });

    test('supports 依据 players/sessions 特征', () {
      expect(parser.supports('a.json', _acContent), isTrue);
      expect(parser.supports('a.txt', _acContent), isFalse);
      expect(parser.supports('a.json', '{"foo":1}'), isFalse);
    });

    test('非法 JSON 返回解析错误', () {
      final preview = parser.parse('{oops', 'race_out.json');
      expect(preview.errors.first.code, 'IMPORT_PARSE');
    });
  });

  group('AccJsonParser', () {
    const parser = AccJsonParser();

    test('按玩家 carId 过滤圈速、flags 无效圈与文件名场次类型', () {
      final preview = parser.parse(
        '\uFEFF$_accContent',
        'Race.json',
        playerName: 'YONGL L',
      );
      expect(preview.errors, isEmpty);
      expect(preview.sessions, hasLength(1));

      final draft = preview.sessions.first;
      expect(draft.game, 'ACC');
      expect(draft.sessionType, 'race');
      expect(draft.carName, 'Player Team #66');
      expect(draft.position, 2);
      expect(draft.laps, hasLength(3));
      expect(draft.lapCount, 3);
      expect(draft.bestLapMs, 147015);
      expect(draft.laps[1].isValid, isFalse);
      expect(draft.laps[0].sector3Ms, 51015);
      // 文件内没有赛道名，应给出提示但仍生成记录。
      expect(draft.trackName, '未知赛道');
      expect(preview.warnings, isNotEmpty);
    });

    test('Qualifying 文件名识别为排位', () {
      final preview = parser.parse(_accContent, 'Qualifying.json');
      expect(preview.sessions.first.sessionType, 'qualifying');
    });

    test('非法 JSON 返回解析错误', () {
      final preview = parser.parse('{oops', 'Race.json');
      expect(preview.errors.first.code, 'IMPORT_PARSE');
    });

    test('supports 依据 sessionDef / snapShot 特征', () {
      expect(parser.supports('Race.json', _accContent), isTrue);
      expect(parser.supports('Race.xml', _accContent), isFalse);
      expect(parser.supports('Race.json', '{"foo":1}'), isFalse);
    });
  });

  group('LmuXmlParser', () {
    const parser = LmuXmlParser();

    test('解析真实 rFactor XML：圈速文本秒、扇区、车辆与赛道长度', () {
      final preview = parser.parse(
        _lmuContent,
        '2026_11_05_22_00_00-64P1.xml',
        playerName: 'YONG L',
      );
      expect(preview.errors, isEmpty);
      expect(preview.sessions, hasLength(2));

      final practice = preview.sessions.first;
      expect(practice.game, 'LMU');
      expect(practice.trackName, 'Circuit de la Sarthe');
      expect(practice.trackLengthM, 13624);
      expect(practice.sessionType, 'practice');
      expect(practice.carName, 'McLaren 720S LMGT3 Evo');
      expect(practice.position, 3);
      expect(practice.lapCount, 3);
      // `--.----` 被跳过，最快圈 144.4 秒。
      expect(practice.laps, hasLength(2));
      expect(practice.bestLapMs, 144400);
      expect(practice.laps.first.lapTimeMs, 144506);
      expect(practice.laps.first.sector1Ms, 41930);
      expect(practice.startedAt.year, 2026);

      final race = preview.sessions.last;
      expect(race.sessionType, 'race');
      expect(race.position, 2);
      expect(race.lapCount, 1);
      expect(race.bestLapMs, 145000);
    });

    test('非法 XML 返回错误', () {
      final preview = parser.parse('<rFactorXML', 'broken.xml');
      expect(preview.errors.first.code, 'IMPORT_PARSE');
    });

    test('supports 依据 RaceResults / rFactorXML 特征', () {
      expect(parser.supports('a.xml', _lmuContent), isTrue);
      expect(parser.supports('a.xml', '<Results/>'), isFalse);
      expect(parser.supports('a.txt', _lmuContent), isFalse);
    });
  });
}
