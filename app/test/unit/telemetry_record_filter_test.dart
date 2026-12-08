import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/telemetry/data/recording/telemetry_record_filter.dart';
import 'package:pushpush/features/telemetry/data/recording/telemetry_record_store.dart';

TelemetryRecordInfo _info({
  String name = 'telemetry-1.jsonl',
  String? game = 'ACC',
  String? trackName = 'monza',
  String? carName = 'ferrari_488_gt3',
  String? sessionType = '练习',
}) {
  return TelemetryRecordInfo(
    name: name,
    startedAt: DateTime(2026, 12, 8, 10),
    durationMs: 1000,
    frameCount: 10,
    sizeBytes: 1024,
    game: game,
    trackName: trackName,
    carName: carName,
    sessionType: sessionType,
  );
}

void main() {
  group('TelemetryRecordFilter', () {
    test('空条件视为未筛选并匹配全部', () {
      const filter = TelemetryRecordFilter();
      expect(filter.isActive, isFalse);
      expect(filter.matches(_info()), isTrue);
      expect(filter.matches(_info(game: null, trackName: null)), isTrue);
    });

    test('按游戏 / 赛道 / 车型 / 场次匹配并忽略大小写与空格', () {
      const filter = TelemetryRecordFilter(
        game: ' acc ',
        trackName: 'MONZA',
        carName: 'Ferrari_488_GT3',
        sessionType: '练习',
      );
      expect(filter.isActive, isTrue);
      expect(filter.matches(_info()), isTrue);
      expect(filter.matches(_info(trackName: 'spa')), isFalse);
      expect(filter.matches(_info(game: 'AC')), isFalse);
    });

    test('copyWith 支持逐项清空筛选项', () {
      const filter = TelemetryRecordFilter(
        game: 'ACC',
        trackName: 'monza',
        carName: 'gt3',
        sessionType: '正赛',
      );
      final cleared = filter.copyWith(
        clearGame: true,
        clearTrack: true,
        clearCar: true,
        clearSession: true,
      );
      expect(cleared.isActive, isFalse);
      expect(filter.copyWith(trackName: 'spa').game, 'ACC');
    });
  });
}
