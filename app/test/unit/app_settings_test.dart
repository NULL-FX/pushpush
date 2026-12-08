import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/shared/models/app_settings.dart';

void main() {
  group('AppSettings', () {
    test('默认不保存其他玩家遥测、不悬浮任何卡片', () {
      const settings = AppSettings();
      expect(settings.saveOtherPlayersTelemetry, isFalse);
      expect(settings.telemetryFloatCards, isEmpty);
      expect(settings.autoSaveTelemetry, isTrue);
    });

    test('copyWith 更新遥测开关与悬浮卡片且保留其他字段', () {
      const settings = AppSettings(themeMode: ThemeMode.light);
      final updated = settings.copyWith(
        saveOtherPlayersTelemetry: true,
        telemetryFloatCards: const ['fuel', 'lap'],
      );
      expect(updated.saveOtherPlayersTelemetry, isTrue);
      expect(updated.telemetryFloatCards, const ['fuel', 'lap']);
      expect(updated.themeMode, ThemeMode.light);
      expect(updated.autoSaveTelemetry, isTrue);
    });
  });
}
