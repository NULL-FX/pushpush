import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/telemetry/domain/entities/telemetry_frame.dart';
import 'package:pushpush/features/telemetry/presentation/replay/telemetry_replay_window.dart';

TelemetryFrame _frame(int index, DateTime startedAt) {
  return TelemetryFrame(
    timestamp: startedAt.add(Duration(milliseconds: index * 10)),
    speedKph: 100,
  );
}

void main() {
  final startedAt = DateTime(2026, 12, 5, 10);
  final frames = <TelemetryFrame>[
    for (var i = 0; i < 6000; i++) _frame(i, startedAt),
  ];

  test('以播放位置为中心截取 15 秒窗口', () {
    final window = buildReplayWindow(frames, elapsedMs: 30000);

    expect(window.startMs, 22500);
    expect(window.endMs, 37500);
    expect(window.frames, hasLength(1501));
    expect(window.frames.first.timestamp, startedAt.add(const Duration(milliseconds: 22500)));
    expect(window.frames.last.timestamp, startedAt.add(const Duration(milliseconds: 37500)));
  });

  test('开头与结尾贴住录制边界', () {
    final head = buildReplayWindow(frames, elapsedMs: 0);
    expect(head.startMs, 0);
    expect(head.endMs, 15000);
    expect(head.frames.first.timestamp, startedAt);
    expect(head.frames, hasLength(1501));

    // 6000 帧 × 10ms，最后一帧位于 59990ms。
    final tail = buildReplayWindow(frames, elapsedMs: 59990);
    expect(tail.startMs, 44990);
    expect(tail.endMs, 59990);
    expect(tail.frames, hasLength(1501));
    expect(
      tail.frames.last.timestamp,
      startedAt.add(const Duration(milliseconds: 59990)),
    );
  });

  test('录制不足 15 秒时返回全部帧', () {
    final short = <TelemetryFrame>[
      for (var i = 0; i < 1001; i++) _frame(i, startedAt),
    ];
    final window = buildReplayWindow(short, elapsedMs: 5000);
    expect(window.startMs, 0);
    expect(window.endMs, 10000);
    expect(window.frames, hasLength(1001));
  });

  test('空录制返回空窗口', () {
    final window = buildReplayWindow(const <TelemetryFrame>[], elapsedMs: 1000);
    expect(window.frames, isEmpty);
    expect(window.spanMs, 0);
  });
}
