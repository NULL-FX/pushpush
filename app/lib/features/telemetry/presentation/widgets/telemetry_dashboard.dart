import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_kit.dart';
import '../../domain/entities/telemetry_frame.dart';
import '../../domain/entities/telemetry_layout.dart';
import 'telemetry_gauges.dart';

/// 遥测仪表盘：纯展示组件，实时页与回放页共用。
///
/// 卡片顺序、显隐与列数由 [layout] 决定；传入 [onReorder] 后可长按卡片
/// 直接拖动排序，实时页与回放页共用同一份持久化布局。
class TelemetryDashboard extends StatelessWidget {
  const TelemetryDashboard({
    super.key,
    this.frame,
    this.frames = const <TelemetryFrame>[],
    this.mapFrames = const <TelemetryFrame>[],
    this.layout = TelemetryLayout.defaults,
    this.onReorder,
    this.floatingCards = const <String>{},
    this.onToggleFloat,
  });

  /// 直接指定的当前帧，优先级高于 [frames]。
  final TelemetryFrame? frame;

  /// 备用帧列表，仅在 [frame] 为空时取最后一帧。
  final List<TelemetryFrame> frames;

  /// 用于整合赛道轮廓的位置采样；为空时退回 [frames]。
  final List<TelemetryFrame> mapFrames;

  /// 卡片顺序、显隐与列数。
  final TelemetryLayout layout;

  /// 拖动排序后的新顺序回调；为 null 时禁用拖动。
  final ValueChanged<List<String>>? onReorder;

  /// 已加入悬浮面板的卡片 ID。
  final Set<String> floatingCards;

  /// 点击卡片图钉时的回调；为 null 时不显示图钉。
  final ValueChanged<String>? onToggleFloat;

  TelemetryFrame? get _active {
    if (frame != null) return frame;
    return frames.isEmpty ? null : frames.last;
  }

  @override
  Widget build(BuildContext context) {
    final active = _active;
    if (active == null) {
      return const _DashboardEmpty();
    }
    final cards = layout.visibleCards;
    if (cards.isEmpty) {
      return const _DashboardAllHidden();
    }
    final map = mapFrames.isNotEmpty ? mapFrames : frames;

    return LayoutBuilder(
      builder: (context, constraints) {
        // 双列在窄屏会自动退回单列，避免轮胎卡片被压得过窄。
        final twoColumns =
            (layout.columns == 2 ||
                (layout.columns == 0 && constraints.maxWidth >= 760)) &&
            constraints.maxWidth >= 560 &&
            cards.length >= 2;
        if (!twoColumns) {
          return _cardColumn(cards, active, map);
        }
        final left = <String>[];
        final right = <String>[];
        for (var i = 0; i < cards.length; i++) {
          (i.isEven ? left : right).add(cards[i]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _cardColumn(left, active, map)),
            const SizedBox(width: AppTheme.gap),
            Expanded(child: _cardColumn(right, active, map)),
          ],
        );
      },
    );
  }

  /// 卡片按顺序排成一列，高度互不牵连（简化版瀑布流）。
  Widget _cardColumn(
    List<String> ids,
    TelemetryFrame active,
    List<TelemetryFrame> map,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < ids.length; i++) ...[
          if (i > 0) const SizedBox(height: AppTheme.gap),
          _maybeDraggable(ids[i], active, map),
        ],
      ],
    );
  }

  Widget _maybeDraggable(
    String id,
    TelemetryFrame active,
    List<TelemetryFrame> map,
  ) {
    Widget cardFor() => _buildCard(id, active, map);
    final onReorder = this.onReorder;
    if (onReorder == null) return cardFor();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 320.0;
        return LongPressDraggable<String>(
          data: id,
          hapticFeedbackOnStart: true,
          feedback: SizedBox(
            width: width,
            child: Material(
              color: Colors.transparent,
              child: Opacity(opacity: 0.94, child: cardFor()),
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: cardFor()),
          child: DragTarget<String>(
            onWillAcceptWithDetails: (details) => details.data != id,
            onAcceptWithDetails: (details) {
              final next = List<String>.of(layout.order);
              final from = next.indexOf(details.data);
              final to = next.indexOf(id);
              if (from < 0 || to < 0 || from == to) return;
              final moved = next.removeAt(from);
              next.insert(to, moved);
              onReorder(next);
            },
            builder: (context, candidates, rejected) {
              final highlight = candidates.isNotEmpty;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.panelRadius + 2),
                  border: Border.all(
                    color: highlight ? AppTheme.accent : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: cardFor(),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCard(
    String id,
    TelemetryFrame active,
    List<TelemetryFrame> map,
  ) {
    switch (id) {
      case TelemetryLayout.trackCard:
        return _panel(
          id,
          '赛道位置',
          'TRACK',
          TrackPositionMap(frames: map, currentFrame: active),
        );
      case TelemetryLayout.lapCard:
        return _panel(id, '圈速', 'LAPS', _LapTimes(frame: active));
      case TelemetryLayout.rpmCard:
        return _panel(
          id,
          '转速',
          'RPM',
          RpmBar(rpm: active.rpm, maxRpm: active.maxRpm),
        );
      case TelemetryLayout.pedalsCard:
        return _panel(
          id,
          '踏板',
          'PEDALS',
          PedalBars(
            throttle: active.throttle,
            brake: active.brake,
            clutch: active.clutch,
            height: 100,
          ),
        );
      case TelemetryLayout.steeringCard:
        return _panel(
          id,
          '方向盘',
          'STEERING',
          SteeringIndicator(steer: active.steer),
        );
      case TelemetryLayout.gforceCard:
        return _panel(id, 'G 值', 'G-FORCE', _GForce(frame: active));
      case TelemetryLayout.tyrePressureCard:
        return _panel(id, '胎压', 'PRESSURES', TyrePressureGrid(frame: active));
      case TelemetryLayout.tyreTempCard:
        return _panel(id, '胎温', 'TEMPS', TyreTempGrid(frame: active));
      case TelemetryLayout.tyreWearCard:
        return _panel(
          id,
          '磨损与刹车温度',
          'WEAR / BRAKE',
          TyreWearGrid(frame: active),
        );
      case TelemetryLayout.fuelCard:
        return _panel(id, '油量', 'FUEL', _FuelBar(fuelL: active.fuelL));
      case TelemetryLayout.sessionCard:
      default:
        return _panel(id, '场次信息', 'SESSION', _SessionInfo(frame: active));
    }
  }

  /// 卡片面板；[onToggleFloat] 存在时在标题右侧显示悬浮图钉。
  Widget _panel(String id, String title, String eyebrow, Widget child) {
    final onToggleFloat = this.onToggleFloat;
    final floating = floatingCards.contains(id);
    return _SectionPanel(
      title: title,
      eyebrow: eyebrow,
      trailing: onToggleFloat == null
          ? null
          : IconButton(
              tooltip: floating ? '取消悬浮' : '悬浮显示',
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              onPressed: () => onToggleFloat(id),
              icon: Icon(
                floating ? Icons.push_pin : Icons.push_pin_outlined,
                size: 17,
                color: floating ? AppTheme.accent : null,
              ),
            ),
      child: child,
    );
  }
}

class _DashboardAllHidden extends StatelessWidget {
  const _DashboardAllHidden();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPanel(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.dashboard_customize_outlined,
            size: 32,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 10),
          Text('已隐藏全部遥测卡片', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            '点击页面上方的「布局」，重新选择要显示的卡片。',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardEmpty extends StatelessWidget {
  const _DashboardEmpty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPanel(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.speed_outlined,
            size: 34,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 10),
          Text('暂无遥测数据', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            '启动 ACC 或 AC 并进入赛道后自动读取。',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionPanel extends StatelessWidget {
  const _SectionPanel({
    required this.title,
    required this.eyebrow,
    required this.child,
    this.trailing,
  });

  final String title;
  final String eyebrow;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            eyebrow: eyebrow,
            title: title,
            showRule: false,
            trailing: trailing,
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _Info {
  const _Info(this.label, this.value);

  final String label;
  final String value;
}

class _LapTimes extends StatelessWidget {
  const _LapTimes({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    final items = <_Info>[
      _Info('当前圈', frame.lapNumber == null ? '—' : '${frame.lapNumber}'),
      _Info('名次', frame.position == null ? '—' : '${frame.position}'),
      _Info('位置', frame.inPit ? '维修区' : '赛道'),
      _Info('当前圈速', fmtLap(frame.currentLapMs)),
      _Info('上一圈', fmtLap(frame.lastLapMs)),
      _Info('最快圈', fmtLap(frame.bestLapMs)),
    ];
    return _InfoGrid(items: items);
  }
}

class _SessionInfo extends StatelessWidget {
  const _SessionInfo({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    final items = <_Info>[
      _Info('游戏', _text(frame.game)),
      _Info('赛道', _text(frame.trackName)),
      _Info('车型', _text(frame.carName)),
      _Info('比赛类型', _text(frame.sessionType)),
      _Info('当前圈', frame.lapNumber == null ? '—' : '${frame.lapNumber}'),
      _Info('名次', frame.position == null ? '—' : '${frame.position}'),
    ];
    return _InfoGrid(items: items);
  }
}

/// 场次 / 圈速共用的自适应信息网格。
class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.items});

  final List<_Info> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 520 ? 3 : 2;
        const gap = 12.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: 12,
          children: [
            for (final item in items)
              SizedBox(
                width: width > 0 ? width : null,
                child: _InfoTile(label: item.label, value: item.value),
              ),
          ],
        );
      },
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});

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
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// G 值卡片：圆盘 + 三轴读数。
class _GForce extends StatelessWidget {
  const _GForce({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GGauge(gLat: frame.gLat, gLon: frame.gLon),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _GValue(label: '横向', value: frame.gLat),
              const SizedBox(height: 8),
              _GValue(label: '纵向', value: frame.gLon),
              const SizedBox(height: 8),
              _GValue(label: '垂直', value: frame.gVert),
            ],
          ),
        ),
        Text(
          '±2G',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _GValue extends StatelessWidget {
  const _GValue({required this.label, required this.value});

  final String label;
  final double value;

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
          value.isFinite ? '${value.toStringAsFixed(1)} G' : '—',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _FuelBar extends StatelessWidget {
  const _FuelBar({required this.fuelL});

  final double fuelL;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fuel = fuelL.isFinite ? fuelL.clamp(0.0, 100.0).toDouble() : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              fuel.toStringAsFixed(1),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                'L',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const Spacer(),
            Text(
              '0–100 L 参考刻度',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 8,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.8,
                  ),
                ),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: fuel / 100,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: theme.colorScheme.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text('0', style: _axisStyle(context)),
            const Spacer(),
            Text('50', style: _axisStyle(context)),
            const Spacer(),
            Text('100 L', style: _axisStyle(context)),
          ],
        ),
      ],
    );
  }
}

TextStyle? _axisStyle(BuildContext context) {
  return Theme.of(context).textTheme.labelSmall?.copyWith(
    fontSize: 10,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );
}

String _text(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? '—' : text;
}
