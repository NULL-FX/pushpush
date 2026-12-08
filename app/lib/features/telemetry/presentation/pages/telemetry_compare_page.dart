import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_kit.dart';
import '../../data/recording/telemetry_record_store.dart';
import '../../domain/entities/telemetry_frame.dart';
import '../../domain/entities/telemetry_lap.dart';
import '../providers/telemetry_providers.dart';
import '../widgets/telemetry_compare_chart.dart';
import '../widgets/telemetry_gauges.dart';

/// 遥测对比页：加载两条录制，按各自圈次对齐后叠加曲线。
class TelemetryComparePage extends ConsumerStatefulWidget {
  const TelemetryComparePage({
    super.key,
    required this.firstName,
    required this.secondName,
  });

  final String firstName;
  final String secondName;

  @override
  ConsumerState<TelemetryComparePage> createState() =>
      _TelemetryComparePageState();
}

class _TelemetryComparePageState extends ConsumerState<TelemetryComparePage> {
  TelemetryRecording? _a;
  TelemetryRecording? _b;
  TelemetryLapIndex? _lapsA;
  TelemetryLapIndex? _lapsB;
  int _spanA = 0;
  int _spanB = 0;
  TelemetryCompareMetric _metric = TelemetryCompareMetric.speed;
  double? _cursorMs;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final store = ref.read(telemetryRecordStoreProvider);
      final loaded = await Future.wait([
        store.load(widget.firstName),
        store.load(widget.secondName),
      ]);
      if (!mounted) return;
      final a = loaded[0];
      final b = loaded[1];
      if (a == null || b == null) {
        setState(() {
          _loading = false;
          _error = '找不到录制文件，可能已被删除或移动。';
        });
        return;
      }
      final lapsA = TelemetryLapIndex.fromFrames(a.frames);
      final lapsB = TelemetryLapIndex.fromFrames(b.frames);
      final sameFile = a.info.name == b.info.name;
      final spanA = _defaultSpanIndex(lapsA);
      setState(() {
        _a = a;
        _b = b;
        _lapsA = lapsA;
        _lapsB = lapsB;
        _spanA = spanA;
        // 同一录制对比时默认选另一圈，直接呈现两圈差异。
        _spanB = _defaultSpanIndex(lapsB, exclude: sameFile ? spanA : null);
        _cursorMs = null;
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

  int _defaultSpanIndex(TelemetryLapIndex laps, {int? exclude}) {
    if (laps.spans.isEmpty) return 0;
    // 默认选时长最长的一段，通常是完整计时圈；同一录制时避开 A 已选的圈。
    var best = 0;
    var bestDuration = -1.0;
    for (var i = 0; i < laps.spans.length; i++) {
      if (i == exclude) continue;
      final span = laps.spans[i];
      final duration = span.endMs - span.startMs;
      if (duration > bestDuration) {
        bestDuration = duration;
        best = i;
      }
    }
    return bestDuration < 0 ? 0 : best;
  }

  bool get _sameFile =>
      _a != null && _b != null && _a!.info.name == _b!.info.name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: '返回历史数据',
          onPressed: () => context.go('/telemetry/history'),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('遥测对比'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _error;
    if (error != null) {
      return _CompareError(message: error);
    }
    final a = _a;
    final b = _b;
    if (a == null || b == null) {
      return const _CompareError(message: '录制内容为空，无法对比。');
    }

    final spanA = _spanOf(_lapsA, _spanA);
    final spanB = _spanOf(_lapsB, _spanB);
    final framesA = _framesOf(a, spanA);
    final framesB = _framesOf(b, spanB);
    final durationA = _durationOf(a, spanA);
    final durationB = _durationOf(b, spanB);
    final maxDuration = math.max(durationA, durationB);
    final statsA = spanA == null
        ? null
        : _lapsA?.statsFor(spanA, spanA.endIndex);
    final statsB = spanB == null
        ? null
        : _lapsB?.statsFor(spanB, spanB.endIndex);
    final lapA = _lapTimeOf(a, spanA);
    final lapB = _lapTimeOf(b, spanB);
    final sameSetup = _sameContext(a.info, b.info);
    final sameFile = _sameFile;
    final sameLap = sameFile && _spanA == _spanB;
    final snapshotA = _frameAt(framesA, _cursorMs);
    final snapshotB = _frameAt(framesB, _cursorMs);

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        AppBoard(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                eyebrow: 'TELEMETRY · COMPARE',
                title: '数据对比',
                subtitle: sameFile
                    ? '同一录制的两个圈次按各自起点对齐，横轴为圈内时间。'
                    : '两条曲线按各自所选圈的起点对齐，横轴为圈内时间。',
                showRule: false,
                trailing: IconButton(
                  tooltip: '交换 A / B',
                  onPressed: _swap,
                  icon: const Icon(Icons.swap_horiz),
                ),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final lanes = [
                    _LaneCard(
                      label: 'A',
                      color: AppTheme.accent,
                      info: a.info,
                      laps: _lapsA,
                      selectedIndex: _spanA,
                      onChanged: (index) => setState(() => _spanA = index),
                    ),
                    _LaneCard(
                      label: 'B',
                      color: AppTheme.info,
                      info: b.info,
                      laps: _lapsB,
                      selectedIndex: _spanB,
                      onChanged: (index) => setState(() => _spanB = index),
                    ),
                  ];
                  if (constraints.maxWidth >= 720) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: lanes[0]),
                        const SizedBox(width: 12),
                        Expanded(child: lanes[1]),
                      ],
                    );
                  }
                  return Column(
                    children: [lanes[0], const SizedBox(height: 10), lanes[1]],
                  );
                },
              ),
              if (sameLap) ...[
                const SizedBox(height: 12),
                const _SameLapHint(),
              ],
              if (!sameSetup) ...[const SizedBox(height: 12), _SetupWarning()],
            ],
          ),
        ),
        const SizedBox(height: AppTheme.gap),
        AppBoard(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                eyebrow: 'LAP SUMMARY',
                title: '圈次摘要',
                showRule: false,
                trailing: _DeltaBadge(lapA: lapA, lapB: lapB),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cards = [
                    _SummaryCard(
                      label: '数据 A',
                      color: AppTheme.accent,
                      span: spanA,
                      lapTimeMs: lapA,
                      stats: statsA,
                    ),
                    _SummaryCard(
                      label: '数据 B',
                      color: AppTheme.info,
                      span: spanB,
                      lapTimeMs: lapB,
                      stats: statsB,
                    ),
                  ];
                  if (constraints.maxWidth >= 640) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 12),
                        Expanded(child: cards[1]),
                      ],
                    );
                  }
                  return Column(
                    children: [cards[0], const SizedBox(height: 10), cards[1]],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.gap),
        AppBoard(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                eyebrow: 'TRACK & LIVE',
                title: '赛道位置与读数',
                subtitle: _cursorMs == null
                    ? '显示所选圈终点的位置与读数；拖动下方游标可查看同一时刻。'
                    : '显示游标时刻的位置与读数，A / B 同步更新。',
                showRule: false,
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cards = [
                    _SnapshotCard(
                      label: 'A',
                      color: AppTheme.accent,
                      trackName: a.info.trackName,
                      frame: snapshotA,
                      mapFrames: framesA,
                      hint: _cursorMs == null ? '圈末读数' : '游标时刻读数',
                    ),
                    _SnapshotCard(
                      label: 'B',
                      color: AppTheme.info,
                      trackName: b.info.trackName,
                      frame: snapshotB,
                      mapFrames: framesB,
                      hint: _cursorMs == null ? '圈末读数' : '游标时刻读数',
                    ),
                  ];
                  if (constraints.maxWidth >= 640) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 12),
                        Expanded(child: cards[1]),
                      ],
                    );
                  }
                  return Column(
                    children: [cards[0], const SizedBox(height: 10), cards[1]],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.gap),
        AppBoard(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                eyebrow: 'TRACE',
                title: '曲线对比',
                subtitle: '切换指标后两条曲线同步更新；拖动下方游标可读取同一时刻的数值。',
                showRule: false,
                trailing: SegmentedButton<TelemetryCompareMetric>(
                  segments: [
                    for (final metric in TelemetryCompareMetric.values)
                      ButtonSegment(value: metric, label: Text(metric.label)),
                  ],
                  selected: {_metric},
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onSelectionChanged: (selection) =>
                      setState(() => _metric = selection.first),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 18,
                runSpacing: 6,
                children: [
                  _SeriesLegend(
                    color: AppTheme.accent,
                    label: 'A · ${_shortLabel(a.info)}',
                  ),
                  _SeriesLegend(
                    color: AppTheme.info,
                    label: 'B · ${_shortLabel(b.info)}',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TelemetryCompareChart(
                framesA: framesA,
                framesB: framesB,
                durationMs: maxDuration,
                metric: _metric,
                colorA: AppTheme.accent,
                colorB: AppTheme.info,
                cursorMs: _cursorMs,
                height: 250,
              ),
              const SizedBox(height: 4),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 12,
                  ),
                ),
                child: Slider(
                  value: maxDuration <= 0
                      ? 0
                      : (_cursorMs ?? 0).clamp(0.0, maxDuration).toDouble(),
                  max: maxDuration <= 0 ? 1 : maxDuration,
                  onChanged: maxDuration <= 0
                      ? null
                      : (value) => setState(() => _cursorMs = value),
                ),
              ),
              if (_cursorMs == null)
                Text(
                  '拖动游标查看两条数据在圈内同一时刻的读数。',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              else
                _CursorReadout(
                  metric: _metric,
                  cursorMs: _cursorMs!,
                  framesA: framesA,
                  framesB: framesB,
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _swap() {
    setState(() {
      final a = _a;
      _a = _b;
      _b = a;
      final lapsA = _lapsA;
      _lapsA = _lapsB;
      _lapsB = lapsA;
      final spanA = _spanA;
      _spanA = _spanB;
      _spanB = spanA;
      _cursorMs = null;
    });
  }

  TelemetryLapSpan? _spanOf(TelemetryLapIndex? laps, int index) {
    if (laps == null || laps.spans.isEmpty) return null;
    return laps.spans[index.clamp(0, laps.spans.length - 1)];
  }

  List<TelemetryFrame> _framesOf(
    TelemetryRecording recording,
    TelemetryLapSpan? span,
  ) {
    if (recording.frames.isEmpty) return const <TelemetryFrame>[];
    if (span == null) return recording.frames;
    final end = span.endIndex.clamp(0, recording.frames.length - 1);
    final start = span.startIndex.clamp(0, end);
    return recording.frames.sublist(start, end + 1);
  }

  double _durationOf(TelemetryRecording recording, TelemetryLapSpan? span) {
    if (span != null) {
      final duration = span.endMs - span.startMs;
      return duration.isFinite && duration > 0 ? duration : 0;
    }
    return recording.info.durationMs.toDouble();
  }

  int? _lapTimeOf(TelemetryRecording recording, TelemetryLapSpan? span) {
    if (span == null) return null;
    // 圈次时长按圈起止时间计算：圈末帧可能已经跨入下一圈，
    // currentLapMs 会被重置为几毫秒，不能用于圈速。
    final duration = (span.endMs - span.startMs).round();
    if (duration > 0) return duration;
    final frames = recording.frames;
    if (frames.isEmpty) return null;
    final index = span.endIndex.clamp(0, frames.length - 1);
    final fromFrame = frames[index].currentLapMs;
    if (fromFrame != null && fromFrame > 0) return fromFrame;
    final lastLap = frames[index].lastLapMs;
    if (lastLap != null && lastLap > 0) return lastLap;
    return null;
  }

  /// 取圈内 [ms] 时刻的帧；[ms] 为空时取圈末帧。
  TelemetryFrame? _frameAt(List<TelemetryFrame> frames, double? ms) {
    if (frames.isEmpty) return null;
    if (ms == null || !ms.isFinite) return frames.last;
    final base = frames.first.timestamp.millisecondsSinceEpoch;
    var low = 0;
    var high = frames.length - 1;
    var found = 0;
    while (low <= high) {
      final mid = (low + high) ~/ 2;
      final relative = frames[mid].timestamp.millisecondsSinceEpoch - base;
      if (relative <= ms) {
        found = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    return frames[found];
  }
}

class _CompareError extends StatelessWidget {
  const _CompareError({required this.message});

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

class _LaneCard extends StatelessWidget {
  const _LaneCard({
    required this.label,
    required this.color,
    required this.info,
    required this.laps,
    required this.selectedIndex,
    required this.onChanged,
  });

  final String label;
  final Color color;
  final TelemetryRecordInfo info;
  final TelemetryLapIndex? laps;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spans = laps?.spans ?? const <TelemetryLapSpan>[];
    final title = <String>[
      info.trackName ?? '',
      info.carName ?? '',
    ].where((value) => value.trim().isNotEmpty).join(' · ');
    return AppTile(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _LaneBadge(label: label, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.isEmpty ? info.name : title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${info.game ?? '未知游戏'} · '
                      '${fmtDateTime(info.startedAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '圈次',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: spans.isEmpty
                    ? Text(
                        '无可选圈次，按整段录制对齐',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    : DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: selectedIndex.clamp(0, spans.length - 1),
                          isExpanded: true,
                          isDense: true,
                          items: [
                            for (var i = 0; i < spans.length; i++)
                              DropdownMenuItem(
                                value: i,
                                child: Text(
                                  _spanLabel(spans[i], i),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) onChanged(value);
                          },
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LaneBadge extends StatelessWidget {
  const _LaneBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: color, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.color,
    required this.span,
    required this.lapTimeMs,
    required this.stats,
  });

  final String label;
  final Color color;
  final TelemetryLapSpan? span;
  final int? lapTimeMs;
  final LapSpeedStats? stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.45,
        ),
        borderRadius: BorderRadius.circular(AppTheme.tileRadius),
        border: Border.all(color: AppTheme.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 7),
              Text(
                '$label · ${span?.lapNumber == null ? '整段' : '第 ${span!.lapNumber} 圈'}',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _ValueLine(label: '圈速', value: fmtLap(lapTimeMs)),
          const SizedBox(height: 7),
          _ValueLine(
            label: '均速',
            value: stats == null ? '—' : '${stats!.averageKph.round()} km/h',
          ),
          const SizedBox(height: 7),
          _ValueLine(
            label: '最高速',
            value: stats == null ? '—' : '${stats!.maxKph.round()} km/h',
          ),
        ],
      ),
    );
  }
}

class _SnapshotCard extends StatelessWidget {
  const _SnapshotCard({
    required this.label,
    required this.color,
    required this.trackName,
    required this.frame,
    required this.mapFrames,
    required this.hint,
  });

  final String label;
  final Color color;
  final String? trackName;
  final TelemetryFrame? frame;

  /// 本圈位置采样，用于整合赛道轮廓。
  final List<TelemetryFrame> mapFrames;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final snapshot = frame;
    final gear = snapshot == null
        ? '—'
        : (snapshot.gear < 0
              ? 'R'
              : (snapshot.gear == 0 ? 'N' : '${snapshot.gear}'));
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.45,
        ),
        borderRadius: BorderRadius.circular(AppTheme.tileRadius),
        border: Border.all(color: AppTheme.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _LaneBadge(label: label, color: color),
              const SizedBox(width: 8),
              Text(
                snapshot == null ? '无数据' : hint,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TrackPositionMap(
            frames: mapFrames,
            currentFrame: snapshot,
            trackName: trackName,
            height: 150,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 20,
            runSpacing: 8,
            children: [
              _Readout(
                label: '时速',
                value: snapshot == null
                    ? '—'
                    : '${snapshot.speedKph.round()} km/h',
              ),
              _Readout(
                label: '转速',
                value: snapshot == null || snapshot.rpm <= 0
                    ? '—'
                    : '${snapshot.rpm} rpm',
              ),
              _Readout(label: '档位', value: gear),
              _Readout(
                label: '油门',
                value: snapshot == null
                    ? '—'
                    : '${(snapshot.throttle.clamp(0.0, 1.0) * 100).round()}%',
              ),
              _Readout(
                label: '刹车',
                value: snapshot == null
                    ? '—'
                    : '${(snapshot.brake.clamp(0.0, 1.0) * 100).round()}%',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _ValueLine extends StatelessWidget {
  const _ValueLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _DeltaBadge extends StatelessWidget {
  const _DeltaBadge({required this.lapA, required this.lapB});

  final int? lapA;
  final int? lapB;

  @override
  Widget build(BuildContext context) {
    if (lapA == null || lapB == null || lapA! <= 0 || lapB! <= 0) {
      return const SizedBox.shrink();
    }
    final deltaMs = lapB! - lapA!;
    final slower = deltaMs > 0;
    final color = slower ? AppTheme.signal : AppTheme.success;
    final sign = deltaMs >= 0 ? '+' : '-';
    final seconds = (deltaMs.abs() / 1000).toStringAsFixed(3);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        'B - A  $sign$seconds s',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _SameLapHint extends StatelessWidget {
  const _SameLapHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.info.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppTheme.tileRadius),
        border: Border.all(color: AppTheme.info.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 17, color: AppTheme.info),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'A 与 B 选择了同一圈，曲线完全重合；请在任意一侧切换到另一圈。',
              style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.info),
            ),
          ),
        ],
      ),
    );
  }
}

class _SetupWarning extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.warning.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppTheme.tileRadius),
        border: Border.all(color: AppTheme.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 17,
            color: AppTheme.warning,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '两条录制的游戏、赛道或车型不一致，对比结果仅供参考。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SeriesLegend extends StatelessWidget {
  const _SeriesLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _CursorReadout extends StatelessWidget {
  const _CursorReadout({
    required this.metric,
    required this.cursorMs,
    required this.framesA,
    required this.framesB,
  });

  final TelemetryCompareMetric metric;
  final double cursorMs;
  final List<TelemetryFrame> framesA;
  final List<TelemetryFrame> framesB;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueA = _valueAt(framesA, cursorMs);
    final valueB = _valueAt(framesB, cursorMs);
    final delta = valueB == null || valueA == null ? null : valueB - valueA;
    final deltaColor = delta == null || delta.abs() < 0.01
        ? theme.colorScheme.onSurfaceVariant
        : (delta > 0 ? AppTheme.success : AppTheme.signal);

    return Row(
      children: [
        _CursorValue(
          label: 'A',
          color: AppTheme.accent,
          value: _format(metric, valueA),
        ),
        const SizedBox(width: 18),
        _CursorValue(
          label: 'B',
          color: AppTheme.info,
          value: _format(metric, valueB),
        ),
        const Spacer(),
        if (delta != null)
          Text(
            'Δ ${_signed(metric, delta)}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: deltaColor,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
      ],
    );
  }

  double? _valueAt(List<TelemetryFrame> frames, double ms) {
    if (frames.isEmpty) return null;
    final base = frames.first.timestamp.millisecondsSinceEpoch.toDouble();
    var low = 0;
    var high = frames.length - 1;
    var found = -1;
    while (low <= high) {
      final mid = (low + high) ~/ 2;
      final rel = frames[mid].timestamp.millisecondsSinceEpoch - base;
      if (rel <= ms) {
        found = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    final frame = frames[found < 0 ? 0 : found];
    return switch (metric) {
      TelemetryCompareMetric.speed =>
        frame.speedKph.isFinite ? frame.speedKph : null,
      TelemetryCompareMetric.throttle =>
        frame.throttle.isFinite ? frame.throttle : null,
      TelemetryCompareMetric.brake => frame.brake.isFinite ? frame.brake : null,
    };
  }

  String _format(TelemetryCompareMetric metric, double? value) {
    if (value == null || !value.isFinite) return '—';
    return switch (metric) {
      TelemetryCompareMetric.speed => '${value.round()} km/h',
      TelemetryCompareMetric.throttle || TelemetryCompareMetric.brake =>
        '${(value.clamp(0.0, 1.0) * 100).round()}%',
    };
  }

  String _signed(TelemetryCompareMetric metric, double delta) {
    final sign = delta >= 0 ? '+' : '-';
    if (metric == TelemetryCompareMetric.speed) {
      return '$sign${delta.abs().round()} km/h';
    }
    return '$sign${(delta.abs() * 100).round()}%';
  }
}

class _CursorValue extends StatelessWidget {
  const _CursorValue({
    required this.label,
    required this.color,
    required this.value,
  });

  final String label;
  final Color color;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label ',
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

String _spanLabel(TelemetryLapSpan span, int index) {
  final lap = span.lapNumber == null ? index + 1 : span.lapNumber!;
  final duration = (span.endMs - span.startMs).round();
  return '第 $lap 圈 · ${fmtLap(duration)}';
}

String _shortLabel(TelemetryRecordInfo info) {
  final parts = <String>[
    if ((info.trackName ?? '').trim().isNotEmpty) info.trackName!.trim(),
    if ((info.carName ?? '').trim().isNotEmpty) info.carName!.trim(),
  ];
  return parts.isEmpty ? info.name : parts.join(' · ');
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
