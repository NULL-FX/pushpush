import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../settings/providers/settings_providers.dart';
import '../../data/import/car_media_reader.dart';
import '../../data/import/local_game_scanner.dart';
import '../../data/import/local_import_service.dart';
import '../../domain/entities/garage_entities.dart';

final garageSessionsProvider = FutureProvider.family<List<GameSession>, SessionFilter>((ref, filter) {
  return ref.watch(garageRepositoryProvider).listSessions(filter);
});

final garageSummaryProvider = FutureProvider<GarageSummary>((ref) {
  return ref.watch(garageRepositoryProvider).summary();
});

final garageDetailProvider = FutureProvider.family<GameSessionDetail?, String>((ref, id) {
  return ref.watch(garageRepositoryProvider).getSession(id);
});

final garageTracksProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(garageRepositoryProvider).knownTracks();
});

/// 数据页车辆筛选的可选车辆。
final garageCarsProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(garageRepositoryProvider).knownCars();
});

/// 首页里程报告：来自数据库（历史录制 + 文件成绩，已交叉去重），
/// 因此不会因 AC 成绩文件被覆盖、或历史录制没有对应文件而少算里程。
final FutureProvider<List<GameRootReport>> garageMileageProvider = FutureProvider<List<GameRootReport>>((ref) async {
  await ref.watch(localImportSyncProvider.future);
  final repository = ref.watch(garageRepositoryProvider);
  final sessions = await repository.allSessions();
  final lapCounts = await repository.lapCountsBySession();
  return buildMileageReports(sessions, lapCounts: lapCounts);
});

/// 首页「车型里程」：跨游戏合并相同车型后按里程排序。
final garageCarMileageProvider = FutureProvider<List<CarMileage>>((ref) async {
  final reports = await ref.watch(garageMileageProvider.future);
  return aggregateCarMileage(reports);
});

/// 本地车辆图片资源，key 为 `游戏|车型ID`（如 `AC|cadillac_ct5v_blackwing_c`）。
final carMediaProvider = FutureProvider.family<CarMedia?, String>((ref, key) async {
  final separator = key.indexOf('|');
  if (separator <= 0) return null;
  final game = key.substring(0, separator);
  final carId = key.substring(separator + 1);
  if (game.isEmpty || carId.isEmpty) return null;
  final settings = await ref.watch(settingsProvider.future);
  String? root;
  for (final binding in settings.gameRoots) {
    if ((binding.game ?? '').toUpperCase() == game.toUpperCase()) {
      root = binding.path;
      break;
    }
  }
  return const CarMediaReader().read(
    gameRoot: root,
    game: game,
    carId: carId,
  );
});

/// 本地 AC / ACC / LMU 成绩扫描器。
final localGameScannerProvider = Provider<LocalGameScanner>((ref) => LocalGameScanner());

/// 本地成绩入库服务：扫描文件并与历史录制交叉校验。
final localImportServiceProvider = Provider<LocalImportService>((ref) {
  return LocalImportService(repository: ref.watch(garageRepositoryProvider));
});

/// 数据页首帧触发的自动同步：把已绑定根目录的成绩文件写入数据库，
/// 与历史录制按「游戏 + 赛道 + 类型 + 时间」交叉校验，同一场次只保留一条。
final localImportSyncProvider = FutureProvider<LocalSyncResult>((ref) async {
  final settings = await ref.watch(settingsProvider.future);
  // 即使没有绑定游戏根目录，也要读取本地成绩与历史录制（AC/ACC）。
  final result = await ref.watch(localImportServiceProvider).sync(settings.gameRoots);
  if (result.changed) {
    ref.invalidate(garageSessionsProvider);
    ref.invalidate(garageSummaryProvider);
    ref.invalidate(garageTracksProvider);
    ref.invalidate(garageCarsProvider);
  }
  return result;
});

/// 已绑定游戏根目录的实时扫描结果：绑定/解绑根目录或手动刷新后自动重算，
/// 供首页里程赛道表直接展示，无需重启应用。
final gameRootReportsProvider = FutureProvider<List<GameRootReport>>((ref) async {
  final settings = await ref.watch(settingsProvider.future);
  if (settings.gameRoots.isEmpty) return const [];
  final scanner = ref.watch(localGameScannerProvider);
  final reports = <GameRootReport>[];
  for (final binding in settings.gameRoots) {
    try {
      reports.add(
        await scanner.inspectRoot(binding.path, gameHint: binding.game),
      );
    } catch (_) {
      // 单个根目录不可读时跳过，避免整张卡片失败。
    }
  }
  return reports;
});

/// 列表筛选条件（页面内可修改）。
final sessionFilterProvider = StateProvider<SessionFilter>((ref) => const SessionFilter());

void invalidateGarage(WidgetRef ref) {
  // 手动刷新时同时重新读取本地成绩文件，保持与文件数据一致。
  ref.invalidate(localImportSyncProvider);
  ref.invalidate(garageSessionsProvider);
  ref.invalidate(garageSummaryProvider);
  ref.invalidate(garageTracksProvider);
  ref.invalidate(garageCarsProvider);
  ref.invalidate(garageMileageProvider);
}
