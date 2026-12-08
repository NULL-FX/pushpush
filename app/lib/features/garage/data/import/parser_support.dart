import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../domain/entities/garage_entities.dart';

/// 文件导入解析器统一接口。
abstract class SessionFileParser {
  String get format;

  /// 根据文件名与内容特征判断是否支持。
  bool supports(String fileName, String content);

  /// 解析文件内容。
  ///
  /// [modifiedAt] 用于缺少时间字段的成绩文件（AC / ACC），
  /// [playerName] 用于在多人成绩中定位玩家，
  /// [gameRoot] 供 AC 读取安装目录中的 `ui_track.json`。
  ImportPreview parse(
    String content,
    String fileName, {
    DateTime? modifiedAt,
    String? playerName,
    String? gameRoot,
  });
}

/// 按 BOM 解码文本：UTF-8 / UTF-16LE / UTF-16BE；无 BOM 时按 UTF-8 容错解码。
String decodeTextBytes(List<int> bytes) {
  if (bytes.length >= 3 &&
      bytes[0] == 0xEF &&
      bytes[1] == 0xBB &&
      bytes[2] == 0xBF) {
    return utf8.decode(bytes.sublist(3), allowMalformed: true);
  }
  if (bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE) {
    return _decodeUtf16(bytes, 2, littleEndian: true);
  }
  if (bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF) {
    return _decodeUtf16(bytes, 2, littleEndian: false);
  }
  // 无 BOM 的 UTF-16LE：ASCII 文本会出现大量 0x00。
  if (bytes.length >= 4 && bytes[1] == 0 && bytes[3] == 0) {
    return _decodeUtf16(bytes, 0, littleEndian: true);
  }
  return utf8.decode(bytes, allowMalformed: true);
}

String _decodeUtf16(
  List<int> bytes,
  int offset, {
  required bool littleEndian,
}) {
  final units = <int>[];
  for (var i = offset; i + 1 < bytes.length; i += 2) {
    units.add(
      littleEndian ? bytes[i] | (bytes[i + 1] << 8) : (bytes[i] << 8) | bytes[i + 1],
    );
  }
  return String.fromCharCodes(units);
}

/// 宽松比较玩家名：忽略大小写、空白、标点与 `#123` 后缀，
/// 支持「全名 = 名 + 姓」以及仅首名匹配。
bool looseNameMatch(String? a, String? b) {
  final left = _nameTokens(a);
  final right = _nameTokens(b);
  if (left.isEmpty || right.isEmpty) return false;
  final leftJoined = left.join(' ');
  final rightJoined = right.join(' ');
  if (leftJoined == rightJoined) return true;
  if (left.length == 1 || right.length == 1) {
    final single = left.length == 1 ? leftJoined : rightJoined;
    final multi = left.length == 1 ? rightJoined : leftJoined;
    return single.length >= 2 && multi.contains(single);
  }
  if (left.first == right.first && left.last == right.last) return true;
  if (left.first == right.first && left.last[0] == right.last[0]) return true;
  return false;
}

List<String> _nameTokens(String? value) {
  if (value == null) return const [];
  final cleaned = value
      .toLowerCase()
      .replaceAll(RegExp(r'#\d+'), ' ')
      .replaceAll(RegExp(r'[^a-z0-9\u4e00-\u9fff]+'), ' ')
      .trim();
  if (cleaned.isEmpty) return const [];
  return cleaned.split(RegExp(r'\s+')).where((item) => item.isNotEmpty).toList();
}

/// AC 车型 ID 美化：`cadillac_formula1_mac_26` → `Cadillac Formula1 Mac 26`。
String prettyAcCarName(String raw) {
  var name = raw
      .replaceFirst(RegExp(r'^(ks|ac|rss|urd|bmw)_'), '')
      .replaceAll('_', ' ')
      .trim();
  if (name.isEmpty) return raw;
  name = name
      .split(RegExp(r'\s+'))
      .map((word) => word.isEmpty ? word : word[0].toUpperCase() + word.substring(1))
      .join(' ');
  return name;
}

/// 去重键：来源 + 文件内容 + 文件内序号。
String computeFileHash({
  required String source,
  required String content,
  required int index,
}) {
  return sha256.convert(utf8.encode('$source|$index|$content')).toString();
}

/// 把各种时间表示统一成毫秒；无法识别返回 null。
int? parseTimeToMs(Object? value) {
  if (value == null) return null;
  if (value is int) return value > 0 ? value : null;
  if (value is double) {
    if (value <= 0) return null;
    return value >= 10000 ? value.round() : (value * 1000).round();
  }
  if (value is List) {
    // ACC 风格 [h, m, s, ms]
    final numbers = value.map((item) => num.tryParse(item.toString())).toList();
    if (numbers.any((item) => item == null)) return null;
    final parts = numbers.map((item) => item!.toDouble()).toList();
    double total = 0;
    for (final part in parts) {
      total = total * 60 + part;
    }
    return (total * 1000).round();
  }
  if (value is String) {
    final text = value.trim().replaceAll(',', '.');
    if (text.isEmpty) return null;
    // rFactor 未完成圈：`--.----`。
    if (text.contains('-') && !text.startsWith('-')) return null;
    if (text.contains(':')) {
      final parts = text.split(':');
      if (parts.length != 2 && parts.length != 3) return null;
      var total = 0.0;
      for (final part in parts) {
        final number = double.tryParse(part);
        if (number == null) return null;
        total = total * 60 + number;
      }
      final ms = (total * 1000).round();
      return ms > 0 ? ms : null;
    }
    final number = double.tryParse(text);
    if (number == null || number <= 0) return null;
    return number >= 10000 ? number.round() : (number * 1000).round();
  }
  return null;
}

/// 从任意对象里取第一个非空字段。
Object? firstValue(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value != null && value.toString().trim().isNotEmpty) return value;
  }
  return null;
}

/// 名称字段既可能是字符串，也可能是 {name: ...} 对象。
String? readName(Object? value) {
  if (value == null) return null;
  if (value is String) return value.trim().isEmpty ? null : value.trim();
  if (value is Map) {
    final name = value['name'] ?? value['Name'] ?? value['displayName'];
    return readName(name);
  }
  return null;
}
