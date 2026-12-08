import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// 遥测板块的两个子页面。
enum TelemetrySection { live, history }

/// 实时遥测 / 历史数据的分段切换。
class TelemetrySectionTabs extends StatelessWidget {
  const TelemetrySectionTabs({super.key, required this.current});

  final TelemetrySection current;

  static String routeOf(TelemetrySection section) {
    return switch (section) {
      TelemetrySection.live => '/telemetry',
      TelemetrySection.history => '/telemetry/history',
    };
  }

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<TelemetrySection>(
      segments: const [
        ButtonSegment(
          value: TelemetrySection.live,
          icon: Icon(Icons.sensors, size: 16),
          label: Text('实时遥测'),
        ),
        ButtonSegment(
          value: TelemetrySection.history,
          icon: Icon(Icons.history, size: 16),
          label: Text('历史数据'),
        ),
      ],
      selected: {current},
      showSelectedIcon: false,
      style: const ButtonStyle(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onSelectionChanged: (selection) {
        final target = selection.first;
        if (target == current) return;
        context.go(routeOf(target));
      },
    );
  }
}
