import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/providers.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../auth/presentation/providers/auth_providers.dart';
import '../../garage/data/import/local_game_scanner.dart';
import '../../garage/presentation/providers/garage_providers.dart';
import '../../telemetry/presentation/providers/telemetry_providers.dart';
import '../../telemetry/presentation/widgets/telemetry_status_chip.dart';
import '../../../shared/models/app_settings.dart';
import '../providers/settings_providers.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _scrollController = ScrollController();
  final _telemetrySectionKey = GlobalKey();
  ProviderSubscription<AsyncValue<AppSettings>>? _settingsSubscription;
  bool _busy = false;
  bool _focusHandled = false;
  bool _gameRootsAutoInspected = false;
  bool _gameScanning = false;
  String? _scanningPath;
  final Map<String, GameRootReport> _gameReports = {};

  @override
  void initState() {
    super.initState();
    _settingsSubscription = ref.listenManual<AsyncValue<AppSettings>>(
      settingsProvider,
      (previous, next) {
        final value = next.valueOrNull;
        if (next is AsyncData<AppSettings> &&
            value != null &&
            value.gameRoots.isNotEmpty &&
            !_gameRootsAutoInspected) {
          _gameRootsAutoInspected = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _inspectAll(value.gameRoots);
          });
        }
      },
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _settingsSubscription?.close();
    _scrollController.dispose();
    super.dispose();
  }

  /// 从遥测页跳转过来时（`/settings?section=telemetry`），滚动到遥测区块。
  void _scrollToTelemetryIfNeeded() {
    if (_focusHandled) return;
    if (GoRouterState.of(context).uri.queryParameters['section'] !=
        'telemetry') {
      return;
    }
    _focusHandled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _telemetrySectionKey.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 250),
        alignment: 0.05,
      );
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// 先让玩家选择游戏，再指定该游戏的安装根目录（可重复添加多个）。
  Future<void> _pickGameRoot() async {
    final game = await showDialog<String>(
      context: context,
      builder: (context) => const _GameRootPickerDialog(),
    );
    if (game == null || !mounted) return;
    final path = await FilePicker.platform.getDirectoryPath(
      dialogTitle: '选择${_gameLabel(game)}的根目录',
    );
    if (path == null || path.isEmpty) return;
    await ref
        .read(settingsProvider.notifier)
        .addGameRoot(GameRootBinding(path: path, game: game));
    if (!mounted) return;
    await _inspectGameRoot(path, gameHint: game);
  }

  Future<void> _inspectGameRoot(String root, {String? gameHint}) async {
    setState(() {
      _gameScanning = true;
      _scanningPath = root;
    });
    try {
      final report = await ref
          .read(localGameScannerProvider)
          .inspectRoot(root, gameHint: gameHint);
      if (!mounted) return;
      setState(() => _gameReports[root] = report);
      // 让首页里程赛道表同步刷新（无需重启应用）。
      ref.invalidate(gameRootReportsProvider);
      // 下次进入「数据」页时重新做文件成绩入库与交叉校验。
      ref.invalidate(localImportSyncProvider);
      if (!report.hasData) {
        _showMessage('$root 下没有找到成绩或调教数据，请确认选择的是游戏根目录');
      }
    } catch (error) {
      if (!mounted) return;
      _showMessage('读取游戏数据失败：$error');
    } finally {
      if (mounted) {
        setState(() {
          _gameScanning = false;
          _scanningPath = null;
        });
      }
    }
  }

  /// 依次读取全部已绑定的游戏根目录。
  Future<void> _inspectAll(List<GameRootBinding> roots) async {
    if (roots.isEmpty) return;
    setState(() => _gameScanning = true);
    try {
      final scanner = ref.read(localGameScannerProvider);
      for (final binding in roots) {
        if (!mounted) return;
        setState(() => _scanningPath = binding.path);
        try {
          final report = await scanner.inspectRoot(
            binding.path,
            gameHint: binding.game,
          );
          if (!mounted) return;
          setState(() => _gameReports[binding.path] = report);
        } catch (error) {
          if (!mounted) return;
          _showMessage('读取 ${binding.path} 失败：$error');
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _gameScanning = false;
          _scanningPath = null;
        });
      }
      ref.invalidate(gameRootReportsProvider);
      ref.invalidate(localImportSyncProvider);
    }
  }

  Future<void> _removeGameRoot(GameRootBinding binding) async {
    await ref.read(settingsProvider.notifier).removeGameRoot(binding.path);
    if (!mounted) return;
    setState(() => _gameReports.remove(binding.path));
    ref.invalidate(gameRootReportsProvider);
    _showMessage('已解除绑定：${binding.path}');
  }

  Future<void> _exportBackup() async {
    setState(() => _busy = true);
    try {
      final data = await ref.read(garageRepositoryProvider).exportBackup();
      final directory = await getApplicationDocumentsDirectory();
      final stamp = DateTime.now()
          .toLocal()
          .toIso8601String()
          .replaceAll(':', '-')
          .split('.')
          .first;
      final file = File(
        '${directory.path}${Platform.pathSeparator}pushpush-backup-$stamp.json',
      );
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(data),
      );
      if (!mounted) return;
      _showMessage('备份已写入 ${file.path}');
    } catch (error) {
      if (!mounted) return;
      _showMessage('导出失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    setState(() => _busy = true);
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      final path = picked?.files.single.path;
      if (path == null) return;
      final file = File(path);
      // 备份文件来自外部，限制读取大小，避免误选超大文件卡死主线程。
      if (await file.length() > 20 * 1024 * 1024) {
        throw Exception('备份文件超过 20MB');
      }
      final content = await file.readAsString();
      final count = await ref
          .read(garageRepositoryProvider)
          .restoreBackup(content);
      invalidateGarage(ref);
      if (!mounted) return;
      _showMessage('已恢复 $count 条记录');
    } catch (error) {
      if (!mounted) return;
      _showMessage('恢复失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clearGarage() async {
    final controller = TextEditingController();
    final answer = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.clearGarage),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(AppStrings.clearGarageConfirm),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'DELETE',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text(AppStrings.confirm),
          ),
        ],
      ),
    );
    controller.dispose();
    if (answer != 'DELETE') return;
    await ref.read(garageRepositoryProvider).clearAll();
    invalidateGarage(ref);
    if (mounted) _showMessage('本地数据已清空');
  }

  @override
  Widget build(BuildContext context) {
    _scrollToTelemetryIfNeeded();
    final settingsAsync = ref.watch(settingsProvider);
    final settings = settingsAsync.valueOrNull ?? const AppSettings();
    final telemetry = ref.watch(telemetryProvider);
    final auth = ref.watch(authProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.navSettings)),
      body: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _Section(
            title: '账号',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Theme.of(context).colorScheme.primary
                          .withValues(alpha: 0.15),
                      child: Icon(
                        auth.isGuest ? Icons.person_outline : Icons.person,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(auth.label, style: theme.textTheme.titleSmall),
                          const SizedBox(height: 2),
                          Text(
                            auth.account?.email ??
                                (auth.isGuest ? '离线使用，数据仅保存在本机' : '未登录'),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (auth.account != null)
                      TextButton(
                        onPressed: () async {
                          await ref.read(authProvider.notifier).signOut();
                          if (context.mounted) context.go('/login');
                        },
                        child: const Text('退出'),
                      )
                    else
                      FilledButton(
                        onPressed: () => context.go('/login'),
                        child: const Text('登录 / 注册'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  auth.account == null
                      ? '使用邮箱注册登录后，账号资料与圈速归属会随账号保存；多端同步服务已预留接口，上线后可直接查看其他设备的场次。'
                      : '当前为本地账号，数据保存在本机。多端同步服务已预留接口，上线后可在其他设备查看同一账号的数据。',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          _Section(
            title: AppStrings.settingsAppearance,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.themeMode, style: theme.textTheme.labelMedium),
                const SizedBox(height: 8),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(AppStrings.themeDark),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(AppStrings.themeLight),
                    ),
                  ],
                  selected: {
                    settings.themeMode == ThemeMode.system
                        ? ThemeMode.dark
                        : settings.themeMode,
                  },
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) => ref
                      .read(settingsProvider.notifier)
                      .setThemeMode(selection.first),
                ),
              ],
            ),
          ),
          _Section(
            key: _telemetrySectionKey,
            title: AppStrings.settingsTelemetry,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      AppStrings.telemetryStatus,
                      style: theme.textTheme.labelMedium,
                    ),
                    const SizedBox(width: 10),
                    TelemetryStatusChip(status: telemetry.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '启动 ACC 或 AC 并进入赛道后，会自动读取实时遥测；无需安装任何插件。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(AppStrings.telemetryAutoSave),
                  subtitle: const Text(AppStrings.telemetryAutoSaveHint),
                  value: settings.autoSaveTelemetry,
                  onChanged: (value) => ref
                      .read(settingsProvider.notifier)
                      .setAutoSaveTelemetry(value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('保存其他玩家的遥测'),
                  subtitle: const Text('开启后，回放或观战其他玩家时也会录制；关闭时只保存自己的实时驾驶数据。'),
                  value: settings.saveOtherPlayersTelemetry,
                  onChanged: (value) => ref
                      .read(settingsProvider.notifier)
                      .setSaveOtherPlayersTelemetry(value),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => context.push('/telemetry'),
                      icon: const Icon(Icons.speed),
                      label: const Text(AppStrings.telemetryOpen),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/help'),
                      icon: const Icon(Icons.school_outlined),
                      label: const Text(AppStrings.telemetryTutorial),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _Section(
            title: '游戏数据',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _GameRootStatusChip(
                      bound: settings.gameRoots.isNotEmpty,
                      count: settings.gameRoots.length,
                      scanning: _gameScanning,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '可同时绑定多个游戏根目录（神力科莎 / 神力科莎竞速版 / 勒芒），分别读取比赛记录、圈数、里程、车辆使用与调教数据。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                if (settings.gameRoots.isEmpty)
                  Text(
                    '尚未绑定游戏根目录',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  for (final binding in settings.gameRoots)
                    _GameRootTile(
                      binding: binding,
                      report: _gameReports[binding.path],
                      scanning: _gameScanning && _scanningPath == binding.path,
                      onRemove: () => _removeGameRoot(binding),
                    ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: _gameScanning ? null : _pickGameRoot,
                      icon: const Icon(Icons.folder_open),
                      label: const Text('添加游戏根目录'),
                    ),
                    if (settings.gameRoots.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: _gameScanning
                            ? null
                            : () => _inspectAll(settings.gameRoots),
                        icon: const Icon(Icons.refresh),
                        label: const Text('重新读取全部'),
                      ),
                  ],
                ),
                if (_gameScanning) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(minHeight: 2),
                  const SizedBox(height: 6),
                  Text('正在读取游戏数据…', style: theme.textTheme.labelSmall),
                ],
                if (!_gameScanning && _gameReports.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _GameRootSummary(
                    reports: [
                      for (final binding in settings.gameRoots)
                        if (_gameReports[binding.path] != null)
                          _gameReports[binding.path]!,
                    ],
                  ),
                ],
              ],
            ),
          ),
          _Section(
            title: AppStrings.settingsData,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _exportBackup,
                      icon: const Icon(Icons.save_alt),
                      label: const Text(AppStrings.exportBackup),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _restoreBackup,
                      icon: const Icon(Icons.file_open_outlined),
                      label: const Text(AppStrings.restoreBackup),
                    ),
                    OutlinedButton.icon(
                      onPressed: _clearGarage,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                      icon: const Icon(Icons.delete_forever_outlined),
                      label: const Text(AppStrings.clearGarage),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '备份为 JSON，包含全部数据与圈速。',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          _Section(
            title: AppStrings.settingsAbout,
            child: Text(
              AppStrings.aboutText,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Reveal(
        index: 0,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 12),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 多个游戏根目录的读取结果汇总：比赛、圈数、里程、车辆使用与调教。
class _GameRootSummary extends StatelessWidget {
  const _GameRootSummary({required this.reports});

  final List<GameRootReport> reports;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    var sessions = 0;
    var races = 0;
    var qualifying = 0;
    var practice = 0;
    var laps = 0;
    var distance = 0.0;
    int? bestLap;
    final unknownTracks = <String>{};
    final cars = <String, CarUsage>{};
    final setups = <String, SetupInfo>{};
    final recent = <SessionDigest>[];

    for (final report in reports) {
      sessions += report.sessionCount;
      races += report.raceCount;
      qualifying += report.qualifyingCount;
      practice += report.practiceCount;
      laps += report.totalLaps;
      distance += report.distanceKm;
      unknownTracks.addAll(report.unknownTracks);
      final reportBest = report.bestLapMs;
      if (reportBest != null && (bestLap == null || reportBest < bestLap)) {
        bestLap = reportBest;
      }
      for (final car in report.cars) {
        final current = cars[car.car];
        cars[car.car] = CarUsage(
          car: car.car,
          sessions: (current?.sessions ?? 0) + car.sessions,
          laps: (current?.laps ?? 0) + car.laps,
        );
      }
      for (final setup in report.setups) {
        setups[setup.path] = setup;
      }
      recent.addAll(report.recentSessions);
    }

    final carList = cars.values.toList()
      ..sort((a, b) {
        final bySessions = b.sessions.compareTo(a.sessions);
        return bySessions != 0 ? bySessions : b.laps.compareTo(a.laps);
      });
    recent.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    final singleGame = reports.length == 1 ? reports.first.game : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (singleGame != null)
              _Stat(label: '识别游戏', value: reports.first.gameLabel),
            _Stat(label: '比赛场次', value: '$sessions'),
            _Stat(
              label: '正赛 / 排位 / 练习',
              value: '$races / $qualifying / $practice',
            ),
            _Stat(label: '总圈数', value: '$laps'),
            _Stat(label: '里程', value: '约 ${distance.toStringAsFixed(1)} km'),
            _Stat(label: '最快圈', value: fmtLap(bestLap)),
            _Stat(label: '调教文件', value: '${setups.length}'),
          ],
        ),
        if (recent.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text('最近比赛记录', style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          for (final item in recent.take(8))
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '· ${fmtDateTime(item.startedAt)} · ${item.trackName} · '
                '${item.carName} · ${item.sessionTypeLabel} · '
                '${item.laps} 圈 · 最快 ${fmtLap(item.bestLapMs)}',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        if (carList.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text('车辆使用', style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          for (final car in carList.take(5))
            Text(
              '· ${car.car} — ${car.sessions} 场 / ${car.laps} 圈',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
        ],
        if (setups.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text('最近调教', style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          for (final setup in setups.values.take(5))
            Text(
              '· ${setup.name}${(setup.car ?? '').isEmpty ? '' : '（${setup.car}）'}',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
        if (unknownTracks.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            '未收录赛道长度：${unknownTracks.take(4).join('、')}（未计入里程）',
            style: theme.textTheme.labelSmall?.copyWith(color: muted),
          ),
        ],
      ],
    );
  }
}

/// 单个游戏根目录：游戏、路径、读取结果与解绑按钮。
class _GameRootTile extends StatelessWidget {
  const _GameRootTile({
    required this.binding,
    required this.report,
    required this.scanning,
    required this.onRemove,
  });

  final GameRootBinding binding;
  final GameRootReport? report;
  final bool scanning;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final game = report?.game ?? binding.game;
    final summary = report == null
        ? (scanning ? '正在读取…' : '尚未读取')
        : report!.hasData
        ? '${report!.sessionCount} 场 · ${report!.totalLaps} 圈 · '
              '${report!.distanceKm.toStringAsFixed(1)} km'
        : '没有找到成绩或调教数据';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              switch (game) {
                'AC' => Icons.sports_motorsports_outlined,
                'ACC' => Icons.speed,
                'LMU' => Icons.timer_outlined,
                _ => Icons.videogame_asset_outlined,
              },
              size: 20,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_gameLabel(game), style: theme.textTheme.labelLarge),
                const SizedBox(height: 2),
                Text(
                  binding.path,
                  style: theme.textTheme.labelSmall?.copyWith(color: muted),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  summary,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: report?.hasData == true
                        ? theme.colorScheme.primary
                        : muted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: '解除绑定',
            onPressed: scanning ? null : onRemove,
            icon: const Icon(Icons.delete_outline, size: 20),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}

/// 游戏根目录绑定状态：未绑定 / 已绑定 N 个 / 正在读取。
class _GameRootStatusChip extends StatelessWidget {
  const _GameRootStatusChip({
    required this.bound,
    required this.count,
    required this.scanning,
  });

  final bool bound;
  final int count;
  final bool scanning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (scanning) {
      return StatusChip(
        label: '正在读取游戏数据…',
        icon: Icons.hourglass_top,
        color: theme.colorScheme.primary,
      );
    }
    if (!bound) {
      return StatusChip(
        label: '未绑定游戏根目录',
        icon: Icons.link_off,
        color: theme.colorScheme.onSurfaceVariant,
      );
    }
    return StatusChip(
      label: '已绑定 $count 个根目录',
      icon: Icons.link,
      color: const Color(0xFF2DBE6C),
    );
  }
}

String _gameLabel(String? game) => switch (game) {
  'AC' => '神力科莎',
  'ACC' => '神力科莎 竞速版',
  'LMU' => '勒芒',
  _ => '游戏',
};

/// 获取游戏根目录前先选择游戏。
class _GameRootPickerDialog extends StatelessWidget {
  const _GameRootPickerDialog();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('获取游戏根目录'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '先选择要读取的游戏，再指定它的安装根目录。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            _GameOption(
              icon: Icons.sports_motorsports_outlined,
              title: '神力科莎',
              subtitle: 'Assetto Corsa',
              onTap: () => Navigator.of(context).pop('AC'),
            ),
            _GameOption(
              icon: Icons.speed,
              title: '神力科莎 竞速版',
              subtitle: 'Assetto Corsa Competizione',
              onTap: () => Navigator.of(context).pop('ACC'),
            ),
            _GameOption(
              icon: Icons.timer_outlined,
              title: '勒芒',
              subtitle: 'Le Mans Ultimate',
              onTap: () => Navigator.of(context).pop('LMU'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
      ],
    );
  }
}

class _GameOption extends StatelessWidget {
  const _GameOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
