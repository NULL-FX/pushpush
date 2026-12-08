import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/telemetry/domain/entities/telemetry_layout.dart';
import 'package:pushpush/features/telemetry/overlay/telemetry_overlay_args.dart';

void main() {
  group('悬浮窗启动参数', () {
    test('解析卡片 ID 并拒绝未知卡片', () {
      expect(
        overlayCardFromArgs(['--telemetry-overlay=lap']),
        TelemetryLayout.lapCard,
      );
      expect(
        overlayCardFromArgs(['--foo', '--telemetry-overlay=fuel']),
        TelemetryLayout.fuelCard,
      );
      expect(overlayCardFromArgs([]), isNull);
      expect(overlayCardFromArgs(['--telemetry-overlay=unknown']), isNull);
      expect(overlayCardFromArgs(['--telemetry-overlay=']), isNull);
    });

    test('解析父进程与槽位，缺省槽位为 0', () {
      expect(overlayParentPidFromArgs(['--parent-pid=4321']), 4321);
      expect(overlayParentPidFromArgs(['--parent-pid=x']), isNull);
      expect(overlayParentPidFromArgs([]), isNull);
      expect(overlaySlotFromArgs([]), 0);
      expect(overlaySlotFromArgs(['--slot=3']), 3);
      expect(overlaySlotFromArgs(['--slot=x']), 0);
    });

    test('不同数据使用不同窗口尺寸', () {
      expect(
        telemetryOverlaySize(TelemetryLayout.rpmCard).height,
        lessThan(telemetryOverlaySize(TelemetryLayout.tyreTempCard).height),
      );
      expect(
        telemetryOverlaySize(TelemetryLayout.sessionCard).width,
        telemetryOverlaySize(TelemetryLayout.fuelCard).width,
      );
    });

    test('多窗口从右下角向上排列且不超出屏幕', () {
      final first = overlaySlotAlignment(0);
      final second = overlaySlotAlignment(1);
      expect(first.x, lessThanOrEqualTo(1));
      expect(second.y, lessThan(first.y));
      expect(overlaySlotAlignment(99).y, greaterThanOrEqualTo(-0.9));
    });
  });
}
