import 'dart:typed_data';

import '../../domain/entities/telemetry_frame.dart';

/// 静态页布局。
enum StaticLayout { unknown, acc, ac }

/// 物理页解码结果（`Local\acpmf_physics`）。
class PhysicsPacket {
  const PhysicsPacket({
    this.packetId = 0,
    this.gas = 0,
    this.brake = 0,
    this.clutch = 0,
    this.fuel = 0,
    this.gear = 0,
    this.rpms = 0,
    this.steerAngle = 0,
    this.speedKmh = 0,
    this.gLat = 0,
    this.gVert = 0,
    this.gLon = 0,
    this.wheelPressures = const <double>[0, 0, 0, 0],
    this.tyreTemps = const <double>[0, 0, 0, 0],
    this.tyreInnerTemps = const <double>[0, 0, 0, 0],
    this.tyreMiddleTemps = const <double>[0, 0, 0, 0],
    this.tyreOuterTemps = const <double>[0, 0, 0, 0],
    this.tyreWear = const <double>[0, 0, 0, 0],
    this.brakeTemps = const <double>[0, 0, 0, 0],
  });

  final int packetId;
  final double gas;
  final double brake;

  /// 离合器踏板行程，范围 0..1。
  final double clutch;
  final double fuel;
  final int gear;
  final int rpms;
  final double steerAngle;
  final double speedKmh;

  /// accG[0]，横向 G。
  final double gLat;

  /// accG[1]，垂直 G。
  final double gVert;

  /// accG[2]，纵向 G。
  final double gLon;

  /// 四轮胎压（psi）。
  final List<double> wheelPressures;

  /// 四轮胎芯温度（℃）。
  final List<double> tyreTemps;

  /// 四轮轮胎内侧温度（℃）。
  final List<double> tyreInnerTemps;

  /// 四轮轮胎中部温度（℃）。
  final List<double> tyreMiddleTemps;

  /// 四轮轮胎外侧温度（℃）。
  final List<double> tyreOuterTemps;

  /// 四轮轮胎磨损，0=新胎，1=完全磨损。
  final List<double> tyreWear;

  /// 四轮刹车温度（℃）。
  final List<double> brakeTemps;
}

/// 图形页解码结果（`Local\acpmf_graphics`）。
class GraphicsPacket {
  const GraphicsPacket({
    this.packetId = 0,
    this.status = 0,
    this.session = 0,
    this.completedLaps = 0,
    this.position = 0,
    this.currentLapMs = 0,
    this.lastLapMs = 0,
    this.bestLapMs = 0,
    this.isInPit = 0,
    this.trackPosition,
    this.carX,
    this.carZ,
  });

  final int packetId;

  /// 实例状态：0=关闭，1=回放，2=实时，3=暂停。
  final int status;
  final int session;
  final int completedLaps;
  final int position;
  final int currentLapMs;
  final int lastLapMs;
  final int bestLapMs;
  final int isInPit;

  /// 赛道位置（圈进度 0..1），越界或非法为 null。
  final double? trackPosition;

  /// 车辆世界坐标 X（米），缓冲不足或非法为 null。
  final double? carX;

  /// 车辆世界坐标 Z（米），缓冲不足或非法为 null。
  final double? carZ;
}

/// 静态页解码结果（`Local\acpmf_static`）。
class StaticPacket {
  const StaticPacket({
    this.layout = StaticLayout.unknown,
    this.carModel,
    this.track,
    this.maxRpm = 0,
  });

  final StaticLayout layout;
  final String? carModel;
  final String? track;
  final int maxRpm;

  /// 游戏名称：ACC / AC / ACC / AC（无法识别布局时）。
  String get game {
    switch (layout) {
      case StaticLayout.acc:
        return 'ACC';
      case StaticLayout.ac:
        return 'AC';
      case StaticLayout.unknown:
        return 'ACC / AC';
    }
  }

  /// 数据来源标识。
  String get source => layout == StaticLayout.ac ? 'ac' : 'acc';
}

/// ACC / AC 共享内存字节解码器。
///
/// 只做纯字节处理，不依赖任何平台 API，便于用合成缓冲做单元测试。
class AccSharedMemoryDecoder {
  const AccSharedMemoryDecoder();

  /// 解码物理页，按 [layout] 选择 ACC / AC 的物理布局，越界字段按 0 处理。
  PhysicsPacket decodePhysics(
    Uint8List bytes, {
    StaticLayout layout = StaticLayout.acc,
  }) {
    final data = ByteData.sublistView(bytes);
    // AC 与 ACC 的物理页前 416 字节结构一致：刹车温度 348、离合 364、
    // 胎内/中/外温 368/384/400。旧代码误用了 ACC 专属偏移，会读到
    // 车身姿态与速度向量，导致轮胎温度和刹车温度是垃圾值。
    return PhysicsPacket(
      packetId: _readInt32(data, 0),
      gas: _readFloat32(data, 4),
      brake: _readFloat32(data, 8),
      clutch: _readFloat32(data, 364),
      fuel: _readFloat32(data, 12),
      gear: _readInt32(data, 16),
      rpms: _readInt32(data, 20),
      steerAngle: _readFloat32(data, 24),
      speedKmh: _readFloat32(data, 28),
      gLat: _readFloat32(data, 44),
      gVert: _readFloat32(data, 48),
      // 共享内存的纵向 G 以制动为正，取反后统一为“加速为正、制动为负”。
      gLon: -_readFloat32(data, 52),
      wheelPressures: _readFloat32List(data, const [88, 92, 96, 100]),
      tyreTemps: _readFloat32List(data, const [152, 156, 160, 164]),
      tyreInnerTemps: _readFloat32List(data, const [368, 372, 376, 380]),
      tyreMiddleTemps: _readFloat32List(data, const [384, 388, 392, 396]),
      tyreOuterTemps: _readFloat32List(data, const [400, 404, 408, 412]),
      tyreWear: _readFloat32List(data, const [120, 124, 128, 132]),
      brakeTemps: _readFloat32List(data, const [348, 352, 356, 360]),
    );
  }

  /// 解码图形页，越界字段按 0 处理；赛道位置与车辆坐标为 null。
  GraphicsPacket decodeGraphics(Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    final carCoordinates = _readCarCoordinates(data);
    return GraphicsPacket(
      packetId: _readInt32(data, 0),
      status: _readInt32(data, 4),
      session: _readInt32(data, 8),
      completedLaps: _readInt32(data, 132),
      position: _readInt32(data, 136),
      currentLapMs: _readInt32(data, 140),
      lastLapMs: _readInt32(data, 144),
      bestLapMs: _readInt32(data, 148),
      isInPit: _readInt32(data, 160),
      trackPosition: _readTrackPosition(data),
      carX: carCoordinates.$1,
      carZ: carCoordinates.$2,
    );
  }

  /// 解码静态页。
  ///
  /// AC 与 ACC 的静态页前段结构相同（车名偏移 68、赛道 134、最大转速 410），
  /// 两者的区别只在版本号：ACC 为 1.8.x / 1.9.x，AC 为 1.7.x / 1.16.x。
  /// 旧逻辑把偏移 0 的宽字符按 int32 读取，版本号 "1.7" 恰好落在阈值内，
  /// 会把 AC 误判为 ACC，进而读到错误的物理页偏移。
  StaticPacket decodeStatic(Uint8List bytes) {
    if (bytes.length < 68) {
      return const StaticPacket();
    }
    final data = ByteData.sublistView(bytes);
    final smVersion = _readWideString(bytes, 0, maxChars: 15);
    final acVersion = _readWideString(bytes, 30, maxChars: 15);
    final layout =
        _layoutFromVersion(acVersion) ??
        _layoutFromVersion(smVersion) ??
        StaticLayout.unknown;
    final maxRpm = _readInt32(data, 410);
    return StaticPacket(
      layout: layout,
      carModel: _readWideString(bytes, 68, maxChars: 33),
      track: _readWideString(bytes, 134, maxChars: 33),
      maxRpm: maxRpm >= 500 && maxRpm <= 30000 ? maxRpm : 0,
    );
  }

  /// 合并三页数据生成遥测帧。
  TelemetryFrame buildFrame({
    required PhysicsPacket physics,
    required GraphicsPacket graphics,
    StaticPacket? staticPage,
    DateTime? timestamp,
  }) {
    final page = staticPage;
    return TelemetryFrame(
      timestamp: timestamp ?? DateTime.now(),
      source: page?.source ?? 'acc',
      game: page?.game ?? 'ACC / AC',
      trackName: page?.track,
      carName: page?.carModel,
      sessionType: sessionLabelOf(
        graphics.session,
        isAc: page?.layout == StaticLayout.ac,
      ),
      live: graphics.status == 2,
      replay: graphics.status == 1,
      speedKph: physics.speedKmh,
      rpm: physics.rpms,
      maxRpm: page?.maxRpm ?? 0,
      gear: normalizeGear(physics.gear),
      throttle: physics.gas,
      brake: physics.brake,
      clutch: physics.clutch,
      steer: (physics.steerAngle / 0.6).clamp(-1.0, 1.0).toDouble(),
      gLat: physics.gLat,
      gLon: physics.gLon,
      gVert: physics.gVert,
      fuelL: physics.fuel,
      tyrePressures: List<double>.of(physics.wheelPressures),
      tyreTemps: List<double>.of(physics.tyreTemps),
      tyreInnerTemps: List<double>.of(physics.tyreInnerTemps),
      tyreMiddleTemps: List<double>.of(physics.tyreMiddleTemps),
      tyreOuterTemps: List<double>.of(physics.tyreOuterTemps),
      tyreWear: List<double>.of(physics.tyreWear),
      brakeTemps: List<double>.of(physics.brakeTemps),
      trackPosition: graphics.trackPosition,
      carX: graphics.carX,
      carZ: graphics.carZ,
      lapNumber: graphics.completedLaps >= 0
          ? graphics.completedLaps + 1
          : null,
      position: graphics.position > 0 ? graphics.position : null,
      currentLapMs: _validLapMs(graphics.currentLapMs),
      lastLapMs: _validLapMs(graphics.lastLapMs),
      bestLapMs: _validLapMs(graphics.bestLapMs),
      inPit: graphics.isInPit != 0,
    );
  }
}

/// 共享内存原始挡位转应用内语义：-1 = R，0 = N，1 起为前进挡。
///
/// ACC / AC 的 `physics.gear` 以 0=R、1=N、2=1 挡编码，
/// 直接显示会出现“倒挡显示 N、空挡显示 1”的错位。
int normalizeGear(int raw) {
  if (raw <= 0) return -1;
  return raw - 1;
}

/// 比赛类型枚举转中文标签。
///
/// 默认使用 ACC 映射；[isAc] 为 true 时使用 AC 映射。
String sessionLabelOf(int session, {bool isAc = false}) {
  if (isAc) {
    switch (session) {
      case 0:
        return '练习';
      case 1:
        return '排位';
      case 2:
        return '正赛';
      case 3:
        return '热圈';
      case 4:
        return '计时赛';
      case 5:
        return '漂移';
      case 6:
        return '直线加速';
      default:
        return '未知';
    }
  }
  switch (session) {
    case 1:
      return '练习';
    case 2:
      return '排位';
    case 3:
      return '正赛';
    case 4:
      return '热圈';
    case 5:
      return '计时赛';
    case 6:
      return '漂移';
    case 7:
      return '直线加速';
    default:
      return '未知';
  }
}

/// 从版本号判断游戏：1.8 / 1.9 为 ACC，其余 1.x 为 AC。
///
/// 版本号不可解析时返回 null，由调用方标记为未知，避免错误录制。
StaticLayout? _layoutFromVersion(String? version) {
  if (version == null) return null;
  final match = RegExp(r'^\s*(\d+)\.(\d+)').firstMatch(version);
  if (match == null) return null;
  final major = int.tryParse(match.group(1) ?? '');
  final minor = int.tryParse(match.group(2) ?? '');
  if (major != 1 || minor == null) return null;
  if (minor == 8 || minor == 9) return StaticLayout.acc;
  if (minor == 7 || minor >= 10) return StaticLayout.ac;
  return null;
}

const int _intMax = 0x7FFFFFFF;

/// 圈速无效（INT_MAX 或 <= 0）返回 null。
int? _validLapMs(int value) {
  if (value <= 0 || value == _intMax) return null;
  return value;
}

int _readInt32(ByteData data, int offset) {
  if (offset < 0 || offset + 4 > data.lengthInBytes) return 0;
  return data.getInt32(offset, Endian.little);
}

double _readFloat32(ByteData data, int offset) {
  if (offset < 0 || offset + 4 > data.lengthInBytes) return 0;
  return data.getFloat32(offset, Endian.little);
}

List<double> _readFloat32List(ByteData data, List<int> offsets) {
  return <double>[for (final offset in offsets) _readFloat32(data, offset)];
}

/// 图形页赛道位置：偏移 248 的 float32，仅当缓冲足够且值在 0..1 时有效。
double? _readTrackPosition(ByteData data) {
  if (data.lengthInBytes < 252) return null;
  final value = data.getFloat32(248, Endian.little);
  if (value.isNaN || value < 0 || value > 1) return null;
  return value;
}

/// 图形页车辆世界坐标：(carX, carZ)，缓冲不足或数值非法时对应项为 null。
///
/// carCoordinates[0] 位于偏移 252，carCoordinates[2] 位于偏移 260（跳过 y）。
(double?, double?) _readCarCoordinates(ByteData data) {
  // 需要读到偏移 260 的 4 字节，至少 264 字节。
  if (data.lengthInBytes < 264) return (null, null);
  final x = data.getFloat32(252, Endian.little);
  final z = data.getFloat32(260, Endian.little);
  return (x.isFinite ? x : null, z.isFinite ? z : null);
}

/// 逐 uint16 读取宽字符串，最多 [maxChars] 个字符。
///
/// 空串或包含不可打印字符时返回 null。
String? _readWideString(Uint8List bytes, int offset, {int maxChars = 64}) {
  final data = ByteData.sublistView(bytes);
  final buffer = StringBuffer();
  for (var i = 0; i < maxChars; i++) {
    final charOffset = offset + i * 2;
    if (charOffset < 0 || charOffset + 2 > bytes.length) break;
    final unit = data.getUint16(charOffset, Endian.little);
    if (unit == 0) break;
    if (_isNonPrintable(unit)) return null;
    buffer.writeCharCode(unit);
  }
  final text = buffer.toString().trim();
  return text.isEmpty ? null : text;
}

bool _isNonPrintable(int unit) {
  if (unit < 0x20) return true;
  if (unit >= 0x7F && unit <= 0x9F) return true;
  return unit == 0xFFFD;
}
