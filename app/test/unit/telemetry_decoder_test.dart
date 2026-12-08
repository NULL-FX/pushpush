import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/telemetry/data/sources/acc_shared_memory_decoder.dart';

const _decoder = AccSharedMemoryDecoder();

void _setInt32(Uint8List bytes, int offset, int value) {
  ByteData.sublistView(bytes).setInt32(offset, value, Endian.little);
}

void _setFloat32(Uint8List bytes, int offset, double value) {
  ByteData.sublistView(bytes).setFloat32(offset, value, Endian.little);
}

void _setWideString(Uint8List bytes, int offset, String text) {
  final data = ByteData.sublistView(bytes);
  for (var i = 0; i < text.length; i++) {
    data.setUint16(offset + i * 2, text.codeUnitAt(i), Endian.little);
  }
}

Uint8List _accStaticPage({
  String carModel = 'ferrari_488_gt3',
  String track = 'monza',
  int maxRpm = 8000,
}) {
  final bytes = Uint8List(512);
  // ACC 版本号为 1.8.x，车型 / 赛道 / 红线与 AC 使用相同偏移。
  _setWideString(bytes, 0, '1.8');
  _setWideString(bytes, 30, '1.8.18');
  _setWideString(bytes, 68, carModel);
  _setWideString(bytes, 134, track);
  _setInt32(bytes, 410, maxRpm);
  return bytes;
}

Uint8List _acStaticPage({
  String carModel = 'ks_ferrari_488_gt3',
  String track = 'spa',
  int maxRpm = 7500,
}) {
  final bytes = Uint8List(512);
  // AC 版本号为 1.16.x（旧版 1.7.x），与 ACC 的 1.8.x 区分。
  _setWideString(bytes, 0, '1.7');
  _setWideString(bytes, 30, '1.16.4');
  _setWideString(bytes, 68, carModel);
  _setWideString(bytes, 134, track);
  _setInt32(bytes, 410, maxRpm);
  return bytes;
}

void main() {
  group('物理页解码', () {
    test('ACC 布局按规格偏移读取全部关键字段', () {
      final bytes = Uint8List(512);
      _setInt32(bytes, 0, 1234);
      _setFloat32(bytes, 4, 0.8);
      _setFloat32(bytes, 8, 0.25);
      _setFloat32(bytes, 12, 55.5);
      _setInt32(bytes, 16, 4);
      _setInt32(bytes, 20, 7200);
      _setFloat32(bytes, 24, 0.3);
      _setFloat32(bytes, 28, 180.5);
      _setFloat32(bytes, 44, 1.2);
      _setFloat32(bytes, 48, -0.5);
      _setFloat32(bytes, 52, 2.4);
      _setFloat32(bytes, 364, 0.45);
      final pressures = [26.1, 26.3, 25.9, 26.0];
      final temps = [80.0, 81.5, 79.5, 82.0];
      final wear = [0.1, 0.2, 0.3, 0.4];
      final innerTemps = [70.0, 71.0, 72.0, 73.0];
      final middleTemps = [74.0, 75.0, 76.0, 77.0];
      final outerTemps = [78.0, 79.0, 80.0, 81.0];
      final brakeTemps = [350.0, 360.0, 340.0, 355.0];
      for (var i = 0; i < 4; i++) {
        _setFloat32(bytes, 88 + i * 4, pressures[i]);
        _setFloat32(bytes, 120 + i * 4, wear[i]);
        _setFloat32(bytes, 152 + i * 4, temps[i]);
        _setFloat32(bytes, 368 + i * 4, innerTemps[i]);
        _setFloat32(bytes, 384 + i * 4, middleTemps[i]);
        _setFloat32(bytes, 400 + i * 4, outerTemps[i]);
        _setFloat32(bytes, 348 + i * 4, brakeTemps[i]);
      }

      final packet = _decoder.decodePhysics(bytes);
      expect(packet.packetId, 1234);
      expect(packet.gas, closeTo(0.8, 1e-6));
      expect(packet.brake, closeTo(0.25, 1e-6));
      expect(packet.clutch, closeTo(0.45, 1e-6));
      expect(packet.fuel, closeTo(55.5, 1e-6));
      expect(packet.gear, 4);
      expect(packet.rpms, 7200);
      expect(packet.steerAngle, closeTo(0.3, 1e-6));
      expect(packet.speedKmh, closeTo(180.5, 1e-6));
      expect(packet.gLat, closeTo(1.2, 1e-6));
      expect(packet.gVert, closeTo(-0.5, 1e-6));
      expect(packet.gLon, closeTo(-2.4, 1e-6));
      for (var i = 0; i < 4; i++) {
        expect(packet.wheelPressures[i], closeTo(pressures[i], 1e-4));
        expect(packet.tyreTemps[i], closeTo(temps[i], 1e-4));
        expect(packet.tyreWear[i], closeTo(wear[i], 1e-4));
        expect(packet.tyreInnerTemps[i], closeTo(innerTemps[i], 1e-4));
        expect(packet.tyreMiddleTemps[i], closeTo(middleTemps[i], 1e-4));
        expect(packet.tyreOuterTemps[i], closeTo(outerTemps[i], 1e-4));
        expect(packet.brakeTemps[i], closeTo(brakeTemps[i], 1e-4));
      }
    });

    test('共享内存挡位编码转换为 R / N / 前进挡', () {
      expect(normalizeGear(0), -1);
      expect(normalizeGear(1), 0);
      expect(normalizeGear(2), 1);
      expect(normalizeGear(7), 6);
      expect(normalizeGear(-1), -1);
    });

    test('AC 布局按规格偏移读取刹车温度、离合与胎温', () {
      final bytes = Uint8List(512);
      _setFloat32(bytes, 364, 0.6);
      final innerTemps = [60.0, 61.0, 62.0, 63.0];
      final middleTemps = [64.0, 65.0, 66.0, 67.0];
      final outerTemps = [68.0, 69.0, 70.0, 71.0];
      final brakeTemps = [400.0, 410.0, 420.0, 430.0];
      for (var i = 0; i < 4; i++) {
        _setFloat32(bytes, 348 + i * 4, brakeTemps[i]);
        _setFloat32(bytes, 368 + i * 4, innerTemps[i]);
        _setFloat32(bytes, 384 + i * 4, middleTemps[i]);
        _setFloat32(bytes, 400 + i * 4, outerTemps[i]);
      }
      // AC 的 clutch 偏移在 ACC 布局下属于胎温外/刹车区域，避免误读。
      _setFloat32(bytes, 212, 0.99);

      final packet = _decoder.decodePhysics(
        bytes,
        layout: StaticLayout.ac,
      );
      expect(packet.clutch, closeTo(0.6, 1e-6));
      for (var i = 0; i < 4; i++) {
        expect(packet.tyreInnerTemps[i], closeTo(innerTemps[i], 1e-4));
        expect(packet.tyreMiddleTemps[i], closeTo(middleTemps[i], 1e-4));
        expect(packet.tyreOuterTemps[i], closeTo(outerTemps[i], 1e-4));
        expect(packet.brakeTemps[i], closeTo(brakeTemps[i], 1e-4));
      }
    });

    test('空缓冲与越界缓冲不崩溃', () {
      final empty = _decoder.decodePhysics(Uint8List(0));
      expect(empty.speedKmh, 0);
      expect(empty.clutch, 0);
      expect(empty.wheelPressures, [0, 0, 0, 0]);
      expect(empty.tyreInnerTemps, [0, 0, 0, 0]);
      expect(empty.tyreMiddleTemps, [0, 0, 0, 0]);
      expect(empty.tyreOuterTemps, [0, 0, 0, 0]);
      expect(empty.tyreWear, [0, 0, 0, 0]);
      expect(empty.brakeTemps, [0, 0, 0, 0]);

      final partial = Uint8List(32);
      _setFloat32(partial, 28, 99.5);
      final packet = _decoder.decodePhysics(partial);
      expect(packet.speedKmh, closeTo(99.5, 1e-6));
      expect(packet.gLat, 0);
      expect(packet.tyreTemps[3], 0);
      expect(packet.tyreWear[0], 0);
      expect(packet.brakeTemps[3], 0);

      final shortAc = Uint8List(300);
      final acPacket = _decoder.decodePhysics(
        shortAc,
        layout: StaticLayout.ac,
      );
      expect(acPacket.clutch, 0);
      expect(acPacket.tyreOuterTemps[3], 0);
      expect(acPacket.brakeTemps[0], 0);
    });
  });

  group('图形页解码', () {
    test('圈速、名次、进站、圈数与赛道位置', () {
      final bytes = Uint8List(256);
      _setInt32(bytes, 0, 77);
      _setInt32(bytes, 8, 3);
      _setInt32(bytes, 132, 5);
      _setInt32(bytes, 136, 3);
      _setInt32(bytes, 140, 90123);
      _setInt32(bytes, 144, 91234);
      _setInt32(bytes, 148, 90500);
      _setInt32(bytes, 160, 1);
      _setFloat32(bytes, 248, 0.42);

      final packet = _decoder.decodeGraphics(bytes);
      expect(packet.packetId, 77);
      expect(packet.status, 0);
      expect(packet.session, 3);
      expect(packet.completedLaps, 5);
      expect(packet.position, 3);
      expect(packet.currentLapMs, 90123);
      expect(packet.lastLapMs, 91234);
      expect(packet.bestLapMs, 90500);
      expect(packet.isInPit, 1);
      expect(packet.trackPosition, closeTo(0.42, 1e-6));
    });

    test('赛道位置缓冲不足或非法时为 null', () {
      expect(_decoder.decodeGraphics(Uint8List(248)).trackPosition, isNull);
      expect(_decoder.decodeGraphics(Uint8List(251)).trackPosition, isNull);

      final tooLarge = Uint8List(256);
      _setFloat32(tooLarge, 248, 1.5);
      expect(_decoder.decodeGraphics(tooLarge).trackPosition, isNull);

      final negative = Uint8List(256);
      _setFloat32(negative, 248, -0.2);
      expect(_decoder.decodeGraphics(negative).trackPosition, isNull);
    });

    test('空图形页不崩溃', () {
      final packet = _decoder.decodeGraphics(Uint8List(0));
      expect(packet.session, 0);
      expect(packet.completedLaps, 0);
      expect(packet.position, 0);
      expect(packet.trackPosition, isNull);
      expect(packet.carX, isNull);
      expect(packet.carZ, isNull);
    });

    test('车辆世界坐标从 252/260 读取 carX/carZ', () {
      final bytes = Uint8List(512);
      _setFloat32(bytes, 248, 0.5);
      // y 位于 256，不应被读取。
      _setFloat32(bytes, 256, 9999.0);
      _setFloat32(bytes, 252, 123.25);
      _setFloat32(bytes, 260, -456.5);

      final packet = _decoder.decodeGraphics(bytes);
      expect(packet.trackPosition, closeTo(0.5, 1e-6));
      expect(packet.carX, closeTo(123.25, 1e-4));
      expect(packet.carZ, closeTo(-456.5, 1e-4));
    });

    test('车辆坐标缓冲不足或非法时为 null', () {
      // 264 字节才足够读到 260 偏移的完整 4 字节。
      final short = Uint8List(263);
      _setFloat32(short, 252, 10.0);
      final shortPacket = _decoder.decodeGraphics(short);
      expect(shortPacket.carX, isNull);
      expect(shortPacket.carZ, isNull);

      final nan = Uint8List(512);
      _setFloat32(nan, 252, double.nan);
      _setFloat32(nan, 260, double.infinity);
      final nanPacket = _decoder.decodeGraphics(nan);
      expect(nanPacket.carX, isNull);
      expect(nanPacket.carZ, isNull);

      final zero = Uint8List(512);
      final zeroPacket = _decoder.decodeGraphics(zero);
      expect(zeroPacket.carX, 0);
      expect(zeroPacket.carZ, 0);
    });
  });

  group('比赛类型映射', () {
    test('ACC 映射按 ACC 会话枚举', () {
      expect(sessionLabelOf(1), '练习');
      expect(sessionLabelOf(2), '排位');
      expect(sessionLabelOf(3), '正赛');
      expect(sessionLabelOf(4), '热圈');
      expect(sessionLabelOf(5), '计时赛');
      expect(sessionLabelOf(6), '漂移');
      expect(sessionLabelOf(7), '直线加速');
      expect(sessionLabelOf(8), '未知');
      expect(sessionLabelOf(0), '未知');
      expect(sessionLabelOf(9), '未知');
    });

    test('AC 映射按 AC 会话枚举', () {
      expect(sessionLabelOf(0, isAc: true), '练习');
      expect(sessionLabelOf(1, isAc: true), '排位');
      expect(sessionLabelOf(2, isAc: true), '正赛');
      expect(sessionLabelOf(3, isAc: true), '热圈');
      expect(sessionLabelOf(4, isAc: true), '计时赛');
      expect(sessionLabelOf(5, isAc: true), '漂移');
      expect(sessionLabelOf(6, isAc: true), '直线加速');
      expect(sessionLabelOf(7, isAc: true), '未知');
    });
  });

  group('静态页解码', () {
    test('识别 ACC 布局并解码车型/赛道/红线', () {
      final packet = _decoder.decodeStatic(_accStaticPage());
      expect(packet.layout, StaticLayout.acc);
      expect(packet.game, 'ACC');
      expect(packet.source, 'acc');
      expect(packet.carModel, 'ferrari_488_gt3');
      expect(packet.track, 'monza');
      expect(packet.maxRpm, 8000);
    });

    test('识别 AC 布局并解码车型/赛道/红线', () {
      final packet = _decoder.decodeStatic(_acStaticPage());
      expect(packet.layout, StaticLayout.ac);
      expect(packet.game, 'AC');
      expect(packet.source, 'ac');
      expect(packet.carModel, 'ks_ferrari_488_gt3');
      expect(packet.track, 'spa');
      expect(packet.maxRpm, 7500);
    });

    test('空或过短静态页返回未知布局', () {
      expect(_decoder.decodeStatic(Uint8List(0)).layout, StaticLayout.unknown);
      expect(_decoder.decodeStatic(Uint8List(2)).layout, StaticLayout.unknown);
      expect(_decoder.decodeStatic(Uint8List(0)).game, 'ACC / AC');
    });

    test('宽字符串含不可打印字符时返回 null', () {
      final bytes = _accStaticPage(carModel: 'bad');
      _setWideString(bytes, 68, 'bad');
      ByteData.sublistView(bytes).setUint16(68 + 3 * 2, 0x0001, Endian.little);
      final packet = _decoder.decodeStatic(bytes);
      expect(packet.carModel, isNull);
      expect(packet.track, 'monza');
    });
  });

  group('帧组装', () {
    test('ACC 完整数据生成遥测帧', () {
      final physicsBytes = Uint8List(512);
      _setInt32(physicsBytes, 0, 9);
      _setFloat32(physicsBytes, 4, 0.8);
      _setFloat32(physicsBytes, 8, 0.2);
      _setFloat32(physicsBytes, 12, 55.5);
      _setInt32(physicsBytes, 16, 4);
      _setInt32(physicsBytes, 20, 7200);
      _setFloat32(physicsBytes, 24, 0.3);
      _setFloat32(physicsBytes, 28, 180.5);
      _setFloat32(physicsBytes, 44, 1.2);
      _setFloat32(physicsBytes, 48, -0.5);
      _setFloat32(physicsBytes, 52, 2.4);
      _setFloat32(physicsBytes, 364, 0.35);
      for (var i = 0; i < 4; i++) {
        _setFloat32(physicsBytes, 88 + i * 4, 26.0 + i);
        _setFloat32(physicsBytes, 120 + i * 4, 0.1 * (i + 1));
        _setFloat32(physicsBytes, 152 + i * 4, 80.0 + i);
        _setFloat32(physicsBytes, 368 + i * 4, 70.0 + i);
        _setFloat32(physicsBytes, 384 + i * 4, 75.0 + i);
        _setFloat32(physicsBytes, 400 + i * 4, 85.0 + i);
        _setFloat32(physicsBytes, 348 + i * 4, 350.0 + i);
      }

      final graphicsBytes = Uint8List(512);
      _setInt32(graphicsBytes, 4, 2);
      _setInt32(graphicsBytes, 8, 3);
      _setInt32(graphicsBytes, 132, 5);
      _setInt32(graphicsBytes, 136, 3);
      _setInt32(graphicsBytes, 140, 90000);
      _setInt32(graphicsBytes, 144, 91000);
      _setInt32(graphicsBytes, 148, 90500);
      _setInt32(graphicsBytes, 160, 1);
      _setFloat32(graphicsBytes, 248, 0.27);
      _setFloat32(graphicsBytes, 252, 321.5);
      _setFloat32(graphicsBytes, 260, -654.25);

      final timestamp = DateTime.utc(2026, 12, 4, 10);
      final frame = _decoder.buildFrame(
        physics: _decoder.decodePhysics(physicsBytes),
        graphics: _decoder.decodeGraphics(graphicsBytes),
        staticPage: _decoder.decodeStatic(_accStaticPage()),
        timestamp: timestamp,
      );

      expect(frame.timestamp, timestamp);
      expect(frame.source, 'acc');
      expect(frame.game, 'ACC');
      expect(frame.sessionType, '正赛');
      expect(frame.trackName, 'monza');
      expect(frame.carName, 'ferrari_488_gt3');
      expect(frame.speedKph, closeTo(180.5, 1e-6));
      expect(frame.rpm, 7200);
      expect(frame.maxRpm, 8000);
      // 原始 4 挡（0=R、1=N、2=1 挡）转换为应用内 3 挡。
      expect(frame.gear, 3);
      expect(frame.throttle, closeTo(0.8, 1e-6));
      expect(frame.brake, closeTo(0.2, 1e-6));
      expect(frame.clutch, closeTo(0.35, 1e-6));
      expect(frame.steer, closeTo(0.5, 1e-6));
      expect(frame.gLat, closeTo(1.2, 1e-6));
      expect(frame.gVert, closeTo(-0.5, 1e-6));
      expect(frame.gLon, closeTo(-2.4, 1e-6));
      expect(frame.fuelL, closeTo(55.5, 1e-6));
      expect(frame.tyrePressures, hasLength(4));
      expect(frame.tyreTemps[1], closeTo(81.0, 1e-4));
      expect(frame.tyreInnerTemps[2], closeTo(72.0, 1e-4));
      expect(frame.tyreMiddleTemps[3], closeTo(78.0, 1e-4));
      expect(frame.tyreOuterTemps[0], closeTo(85.0, 1e-4));
      expect(frame.tyreWear[3], closeTo(0.4, 1e-4));
      expect(frame.brakeTemps[2], closeTo(352.0, 1e-4));
      expect(frame.trackPosition, closeTo(0.27, 1e-6));
      expect(frame.carX, closeTo(321.5, 1e-4));
      expect(frame.carZ, closeTo(-654.25, 1e-4));
      expect(frame.lapNumber, 6);
      expect(frame.position, 3);
      expect(frame.currentLapMs, 90000);
      expect(frame.lastLapMs, 91000);
      expect(frame.bestLapMs, 90500);
      expect(frame.inPit, isTrue);
      expect(frame.live, isTrue);
      expect(frame.replay, isFalse);
    });

    test('AC 静态布局传递来源/游戏名并使用 AC 会话映射', () {
      final physicsBytes = Uint8List(512);
      _setFloat32(physicsBytes, 364, 0.5);
      final graphicsBytes = Uint8List(256);
      // AC 会话 3 = 热圈。
      _setInt32(graphicsBytes, 8, 3);
      final frame = _decoder.buildFrame(
        physics: _decoder.decodePhysics(
          physicsBytes,
          layout: StaticLayout.ac,
        ),
        graphics: _decoder.decodeGraphics(graphicsBytes),
        staticPage: _decoder.decodeStatic(_acStaticPage()),
      );
      expect(frame.source, 'ac');
      expect(frame.game, 'AC');
      expect(frame.sessionType, '热圈');
      expect(frame.clutch, closeTo(0.5, 1e-6));
      expect(frame.maxRpm, 7500);
    });

    test('无静态页时游戏为 ACC / AC，赛道车型留空', () {
      final frame = _decoder.buildFrame(
        physics: _decoder.decodePhysics(Uint8List(512)),
        graphics: _decoder.decodeGraphics(Uint8List(256)),
      );
      expect(frame.game, 'ACC / AC');
      expect(frame.trackName, isNull);
      expect(frame.carName, isNull);
      expect(frame.maxRpm, 0);
      expect(frame.speedKph, 0);
    });

    test('INT_MAX 圈速与非法名次转 null', () {
      final graphicsBytes = Uint8List(256);
      _setInt32(graphicsBytes, 132, 2);
      _setInt32(graphicsBytes, 140, 0);
      _setInt32(graphicsBytes, 144, 0x7FFFFFFF);
      _setInt32(graphicsBytes, 148, 0x7FFFFFFF);
      _setInt32(graphicsBytes, 136, 0);

      final frame = _decoder.buildFrame(
        physics: _decoder.decodePhysics(Uint8List(512)),
        graphics: _decoder.decodeGraphics(graphicsBytes),
      );
      expect(frame.currentLapMs, isNull);
      expect(frame.lastLapMs, isNull);
      expect(frame.bestLapMs, isNull);
      expect(frame.position, isNull);
      expect(frame.lapNumber, 3);
    });

    test('转向角超出范围时归一化到 -1..1', () {
      final positiveBytes = Uint8List(512);
      _setFloat32(positiveBytes, 24, 6.0);
      final negativeBytes = Uint8List(512);
      _setFloat32(negativeBytes, 24, -6.0);

      final graphics = _decoder.decodeGraphics(Uint8List(256));
      expect(
        _decoder
            .buildFrame(
              physics: _decoder.decodePhysics(positiveBytes),
              graphics: graphics,
            )
            .steer,
        1,
      );
      expect(
        _decoder
            .buildFrame(
              physics: _decoder.decodePhysics(negativeBytes),
              graphics: graphics,
            )
            .steer,
        -1,
      );
    });

    test('回放状态标记 replay，且不视为实时', () {
      final physicsBytes = Uint8List(512);
      _setInt32(physicsBytes, 0, 7);
      final graphicsBytes = Uint8List(512);
      // 图形页状态 1 = 回放。
      _setInt32(graphicsBytes, 4, 1);
      _setInt32(graphicsBytes, 8, 2);

      final frame = _decoder.buildFrame(
        physics: _decoder.decodePhysics(physicsBytes),
        graphics: _decoder.decodeGraphics(graphicsBytes),
        staticPage: _decoder.decodeStatic(_accStaticPage()),
      );
      expect(frame.replay, isTrue);
      expect(frame.live, isFalse);
    });

    test('实时状态不是 replay', () {
      final graphicsBytes = Uint8List(512);
      _setInt32(graphicsBytes, 4, 2);
      final frame = _decoder.buildFrame(
        physics: _decoder.decodePhysics(Uint8List(512)),
        graphics: _decoder.decodeGraphics(graphicsBytes),
      );
      expect(frame.live, isTrue);
      expect(frame.replay, isFalse);
    });
  });
}
