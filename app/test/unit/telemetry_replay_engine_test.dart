import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/telemetry/domain/entities/telemetry_frame.dart';
import 'package:pushpush/features/telemetry/presentation/replay/telemetry_replay_engine.dart';

/// 每帧间隔 100 ms，速度逐帧递增，便于断言当前帧。
TelemetryFrame _frame(int index, DateTime startedAt) {
  return TelemetryFrame(
    timestamp: startedAt.add(Duration(milliseconds: index * 100)),
    source: 'acc',
    game: 'ACC',
    speedKph: 100.0 + index,
    gear: 3,
  );
}

void main() {
  final startedAt = DateTime(2026, 12, 4, 12);
  late TelemetryReplayEngine engine;

  setUp(() {
    // 11 帧，时间轴 0..1000 ms。
    engine = TelemetryReplayEngine(
      frames: [for (var i = 0; i <= 10; i++) _frame(i, startedAt)],
    );
  });

  test('初始状态为暂停并停在第一帧', () {
    expect(engine.frames, hasLength(11));
    expect(engine.durationMs, 1000);
    expect(engine.elapsedMs, 0);
    expect(engine.isPlaying, isFalse);
    expect(engine.speed, 1);
    expect(engine.currentIndex, 0);
    expect(engine.currentFrame?.speedKph, 100);
  });

  test('seek 定位到对应帧并夹紧范围', () {
    engine.seek(const Duration(milliseconds: 250));
    expect(engine.elapsedMs, 250);
    expect(engine.currentIndex, 2);
    expect(engine.currentFrame?.speedKph, 102);

    engine.seek(const Duration(milliseconds: 1000));
    expect(engine.elapsedMs, 1000);
    expect(engine.currentIndex, 10);

    engine.seek(const Duration(milliseconds: -100));
    expect(engine.elapsedMs, 0);
    expect(engine.currentIndex, 0);

    engine.seek(const Duration(seconds: 5));
    expect(engine.elapsedMs, 1000);
    expect(engine.currentIndex, 10);
  });

  test('play 后按真实经过时间推进', () {
    engine.play();
    expect(engine.isPlaying, isTrue);

    engine.advance(const Duration(milliseconds: 100));
    expect(engine.elapsedMs, 100);
    expect(engine.currentIndex, 1);

    engine.advance(const Duration(milliseconds: 150));
    expect(engine.elapsedMs, 250);
    expect(engine.currentIndex, 2);
    expect(engine.currentFrame?.speedKph, 102);
  });

  test('pause 后 advance 不再推进', () {
    engine.play();
    engine.advance(const Duration(milliseconds: 100));
    engine.pause();
    expect(engine.isPlaying, isFalse);

    engine.advance(const Duration(milliseconds: 500));
    expect(engine.elapsedMs, 100);
    expect(engine.currentIndex, 1);
  });

  test('0.5x 与 2x 倍速按比例推进', () {
    engine.play();

    engine.setSpeed(0.5);
    expect(engine.speed, 0.5);
    engine.advance(const Duration(milliseconds: 200));
    expect(engine.elapsedMs, 100);
    expect(engine.currentIndex, 1);

    engine.setSpeed(2);
    engine.advance(const Duration(milliseconds: 100));
    expect(engine.elapsedMs, 300);
    expect(engine.currentIndex, 3);
    expect(engine.currentFrame?.speedKph, 103);
  });

  test('推进到末尾自动暂停并停在最后一帧', () {
    engine.play();
    engine.advance(const Duration(milliseconds: 1200));

    expect(engine.elapsedMs, 1000);
    expect(engine.currentIndex, 10);
    expect(engine.isPlaying, isFalse);

    // 已暂停，继续推进不再变化。
    engine.advance(const Duration(milliseconds: 200));
    expect(engine.elapsedMs, 1000);
  });

  test('播放结束后再次 play 从头开始', () {
    engine.seek(const Duration(milliseconds: 1000));
    expect(engine.currentIndex, 10);

    engine.play();
    expect(engine.isPlaying, isTrue);
    expect(engine.elapsedMs, 0);
    expect(engine.currentIndex, 0);
  });

  test('二分查找落在相邻帧之间时取前一帧', () {
    engine.seek(const Duration(milliseconds: 199));
    expect(engine.currentIndex, 1);

    engine.seek(const Duration(milliseconds: 200));
    expect(engine.currentIndex, 2);

    engine.seek(const Duration(milliseconds: 999));
    expect(engine.currentIndex, 9);
  });

  test('空录制不崩溃', () {
    final empty = TelemetryReplayEngine(frames: const <TelemetryFrame>[]);
    expect(empty.durationMs, 0);
    expect(empty.currentFrame, isNull);

    empty.play();
    expect(empty.isPlaying, isFalse);
    empty.advance(const Duration(milliseconds: 100));
    empty.seek(const Duration(milliseconds: 100));
    expect(empty.elapsedMs, 0);
  });
}
