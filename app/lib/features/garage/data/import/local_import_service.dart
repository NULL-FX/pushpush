import 'dart:io';

import '../../../../core/utils/app_logger.dart';
import '../../../../shared/models/app_settings.dart';
import '../../domain/entities/garage_entities.dart';
import '../../domain/repositories/garage_repository.dart';
import 'content_manager_reader.dart';
import 'local_game_scanner.dart';

/// 本地成绩同步结果。
class LocalSyncResult {
  const LocalSyncResult({
    required this.scanned,
    required this.inserted,
    required this.merged,
    required this.skipped,
    required this.failed,
    this.errors = const [],
  });

  final int scanned;
  final int inserted;
  final int merged;
  final int skipped;
  final int failed;
  final List<String> errors;

  bool get changed => inserted > 0 || merged > 0;

  String get summary {
    if (scanned == 0) return '未发现可导入的成绩文件';
    final parts = <String>[
      '扫描 $scanned 条',
      if (inserted > 0) '新增 $inserted 条',
      if (merged > 0) '合并 $merged 条',
      if (skipped > 0) '已存在 $skipped 条',
      if (failed > 0) '失败 $failed 条',
    ];
    return parts.join('，');
  }
}

/// 把本地成绩文件与历史录制场次同步进数据库，
/// 并与文件成绩交叉校验，同一场次只保留一条。
///
/// 本地成绩始终扫描各游戏的默认目录（AC `out`、ACC `Results`、LMU `Results`），
/// 用户额外绑定的根目录只在默认目录未覆盖时补充扫描。
class LocalImportService {
  LocalImportService({
    required GarageRepository repository,
    LocalGameScanner? scanner,
    ContentManagerReader? contentManagerReader,
  })  : _repository = repository,
        _scanner = scanner ?? LocalGameScanner(),
        _contentManagerReader = contentManagerReader ?? ContentManagerReader();

  final GarageRepository _repository;
  final LocalGameScanner _scanner;
  final ContentManagerReader _contentManagerReader;

  Future<LocalSyncResult> sync(List<GameRootBinding> roots) async {
    final drafts = <GameSessionDraft>[];
    final errors = <String>[];

    // 1) 本地成绩文件：默认游戏目录 + 用户绑定目录（已覆盖的不重复扫描）。
    try {
      final defaults = await _scanner.defaultScanDirectories();
      final extras = <String>[];
      for (final binding in roots) {
        final path = binding.path.trim();
        if (path.isEmpty) continue;
        final lower = path.toLowerCase();
        final covered = defaults.any(
          (directory) => directory == lower || directory.startsWith('$lower\\'),
        );
        if (!covered) extras.add(path);
      }
      final scan = await _scanner.scan(extraDirectories: extras);
      drafts.addAll(scan.preview.sessions);
      errors.addAll(scan.preview.errors.map((issue) => issue.message));
      AppLogger.info(
        '本地成绩扫描：${scan.preview.sessions.length} 条'
        '（${scan.sources.where((s) => s.fileCount > 0).map((s) => '${s.game} ${s.fileCount} 个文件').join('，')}）',
      );
    } catch (error) {
      errors.add('本地成绩：$error');
      AppLogger.error('本地成绩扫描失败', error);
    }

    // 2) Content Manager 统计：AC 最完整的本地里程来源（每场含 Distance）。
    if (Platform.isWindows) {
      try {
        final cmHistory = await _contentManagerReader.readDrafts();
        drafts.addAll(cmHistory);
        if (cmHistory.isNotEmpty) {
          AppLogger.info('Content Manager 场次：${cmHistory.length} 条');
          // CM 已覆盖这段历史，清掉旧版本遗留的重复历史录制场次，避免里程重复计算。
          await _repository.removeSessionsBySource(
            game: 'AC',
            source: 'simhub_datastore',
          );
        }
      } catch (error) {
        errors.add('Content Manager 统计：$error');
        AppLogger.error('读取 Content Manager 统计失败', error);
      }
    }

    if (drafts.isEmpty) {
      return LocalSyncResult(
        scanned: 0,
        inserted: 0,
        merged: 0,
        skipped: 0,
        failed: 0,
        errors: errors,
      );
    }

    // 默认目录与绑定目录可能扫描到同一份文件，按来源哈希去重。
    final unique = <String, GameSessionDraft>{};
    final pending = <GameSessionDraft>[];
    for (final draft in drafts) {
      final hash = draft.sourceHash;
      if (hash != null) {
        if (unique.containsKey(hash)) continue;
        unique[hash] = draft;
      }
      pending.add(draft);
    }

    final ImportResult result;
    try {
      result = await _repository.importVerified(pending);
    } catch (error) {
      errors.add('入库失败：$error');
      AppLogger.error('本地成绩入库失败', error);
      return LocalSyncResult(
        scanned: pending.length,
        inserted: 0,
        merged: 0,
        skipped: 0,
        failed: pending.length,
        errors: errors,
      );
    }
    final summary = LocalSyncResult(
      scanned: pending.length,
      inserted: result.success,
      merged: result.merged,
      skipped: result.skipped,
      failed: result.failed,
      errors: errors,
    );
    AppLogger.info('本地成绩入库：${summary.summary}');
    return summary;
  }
}
