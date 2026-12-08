import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_kit.dart';
import '../../../settings/providers/settings_providers.dart';
import '../../data/recording/telemetry_record_store.dart';
import '../../domain/entities/telemetry_frame.dart';
import '../../domain/entities/telemetry_lap.dart';
import '../../domain/entities/telemetry_layout.dart';
import '../providers/telemetry_providers.dart';
import '../replay/telemetry_replay_engine.dart';
import '../replay/telemetry_replay_window.dart';
import '../widgets/telemetry_chart.dart';
import '../widgets/telemetry_dashboard.dart';
import '../widgets/telemetry_layout_dialog.dart';
import '../widgets/telemetry_timeline.dart';

/// 遥测回放页：加载录制文件，复用仪表盘与折线图，支持拖动、播放与倍速。
class TelemetryReplayPage extends ConsumerStatefulWidget {
  const TelemetryReplayPage({super.key, required this.name});

  /// 录制文件名（仅文件名，目录由录制存储解析）。
  final String name;

  @override
  ConsumerState<TelemetryReplayPage> createState() =>
      _TelemetryReplayPageState();
}

class _TelemetryReplayPageState extends ConsumerState<TelemetryReplayPage> {
  TelemetryReplayEngine? _engine;
  TelemetryLapIndex? _laps;
  TelemetryRecordInfo? _info;
  Timer? _timer;
  bool _loading = true;
  bool _overview = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // 33ms ≈ 30 fps；advance 内部按倍速推进，未播放时立即返回。
    _timer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      _engine?.advance(const Duration(milliseconds: 33));
    });
    _load();
  }

  Future<void> _load() async {
    try {
      final recording = await ref
          .read(telemetryRecordStoreProvider)
          .load(widget.name);
      if (!mounted) return;
      if (recording == null) {
        setState(() {
          _loading = false;
          _error = '找不到录制文件，可能已被删除或移动。';
        });
        return;
      }
      setState(() {
        _engine = TelemetryReplayEngine(frames: recording.frames);
        _laps = TelemetryLapIndex.fromFrames(recording.frames);
        _info = recording.info;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '加载录制失败：$error';
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _engine?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).valueOrNull;
    final layout = TelemetryLayout.resolve(
      order: settings?.telemetryCardOrder,
      hidden: settings?.telemetryHiddenCards,
      columns: settings?.telemetryLayoutColumns ?? 0,
    );
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: '返回历史数据',
          onPressed: () => context.go('/telemetry/history'),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(widget.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: _buildBody(layout),
    );
  }

  Widget _buildBody(TelemetryLayout layout) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _error;
    if (error != null) {
      return _ReplayError(message: error);
    }
    final engine = _engine;
    if (engine == null) {
      return const _ReplayError(message: '录制内容为空，无法回放。');
    }
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) => _ReplayBody(
        engine: engine,
        info: _info,
        layout: layout,
        laps: _laps,
        overview: _overview,
        onToggleOverview: () => setState(() => _overview = !_overview),
      ),
    );
  }
}

class _ReplayError extends StatelessWidget {
  const _ReplayError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 40, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => context.go('/telemetry/history'),
              icon: const Icon(Icons.arrow_back),
              label: const Text('返回历史数据'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReplayBody extends ConsumerWidget {
  const _ReplayBody({
    required this.engine,
    required this.info,
    required this.layout,
    required this.laps,
    required this.overview,
    required this.onToggleOverview,
  });

  final TelemetryReplayEngine engine;
  final TelemetryRecordInfo? info;
  final TelemetryLayout layout;
  final TelemetryLapIndex? laps;
  final bool overview;
  final VoidCallback onToggleOverview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final durationMs = engine.durationMs;
    final maxMs = durationMs > 0 ? durationMs.toDouble() : 0.0;
    final elapsed = engine.elapsedMs.isFinite
        ? engine.elapsedMs.clamp(0.0, maxMs).toDouble()
        : 0.0;
    final frame = engine.currentFrame;
    final info = this.info;
    final recording = engine.frames;
    final frameLabel = recording.isEmpty
        ? '暂无帧'
        : '帧 ${engine.currentIndex + 1}/${recording.length}';

    // 总览显示当前圈完整曲线；否则沿用跟随播放位置的 15 秒窗口。
    final List<TelemetryFrame> chartFrames;
    final double chartStart;
    final double chartEnd;
    final double? cursorMs;
    final TelemetryLapSpan? overviewSpan = overview
        ? laps?.spanAt(elapsed)
        : null;
    if (overview) {
      if (overviewSpan != null) {
        chartFrames = recording.sublist(
          overviewSpan.startIndex,
          overviewSpan.endIndex + 1,
        );
        chartStart = overviewSpan.startMs;
        chartEnd = math.max(overviewSpan.endMs, overviewSpan.startMs + 1000);
      } else {
        chartFrames = recording;
        chartStart = 0;
        chartEnd = maxMs > 0 ? maxMs : 1000;
      }
      cursorMs = elapsed - chartStart;
    } else {
      final window = buildReplayWindow(recording, elapsedMs: elapsed);
      chartFrames = window.frames;
      chartStart = window.startMs;
      chartEnd = window.spanMs > 0 ? window.endMs : chartStart + 1000;
      cursorMs = chartFrames.isEmpty ? null : elapsed - chartStart;
    }

    final stats = laps?.statsAt(elapsed);

    // 赛道位置图与对比页一致：使用当前圈的完整位置采样生成轮廓。
    final lapSpan = laps?.spanAt(elapsed);
    final List<TelemetryFrame> mapFrames;
    if (lapSpan != null &&
        lapSpan.startIndex >= 0 &&
        lapSpan.endIndex >= lapSpan.startIndex &&
        lapSpan.endIndex < recording.length) {
      mapFrames = recording.sublist(lapSpan.startIndex, lapSpan.endIndex + 1);
    } else {
      mapFrames = recording;
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        if (info != null && !info.complete) ...[
          const _IncompleteBanner(),
          const SizedBox(height: 12),
        ],
        // 时间条置顶：播放控制、倍速与拖动定位合并在一条紧凑面板内。
        AppBoard(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
          glow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: engine.isPlaying ? '暂停' : '播放',
                    onPressed: maxMs > 0
                        ? () =>
                              engine.isPlaying ? engine.pause() : engine.play()
                        : null,
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.accent,
                      foregroundColor: const Color(0xFF171300),
                      disabledBackgroundColor: AppTheme.line,
                    ),
                    icon: Icon(
                      engine.isPlaying ? Icons.pause : Icons.play_arrow,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    frameLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  SegmentedButton<double>(
                    segments: const [
                      ButtonSegment(value: 0.5, label: Text('0.5x')),
                      ButtonSegment(value: 1, label: Text('1x')),
                      ButtonSegment(value: 2, label: Text('2x')),
                    ],
                    selected: {
                      if (engine.speed == 0.5)
                        0.5
                      else if (engine.speed == 2)
                        2
                      else
                        1,
                    },
                    showSelectedIcon: false,
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onSelectionChanged: (selection) =>
                        engine.setSpeed(selection.first),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              TelemetryTimeline(
                durationMs: maxMs,
                valueMs: elapsed,
                lapStartMs: laps?.lapStartTimes ?? const <double>[],
                onChanged: (value) =>
                    engine.seek(Duration(microseconds: (value * 1000).round())),
                onScrubStart: engine.pause,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.gap),
        AppBoard(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                eyebrow: overview ? 'REPLAY · LAP' : 'REPLAY · 15S',
                title: overview ? '本圈总览' : '近 15 秒',
                subtitle: overview
                    ? '显示当前圈完整的油门与刹车曲线，便于对比整圈节奏。'
                    : '窗口跟随播放位置滚动，暂停后可拖动上方时间条逐帧查看。',
                showRule: false,
                trailing: Text(
                  '${chartFrames.length} 帧',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TelemetryChart(
                frames: chartFrames,
                activeFrame: frame,
                cursorMs: cursorMs,
                rangeStartMs: chartStart,
                rangeEndMs: chartEnd,
                originMs: recording.isEmpty
                    ? null
                    : recording.first.timestamp.millisecondsSinceEpoch,
                lapAverageKph: stats?.averageKph,
                lapMaxKph: stats?.maxKph,
                height: 220,
                overview: overview,
                onToggleOverview: onToggleOverview,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${_fmtClock(chartStart)} – ${_fmtClock(chartEnd)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '共 ${_fmtClock(maxMs)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.gap),
        TelemetryDashboardHeader(
          onEditLayout: () => showTelemetryLayoutDialog(context),
        ),
        const SizedBox(height: 10),
        TelemetryDashboard(
          frame: engine.currentFrame,
          frames: engine.frames,
          mapFrames: mapFrames,
          layout: layout,
          onReorder: (order) =>
              ref.read(settingsProvider.notifier).setTelemetryCardOrder(order),
        ),
      ],
    );
  }
}

class _IncompleteBanner extends StatelessWidget {
  const _IncompleteBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const warning = AppTheme.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: warning.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppTheme.tileRadius),
        border: Border.all(color: warning.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, size: 18, color: warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '录制未正常结束，时间轴可能不完整',
              style: theme.textTheme.bodySmall?.copyWith(color: warning),
            ),
          ),
        ],
      ),
    );
  }
}

String _fmtClock(double milliseconds) {
  final total = milliseconds.isFinite && milliseconds > 0
      ? milliseconds.round()
      : 0;
  final hours = total ~/ 3600000;
  final minutes = (total % 3600000) ~/ 60000;
  final seconds = (total % 60000) ~/ 1000;
  final millis = total % 1000;
  final secondText =
      '${seconds.toString().padLeft(2, '0')}.'
      '${millis.toString().padLeft(3, '0')}';
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$secondText';
  }
  return '${minutes.toString().padLeft(2, '0')}:$secondText';
}
