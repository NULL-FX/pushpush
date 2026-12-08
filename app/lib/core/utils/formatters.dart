import 'package:intl/intl.dart';

/// 缺失值统一占位符。
const String kMissing = '—';

String _two(int value) => value.toString().padLeft(2, '0');

String _three(int value) => value.toString().padLeft(3, '0');

/// 本地时间展示：MM月dd日 HH:mm，跨年补年份。
String fmtDateTime(DateTime? utc, {DateTime? now}) {
  if (utc == null) return kMissing;
  final local = utc.toLocal();
  final reference = (now ?? DateTime.now()).toLocal();
  if (local.year != reference.year) {
    return DateFormat('yyyy年MM月dd日 HH:mm').format(local);
  }
  return DateFormat('MM月dd日 HH:mm').format(local);
}

/// 日期区间：同一天只显示一次时间前缀。
String fmtDateRange(DateTime? start, DateTime? end, {DateTime? now}) {
  if (start == null && end == null) return kMissing;
  if (start == null) return '至 ${fmtDateTime(end, now: now)}';
  if (end == null) return fmtDateTime(start, now: now);
  final s = start.toLocal();
  final e = end.toLocal();
  if (s.year == e.year && s.month == e.month && s.day == e.day) {
    return '${fmtDateTime(start, now: now)} - ${DateFormat('HH:mm').format(e)}';
  }
  return '${fmtDateTime(start, now: now)} - ${fmtDateTime(end, now: now)}';
}

/// 圈速：m:ss.SSS
String fmtLap(int? ms) {
  if (ms == null || ms <= 0) return kMissing;
  final minutes = ms ~/ 60000;
  final seconds = (ms % 60000) ~/ 1000;
  return '$minutes:${_two(seconds)}.${_three(ms % 1000)}';
}

/// 比赛总时长：h:mm:ss.SSS
String fmtRaceDuration(int? ms) {
  if (ms == null || ms <= 0) return kMissing;
  final hours = ms ~/ 3600000;
  final minutes = (ms % 3600000) ~/ 60000;
  final seconds = (ms % 60000) ~/ 1000;
  return '$hours:${_two(minutes)}:${_two(seconds)}.${_three(ms % 1000)}';
}

/// 差距：+x.xxx，领先者显示 —。
String fmtGap(int? ms) {
  if (ms == null || ms <= 0) return kMissing;
  return '+${(ms / 1000).toStringAsFixed(3)}';
}

String fmtInt(int? value) => value == null ? kMissing : '$value';

String fmtLapCount(int? value) => value == null || value <= 0 ? kMissing : '$value';

String fmtPosition(int? value) => value == null || value <= 0 ? kMissing : '$value';

String fmtPoints(double? value) {
  if (value == null) return kMissing;
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(1);
}

String fmtDistanceKm(double? km) => km == null ? kMissing : km.toStringAsFixed(3);

String fmtFuel(double? liters) => liters == null ? kMissing : liters.toStringAsFixed(1);

String fmtTemp(double? celsius) => celsius == null ? kMissing : celsius.round().toString();

/// 分段时间：s.SSS（不足 1 分钟）或 m:ss.SSS。
String fmtSector(int? ms) {
  if (ms == null || ms <= 0) return kMissing;
  if (ms < 60000) return (ms / 1000).toStringAsFixed(3);
  return fmtLap(ms);
}

/// 速度：xxx.x km/h。
String fmtSpeed(double? kph) {
  if (kph == null || kph <= 0) return kMissing;
  return '${kph.toStringAsFixed(1)} km/h';
}

/// 赛道长度：1.234 km。
String fmtTrackLength(int? meters) {
  if (meters == null || meters <= 0) return kMissing;
  return '${(meters / 1000).toStringAsFixed(3)} km';
}

/// 赛道落差：12.8 m（整数时不带小数）。
String fmtElevation(double? meters) {
  if (meters == null || meters <= 0) return kMissing;
  final value = meters % 1 == 0 ? meters.toStringAsFixed(0) : meters.toStringAsFixed(1);
  return '$value m';
}

/// 倒计时：D天 HH:mm:ss 或 HH:mm:ss。
String fmtCountdown(Duration duration) {
  if (duration.isNegative) return '00:00:00';
  final days = duration.inDays;
  final hours = duration.inHours % 24;
  final minutes = duration.inMinutes % 60;
  final seconds = duration.inSeconds % 60;
  final clock = '${_two(hours)}:${_two(minutes)}:${_two(seconds)}';
  return days > 0 ? '$days天 $clock' : clock;
}

/// 解析 UTC 时间，非法值返回 null。
DateTime? parseUtc(Object? value) {
  if (value is! String || value.trim().isEmpty) return null;
  return DateTime.tryParse(value.trim())?.toUtc();
}

String toUtcIso(DateTime dateTime) => dateTime.toUtc().toIso8601String();

/// 把 1:48.432 / 108432 / 108.432 统一成毫秒。
int? parseLapInput(String raw) {
  final text = raw.trim().replaceAll(',', '.');
  if (text.isEmpty) return null;
  if (text.contains(':')) {
    final parts = text.split(':');
    if (parts.length != 2 && parts.length != 3) return null;
    var total = 0.0;
    for (final part in parts) {
      final value = double.tryParse(part);
      if (value == null) return null;
      total = total * 60 + value;
    }
    final ms = (total * 1000).round();
    return ms > 0 ? ms : null;
  }
  final asNumber = double.tryParse(text);
  if (asNumber == null || asNumber <= 0) return null;
  // 大于 10000 视为毫秒，否则视为秒。
  return asNumber >= 10000 ? asNumber.round() : (asNumber * 1000).round();
}
