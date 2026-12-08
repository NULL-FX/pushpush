import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_kit.dart';
import '../../../settings/providers/settings_providers.dart';
import '../../domain/entities/telemetry_layout.dart';

/// 打开遥测卡片布局编辑器；实时页与回放页共用。
Future<void> showTelemetryLayoutDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => const _TelemetryLayoutDialog(),
  );
}

/// 卡片分组标题 + 布局入口，保持实时页与回放页位置一致。
class TelemetryDashboardHeader extends StatelessWidget {
  const TelemetryDashboardHeader({super.key, required this.onEditLayout});

  final VoidCallback onEditLayout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          '遥测卡片',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '长按卡片可直接拖动排序',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: onEditLayout,
          icon: const Icon(Icons.dashboard_customize_outlined, size: 16),
          label: const Text('布局'),
        ),
      ],
    );
  }
}

/// 布局编辑器：拖动排序、开关显隐、切换列数；改动即时保存。
class _TelemetryLayoutDialog extends ConsumerWidget {
  const _TelemetryLayoutDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider).valueOrNull;
    final layout = TelemetryLayout.resolve(
      order: settings?.telemetryCardOrder,
      hidden: settings?.telemetryHiddenCards,
      columns: settings?.telemetryLayoutColumns ?? 0,
    );
    final notifier = ref.read(settingsProvider.notifier);

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                eyebrow: 'LAYOUT',
                title: '遥测卡片布局',
                showRule: false,
                trailing: IconButton(
                  tooltip: '关闭',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '在页面上长按任意卡片即可拖动排序；这里可调整顺序、显隐与列数。实时页与回放页共用这份布局。',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '列数',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('自动')),
                  ButtonSegment(value: 1, label: Text('单列')),
                  ButtonSegment(value: 2, label: Text('双列')),
                ],
                selected: <int>{layout.columns},
                showSelectedIcon: false,
                onSelectionChanged: (selection) =>
                    notifier.setTelemetryLayoutColumns(selection.first),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: (layout.order.length * 52.0)
                    .clamp(0.0, 380.0)
                    .toDouble(),
                child: ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  itemCount: layout.order.length,
                  onReorderItem: (oldIndex, newIndex) {
                    final next = List<String>.of(layout.order);
                    final moved = next.removeAt(oldIndex);
                    next.insert(newIndex, moved);
                    notifier.setTelemetryCardOrder(next);
                  },
                  itemBuilder: (context, index) {
                    final id = layout.order[index];
                    final visible = !layout.hidden.contains(id);
                    final title = TelemetryLayout.titles[id] ?? id;
                    return Material(
                      key: ValueKey<String>(id),
                      color: Colors.transparent,
                      child: SizedBox(
                        height: 52,
                        child: Row(
                          children: [
                            ReorderableDragStartListener(
                              index: index,
                              child: Tooltip(
                                message: '拖动排序',
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: Icon(
                                    Icons.drag_indicator,
                                    size: 20,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                title,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: visible
                                      ? theme.colorScheme.onSurface
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Semantics(
                              label: '$title 显示开关',
                              child: Switch(
                                value: visible,
                                onChanged: (value) =>
                                    notifier.setTelemetryCardVisible(id, value),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  TextButton(
                    onPressed: notifier.resetTelemetryLayout,
                    child: const Text('恢复默认'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('完成'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
