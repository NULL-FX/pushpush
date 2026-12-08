import '../entities/garage_entities.dart';

/// 战绩仓库：本地读写、导入、导出。
abstract class GarageRepository {
  Future<List<GameSession>> listSessions(SessionFilter filter);

  Future<GameSessionDetail?> getSession(String id);

  Future<void> saveDraft(GameSessionDraft draft, {String? id});

  Future<void> deleteSession(String id);

  Future<GarageSummary> summary({String? game});

  Future<List<String>> knownTracks();

  /// 已出现过的车辆名（数据页车辆筛选）。
  Future<List<String>> knownCars();

  /// 全部未删除场次（里程统计用）。
  Future<List<GameSession>> allSessions();

  /// 每个场次实际入库的圈数（场次 lapCount 缺失时兜底）。
  Future<Map<String, int>> lapCountsBySession();

  /// 删除指定来源的场次（CM 统计可用时清理重复的历史录制）。
  Future<void> removeSessionsBySource({required String game, required String source});

  /// 解析文件为导入预览，不写库。
  Future<ImportPreview> previewFile(String path);

  /// CSV 文本预览（便于测试与粘贴导入）。
  Future<ImportPreview> previewCsv(String content, {String fileName = 'pasted.csv'});

  /// 事务写入；返回成功/跳过/失败统计。
  Future<ImportResult> importSessions(List<GameSessionDraft> drafts, {ConflictPolicy policy = ConflictPolicy.skip});

  /// 交叉校验导入：文件成绩与历史录制按「游戏 + 赛道 + 类型 + 时间」
  /// 判定为同一场次时只保留一条，文件数据优先；不会重复展示同一场比赛。
  Future<ImportResult> importVerified(List<GameSessionDraft> drafts);

  /// 备份全部用户数据为 JSON。
  Future<Map<String, Object?>> exportBackup();

  /// 从备份 JSON 恢复，返回写入条数。
  Future<int> restoreBackup(String json);

  /// 清空本地战绩（不删 F1 缓存）。
  Future<void> clearAll();
}
