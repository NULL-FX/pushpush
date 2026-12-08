import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/library/data/track_guides.dart';

void main() {
  test('内置四条赛道攻略且内容完整', () {
    expect(trackGuides, hasLength(4));
    expect(
      trackGuides.map((guide) => guide.id).toList(),
      ['monza', 'lemans', 'silverstone', 'spa'],
    );
    for (final guide in trackGuides) {
      expect(guide.name, isNotEmpty);
      expect(guide.zhName, isNotEmpty);
      expect(guide.lengthM, greaterThan(1000));
      expect(guide.corners, isNotEmpty);
      expect(guide.setups, isNotEmpty);
      for (final corner in guide.corners) {
        expect(corner.brake, isNotEmpty);
        expect(corner.line, isNotEmpty);
        expect(corner.tip, isNotEmpty);
      }
      for (final setup in guide.setups) {
        expect(setup.items, isNotEmpty);
      }
    }
  });

  test('按名称、别名与中文名匹配', () {
    expect(findTrackGuide('Monza')?.id, 'monza');
    expect(findTrackGuide('autodromo nazionale monza')?.id, 'monza');
    expect(findTrackGuide('蒙扎')?.id, 'monza');
    expect(findTrackGuide('Le Mans')?.id, 'lemans');
    expect(findTrackGuide('Circuit de la Sarthe')?.id, 'lemans');
    expect(findTrackGuide('勒芒')?.id, 'lemans');
    expect(findTrackGuide('Silverstone')?.id, 'silverstone');
    expect(findTrackGuide('银石')?.id, 'silverstone');
    expect(findTrackGuide('Spa')?.id, 'spa');
    expect(findTrackGuide('Spa-Francorchamps')?.id, 'spa');
    expect(findTrackGuide('斯帕')?.id, 'spa');
  });

  test('未知赛道返回 null，短名不做模糊匹配', () {
    expect(findTrackGuide('Brands Hatch'), isNull);
    expect(findTrackGuide(''), isNull);
    expect(findTrackGuide('Spark'), isNull);
  });
}
