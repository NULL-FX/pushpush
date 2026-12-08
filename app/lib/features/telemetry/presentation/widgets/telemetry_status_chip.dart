import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/entities/telemetry_status.dart';

/// 遥测连接状态徽章。
///
/// 状态、图标与语义色集中在一处，遥测页 / 设置页 / 帮助页共用，
/// 避免同一状态在不同页面出现不同颜色。
class TelemetryStatusChip extends StatelessWidget {
  const TelemetryStatusChip({super.key, required this.status});

  final TelemetryStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    switch (status.status) {
      case TelemetryConnectionStatus.connected:
        return const StatusChip(
          label: '已连接',
          color: AppTheme.success,
          icon: Icons.sensors,
        );
      case TelemetryConnectionStatus.connecting:
        return StatusChip(
          label: '检测中',
          color: theme.colorScheme.primary,
          icon: Icons.sensors,
        );
      case TelemetryConnectionStatus.error:
        return const StatusChip(
          label: '读取异常',
          color: AppTheme.signal,
          icon: Icons.error_outline,
        );
      case TelemetryConnectionStatus.disconnected:
        return StatusChip(
          label: '未检测到游戏',
          color: theme.colorScheme.onSurfaceVariant,
          icon: Icons.sensors_off_outlined,
        );
    }
  }
}
