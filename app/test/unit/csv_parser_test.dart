import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/garage/data/import/csv_parser.dart';

const _header =
    'game,track,car,session_type,started_at,lap_count,best_lap_ms,average_lap_ms,position,total_time_ms,notes,lap_times_ms';

void main() {
  const parser = CsvSessionParser();

  test('合法 CSV 生成一条记录与圈速', () {
    const content = '$_header\n'
        'ACC,Spa,Ferrari 488 GT3,race,2026-11-15T09:00:00Z,3,1:48.432,1:48.539,3,1:23:45.678,测试,1:48.432;1:48.981;1:48.205\n';
    final preview = parser.parse(content, 'race.csv');
    expect(preview.sessions, hasLength(1));
    expect(preview.errors, isEmpty);
    final draft = preview.sessions.first;
    expect(draft.game, 'ACC');
    expect(draft.trackName, 'Spa');
    expect(draft.sessionType, 'race');
    expect(draft.lapCount, 3);
    expect(draft.bestLapMs, 108432);
    expect(draft.averageLapMs, 108539);
    expect(draft.position, 3);
    expect(draft.totalTimeMs, 5025678);
    expect(draft.laps.map((lap) => lap.lapTimeMs), [108432, 108981, 108205]);
    expect(draft.startedAt, DateTime.utc(2026, 11, 15, 9));
  });

  test('缺少必需列直接报错', () {
    const content = 'game,track,car\nACC,Spa,Ferrari\n';
    final preview = parser.parse(content, 'race.csv');
    expect(preview.sessions, isEmpty);
    expect(preview.errors.first.message, contains('缺少必需列'));
  });

  test('行级错误被记录但其他行继续导入', () {
    const content = '$_header\n'
        'ACC,Spa,Ferrari 488 GT3,race,not-a-date,3,1:48.432,1:48.539,3,,,\n'
        'ACC,Monza,Ferrari 488 GT3,qualifying,2026-11-15T10:00:00Z,2,1:47.000,1:47.100,1,,,\n';
    final preview = parser.parse(content, 'race.csv');
    expect(preview.sessions, hasLength(1));
    expect(preview.errors, hasLength(1));
    expect(preview.errors.first.row, 2);
    expect(preview.sessions.first.trackName, 'Monza');
  });

  test('空文件报错', () {
    final preview = parser.parse('   ', 'empty.csv');
    expect(preview.sessions, isEmpty);
    expect(preview.errors.first.code, 'IMPORT_EMPTY');
  });

  test('BOM 与换行兼容', () {
    const content = '\uFEFF$_header\n'
        'LMU,Monza,Ferrari 296 GT3,race,2026-11-15T09:00:00Z,1,1:47.000,,1,,,\r\n';
    final preview = parser.parse(content, 'race.csv');
    expect(preview.sessions, hasLength(1));
  });

  test('supports 依据扩展名', () {
    expect(parser.supports('race.csv', ''), isTrue);
    expect(parser.supports('race.json', '{"game":"ACC"}'), isFalse);
  });

  test('session_type 归一化', () {
    expect(normalizeSessionType('Practice 1'), 'practice');
    expect(normalizeSessionType('Qualifying'), 'qualifying');
    expect(normalizeSessionType('R'), 'race');
    expect(normalizeSessionType('Sprint'), 'other');
  });
}
