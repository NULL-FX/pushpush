import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/telemetry/data/recording/telemetry_record_store.dart';
import 'package:pushpush/features/telemetry/data/recording/telemetry_sample.dart';

void main() {
  late Directory tempDir;
  late TelemetryRecordStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('telemetry_sample_test_');
    store = TelemetryRecordStore(baseDir: tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('ensureSample 生成示例录制，列表标记 isSample', () async {
    await TelemetrySampleFactory.ensureSample(store);

    final infos = await store.list();
    expect(infos, hasLength(1));
    final info = infos.single;
    expect(info.name, TelemetrySampleFactory.fileName);
    expect(info.isSample, isTrue);
    expect(info.startedAt, TelemetrySampleFactory.startedAt);
    expect(info.game, 'AC');
    expect(info.trackName, '示例环道');
    expect(info.sessionType, '练习');
    expect(info.complete, isTrue);
    expect(info.frameCount, TelemetrySampleFactory.frameCount);
  });

  test('示例可加载且为 2 圈数据', () async {
    await TelemetrySampleFactory.ensureSample(store);

    final recording = await store.load(TelemetrySampleFactory.fileName);
    expect(recording, isNotNull);
    expect(recording!.frames, hasLength(TelemetrySampleFactory.frameCount));
    expect(recording.info.isSample, isTrue);
    expect(recording.frames.first.timestamp, TelemetrySampleFactory.startedAt);
    expect(recording.frames.last.timestamp, isNot(recording.frames.first.timestamp));
    expect(recording.info.durationMs, 119990);

    final first = recording.frames.first;
    expect(first.lapNumber, 1);
    expect(first.lastLapMs, isNull);
    expect(first.bestLapMs, isNull);

    final secondLap = recording.frames.firstWhere((f) => f.lapNumber == 2);
    expect(secondLap.lastLapMs, 60000);
    expect(secondLap.bestLapMs, 60000);
    expect(secondLap.currentLapMs, lessThan(60000));
    // 挡位使用应用内语义：1 起为前进挡，不再包含原始 0/1 编码。
    expect(recording.frames.every((f) => f.gear >= 1), isTrue);
  });

  test('示例回放包含车辆世界坐标且数值有变化', () async {
    await TelemetrySampleFactory.ensureSample(store);

    final recording = await store.load(TelemetrySampleFactory.fileName);
    expect(recording, isNotNull);
    final frames = recording!.frames;
    expect(frames.any((f) => f.carX != null && f.carZ != null), isTrue);
    expect(frames.first.carX, isNotNull);
    expect(frames.first.carZ, isNotNull);
    // 坐标随赛道进度变化，可画出完整轨迹。
    final distinctX = frames.map((f) => f.carX).toSet();
    final distinctZ = frames.map((f) => f.carZ).toSet();
    expect(distinctX.length, greaterThan(1));
    expect(distinctZ.length, greaterThan(1));
  });

  test('二次调用不重复生成文件', () async {
    await TelemetrySampleFactory.ensureSample(store);
    await TelemetrySampleFactory.ensureSample(store);

    final jsonl = await tempDir
        .list()
        .where(
          (entity) =>
              entity is File && entity.path.toLowerCase().endsWith('.jsonl'),
        )
        .toList();
    expect(jsonl, hasLength(1));
    expect(await store.list(), hasLength(1));
  });

  test('示例版本升级时清理旧示例并重建', () async {
    final separator = Platform.pathSeparator;
    await File('${tempDir.path}$separator${TelemetrySampleFactory.markerName}')
        .writeAsString('1');
    final stale = File('${tempDir.path}${separator}sample-old.jsonl');
    await stale.writeAsString('stale');

    await TelemetrySampleFactory.ensureSample(store);

    expect(await stale.exists(), isFalse);
    final infos = await store.list();
    expect(infos, hasLength(1));
    expect(infos.single.name, TelemetrySampleFactory.fileName);
  });

  test('删除示例文件后标记仍在，不再重建', () async {
    await TelemetrySampleFactory.ensureSample(store);
    expect(await store.delete(TelemetrySampleFactory.fileName), isTrue);
    expect(await store.list(), isEmpty);

    await TelemetrySampleFactory.ensureSample(store);
    expect(await store.list(), isEmpty);
  });
}
