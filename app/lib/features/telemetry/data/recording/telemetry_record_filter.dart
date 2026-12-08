import 'telemetry_record_store.dart';

/// 历史遥测录制的筛选条件：游戏、赛道、车型与场次类型。
///
/// 所有条件为空时视为未筛选；比较时忽略首尾空格与大小写。
class TelemetryRecordFilter {
  const TelemetryRecordFilter({
    this.game,
    this.trackName,
    this.carName,
    this.sessionType,
  });

  final String? game;
  final String? trackName;
  final String? carName;
  final String? sessionType;

  bool get isActive =>
      _norm(game) != null ||
      _norm(trackName) != null ||
      _norm(carName) != null ||
      _norm(sessionType) != null;

  bool matches(TelemetryRecordInfo info) {
    return _match(game, info.game) &&
        _match(trackName, info.trackName) &&
        _match(carName, info.carName) &&
        _match(sessionType, info.sessionType);
  }

  TelemetryRecordFilter copyWith({
    String? game,
    String? trackName,
    String? carName,
    String? sessionType,
    bool clearGame = false,
    bool clearTrack = false,
    bool clearCar = false,
    bool clearSession = false,
  }) {
    return TelemetryRecordFilter(
      game: clearGame ? null : (game ?? this.game),
      trackName: clearTrack ? null : (trackName ?? this.trackName),
      carName: clearCar ? null : (carName ?? this.carName),
      sessionType: clearSession ? null : (sessionType ?? this.sessionType),
    );
  }

  static bool _match(String? expected, String? actual) {
    final target = _norm(expected);
    if (target == null) return true;
    return target == _norm(actual);
  }

  static String? _norm(String? value) {
    final text = value?.trim().toLowerCase();
    return text == null || text.isEmpty ? null : text;
  }
}
