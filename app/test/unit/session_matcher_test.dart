import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/garage/data/import/session_matcher.dart';

void main() {
  group('赛道名归一化', () {
    test('忽略大小写、空格与标点', () {
      expect(SessionMatcher.normalizeTrack('Autodromo Nazionale Monza'), 'autodromonazionalemonza');
      expect(SessionMatcher.normalizeTrack('spa-francorchamps'), 'spafrancorchamps');
      expect(SessionMatcher.normalizeTrack('蒙扎'), '蒙扎');
    });

    test('兼容全名与简称', () {
      expect(SessionMatcher.trackMatches('Monza', 'Autodromo Nazionale Monza'), isTrue);
      expect(SessionMatcher.trackMatches('Spa', 'spa_francorchamps'), isTrue);
      expect(SessionMatcher.trackMatches('Monza', 'Silverstone'), isFalse);
      expect(SessionMatcher.trackMatches('', 'Monza'), isFalse);
    });
  });

  group('同场次判定', () {
    final started = DateTime.utc(2026, 11, 15, 9, 0);

    bool same({
      String gameB = 'ACC',
      String trackB = 'Monza',
      String typeB = 'race',
      DateTime? startedB,
    }) {
      return SessionMatcher.sameSession(
        gameA: 'ACC',
        trackA: 'Autodromo Nazionale Monza',
        typeA: 'race',
        startedA: started,
        gameB: gameB,
        trackB: trackB,
        typeB: typeB,
        startedB: startedB ?? started.add(const Duration(minutes: 4)),
      );
    }

    test('游戏、赛道、类型一致且时间接近 → 同一场次', () {
      expect(same(), isTrue);
    });

    test('超出时间窗 → 不同场次', () {
      expect(same(startedB: started.add(const Duration(minutes: 11))), isFalse);
    });

    test('游戏或类型不同 → 不同场次', () {
      expect(same(gameB: 'iRacing'), isFalse);
      expect(same(typeB: 'practice'), isFalse);
    });

    test('赛道不同 → 不同场次', () {
      expect(same(trackB: 'Silverstone'), isFalse);
    });
  });

  group('来源优先级', () {
    test('文件成绩标注为文件数据源', () {
      expect(SessionMatcher.isFileSource('acc_json'), isTrue);
      expect(SessionMatcher.isFileSource('simhub'), isFalse);
    });

    test('文件数据可覆盖历史录制，反之不可', () {
      expect(
        SessionMatcher.shouldReplace(existingSource: 'simhub', incomingSource: 'acc_json'),
        isTrue,
      );
      expect(
        SessionMatcher.shouldReplace(existingSource: 'acc_json', incomingSource: 'simhub'),
        isFalse,
      );
      expect(
        SessionMatcher.shouldReplace(existingSource: 'simhub', incomingSource: 'simhub'),
        isFalse,
      );
    });

    test('来源说明', () {
      expect(SessionMatcher.mergeLabelOf('acc_json'), contains('文件成绩'));
      expect(SessionMatcher.mergeLabelOf('simhub'), '历史录制');
    });
  });
}
