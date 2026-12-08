import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/garage_entities.dart';
import 'lap_sector_table.dart';

/// 多人比赛：选择其他车手作为速度/分段参考。
class DriverComparisonCard extends StatefulWidget {
  const DriverComparisonCard({
    super.key,
    required this.opponents,
    this.playerBestLapMs,
    this.playerSector1Ms,
    this.playerSector2Ms,
    this.playerSector3Ms,
    this.playerAvgSpeedKph,
    this.playerMaxSpeedKph,
    this.trackLengthM,
  });

  final List<GameParticipant> opponents;
  final int? playerBestLapMs;
  final int? playerSector1Ms;
  final int? playerSector2Ms;
  final int? playerSector3Ms;
  final double? playerAvgSpeedKph;
  final double? playerMaxSpeedKph;
  final int? trackLengthM;

  @override
  State<DriverComparisonCard> createState() => _DriverComparisonCardState();
}

class _DriverComparisonCardState extends State<DriverComparisonCard> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final opponents = widget.opponents.where((item) => !item.isPlayer).toList();

    if (opponents.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          '本场未记录其他车手数据。使用 ACC 成绩文件（Results/Race.json）导入多人比赛时，可选择对手进行分段与速度对比。',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.5),
        ),
      );
    }

    GameParticipant? rival;
    for (final item in opponents) {
      if (item.id == _selectedId) {
        rival = item;
        break;
      }
    }
    rival ??= opponents.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '选择参考车手',
                style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
            DropdownButton<String>(
              value: rival.id,
              isDense: true,
              underline: const SizedBox.shrink(),
              items: [
                for (final item in opponents)
                  DropdownMenuItem(
                    value: item.id,
                    child: Text(
                      item.position == null ? item.name : 'P${item.position} ${item.name}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _selectedId = value),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _ComparisonRow(
          label: '最快圈',
          mine: fmtLap(widget.playerBestLapMs),
          rival: fmtLap(rival.bestLapMs),
          deltaMs: _delta(rival.bestLapMs, widget.playerBestLapMs),
          lowerIsBetter: true,
        ),
        _ComparisonRow(
          label: '平均速度',
          mine: fmtSpeed(widget.playerAvgSpeedKph),
          rival: fmtSpeed(rival.avgSpeedKph ?? averageSpeedKphFor(lapTimeMs: rival.averageLapMs, trackLengthM: widget.trackLengthM)),
          deltaMs: null,
          lowerIsBetter: false,
        ),
        _ComparisonRow(
          label: '最高速度',
          mine: fmtSpeed(widget.playerMaxSpeedKph),
          rival: fmtSpeed(rival.maxSpeedKph),
          deltaMs: null,
          lowerIsBetter: false,
        ),
        _ComparisonRow(
          label: 'S1',
          mine: fmtSector(widget.playerSector1Ms),
          rival: fmtSector(rival.sector1Ms),
          deltaMs: _delta(rival.sector1Ms, widget.playerSector1Ms),
          lowerIsBetter: true,
        ),
        _ComparisonRow(
          label: 'S2',
          mine: fmtSector(widget.playerSector2Ms),
          rival: fmtSector(rival.sector2Ms),
          deltaMs: _delta(rival.sector2Ms, widget.playerSector2Ms),
          lowerIsBetter: true,
        ),
        _ComparisonRow(
          label: 'S3',
          mine: fmtSector(widget.playerSector3Ms),
          rival: fmtSector(rival.sector3Ms),
          deltaMs: _delta(rival.sector3Ms, widget.playerSector3Ms),
          lowerIsBetter: true,
        ),
        const SizedBox(height: 8),
        Text(
          _advice(rival),
          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.5),
        ),
      ],
    );
  }

  static int? _delta(int? rivalMs, int? mineMs) {
    if (rivalMs == null || mineMs == null) return null;
    return mineMs - rivalMs;
  }

  String _advice(GameParticipant rival) {
    final segments = <String>[];
    final name = rival.name;
    for (final entry in {
      'S1': [rival.sector1Ms, widget.playerSector1Ms],
      'S2': [rival.sector2Ms, widget.playerSector2Ms],
      'S3': [rival.sector3Ms, widget.playerSector3Ms],
    }.entries) {
      final delta = _delta(entry.value[0], entry.value[1]);
      if (delta != null && delta > 50) {
        segments.add('${entry.key} 落后 ${(delta / 1000).toStringAsFixed(3)}s');
      }
    }
    if (segments.isEmpty) {
      return '与 $name 的分段接近，可参考对方的平均速度与最高速度调整齿比与出弯节奏。';
    }
    return '参考 $name：${segments.join('、')}。建议对比该段刹车点与出弯油门的开度，先追回分段再拼整圈。';
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.label,
    required this.mine,
    required this.rival,
    required this.deltaMs,
    required this.lowerIsBetter,
  });

  final String label;
  final String mine;
  final String rival;
  final int? deltaMs;
  final bool lowerIsBetter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final delta = deltaMs;
    final faster = delta == null || delta == 0
        ? null
        : (lowerIsBetter ? delta < 0 : delta > 0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(
              mine,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodySmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
          SizedBox(
            width: 96,
            child: Text(
              rival,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          SizedBox(
            width: 78,
            child: Text(
              delta == null || delta == 0
                  ? '—'
                  : '${delta > 0 ? '+' : '-'}${(delta.abs() / 1000).toStringAsFixed(3)}',
              textAlign: TextAlign.right,
              style: theme.textTheme.labelSmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
                color: faster == null ? theme.colorScheme.onSurfaceVariant : (faster ? Colors.green : theme.colorScheme.error),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
