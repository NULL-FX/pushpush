import '../../domain/entities/garage_entities.dart';

/// 文件数据与历史录制数据的交叉校验规则。
///
/// 同一场次（游戏 + 赛道 + 类型 + 开始时间相近）只保留一条记录：
/// 文件成绩带有更完整的圈速/分段，优先于历史录制。
class SessionMatcher {
  const SessionMatcher._();

  /// 判定为同一场次的时间窗。
  static const Duration window = Duration(minutes: 10);

  /// 来自游戏成绩文件的数据源（比实时录制更完整）。
  static const Set<String> fileSources = {'acc_json', 'ac_json', 'lmu_xml', 'csv'};

  /// 旧版本历史录制的数据源（仅用于兼容已有数据库）。
  static const String legacyRecordSource = 'simhub';

  static bool isFileSource(String source) => fileSources.contains(source);

  /// 赛道名归一化：忽略大小写、空格与标点差异。
  static String normalizeTrack(String name) {
    return name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\u4e00-\u9fa5]+'), '');
  }

  /// 赛道名是否指向同一条赛道（兼容 "Monza" / "Autodromo Nazionale Monza"）。
  static bool trackMatches(String a, String b) {
    final left = normalizeTrack(a);
    final right = normalizeTrack(b);
    if (left.isEmpty || right.isEmpty) return false;
    return left == right || left.contains(right) || right.contains(left);
  }

  /// 是否为同一场次。
  static bool sameSession({
    required String gameA,
    required String trackA,
    required String typeA,
    required DateTime startedA,
    required String gameB,
    required String trackB,
    required String typeB,
    required DateTime startedB,
    Duration tolerance = SessionMatcher.window,
  }) {
    if (gameA.trim().toUpperCase() != gameB.trim().toUpperCase()) return false;
    if (typeA.trim().toLowerCase() != typeB.trim().toLowerCase()) return false;
    if (!trackMatches(trackA, trackB)) return false;
    return startedA.difference(startedB).abs() <= tolerance;
  }

  /// 已存记录是否应被新草稿替换（文件数据覆盖历史录制）。
  static bool shouldReplace({required String existingSource, required String incomingSource}) {
    if (isFileSource(incomingSource) && !isFileSource(existingSource)) return true;
    return false;
  }

  /// 交叉校验结果的来源说明，用于数据页展示。
  static String mergeLabelOf(String source) {
    if (isFileSource(source)) return '文件成绩（已与历史录制校验）';
    if (source == legacyRecordSource) return '历史录制';
    return sourceLabelOf(source);
  }
}
