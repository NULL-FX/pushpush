import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/garage/data/import/content_manager_reader.dart';

void main() {
  group('ContentManagerReader', () {
    test('解析 CM 场次统计（里程 / 赛道 / 车辆）', () {
      const content = '''
{"CarId":"ks_ferrari_488_gt3","TrackId":"monza","StartedAt":"2026-08-06T13:52:49.4445046+08:00","Time":"00:02:01.2848509","TotalCrashes":1,"GoneOffroad":3,"MaxSpeed":254.7,"Distance":5017.0}
{"CarId":"cadillac_formula1_mac_26","TrackId":"lasvegas23","StartedAt":"2026-11-29T21:10:00+08:00","Distance":12000.0,"MaxSpeed":310.2}
{"CarId":"","TrackId":"monza","StartedAt":"2026-08-06T13:52:49+08:00","Distance":100.0}
{"CarId":"ks_ferrari_488_gt3","TrackId":"monza","StartedAt":"2026-08-07T10:00:00+08:00","Distance":0}
not json
''';

      final drafts = ContentManagerReader.parse(content, sourceFile: 'test.data');

      expect(drafts, hasLength(2));

      final monza = drafts.first;
      expect(monza.game, 'AC');
      expect(monza.trackName, 'monza');
      expect(monza.carName, 'Ferrari 488 Gt3');
      expect(monza.distanceM, 5017.0);
      expect(monza.maxSpeedKph, 254.7);
      expect(monza.source, 'ac_cm');
      expect(monza.lapCount, 1);

      final vegas = drafts.last;
      expect(vegas.trackName, 'lasvegas23');
      expect(vegas.carName, 'Cadillac Formula1 Mac 26');
      expect(vegas.distanceM, 12000.0);
      expect(vegas.lapCount, (12000 / 6201).round());
    });

    test('缺少 Distance 或 StartedAt 的记录被跳过', () {
      const content = '''
{"CarId":"ks_ferrari_488_gt3","TrackId":"monza","StartedAt":"2026-08-06T13:52:49+08:00"}
{"CarId":"ks_ferrari_488_gt3","TrackId":"monza","Distance":1000}
''';
      expect(ContentManagerReader.parse(content), isEmpty);
    });
  });
}
