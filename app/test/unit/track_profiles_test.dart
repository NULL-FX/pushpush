import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/library/data/track_guides.dart';
import 'package:pushpush/features/library/data/track_profiles.dart';

void main() {
  test('主流赛道图鉴数据完整且赛道图资源存在', () {
    expect(trackProfiles, hasLength(18));
    expect(trackProfiles.map((profile) => profile.id).toSet(), hasLength(18));
    for (final profile in trackProfiles) {
      expect(profile.name, isNotEmpty);
      expect(profile.zhName, isNotEmpty);
      expect(profile.country, isNotEmpty);
      expect(profile.fiaGrade, isNotEmpty);
      expect(profile.lengthM, greaterThan(1000));
      expect(profile.elevationM, greaterThanOrEqualTo(0));
      expect(profile.turns, greaterThan(0));
      expect(profile.location, isNotEmpty);
      expect(profile.intro, isNotEmpty);
      expect(profile.aliases, isNotEmpty);
      expect(profile.sourceUrl, startsWith('https://51gt3.com/track/'));
      expect(File(profile.mapAsset).existsSync(), isTrue, reason: profile.mapAsset);
    }
  });

  test('赛道图鉴按英文名、别名与中文名匹配', () {
    expect(findTrackProfile('Autodromo Nazionale Monza')?.id, 'monza');
    expect(findTrackProfile('蒙扎')?.id, 'monza');
    expect(findTrackProfile('Spa')?.id, 'spa');
    expect(findTrackProfile('Circuit de Spa-Francorchamps')?.id, 'spa');
    expect(findTrackProfile('Le Mans')?.id, 'lemans');
    expect(findTrackProfile('Circuit de la Sarthe')?.id, 'lemans');
    expect(findTrackProfile('Shanghai International Circuit')?.id, 'shanghai');
    expect(findTrackProfile('上海')?.id, 'shanghai');
    expect(findTrackProfile('Suzuka')?.id, 'suzuka');
  });

  test('图鉴与详细攻略的赛道可以互相命中', () {
    for (final guide in trackGuides) {
      final profile = findTrackProfile(guide.name);
      expect(profile, isNotNull, reason: guide.name);
      expect(findTrackGuide(profile!.name), isNotNull, reason: profile.name);
    }
  });

  test('未知赛道返回 null', () {
    expect(findTrackProfile('Brands Hatch'), isNull);
    expect(findTrackProfile(''), isNull);
  });
}
