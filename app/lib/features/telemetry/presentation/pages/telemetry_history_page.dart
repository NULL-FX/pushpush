import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_kit.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../data/recording/telemetry_record_filter.dart';
import '../../data/recording/telemetry_record_store.dart';
import '../providers/telemetry_providers.dart';
import '../widgets/telemetry_section_tabs.dart';

/// 历史数据页：列出已保存的遥测录制，支持筛选、回放、多选删除与同条件对比。
class TelemetryHistoryPage extends ConsumerStatefulWidget {
  const TelemetryHistoryPage({super.key});

  @override
  ConsumerState<TelemetryHistoryPage> createState() =>
      _TelemetryHistoryPageState();
}

class _TelemetryHistoryPageState extends ConsumerState<TelemetryHistoryPage> {
  TelemetryRecordFilter _filter = const TelemetryRecordFilter();
  bool _selecting = false;
  final Set<String> _selected = <String>{};

  void _onFilterChanged(TelemetryRecordFilter filter) {
    setState(() {
      _filter = filter;
      _selected.clear();
    });
  }

  void _toggleSelectionMode() {
    setState(() {
      _selecting = !_selecting;
      if (!_selecting) _selected.clear();
    });
  }

  Future<void> _deleteSelected(List<String> names) async {
    if (names.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('删除选中的录制？'),
        content: Text('将删除 ${names.length} 条录制，操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final store = ref.read(telemetryRecordStoreProvider);
    var deleted = 0;
    for (final name in names) {
      try {
        if (await store.delete(name)) deleted++;
      } catch (_) {
        // 单条失败不影响其余删除。
      }
    }
    if (!mounted) return;
    ref.invalidate(telemetryRecordsProvider);
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() {
      _selected.clear();
      _selecting = false;
    });
    messenger?.showSnackBar(SnackBar(content: Text('已删除 $deleted 条录制')));
  }

  @override
  Widget build(BuildContext context) {
    final records = ref.watch(telemetryRecordsProvider);
    final all = records.valueOrNull ?? const <TelemetryRecordInfo>[];
    final filtered = all.where(_filter.matches).toList();
    final selectable = <String>[
      for (final item in filtered)
        if (!item.isSample) item.name,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('遥测'),
        actions: [
          if (_selecting)
            IconButton(
              tooltip: '全选',
              onPressed: selectable.isEmpty
                  ? null
                  : () => setState(
                      () => _selected
                        ..clear()
                        ..addAll(selectable),
                    ),
              icon: const Icon(Icons.select_all),
            ),
          IconButton(
            tooltip: _selecting ? '退出多选' : '多选删除',
            onPressed: all.isEmpty ? null : _toggleSelectionMode,
            icon: Icon(_selecting ? Icons.close : Icons.checklist),
          ),
          IconButton(
            tooltip: '刷新录制列表',
            onPressed: () => ref.invalidate(telemetryRecordsProvider),
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: _selecting
          ? _SelectionBar(
              selected: _selected.length,
              total: selectable.length,
              onCancel: _toggleSelectionMode,
              onDelete: _selected.isEmpty
                  ? null
                  : () => _deleteSelected(_selected.toList()),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TelemetrySectionTabs(current: TelemetrySection.history),
            ),
          ),
          records.when(
            loading: () => const _HistoryLoading(),
            error: (error, stackTrace) => _HistoryError(error: error),
            data: (items) {
              final visible = items.where(_filter.matches).toList();
              return Column(
                children: [
                  if (items.isNotEmpty)
                    _FilterBar(
                      items: items,
                      filter: _filter,
                      onChanged: _onFilterChanged,
                    ),
                  _HistoryBoard(
                    items: visible,
                    totalCount: items.length,
                    filterActive: _filter.isActive,
                    selecting: _selecting,
                    selected: _selected,
                    onClearFilter: () =>
                        _onFilterChanged(const TelemetryRecordFilter()),
                    onToggleSelected: (name) => setState(() {
                      if (!_selected.remove(name)) _selected.add(name);
                    }),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HistoryLoading extends StatelessWidget {
  const _HistoryLoading();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPanel(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Text(
          '正在读取录制列表…',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _HistoryError extends ConsumerWidget {
  const _HistoryError({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('读取录制列表失败', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            '$error',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => ref.invalidate(telemetryRecordsProvider),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('重试'),
          ),
        ],
      ),
    );
  }
}

/// 筛选条：游戏 / 赛道 / 车型 / 场次，值来自当前录制列表。
class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.items,
    required this.filter,
    required this.onChanged,
  });

  final List<TelemetryRecordInfo> items;
  final TelemetryRecordFilter filter;
  final ValueChanged<TelemetryRecordFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final games = _distinct(items.map((item) => item.game));
    final tracks = _distinct(items.map((item) => item.trackName));
    final cars = _distinct(items.map((item) => item.carName));
    final sessions = _distinct(items.map((item) => item.sessionType));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: AppTile(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.filter_alt_outlined,
                  size: 15,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  '筛选',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (filter.isActive)
                  TextButton(
                    onPressed: () => onChanged(const TelemetryRecordFilter()),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: const Text('清除筛选'),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FilterDropdown(
                  label: '游戏',
                  value: filter.game,
                  options: games,
                  onChanged: (value) => onChanged(
                    filter.copyWith(game: value, clearGame: value == null),
                  ),
                ),
                _FilterDropdown(
                  label: '赛道',
                  value: filter.trackName,
                  options: tracks,
                  onChanged: (value) => onChanged(
                    filter.copyWith(
                      trackName: value,
                      clearTrack: value == null,
                    ),
                  ),
                ),
                _FilterDropdown(
                  label: '车型',
                  value: filter.carName,
                  options: cars,
                  onChanged: (value) => onChanged(
                    filter.copyWith(carName: value, clearCar: value == null),
                  ),
                ),
                _FilterDropdown(
                  label: '场次',
                  value: filter.sessionType,
                  options: sessions,
                  onChanged: (value) => onChanged(
                    filter.copyWith(
                      sessionType: value,
                      clearSession: value == null,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static List<String> _distinct(Iterable<String?> values) {
    final set = <String>{};
    for (final value in values) {
      final text = value?.trim();
      if (text != null && text.isNotEmpty) set.add(text);
    }
    final list = set.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = value != null && options.contains(value) ? value! : '';
    return SizedBox(
      width: 168,
      height: 40,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.45,
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.hairline),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selected,
            isExpanded: true,
            isDense: true,
            items: [
              DropdownMenuItem<String>(
                value: '',
                child: Text(
                  '全部$label',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              for (final option in options)
                DropdownMenuItem<String>(
                  value: option,
                  child: Text(
                    option,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
            onChanged: (next) =>
                onChanged(next == null || next.isEmpty ? null : next),
          ),
        ),
      ),
    );
  }
}

class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.selected,
    required this.total,
    required this.onCancel,
    required this.onDelete,
  });

  final int selected;
  final int total;
  final VoidCallback onCancel;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              Text(
                '已选 $selected / $total 条',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              TextButton(onPressed: onCancel, child: const Text('取消')),
              const SizedBox(width: 6),
              FilledButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('删除所选'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryBoard extends ConsumerWidget {
  const _HistoryBoard({
    required this.items,
    required this.totalCount,
    required this.filterActive,
    required this.selecting,
    required this.selected,
    required this.onClearFilter,
    required this.onToggleSelected,
  });

  final List<TelemetryRecordInfo> items;
  final int totalCount;
  final bool filterActive;
  final bool selecting;
  final Set<String> selected;
  final VoidCallback onClearFilter;
  final ValueChanged<String> onToggleSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return AppBoard(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            eyebrow: 'TELEMETRY · HISTORY',
            title: '历史数据',
            subtitle: selecting
                ? '勾选要删除的录制，示例数据不可多选删除。'
                : '回放任意一局录制，或将同一录制的不同圈 / 同条件录制放在一起对比。',
            showRule: false,
            trailing: selecting
                ? null
                : FilledButton.tonalIcon(
                    // 单条录制也可以选择同一文件的另一圈进行对比。
                    onPressed: items.isEmpty
                        ? null
                        : () => _pickComparison(context, items),
                    icon: const Icon(Icons.compare_arrows, size: 17),
                    label: const Text('对比'),
                  ),
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    totalCount == 0 ? '还没有遥测录制' : '没有符合筛选条件的录制',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    totalCount == 0
                        ? '在「实时遥测」中开启自动保存或手动录制，本局结束后会在这里出现。'
                        : '调整上方的游戏、赛道、车型或场次筛选，或清除筛选查看全部录制。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (filterActive) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: onClearFilter,
                      icon: const Icon(Icons.filter_alt_off_outlined, size: 17),
                      label: const Text('清除筛选'),
                    ),
                  ],
                ],
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _RecordTile(
                    info: items[i],
                    selecting: selecting,
                    selected: selected.contains(items[i].name),
                    onToggleSelected: () => onToggleSelected(items[i].name),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _pickComparison(
    BuildContext context,
    List<TelemetryRecordInfo> items,
  ) async {
    final selection = await showDialog<_CompareSelection>(
      context: context,
      builder: (dialogContext) => _ComparePickerDialog(items: items),
    );
    if (selection == null || !context.mounted) return;
    context.go(
      '/telemetry/compare/'
      '${Uri.encodeComponent(selection.first.name)}/'
      '${Uri.encodeComponent(selection.second.name)}',
    );
  }
}

class _RecordTile extends ConsumerWidget {
  const _RecordTile({
    required this.info,
    required this.selecting,
    required this.selected,
    required this.onToggleSelected,
  });

  final TelemetryRecordInfo info;
  final bool selecting;
  final bool selected;
  final VoidCallback onToggleSelected;

  bool get _selectable => !info.isSample;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final title = <String>[
      info.trackName ?? '',
      info.carName ?? '',
      info.sessionType ?? '',
    ].where((value) => value.trim().isNotEmpty).join(' · ');
    final game = info.game?.trim();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (selecting) {
          if (_selectable) onToggleSelected();
          return;
        }
        context.go('/telemetry/replay/${Uri.encodeComponent(info.name)}');
      },
      child: AppTile(
        emphasized: selecting && selected,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            if (selecting)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: SizedBox(
                  width: 28,
                  child: _selectable
                      ? Checkbox(
                          value: selected,
                          visualDensity: VisualDensity.compact,
                          onChanged: (_) => onToggleSelected(),
                        )
                      : Icon(
                          Icons.lock_outline,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                ),
              )
            else
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                child: Icon(
                  Icons.movie_outlined,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title.isEmpty ? info.name : title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (info.isSample) ...[
                        const SizedBox(width: 6),
                        StatusChip(
                          label: AppStrings.telemetrySample,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${game == null || game.isEmpty ? '' : '$game · '}'
                    '${fmtDateTime(info.startedAt)} · '
                    '${_fmtDurationMs(info.durationMs)} · '
                    '${_fmtSize(info.sizeBytes)}'
                    '${info.complete ? '' : ' · 未完整'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            if (!selecting) ...[
              IconButton(
                tooltip: '回放',
                visualDensity: VisualDensity.compact,
                onPressed: () => context.go(
                  '/telemetry/replay/${Uri.encodeComponent(info.name)}',
                ),
                icon: const Icon(Icons.play_circle_outline, size: 20),
              ),
              IconButton(
                tooltip: '删除',
                visualDensity: VisualDensity.compact,
                onPressed: () => _confirmDelete(context, ref),
                icon: const Icon(Icons.delete_outline, size: 20),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('删除这条录制？'),
        content: Text('将删除「${info.name}」，操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await ref.read(telemetryRecordStoreProvider).delete(info.name);
      if (!context.mounted) return;
      ref.invalidate(telemetryRecordsProvider);
      messenger?.showSnackBar(const SnackBar(content: Text('已删除录制')));
    } catch (error) {
      if (!context.mounted) return;
      messenger?.showSnackBar(SnackBar(content: Text('删除失败：$error')));
    }
  }
}

class _CompareSelection {
  const _CompareSelection({required this.first, required this.second});

  final TelemetryRecordInfo first;
  final TelemetryRecordInfo second;
}

/// 对比选择：数据 B 可以是同一录制的不同圈，或同游戏/同赛道/同车型的其他录制。
class _ComparePickerDialog extends StatefulWidget {
  const _ComparePickerDialog({required this.items});

  final List<TelemetryRecordInfo> items;

  @override
  State<_ComparePickerDialog> createState() => _ComparePickerDialogState();
}

class _ComparePickerDialogState extends State<_ComparePickerDialog> {
  late String _first;
  String? _second;

  TelemetryRecordInfo get _firstInfo =>
      widget.items.firstWhere((item) => item.name == _first);

  List<TelemetryRecordInfo> get _comparable => <TelemetryRecordInfo>[
    _firstInfo,
    for (final item in widget.items)
      if (item.name != _first && _sameContext(_firstInfo, item)) item,
  ];

  @override
  void initState() {
    super.initState();
    _first = widget.items.first.name;
    _second = _firstCompatibleName();
  }

  String? _firstCompatibleName() {
    final list = _comparable;
    return list.isEmpty ? null : list.first.name;
  }

  void _onFirstChanged(String? name) {
    if (name == null) return;
    setState(() {
      _first = name;
      _second = _firstCompatibleName();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final comparable = _comparable;
    return AlertDialog(
      title: const Text('对比遥测数据'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '第二条可以选择同一录制的另一圈，也可以选择同游戏、同赛道、同车型的其他录制。',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              const _FieldLabel(label: '数据 A'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _first,
                isExpanded: true,
                items: [
                  for (final item in widget.items)
                    DropdownMenuItem(
                      value: item.name,
                      child: Text(
                        _recordLabel(item),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: _onFirstChanged,
              ),
              const SizedBox(height: 14),
              const _FieldLabel(label: '数据 B'),
              const SizedBox(height: 6),
              if (comparable.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppTheme.tileRadius),
                    border: Border.all(color: AppTheme.hairline),
                  ),
                  child: Text(
                    '没有找到可对比的录制。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  key: ValueKey('second-$_first'),
                  initialValue: _second,
                  isExpanded: true,
                  items: [
                    for (final item in comparable)
                      DropdownMenuItem(
                        value: item.name,
                        child: Text(
                          _recordLabel(
                            item,
                            sameRecording: item.name == _first,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _second = value),
                ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 15,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '同一录制会在对比页默认选中另一圈，可分别切换圈次。',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _second == null
              ? null
              : () {
                  final second = widget.items.firstWhere(
                    (item) => item.name == _second,
                  );
                  Navigator.of(
                    context,
                  ).pop(_CompareSelection(first: _firstInfo, second: second));
                },
          child: const Text('开始对比'),
        ),
      ],
    );
  }

  String _recordLabel(TelemetryRecordInfo info, {bool sameRecording = false}) {
    final track = info.trackName?.trim();
    final car = info.carName?.trim();
    final parts = <String>[
      fmtDateTime(info.startedAt),
      if (track != null && track.isNotEmpty) track else '未知赛道',
      if (car != null && car.isNotEmpty) car else '未知车型',
    ];
    final label = parts.join(' · ');
    return sameRecording ? '$label · 同一录制' : label;
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

bool _sameContext(TelemetryRecordInfo a, TelemetryRecordInfo b) {
  final game = _norm(a.game);
  final track = _norm(a.trackName);
  final car = _norm(a.carName);
  if (game == null || track == null || car == null) return false;
  return game == _norm(b.game) &&
      track == _norm(b.trackName) &&
      car == _norm(b.carName);
}

String? _norm(String? value) {
  final text = value?.trim().toLowerCase();
  return text == null || text.isEmpty ? null : text;
}

String _fmtDuration(Duration duration) {
  final total = duration.isNegative ? Duration.zero : duration;
  final hours = total.inHours;
  final minutes = total.inMinutes % 60;
  final seconds = total.inSeconds % 60;
  final clock =
      '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
  return hours > 0 ? '$hours:$clock' : clock;
}

String _fmtDurationMs(int milliseconds) {
  return _fmtDuration(
    Duration(milliseconds: milliseconds < 0 ? 0 : milliseconds),
  );
}

String _fmtSize(int bytes) {
  if (bytes <= 0) return '0 B';
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
