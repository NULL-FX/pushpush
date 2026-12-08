import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_kit.dart';
import '../../../settings/providers/settings_providers.dart';
import '../../domain/entities/telemetry_layout.dart';
import '../providers/telemetry_providers.dart';
import '../widgets/telemetry_chart.dart';
import '../widgets/telemetry_dashboard.dart';
import '../widgets/telemetry_layout_dialog.dart';
import '../widgets/telemetry_section_tabs.dart';
import '../widgets/telemetry_status_chip.dart';

/// 遥测页：实时图表面板、仪表盘、录制与历史录制列表。
class TelemetryPage extends ConsumerStatefulWidget {
  const TelemetryPage({super.key});

  @override
  ConsumerState<TelemetryPage> createState() => _TelemetryPageState();
}

class _TelemetryPageState extends ConsumerState<TelemetryPage> {
  Future<void> _openLayoutEditor() => showTelemetryLayoutDialog(context);

  /// 卡片图钉：为选中的指标创建或关闭独立悬浮窗。
  void _toggleFloatCard(String id) {
    final settings = ref.read(settingsProvider).valueOrNull;
    final floating = settings?.telemetryFloatCards.contains(id) ?? false;
    ref.read(settingsProvider.notifier).setTelemetryFloatCard(id, !floating);
    if (!floating) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('已创建独立悬浮窗，可拖到屏幕任意位置；关闭悬浮窗即取消悬浮。')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(telemetryProvider);
    final settings = ref.watch(settingsProvider).valueOrNull;
    final autoSave = settings?.autoSaveTelemetry ?? true;
    final layout = TelemetryLayout.resolve(
      order: settings?.telemetryCardOrder,
      hidden: settings?.telemetryHiddenCards,
      columns: settings?.telemetryLayoutColumns ?? 0,
    );

    final canRecord = state.hasData;
    final floatCards = settings?.telemetryFloatCards ?? const <String>[];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('遥测'),
            const SizedBox(width: 10),
            TelemetryStatusChip(status: state.status),
          ],
        ),
        actions: [
          if (!autoSave)
            IconButton(
              tooltip: state.recording ? '停止录制' : '开始录制',
              onPressed: state.recording
                  ? () => ref.read(telemetryProvider.notifier).stopRecording()
                  : (canRecord
                        ? () => ref
                              .read(telemetryProvider.notifier)
                              .startRecording()
                        : null),
              icon: Icon(
                state.recording
                    ? Icons.stop_circle_outlined
                    : Icons.fiber_manual_record,
                color: state.recording
                    ? AppTheme.signal
                    : (canRecord ? AppTheme.signal : null),
              ),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TelemetrySectionTabs(current: TelemetrySection.live),
            ),
          ),
          if (!state.hasData)
            _NoDataPanel(state: state)
          else ...[
            _LiveBoard(state: state),
            const SizedBox(height: AppTheme.gap),
            TelemetryDashboardHeader(onEditLayout: _openLayoutEditor),
            const SizedBox(height: 10),
            TelemetryDashboard(
              frame: state.latest,
              frames: state.recent,
              mapFrames: state.trackMap,
              layout: layout,
              floatingCards: floatCards.toSet(),
              onToggleFloat: _toggleFloatCard,
              onReorder: (order) => ref
                  .read(settingsProvider.notifier)
                  .setTelemetryCardOrder(order),
            ),
          ],
          const SizedBox(height: AppTheme.gap),
          if (autoSave)
            _AutoSavePanel(
              recording: state.recording,
              startedAt: state.recordingStartedAt,
              hasData: state.hasData,
            )
          else if (state.hasData)
            _RecordingPanel(
              recording: state.recording,
              startedAt: state.recordingStartedAt,
            ),
        ],
      ),
    );
  }
}

class _NoDataPanel extends ConsumerWidget {
  const _NoDataPanel({required this.state});

  final TelemetryState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return AppPanel(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppTheme.tileRadius),
            ),
            child: Icon(
              Icons.sensors_off_outlined,
              size: 24,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '未检测到遥测数据',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '启动 ACC 或 AC 并进入赛道后自动读取，无需安装插件。',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          AppTile(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    state.hint,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => ref.read(telemetryProvider.notifier).retry(),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('重试检测'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go('/help'),
                icon: const Icon(Icons.school_outlined, size: 18),
                label: const Text('查看帮助'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 实时主板卡：状态 + 图例 + 折线图，是遥测页唯一的视觉焦点。
class _LiveBoard extends StatelessWidget {
  const _LiveBoard({required this.state});

  final TelemetryState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppBoard(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (state.recording) ...[
                const LiveDot(),
                const SizedBox(width: 8),
                Text(
                  'REC',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppTheme.signal,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Text(
                '实时遥测',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '最近约 30 秒',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                '${state.recent.length} 帧',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TelemetryChart(
            frames: state.recent,
            activeFrame: state.latest,
            lapAverageKph: state.lapAverageKph,
            lapMaxKph: state.lapMaxKph,
            height: 200,
          ),
        ],
      ),
    );
  }
}

class _AutoSavePanel extends StatelessWidget {
  const _AutoSavePanel({
    required this.recording,
    required this.startedAt,
    required this.hasData,
  });

  final bool recording;
  final DateTime? startedAt;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final recordingStyle = theme.textTheme.labelSmall?.copyWith(
      color: AppTheme.signal,
      fontWeight: FontWeight.w600,
    );
    // 只有录制中才挂 1 秒计时器，且只重建这一行文字，不重建整页。
    final Widget status;
    if (!hasData) {
      status = Text('等待游戏', style: mutedStyle);
    } else if (recording && startedAt != null) {
      status = _RecordingElapsedText(
        startedAt: startedAt!,
        prefix: '本局录制中 · 结束后保存 ',
        style: recordingStyle,
      );
    } else {
      status = Text('自动保存已开启 · 等待本局结束', style: mutedStyle);
    }
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                AppStrings.telemetryAutoSave,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (recording) ...[const LiveDot(), const SizedBox(width: 7)],
              Flexible(child: status),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '实时帧先写入临时文件；本局结束（离开游戏、切换赛道或场次）时自动合并保存为一个 JSONL 文件，录制期间不会出现在历史列表。',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// 录制时长文字：仅在挂载期间每秒局部刷新，避免整页 setState。
class _RecordingElapsedText extends StatefulWidget {
  const _RecordingElapsedText({
    required this.startedAt,
    required this.prefix,
    required this.style,
    this.suffix = '',
  });

  final DateTime startedAt;
  final String prefix;
  final String suffix;
  final TextStyle? style;

  @override
  State<_RecordingElapsedText> createState() => _RecordingElapsedTextState();
}

class _RecordingElapsedTextState extends State<_RecordingElapsedText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = DateTime.now().difference(widget.startedAt);
    return Text(
      '${widget.prefix}${_fmtDuration(elapsed)}${widget.suffix}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.right,
      style: widget.style,
    );
  }
}

class _RecordingPanel extends ConsumerWidget {
  const _RecordingPanel({required this.recording, this.startedAt});

  final bool recording;
  final DateTime? startedAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final startedAt = this.startedAt;
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '录制',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (recording) ...[
                const LiveDot(),
                const SizedBox(width: 7),
                if (startedAt != null)
                  _RecordingElapsedText(
                    startedAt: startedAt,
                    prefix: '录制中 · 已录 ',
                    suffix: ' · 结束后保存',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppTheme.signal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            recording
                ? '本局帧先缓存在临时文件；停止或本局结束时合并保存为一个 JSONL 文件，随后可在下方历史录制中回放。'
                : '开始录制后，这里会显示红点与已录时长。',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          if (recording)
            OutlinedButton.icon(
              onPressed: () =>
                  ref.read(telemetryProvider.notifier).stopRecording(),
              icon: const Icon(Icons.stop_circle_outlined, size: 18),
              label: const Text('停止录制'),
            )
          else
            FilledButton.icon(
              onPressed: () =>
                  ref.read(telemetryProvider.notifier).startRecording(),
              icon: const Icon(Icons.fiber_manual_record, size: 18),
              label: const Text('开始录制'),
            ),
        ],
      ),
    );
  }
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
