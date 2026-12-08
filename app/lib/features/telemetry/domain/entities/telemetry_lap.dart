import 'telemetry_frame.dart';

/// 一段圈次：记录该圈在帧序列中的起止下标与相对时间。
class TelemetryLapSpan {
  const TelemetryLapSpan({
    required this.lapNumber,
    required this.startIndex,
    required this.endIndex,
    required this.startMs,
    required this.endMs,
  });

  /// 圈号；录制缺少圈号时为 null。
  final int? lapNumber;

  /// 起始帧下标（含）。
  final int startIndex;

  /// 结束帧下标（含）。
  final int endIndex;

  /// 相对第一帧的起始时间（毫秒）。
  final double startMs;

  /// 相对第一帧的结束时间（毫秒）。
  final double endMs;
}

/// 某一圈截至某一时刻的速度统计。
class LapSpeedStats {
  const LapSpeedStats({
    required this.averageKph,
    required this.maxKph,
    required this.sampleCount,
  });

  final double averageKph;
  final double maxKph;
  final int sampleCount;
}

/// 圈次索引：按 `lapNumber` 变化切分帧序列，供时间轴标记与圈速统计使用。
class TelemetryLapIndex {
  TelemetryLapIndex._(this.frames, this.spans);

  final List<TelemetryFrame> frames;
  final List<TelemetryLapSpan> spans;

  static TelemetryLapIndex fromFrames(List<TelemetryFrame> frames) {
    if (frames.isEmpty) {
      return TelemetryLapIndex._(frames, const <TelemetryLapSpan>[]);
    }
    final base = frames.first.timestamp;
    double relativeMs(TelemetryFrame frame) =>
        frame.timestamp.difference(base).inMilliseconds.toDouble();

    final spans = <TelemetryLapSpan>[];
    var startIndex = 0;
    var lapNumber = frames.first.lapNumber;

    for (var i = 1; i < frames.length; i++) {
      final nextLap = frames[i].lapNumber;
      if (nextLap == null) continue;
      if (lapNumber == null) {
        // 录制开头缺少圈号时，从第一次拿到圈号的位置开始计圈。
        lapNumber = nextLap;
        startIndex = i;
        continue;
      }
      if (nextLap != lapNumber) {
        spans.add(
          TelemetryLapSpan(
            lapNumber: lapNumber,
            startIndex: startIndex,
            endIndex: i - 1,
            startMs: relativeMs(frames[startIndex]),
            endMs: relativeMs(frames[i - 1]),
          ),
        );
        startIndex = i;
        lapNumber = nextLap;
      }
    }

    spans.add(
      TelemetryLapSpan(
        lapNumber: lapNumber,
        startIndex: startIndex,
        endIndex: frames.length - 1,
        startMs: relativeMs(frames[startIndex]),
        endMs: relativeMs(frames.last),
      ),
    );
    return TelemetryLapIndex._(
      frames,
      List<TelemetryLapSpan>.unmodifiable(spans),
    );
  }

  bool get isEmpty => spans.isEmpty;

  /// 每圈开始时间（毫秒），供时间轴绘制标记。
  List<double> get lapStartTimes => <double>[
    for (final span in spans) span.startMs,
  ];

  /// 播放位置所在的圈；越界时返回首圈或末圈。
  TelemetryLapSpan? spanAt(double elapsedMs) {
    if (spans.isEmpty) return null;
    for (final span in spans) {
      if (elapsedMs >= span.startMs && elapsedMs <= span.endMs) return span;
    }
    return elapsedMs < spans.first.startMs ? spans.first : spans.last;
  }

  /// 当前圈截至 [elapsedMs] 的速度均值和最高值；无有效采样时为 null。
  LapSpeedStats? statsAt(double elapsedMs) {
    final span = spanAt(elapsedMs);
    if (span == null) return null;
    final base = frames.first.timestamp;
    var upTo = span.startIndex;
    for (var i = span.startIndex; i <= span.endIndex; i++) {
      final ms = frames[i].timestamp.difference(base).inMilliseconds;
      if (ms <= elapsedMs) {
        upTo = i;
      } else {
        break;
      }
    }
    return statsFor(span, upTo);
  }

  /// 统计 [span] 中从起始到 [upToIndex] 的帧速度。
  LapSpeedStats? statsFor(TelemetryLapSpan span, int upToIndex) {
    final end = upToIndex.clamp(span.startIndex, span.endIndex);
    var sum = 0.0;
    var count = 0;
    var maxSpeed = 0.0;
    for (var i = span.startIndex; i <= end; i++) {
      final speed = frames[i].speedKph;
      if (!speed.isFinite || speed < 0) continue;
      sum += speed;
      count++;
      if (speed > maxSpeed) maxSpeed = speed;
    }
    if (count == 0) return null;
    return LapSpeedStats(
      averageKph: sum / count,
      maxKph: maxSpeed,
      sampleCount: count,
    );
  }
}
