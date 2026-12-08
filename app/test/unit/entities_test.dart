import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/garage/domain/entities/garage_entities.dart';

void main() {
  group('GameSessionDraft', () {
    test('缺少 bestLapMs 时从有效圈速推算', () {
      final draft = GameSessionDraft(
        game: 'ACC',
        trackName: 'Spa',
        carName: 'Ferrari',
        sessionType: 'race',
        startedAt: DateTime.utc(2026, 11, 15),
        source: 'csv',
        laps: const [
          GameLapDraft(lapNumber: 1, lapTimeMs: 109000),
          GameLapDraft(lapNumber: 2, lapTimeMs: 108000),
          GameLapDraft(lapNumber: 3, lapTimeMs: 100000, isValid: false),
        ],
      );
      expect(draft.effectiveBestLapMs, 108000);
    });

    test('显式 bestLapMs 优先', () {
      final draft = GameSessionDraft(
        game: 'ACC',
        trackName: 'Spa',
        carName: 'Ferrari',
        sessionType: 'race',
        startedAt: DateTime.utc(2026, 11, 15),
        source: 'csv',
        bestLapMs: 107999,
        laps: const [GameLapDraft(lapNumber: 1, lapTimeMs: 109000)],
      );
      expect(draft.effectiveBestLapMs, 107999);
    });
  });

  group('SessionFilter', () {
    test('相等性基于全部字段', () {
      expect(const SessionFilter(game: 'ACC'), const SessionFilter(game: 'ACC'));
      expect(const SessionFilter(game: 'ACC') == const SessionFilter(game: 'LMU'), isFalse);
      expect(const SessionFilter(game: 'ACC').hashCode, const SessionFilter(game: 'ACC').hashCode);
    });

    test('copyWith 支持清空过滤条件', () {
      const filter = SessionFilter(game: 'ACC', trackName: 'Spa');
      expect(filter.copyWith(game: 'LMU').trackName, 'Spa');
      expect(filter.copyWith(clearGame: true).game, isNull);
      expect(filter.copyWith(clearTrack: true).trackName, isNull);
      expect(filter.copyWith(limit: 100).limit, 100);
    });
  });
}
