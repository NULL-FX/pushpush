import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/reveal.dart';
import '../../data/import/local_game_scanner.dart';
import '../../domain/entities/garage_entities.dart';
import '../providers/garage_providers.dart';
import '../widgets/driver_comparison_card.dart';
import '../widgets/lap_sector_table.dart';
import 'session_form_page.dart';

class GarageDetailPage extends ConsumerWidget {
  const GarageDetailPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(garageDetailProvider(sessionId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('数据详情'),
        actions: [
          IconButton(
            tooltip: AppStrings.refresh,
            onPressed: () => ref.invalidate(garageDetailProvider(sessionId)),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncValueView<GameSessionDetail?>(
        value: detail,
        isEmpty: (data) => data == null,
        emptyBuilder: (context) => const EmptyView(
          title: '记录不存在或已删除',
          icon: Icons.search_off,
        ),
        onRetry: () => ref.invalidate(garageDetailProvider(sessionId)),
        builder: (data) => _DetailBody(detail: data!),
      ),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.detail});

  final GameSessionDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final session = detail.session;
    final validLaps = detail.laps.where((lap) => lap.isValid).toList();

    final trackLengthM = session.trackLengthM ??
        (LocalGameScanner.trackLengthKmOf(session.trackName) == null
            ? null
            : (LocalGameScanner.trackLengthKmOf(session.trackName)! * 1000).round());
    final referenceAvgSpeed = (session.avgSpeedKph != null && session.avgSpeedKph! > 0)
        ? session.avgSpeedKph
        : averageSpeedKphFor(lapTimeMs: session.averageLapMs, trackLengthM: trackLengthM);

    final bestSector1 = _bestSector(validLaps.map((lap) => lap.sector1Ms));
    final bestSector2 = _bestSector(validLaps.map((lap) => lap.sector2Ms));
    final bestSector3 = _bestSector(validLaps.map((lap) => lap.sector3Ms));
    final hasSectorData = validLaps.any((lap) => lap.hasSectors);
    final theoreticalLapMs = bestSector1 != null && bestSector2 != null && bestSector3 != null
        ? bestSector1 + bestSector2 + bestSector3
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Reveal(
          index: 0,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          session.trackName,
                          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () async {
                          final changed = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(builder: (_) => SessionFormPage(initial: detail)),
                          );
                          if (changed == true) {
                            ref.invalidate(garageDetailProvider(session.id));
                            invalidateGarage(ref);
                          }
                        },
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text(AppStrings.edit),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${session.game} · ${session.carName} · ${session.sessionTypeLabel}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InfoChip(icon: Icons.schedule, label: fmtDateTime(session.startedAt)),
                      _InfoChip(icon: Icons.source_outlined, label: session.sourceLabel),
                      if (session.notes != null)
                        _InfoChip(icon: Icons.notes_outlined, label: session.notes!),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Reveal(
          index: 1,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 24,
                runSpacing: 16,
                children: [
                  _Metric(label: AppStrings.bestLap, value: fmtLap(session.bestLapMs)),
                  _Metric(label: AppStrings.averageLap, value: fmtLap(session.averageLapMs)),
                  _Metric(label: AppStrings.theoreticalLap, value: fmtLap(theoreticalLapMs)),
                  _Metric(label: AppStrings.maxSpeed, value: fmtSpeed(session.maxSpeedKph)),
                  _Metric(label: AppStrings.averageSpeed, value: fmtSpeed(referenceAvgSpeed)),
                  if (trackLengthM != null)
                    _Metric(label: AppStrings.trackLength, value: fmtTrackLength(trackLengthM)),
                  _Metric(label: AppStrings.totalTime, value: fmtRaceDuration(session.totalTimeMs)),
                  _Metric(label: AppStrings.laps, value: fmtLapCount(session.lapCount)),
                  _Metric(label: AppStrings.position, value: fmtPosition(session.position)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Reveal(
          index: 2,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.lapTrend, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 12),
                  if (validLaps.length < 2)
                    const EmptyView(title: AppStrings.noLapDetail, icon: Icons.show_chart)
                  else
                    SizedBox(height: 220, child: _LapChart(laps: validLaps)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Reveal(
          index: 3,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(AppStrings.sectorTable, style: theme.textTheme.titleSmall),
                      ),
                      if (trackLengthM != null)
                        Text(
                          fmtTrackLength(trackLengthM),
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.averageSpeedHint,
                    style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  if (validLaps.isEmpty)
                    const EmptyView(title: AppStrings.noLapDetail, icon: Icons.timer_outlined)
                  else if (!hasSectorData && session.maxSpeedKph == null)
                    Text(
                      AppStrings.sectorTableHint,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.5),
                    )
                  else
                    LapSectorTable(
                      laps: detail.laps,
                      trackLengthM: trackLengthM,
                      bestLapMs: session.bestLapMs,
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Reveal(
          index: 4,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.driverReference, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    '多人比赛可选择其他车手，参考其分段速度与走线节奏。',
                    style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  DriverComparisonCard(
                    opponents: detail.participants,
                    playerBestLapMs: session.bestLapMs,
                    playerSector1Ms: bestSector1,
                    playerSector2Ms: bestSector2,
                    playerSector3Ms: bestSector3,
                    playerAvgSpeedKph: referenceAvgSpeed,
                    playerMaxSpeedKph: session.maxSpeedKph,
                    trackLengthM: trackLengthM,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Reveal(
          index: 5,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.lapTimes, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  if (detail.laps.isEmpty)
                    const EmptyView(title: AppStrings.noLapDetail, icon: Icons.timer_outlined)
                  else
                    for (final lap in detail.laps) _LapRow(lap: lap, bestMs: session.bestLapMs),
                  if (session.lapsIncomplete(detail.laps))
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '圈速明细数量与总圈数不一致（${detail.laps.length}/${fmtLapCount(session.lapCount)}），可能未完整记录',
                        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.error),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => _confirmDelete(context, ref),
          style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
          icon: const Icon(Icons.delete_outline),
          label: const Text(AppStrings.delete),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.deleteConfirmTitle),
        content: const Text(AppStrings.deleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(garageRepositoryProvider).deleteSession(detail.session.id);
    ref.invalidate(garageDetailProvider(detail.session.id));
    invalidateGarage(ref);
    if (context.mounted) context.go('/garage');
  }

  static int? _bestSector(Iterable<int?> values) {
    final numbers = values.whereType<int>().where((value) => value > 0).toList();
    if (numbers.isEmpty) return null;
    numbers.sort();
    return numbers.first;
  }
}

class _LapChart extends StatelessWidget {
  const _LapChart({required this.laps});

  final List<GameLap> laps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final times = laps.map((lap) => lap.lapTimeMs).toList();
    final minMs = times.reduce((a, b) => a < b ? a : b);
    final maxMs = times.reduce((a, b) => a > b ? a : b);
    final minY = (minMs / 1000) - 0.5;
    final maxY = (maxMs / 1000) + 0.5;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (laps.length - 1).toDouble(),
        minY: minY,
        maxY: maxY,
        clipData: const FlClipData.all(),
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 58,
              interval: ((maxY - minY) / 4).clamp(0.2, 60),
              getTitlesWidget: (value, meta) => Text(
                fmtLap((value * 1000).round()),
                style: theme.textTheme.labelSmall,
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              interval: laps.length > 10 ? 5 : 1,
              getTitlesWidget: (value, meta) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('${value.toInt() + 1}', style: theme.textTheme.labelSmall),
              ),
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var index = 0; index < laps.length; index++)
                FlSpot(index.toDouble(), laps[index].lapTimeMs / 1000),
            ],
            isCurved: false,
            barWidth: 2,
            color: theme.colorScheme.primary,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

class _LapRow extends StatelessWidget {
  const _LapRow({required this.lap, required this.bestMs});

  final GameLap lap;
  final int? bestMs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final delta = bestMs == null ? null : lap.lapTimeMs - bestMs!;
    final isBest = bestMs != null && lap.lapTimeMs == bestMs;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text('L${lap.lapNumber}', style: theme.textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              fmtLap(lap.lapTimeMs),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
                color: lap.isValid ? null : theme.colorScheme.error,
                fontWeight: isBest ? FontWeight.w700 : null,
              ),
            ),
          ),
          if (!lap.isValid)
            Text(AppStrings.invalidLap, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.error))
          else if (delta != null && delta > 0)
            Text('+${(delta / 1000).toStringAsFixed(3)}', style: theme.textTheme.labelSmall)
          else if (isBest)
            Text('BEST', style: theme.textTheme.labelSmall?.copyWith(color: Colors.green)),
          if (lap.tyreCompound != null) ...[
            const SizedBox(width: 8),
            Text(lap.tyreCompound!, style: theme.textTheme.labelSmall),
          ],
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 260),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
