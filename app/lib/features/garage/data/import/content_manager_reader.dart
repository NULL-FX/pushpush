import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import '../../domain/entities/garage_entities.dart';
import 'local_game_scanner.dart';
import 'parser_support.dart';

/// 读取 Content Manager 的 `Progress/Profile (Sessions).data`。
///
/// CM 会为每一场 AC 记录一条 JSON（含 `CarId`、`TrackId`、`StartedAt`、
/// `Distance`、`MaxSpeed` 等），这是 AC 本地最完整的里程来源：
/// 游戏自身的 `out/race_out.json` 只保留最后一场，旧版历史录制也会定期清理。
class ContentManagerReader {
  ContentManagerReader({this.dataFilePath});

  /// 指定 profile 文件；为空时使用默认的 `%LOCALAPPDATA%` 路径。
  final String? dataFilePath;

  static String? defaultDataFile() {
    if (!Platform.isWindows) return null;
    final local = Platform.environment['LOCALAPPDATA'];
    if (local == null || local.trim().isEmpty) return null;
    return '$local\\AcTools Content Manager\\Progress\\Profile (Sessions).data';
  }

  Future<List<GameSessionDraft>> readDrafts() async {
    final path = dataFilePath ?? defaultDataFile();
    if (path == null) return const [];
    final file = File(path);
    try {
      if (!await file.exists()) return const [];
      // 与本地成绩扫描保持一致：超过 40MB 的文件直接跳过，避免一次性读爆内存。
      if (await file.length() > 40 * 1024 * 1024) return const [];
      return parse(await file.readAsString(), sourceFile: path);
    } catch (_) {
      return const [];
    }
  }

  /// 解析 JSON Lines 内容（便于单元测试）。
  static List<GameSessionDraft> parse(
    String content, {
    String? sourceFile,
  }) {
    final drafts = <GameSessionDraft>[];
    final seen = <String>{};
    for (final line in const LineSplitter().convert(content)) {
      final text = line.trim();
      if (!text.startsWith('{')) continue;
      Map<String, dynamic> json;
      try {
        json = Map<String, dynamic>.from(jsonDecode(text) as Map);
      } catch (_) {
        continue;
      }

      final trackId = (json['TrackId'] ?? '').toString().trim();
      final carId = (json['CarId'] ?? '').toString().trim();
      final distance = _asDouble(json['Distance']);
      final startedAt = DateTime.tryParse((json['StartedAt'] ?? '').toString());
      if (trackId.isEmpty ||
          carId.isEmpty ||
          distance == null ||
          distance <= 0 ||
          startedAt == null) {
        continue;
      }
      if (startedAt.isAfter(DateTime.now().add(const Duration(minutes: 5)))) {
        continue;
      }

      final hash = sha256
          .convert(
            utf8.encode(
              'ac_cm|$carId|$trackId|${startedAt.toUtc().toIso8601String()}|${distance.round()}',
            ),
          )
          .toString();
      if (!seen.add(hash)) continue;

      final lengthKm = LocalGameScanner.trackLengthKmOf(trackId);
      final trackLengthM = lengthKm == null ? null : lengthKm * 1000;
      // CM 只记录里程不记录圈数，按赛道长度反推一个近似圈数用于展示。
      final lapCount = (trackLengthM != null && trackLengthM > 0)
          ? (distance / trackLengthM).round().clamp(1, 9999).toInt()
          : null;

      drafts.add(
        GameSessionDraft(
          game: 'AC',
          trackName: trackId,
          trackId: trackId,
          carName: prettyAcCarName(carId),
          carId: carId,
          sessionType: 'unknown',
          startedAt: startedAt.toUtc(),
          lapCount: lapCount,
          trackLengthM: trackLengthM,
          distanceM: distance,
          maxSpeedKph: _asDouble(json['MaxSpeed']),
          source: 'ac_cm',
          sourceHash: hash,
          sourceFile: sourceFile,
          notes: 'Content Manager 统计',
        ),
      );
    }
    return drafts;
  }

  static double? _asDouble(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }
}
