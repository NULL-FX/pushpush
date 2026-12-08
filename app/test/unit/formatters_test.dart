import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/core/utils/formatters.dart';

void main() {
  group('parseLapInput', () {
    test('解析 m:ss.SSS', () {
      expect(parseLapInput('1:48.432'), 108432);
    });

    test('解析 h:mm:ss.SSS', () {
      expect(parseLapInput('1:02:03.004'), 3723004);
    });

    test('纯秒数自动换算', () {
      expect(parseLapInput('108.432'), 108432);
    });

    test('毫秒整数原样使用', () {
      expect(parseLapInput('108432'), 108432);
    });

    test('逗号小数点兼容', () {
      expect(parseLapInput('1:48,432'), 108432);
    });

    test('非法输入返回 null', () {
      expect(parseLapInput(''), isNull);
      expect(parseLapInput('abc'), isNull);
      expect(parseLapInput('1:2:3:4'), isNull);
      expect(parseLapInput('0'), isNull);
    });
  });

  group('圈速与时长格式化', () {
    test('fmtLap 补零', () {
      expect(fmtLap(108432), '1:48.432');
      expect(fmtLap(60000), '1:00.000');
      expect(fmtLap(null), kMissing);
      expect(fmtLap(0), kMissing);
    });

    test('fmtRaceDuration', () {
      expect(fmtRaceDuration(3723004), '1:02:03.004');
      expect(fmtRaceDuration(null), kMissing);
    });

    test('fmtGap 领先者为占位符', () {
      expect(fmtGap(1234), '+1.234');
      expect(fmtGap(0), kMissing);
      expect(fmtGap(null), kMissing);
    });
  });

  group('缺失值', () {
    test('统一占位符', () {
      expect(fmtInt(null), kMissing);
      expect(fmtLapCount(0), kMissing);
      expect(fmtPosition(null), kMissing);
      expect(fmtPoints(null), kMissing);
      expect(fmtDistanceKm(null), kMissing);
      expect(fmtFuel(null), kMissing);
      expect(fmtTemp(null), kMissing);
    });
  });

  test('parseUtc 统一 UTC', () {
    final parsed = parseUtc('2026-11-15T09:00:00+08:00');
    expect(parsed?.isUtc, isTrue);
    expect(parsed, DateTime.utc(2026, 11, 15, 1));
    expect(parseUtc(null), isNull);
    expect(parseUtc('bad'), isNull);
  });

  test('fmtCountdown', () {
    expect(fmtCountdown(const Duration(hours: 1, minutes: 2, seconds: 3)), '01:02:03');
    expect(fmtCountdown(const Duration(days: 2, hours: 3)), '2天 03:00:00');
    expect(fmtCountdown(const Duration(seconds: -5)), '00:00:00');
  });
}
