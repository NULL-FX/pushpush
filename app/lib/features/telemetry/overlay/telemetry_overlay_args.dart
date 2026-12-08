import 'package:flutter/painting.dart';

import '../domain/entities/telemetry_layout.dart';

/// 独立悬浮窗的启动参数前缀。
const String _overlayPrefix = '--telemetry-overlay=';
const String _parentPrefix = '--parent-pid=';
const String _slotPrefix = '--slot=';

/// 从命令行参数解析要悬浮的卡片 ID；不是悬浮进程时返回 null。
String? overlayCardFromArgs(List<String> args) {
  for (final arg in args) {
    if (!arg.startsWith(_overlayPrefix)) continue;
    final id = arg.substring(_overlayPrefix.length).trim();
    if (TelemetryLayout.defaultOrder.contains(id)) return id;
  }
  return null;
}

int? overlayParentPidFromArgs(List<String> args) {
  for (final arg in args) {
    if (!arg.startsWith(_parentPrefix)) continue;
    return int.tryParse(arg.substring(_parentPrefix.length));
  }
  return null;
}

int overlaySlotFromArgs(List<String> args) {
  for (final arg in args) {
    if (!arg.startsWith(_slotPrefix)) continue;
    return int.tryParse(arg.substring(_slotPrefix.length)) ?? 0;
  }
  return 0;
}

/// 每种数据使用紧贴内容的窗口尺寸，避免空白过大或内容溢出。
Size telemetryOverlaySize(String cardId) {
  switch (cardId) {
    case TelemetryLayout.sessionCard:
      return const Size(274, 172);
    case TelemetryLayout.lapCard:
      return const Size(274, 176);
    case TelemetryLayout.rpmCard:
      return const Size(274, 140);
    case TelemetryLayout.pedalsCard:
      return const Size(274, 176);
    case TelemetryLayout.steeringCard:
      return const Size(274, 132);
    case TelemetryLayout.gforceCard:
      return const Size(274, 156);
    case TelemetryLayout.tyrePressureCard:
    case TelemetryLayout.tyreTempCard:
    case TelemetryLayout.tyreWearCard:
      return const Size(274, 200);
    case TelemetryLayout.fuelCard:
      return const Size(274, 142);
    case TelemetryLayout.trackCard:
      return const Size(274, 140);
    default:
      return const Size(274, 160);
  }
}

/// 多个悬浮窗从屏幕右下角向上排列，互不遮挡。
Alignment overlaySlotAlignment(int slot) {
  final y = (0.84 - slot * 0.42).clamp(-0.9, 0.9).toDouble();
  return Alignment(0.97, y);
}
