import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/garage_entities.dart';

/// 单圈平均速度：优先使用采样值，否则用赛道长度与圈速换算。
double? lapAverageSpeedKph(GameLap lap, int? trackLengthM) {
  if (lap.avgSpeedKph != null && lap.avgSpeedKph! > 0) return lap.avgSpeedKph;
  return averageSpeedKphFor(
    lapTimeMs: lap.lapTimeMs,
    trackLengthM: trackLengthM,
  );
}

double? averageSpeedKphFor({required int? lapTimeMs, required int? trackLengthM}) {
  if (lapTimeMs == null || lapTimeMs <= 0) return null;
  if (trackLengthM == null || trackLengthM <= 0) return null;
  return (trackLengthM / 1000) / (lapTimeMs / 3600000);
}

/// 分段与速度明细表。
///
/// 每圈展示 S1/S2/S3 耗时、单圈、最高速、平均速；
/// 底部给出「最佳分段理论圈」与「平均分段」两行参考值。
class LapSectorTable extends StatelessWidget {
  const LapSectorTable({
    super.key,
    required this.laps,
    required this.trackLengthM,
    this.bestLapMs,
  });

  final List<GameLap> laps;
  final int? trackLengthM;
  final int? bestLapMs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = laps.where((lap) => lap.isValid).toList();

    final bestS1 = _bestOf(rows.map((lap) => lap.sector1Ms));
    final bestS2 = _bestOf(rows.map((lap) => lap.sector2Ms));
    final bestS3 = _bestOf(rows.map((lap) => lap.sector3Ms));
    final bestSectorLapMs = bestS1 != null && bestS2 != null && bestS3 != null ? bestS1 + bestS2 + bestS3 : null;

    final withSectors = rows.where((lap) => lap.hasSectors).toList();
    final avgS1 = _averageOf(withSectors.map((lap) => lap.sector1Ms));
    final avgS2 = _averageOf(withSectors.map((lap) => lap.sector2Ms));
    final avgS3 = _averageOf(withSectors.map((lap) => lap.sector3Ms));

    final speeds = rows.map((lap) => lapAverageSpeedKph(lap, trackLengthM)).whereType<double>().toList();
    final avgSpeed = speeds.isEmpty ? null : speeds.reduce((a, b) => a + b) / speeds.length;
    final maxSpeed = _bestOfDouble(rows.map((lap) => lap.maxSpeedKph));

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 18,
        headingRowHeight: 34,
        dataRowMinHeight: 30,
        dataRowMaxHeight: 36,
        headingTextStyle: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        dataTextStyle: theme.textTheme.bodySmall,
        columns: const [
          DataColumn(label: Text('圈')),
          DataColumn(label: Text('S1'), numeric: true),
          DataColumn(label: Text('S2'), numeric: true),
          DataColumn(label: Text('S3'), numeric: true),
          DataColumn(label: Text('单圈'), numeric: true),
          DataColumn(label: Text('最高速'), numeric: true),
          DataColumn(label: Text('平均速'), numeric: true),
        ],
        rows: [
          for (final lap in rows)
            DataRow(
              cells: [
                DataCell(
                  Text(
                    'L${lap.lapNumber}',
                    style: lap.lapTimeMs == bestLapMs
                        ? const TextStyle(fontWeight: FontWeight.w700, color: Colors.green)
                        : null,
                  ),
                ),
                _cell(lap.sector1Ms, bestS1),
                _cell(lap.sector2Ms, bestS2),
                _cell(lap.sector3Ms, bestS3),
                DataCell(Text(fmtLap(lap.lapTimeMs))),
                DataCell(Text(fmtSpeed(lap.maxSpeedKph))),
                DataCell(Text(fmtSpeed(lapAverageSpeedKph(lap, trackLengthM)))),
              ],
            ),
          if (rows.isNotEmpty)
            DataRow(
              color: WidgetStatePropertyAll(theme.colorScheme.primary.withValues(alpha: 0.06)),
              cells: [
                const DataCell(Text('理论', style: TextStyle(fontWeight: FontWeight.w700))),
                DataCell(Text(fmtSector(bestS1))),
                DataCell(Text(fmtSector(bestS2))),
                DataCell(Text(fmtSector(bestS3))),
                DataCell(
                  Text(
                    fmtLap(bestSectorLapMs),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                DataCell(Text(fmtSpeed(maxSpeed))),
                DataCell(Text(fmtSpeed(avgSpeed))),
              ],
            ),
          if (rows.isNotEmpty)
            DataRow(
              cells: [
                const DataCell(Text('均值')),
                DataCell(Text(fmtSector(avgS1))),
                DataCell(Text(fmtSector(avgS2))),
                DataCell(Text(fmtSector(avgS3))),
                DataCell(Text(fmtLap(_averageOf(rows.map((lap) => lap.lapTimeMs))))),
                DataCell(Text(fmtSpeed(maxSpeed))),
                DataCell(Text(fmtSpeed(avgSpeed))),
              ],
            ),
        ],
      ),
    );
  }

  DataCell _cell(int? value, int? best) {
    final isBest = value != null && best != null && value == best;
    return DataCell(
      Text(
        fmtSector(value),
        style: isBest ? const TextStyle(color: Colors.green, fontWeight: FontWeight.w700) : null,
      ),
    );
  }

  static int? _bestOf(Iterable<int?> values) {
    final numbers = values.whereType<int>().where((value) => value > 0).toList();
    if (numbers.isEmpty) return null;
    numbers.sort();
    return numbers.first;
  }

  static double? _bestOfDouble(Iterable<double?> values) {
    final numbers = values.whereType<double>().where((value) => value > 0).toList();
    if (numbers.isEmpty) return null;
    numbers.sort();
    return numbers.last;
  }

  static int? _averageOf(Iterable<int?> values) {
    final numbers = values.whereType<int>().where((value) => value > 0).toList();
    if (numbers.isEmpty) return null;
    return (numbers.reduce((a, b) => a + b) / numbers.length).round();
  }
}
