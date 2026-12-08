/// 一帧实时遥测采样数据。
class TelemetryFrame {
  const TelemetryFrame({
    required this.timestamp,
    this.source = 'acc',
    this.game,
    this.trackName,
    this.carName,
    this.sessionType,
    this.speedKph = 0,
    this.rpm = 0,
    this.maxRpm = 0,
    this.gear = 0,
    this.throttle = 0,
    this.brake = 0,
    this.clutch = 0,
    this.steer = 0,
    this.gLat = 0,
    this.gLon = 0,
    this.gVert = 0,
    this.fuelL = 0,
    this.tyrePressures = const <double>[0, 0, 0, 0],
    this.tyreTemps = const <double>[0, 0, 0, 0],
    this.tyreInnerTemps = const <double>[0, 0, 0, 0],
    this.tyreMiddleTemps = const <double>[0, 0, 0, 0],
    this.tyreOuterTemps = const <double>[0, 0, 0, 0],
    this.tyreWear = const <double>[0, 0, 0, 0],
    this.brakeTemps = const <double>[0, 0, 0, 0],
    this.trackPosition,
    this.carX,
    this.carZ,
    this.lapNumber,
    this.position,
    this.currentLapMs,
    this.lastLapMs,
    this.bestLapMs,
    this.inPit = false,
    this.live = false,
    this.replay = false,
  });

  /// 采样时间。
  final DateTime timestamp;

  /// 数据来源：'acc' | 'ac'。
  final String source;

  /// 游戏名称：'ACC' | 'AC' | 'ACC / AC'。
  final String? game;
  final String? trackName;
  final String? carName;

  /// 比赛类型的中文标签。
  final String? sessionType;
  final double speedKph;
  final int rpm;

  /// 红线转速；0 表示未知。
  final int maxRpm;

  /// 挡位：-1=R，0=N，1 起为前进挡（已从共享内存原始编码转换）。
  final int gear;
  final double throttle;
  final double brake;

  /// 离合器踏板行程，范围 0..1。
  final double clutch;

  /// 归一化转向，范围 -1..1。
  final double steer;
  final double gLat;
  final double gLon;
  final double gVert;
  final double fuelL;

  /// 四轮胎压（psi）。
  final List<double> tyrePressures;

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

  /// 赛道位置（圈进度 0..1），未知为 null。
  final double? trackPosition;

  /// 车辆世界坐标 X（米），用于实时轨迹绘制；未知为 null。
  final double? carX;

  /// 车辆世界坐标 Z（米），用于实时轨迹绘制；未知为 null。
  final double? carZ;

  /// 当前圈（从 1 开始）。
  final int? lapNumber;
  final int? position;
  final int? currentLapMs;
  final int? lastLapMs;
  final int? bestLapMs;
  final bool inPit;

  /// 图形页状态是否为实时（2）；菜单、回放与暂停为 false。
  final bool live;

  /// 图形页状态是否为回放（1）；此时画面可能是其他玩家的车。
  final bool replay;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'timestamp': timestamp.toIso8601String(),
      'source': source,
      'game': game,
      'trackName': trackName,
      'carName': carName,
      'sessionType': sessionType,
      'speedKph': speedKph,
      'rpm': rpm,
      'maxRpm': maxRpm,
      'gear': gear,
      'throttle': throttle,
      'brake': brake,
      'clutch': clutch,
      'steer': steer,
      'gLat': gLat,
      'gLon': gLon,
      'gVert': gVert,
      'fuelL': fuelL,
      'tyrePressures': tyrePressures,
      'tyreTemps': tyreTemps,
      'tyreInnerTemps': tyreInnerTemps,
      'tyreMiddleTemps': tyreMiddleTemps,
      'tyreOuterTemps': tyreOuterTemps,
      'tyreWear': tyreWear,
      'brakeTemps': brakeTemps,
      'trackPosition': trackPosition,
      'carX': carX,
      'carZ': carZ,
      'lapNumber': lapNumber,
      'position': position,
      'currentLapMs': currentLapMs,
      'lastLapMs': lastLapMs,
      'bestLapMs': bestLapMs,
      'inPit': inPit,
      'live': live,
      'replay': replay,
    };
  }

  factory TelemetryFrame.fromJson(Map<String, dynamic> json) {
    return TelemetryFrame(
      timestamp:
          DateTime.tryParse(_string(json['timestamp']) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      source: _string(json['source']) ?? 'acc',
      game: _string(json['game']),
      trackName: _string(json['trackName']),
      carName: _string(json['carName']),
      sessionType: _string(json['sessionType']),
      speedKph: _double(json['speedKph']),
      rpm: _int(json['rpm']) ?? 0,
      maxRpm: _int(json['maxRpm']) ?? 0,
      gear: _int(json['gear']) ?? 0,
      throttle: _double(json['throttle']),
      brake: _double(json['brake']),
      clutch: _double(json['clutch']),
      steer: _double(json['steer']),
      gLat: _double(json['gLat']),
      gLon: _double(json['gLon']),
      gVert: _double(json['gVert']),
      fuelL: _double(json['fuelL']),
      tyrePressures: _fixedList(json['tyrePressures']),
      tyreTemps: _fixedList(json['tyreTemps']),
      tyreInnerTemps: _fixedList(json['tyreInnerTemps']),
      tyreMiddleTemps: _fixedList(json['tyreMiddleTemps']),
      tyreOuterTemps: _fixedList(json['tyreOuterTemps']),
      tyreWear: _fixedList(json['tyreWear']),
      brakeTemps: _fixedList(json['brakeTemps']),
      trackPosition: _nullableDouble(json['trackPosition']),
      carX: _finiteNullableDouble(json['carX']),
      carZ: _finiteNullableDouble(json['carZ']),
      lapNumber: _int(json['lapNumber']),
      position: _int(json['position']),
      currentLapMs: _int(json['currentLapMs']),
      lastLapMs: _int(json['lastLapMs']),
      bestLapMs: _int(json['bestLapMs']),
      inPit: json['inPit'] == true,
      live: json['live'] == true,
      replay: json['replay'] == true,
    );
  }
}

/// 四轮列表固定为 4 项，缺失或非法值补 0。
List<double> _fixedList(Object? value) {
  final result = <double>[0, 0, 0, 0];
  if (value is List) {
    for (var i = 0; i < 4 && i < value.length; i++) {
      result[i] = _double(value[i]);
    }
  }
  return result;
}

int? _int(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

double _double(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

double? _nullableDouble(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

/// 仅接受有限数值，否则为 null。
double? _finiteNullableDouble(Object? value) {
  final parsed = _nullableDouble(value);
  if (parsed == null || !parsed.isFinite) return null;
  return parsed;
}

String? _string(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}
