import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/telemetry/data/recording/telemetry_record_store.dart';
import 'package:pushpush/features/telemetry/domain/entities/telemetry_frame.dart';

TelemetryFrame _frame(int index, DateTime startedAt) {
  return TelemetryFrame(
    timestamp: startedAt.add(Duration(milliseconds: index * 50)),
    source: 'acc',
    game: 'ACC',
    trackName: 'monza',
    carName: 'ferrari_488_gt3',
    sessionType: '练习',
    speedKph: 100.0 + index,
    rpm: 7000 + index,
    maxRpm: 8000,
    gear: 3,
    throttle: 0.6,
    brake: 0.1,
    steer: 0.2,
    gLat: 1.1,
    gLon: 0.8,
    gVert: 0.05,
    fuelL: 40,
    tyrePressures: const [26.1, 26.2, 26.3, 26.4],
    tyreTemps: const [80, 81, 82, 83],
    brakeTemps: const [350, 351, 352, 353],
    lapNumber: 2,
    position: 4,
    currentLapMs: 1000 + index,
    lastLapMs: 90000,
    bestLapMs: 89000,
  );
}

void main() {
  late Directory tempDir;
  late TelemetryRecordStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('telemetry_record_test_');
    store = TelemetryRecordStore(baseDir: tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('directory 返回注入目录', () async {
    final dir = await store.directory();
    expect(dir.path, tempDir.path);
  });

  test('本局结束前不生成历史文件，结束后保存为一个文件', () async {
    final startedAt = DateTime(2026, 12, 4, 10, 30);
    final recorder = await store.start(firstFrame: _frame(0, startedAt));
    recorder.add(_frame(1, startedAt));
    recorder.add(_frame(2, startedAt));

    // 录制期间只写临时文件，正式文件尚不存在，历史列表为空。
    expect(await recorder.file.exists(), isFalse);
    expect(await recorder.pendingFile.exists(), isTrue);
    expect(await store.list(), isEmpty);

    await recorder.stop();
    expect(recorder.frameCount, 3);
    expect(recorder.isClosed, isTrue);
    expect(await recorder.file.exists(), isTrue);
    expect(await recorder.pendingFile.exists(), isFalse);

    final infos = await store.list();
    expect(infos, hasLength(1));
    final info = infos.single;
    expect(info.name, endsWith('.jsonl'));
    expect(info.startedAt, startedAt);
    expect(info.durationMs, 100);
    expect(info.frameCount, 3);
    expect(info.sizeBytes, greaterThan(0));
    expect(info.game, 'ACC');
    expect(info.trackName, 'monza');
    expect(info.carName, 'ferrari_488_gt3');
    expect(info.sessionType, '练习');
    expect(info.complete, isTrue);

    final recording = await store.load(info.name);
    expect(recording, isNotNull);
    expect(recording!.frames, hasLength(3));
    expect(recording.info.complete, isTrue);
    expect(recording.info.frameCount, 3);
    expect(recording.frames.first.timestamp, startedAt);
    expect(
      recording.frames.last.timestamp,
      startedAt.add(const Duration(milliseconds: 100)),
    );
    expect(recording.frames[1].speedKph, closeTo(101, 1e-9));
    expect(recording.frames[2].brakeTemps[0], closeTo(350, 1e-9));

    expect(await store.delete(info.name), isTrue);
    expect(await store.list(), isEmpty);
    expect(await store.delete(info.name), isFalse);
    expect(await store.load(info.name), isNull);
  });

  test('无意义的空录制结束时直接删除，不生成历史记录', () async {
    final startedAt = DateTime(2026, 12, 4, 10, 45);
    final recorder = await store.start(
      firstFrame: TelemetryFrame(timestamp: startedAt, source: 'acc'),
    );

    final saved = await recorder.stop();
    expect(saved, isFalse);
    expect(recorder.isMeaningful, isFalse);
    expect(await recorder.file.exists(), isFalse);
    expect(await recorder.pendingFile.exists(), isFalse);
    expect(await store.list(), isEmpty);
  });

  test('中止录制只删除临时文件，不生成历史记录', () async {
    final startedAt = DateTime(2026, 12, 4, 11);
    final recorder = await store.start(firstFrame: _frame(0, startedAt));
    recorder.add(_frame(1, startedAt));
    recorder.add(_frame(2, startedAt));
    await recorder.abort();

    expect(await recorder.file.exists(), isFalse);
    expect(await recorder.pendingFile.exists(), isFalse);
    expect(await store.list(), isEmpty);
  });

  test('开新局前清理上次异常退出的临时文件', () async {
    final dir = await store.directory();
    final stale = File(
      '${dir.path}${Platform.pathSeparator}telemetry-stale.jsonl.pending',
    );
    await stale.writeAsString('stale');
    await stale.setLastModified(
      DateTime.now().subtract(const Duration(minutes: 2)),
    );

    final recorder = await store.start(
      firstFrame: _frame(0, DateTime(2026, 12, 4, 12)),
    );
    expect(await stale.exists(), isFalse);
    await recorder.abort();
  });

  test('坏行被跳过，无法识别的文件不进入列表', () async {
    final dir = await store.directory();
    final valid = File(
      '${dir.path}${Platform.pathSeparator}telemetry-manual.jsonl',
    );
    await valid.writeAsString(
      [
        '{"type":"header","version":1,"startedAt":"2026-12-04T10:00:00.000",'
            '"game":"AC","trackName":"spa","carName":"bmw","intervalMs":50}',
        'not-json',
        '{"type":"frame","t":0,"source":"ac","speedKph":123.5}',
        '{"type":"frame","t":50,"speedKph":130}',
      ].join('\n'),
    );
    final invalid = File(
      '${dir.path}${Platform.pathSeparator}telemetry-bad.jsonl',
    );
    await invalid.writeAsString('broken\n');

    final infos = await store.list();
    expect(infos, hasLength(1));
    expect(infos.single.game, 'AC');
    expect(infos.single.complete, isFalse);
    expect(infos.single.durationMs, 50);

    final recording = await store.load(infos.single.name);
    expect(recording, isNotNull);
    expect(recording!.frames, hasLength(2));
    expect(recording.frames.first.speedKph, closeTo(123.5, 1e-6));
    expect(recording.frames.last.speedKph, closeTo(130, 1e-6));
    expect(
      recording.frames.last.timestamp,
      DateTime.parse('2026-12-04T10:00:00.000')
          .add(const Duration(milliseconds: 50)),
    );
  });

  test('非法文件名不会越出录制目录', () async {
    expect(await store.load('../secret.jsonl'), isNull);
    expect(await store.delete('..\\secret.jsonl'), isFalse);
  });
}
