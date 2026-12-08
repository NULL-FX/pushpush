import 'dart:math' as math;

import '../../domain/entities/telemetry_frame.dart';

/// 回放折线图的时间窗口。
class TelemetryReplayWindow {
  const TelemetryReplayWindow({
    required this.frames,
    required this.startMs,
    required this.endMs,
  });

  /// 窗口内的帧（按时间升序）。
  final List<TelemetryFrame> frames;

  /// 窗口起点（相对第一帧的毫秒）。
  final double startMs;

  /// 窗口终点（相对第一帧的毫秒）。
  final double endMs;

  double get spanMs => math.max(endMs - startMs, 0);
}

/// 以 [elapsedMs] 为中心取 [windowMs] 毫秒的窗口，越界时贴住录制首尾。
///
/// 默认 15 秒，让回放时能看清每个刹车点与开油点，而不是压缩全程。
TelemetryReplayWindow buildReplayWindow(
  List<TelemetryFrame> frames, {
  required double elapsedMs,
  double windowMs = 15000,
}) {
  if (frames.isEmpty) {
    return const TelemetryReplayWindow(
      frames: <TelemetryFrame>[],
      startMs: 0,
      endMs: 0,
    );
  }
  final durationMs = math.max<double>(
    frames.last.timestamp
        .difference(frames.first.timestamp)
        .inMilliseconds
        .toDouble(),
    0.0,
  );
  final window = windowMs > 0 ? windowMs : 15000.0;
  final cursor = elapsedMs.isFinite
      ? elapsedMs.clamp(0.0, durationMs).toDouble()
      : 0.0;

  var start = cursor - window / 2;
  var end = cursor + window / 2;
  if (start < 0) {
    start = 0;
    end = math.min<double>(durationMs, window);
  }
  if (end > durationMs) {
    end = durationMs;
    start = math.max<double>(0.0, end - window);
  }

  final base = frames.first.timestamp.millisecondsSinceEpoch;
  double timeOf(TelemetryFrame frame) =>
      (frame.timestamp.millisecondsSinceEpoch - base).toDouble();

  // 二分查找窗口内的首帧。
  var low = 0;
  var high = frames.length - 1;
  while (low < high) {
    final mid = (low + high) >> 1;
    if (timeOf(frames[mid]) < start) {
      low = mid + 1;
    } else {
      high = mid;
    }
  }
  final startIndex = low;

  var endIndex = startIndex;
  while (endIndex + 1 < frames.length && timeOf(frames[endIndex + 1]) <= end) {
    endIndex++;
  }

  return TelemetryReplayWindow(
    frames: frames.sublist(startIndex, endIndex + 1),
    startMs: start,
    endMs: end,
  );
}
