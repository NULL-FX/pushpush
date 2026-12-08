import 'dart:io';
import 'dart:math' as math;

import '../../domain/entities/telemetry_frame.dart';
import 'telemetry_record_store.dart';
import 'telemetry_recorder.dart';

/// 内置示例录制：首次访问历史列表时生成，便于无游戏时浏览回放与分析。
///
/// 通过录制目录下的 `.sample-ready` 标记版本保证幂等；旧版本示例会被清理，
/// 升级后自动重建，用户删除示例后也不会在每次启动时重复生成。
class TelemetrySampleFactory {
  TelemetrySampleFactory._();

  /// 固定的示例文件名（与内容中的开始时间一致）。
  static const String fileName = 'sample-telemetry-20261205-193000.jsonl';

  /// 标记文件，内容为已生成的示例版本。
  static const String markerName = '.sample-ready';

  /// 示例内容版本；升级后旧示例会被清理并重建。
  static const int sampleVersion = 2;

  /// 示例开始时间。
  static final DateTime startedAt = DateTime(2026, 12, 5, 19, 30);

  /// 采样间隔（毫秒）。
  static const int intervalMs = 10;

  /// 单圈时长：60 秒。
  static const int lapDurationMs = 60000;

  /// 示例圈数。
  static const int lapCount = 2;

  /// 采样总帧数：2 圈 × 60 秒 × 100 Hz。
  static const int frameCount = lapCount * lapDurationMs ~/ intervalMs;

  /// 若示例版本过期或尚未生成，则清理旧示例并写入新示例。
  static Future<void> ensureSample(TelemetryRecordStore store) async {
    final dir = await store.directory();
    final separator = Platform.pathSeparator;
    final marker = File('${dir.path}$separator$markerName');
    if (await marker.exists()) {
      final version = (await marker.readAsString()).trim();
      if (version == '$sampleVersion') return;
    }

    await _removePreviousSamples(dir);
    final file = File('${dir.path}$separator$fileName');
    final recorder = TelemetryRecorder(
      file: file,
      firstFrame: _buildFrame(0),
      intervalMs: intervalMs,
      extraHeader: const <String, dynamic>{
        'sample': true,
        'sampleVersion': sampleVersion,
      },
    );
    // 逐帧写入，避免在内存中堆积上万帧。
    for (var index = 1; index < frameCount; index++) {
      recorder.add(_buildFrame(index));
    }
    await recorder.stop();
    await marker.writeAsString('$sampleVersion');
  }

  /// 删除旧版本示例文件，避免历史列表出现多条示例。
  static Future<void> _removePreviousSamples(Directory dir) async {
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final name = entity.path.replaceAll('\\', '/').split('/').last;
      if (name.startsWith('sample-')) {
        try {
          await entity.delete();
        } catch (_) {
          // 文件被占用时跳过；本次使用新文件名，不会覆盖失败。
        }
      }
    }
  }

  // 一圈内 6 个弯：中心位置、深度与方向，用高斯衰减模拟刹车/转向。
  static const List<double> _cornerCenters = <double>[
    0.07,
    0.20,
    0.34,
    0.50,
    0.65,
    0.82,
  ];
  static const List<double> _cornerDepths = <double>[
    0.55,
    1.0,
    0.65,
    0.90,
    0.50,
    0.75,
  ];
  static const List<int> _cornerSigns = <int>[1, -1, 1, -1, 1, -1];

  static double _bump(double lapProgress, double center, double width) {
    var delta = lapProgress - center;
    if (delta > 0.5) delta -= 1;
    if (delta < -0.5) delta += 1;
    return math.exp(-(delta * delta) / (2 * width * width));
  }

  static double _cornerLoad(double lapProgress) {
    var load = 0.0;
    for (var i = 0; i < _cornerCenters.length; i++) {
      load +=
          _cornerDepths[i] *
          _bump(lapProgress, _cornerCenters[i], 0.030 + 0.012 * (i % 3));
    }
    return load.clamp(0.0, 1.0).toDouble();
  }

  static double _speedAt(double lapProgress) =>
      (292 - 215 * _cornerLoad(lapProgress)).toDouble();

  static TelemetryFrame _buildFrame(int index) {
    final elapsedMs = index * intervalMs;
    const totalMs = frameCount * intervalMs;
    final lapNumber = elapsedMs ~/ lapDurationMs + 1;
    final currentLapMs = elapsedMs % lapDurationMs;
    final progress = currentLapMs / lapDurationMs;
    final overall = elapsedMs / totalMs;

    final speed = _speedAt(progress);
    // 用前方一小段的加速度推导油门/刹车，形成真实的前后衔接。
    final lookAhead = _speedAt((progress + 0.0012) % 1);
    final delta = lookAhead - speed;
    final brake = (delta < 0 ? -delta * 42 : 0.0).clamp(0.0, 1.0).toDouble();
    final throttle = brake > 0.02
        ? 0.0
        : (0.90 + delta * 10).clamp(0.0, 1.0).toDouble();

    var steer = 0.0;
    for (var i = 0; i < _cornerCenters.length; i++) {
      steer +=
          _cornerSigns[i] *
          _cornerDepths[i] *
          _bump(progress, _cornerCenters[i], 0.030 + 0.012 * (i % 3)) *
          0.95;
    }
    steer = steer.clamp(-1.0, 1.0).toDouble();

    // 复合椭圆赛道，圈末与圈首坐标连续。
    final trackAngle = 2 * math.pi * progress;
    final carX =
        430 * math.cos(trackAngle) +
        42 * math.sin(3 * trackAngle) +
        14 * math.sin(5 * trackAngle);
    final carZ =
        255 * math.sin(trackAngle) +
        30 * math.sin(2 * trackAngle) -
        20 * math.cos(3 * trackAngle);

    final gear = (speed / 45).floor().clamp(1, 6);
    final rpm =
        (1200 + (speed / 292) * 6500 + 90 * math.sin(8 * math.pi * progress))
            .round()
            .clamp(1200, 8000);
    final clutch = elapsedMs < 800
        ? (1 - elapsedMs / 800).clamp(0.0, 1.0).toDouble()
        : 0.0;

    final load = _cornerLoad(progress);
    final tyrePressures = <double>[
      for (var i = 0; i < 4; i++)
        (26.4 +
                0.35 * load +
                0.25 * math.sin(4 * math.pi * progress + i * 0.8) +
                i * 0.12)
            .clamp(25.5, 27.5)
            .toDouble(),
    ];
    final tyreTemps = <double>[];
    final tyreInnerTemps = <double>[];
    final tyreMiddleTemps = <double>[];
    final tyreOuterTemps = <double>[];
    final tyreWear = <double>[];
    final brakeTemps = <double>[];
    for (var i = 0; i < 4; i++) {
      final middle =
          78 + 10 * load + i * 0.6 + 1.5 * math.sin(8 * math.pi * progress + i);
      // 外侧略高于内侧，符合弯道中的胎温分布。
      final inner = middle - 3;
      final outer = middle + 4;
      tyreInnerTemps.add(inner);
      tyreMiddleTemps.add(middle);
      tyreOuterTemps.add(outer);
      tyreTemps.add(middle);
      tyreWear.add((0.02 + 0.05 * overall + i * 0.0004).toDouble());
      brakeTemps.add(290 + brake * 420 + (i < 2 ? 35 : 0) + i * 7);
    }

    return TelemetryFrame(
      timestamp: startedAt.add(Duration(milliseconds: elapsedMs)),
      source: 'ac',
      game: 'AC',
      trackName: '示例环道',
      carName: '示例 GT3',
      sessionType: '练习',
      speedKph: speed,
      rpm: rpm,
      maxRpm: 8000,
      gear: gear,
      throttle: throttle,
      brake: brake,
      clutch: clutch,
      steer: steer,
      gLat: (steer * speed / 85).clamp(-3.2, 3.2).toDouble(),
      gLon: ((throttle - brake) * 1.9).clamp(-2.2, 2.2).toDouble(),
      gVert: 0.10 * math.sin(6 * math.pi * progress),
      fuelL: 55 - 3.0 * overall,
      tyrePressures: tyrePressures,
      tyreTemps: tyreTemps,
      tyreInnerTemps: tyreInnerTemps,
      tyreMiddleTemps: tyreMiddleTemps,
      tyreOuterTemps: tyreOuterTemps,
      tyreWear: tyreWear,
      brakeTemps: brakeTemps,
      trackPosition: progress,
      carX: carX,
      carZ: carZ,
      lapNumber: lapNumber,
      position: 4,
      currentLapMs: currentLapMs,
      lastLapMs: lapNumber > 1 ? lapDurationMs : null,
      bestLapMs: lapNumber > 1 ? lapDurationMs : null,
      inPit: false,
    );
  }
}
