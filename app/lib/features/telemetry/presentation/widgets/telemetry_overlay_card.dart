import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/telemetry_frame.dart';
import '../../domain/entities/telemetry_layout.dart';

/// 独立悬浮窗中的单张遥测卡片：沿用软件内的配色与数据层级，
/// 数值与条形使用轻量补间动画，窗口本身由系统置顶并可拖到屏幕任意位置。
class TelemetryOverlayCard extends StatelessWidget {
  const TelemetryOverlayCard({
    super.key,
    required this.cardId,
    required this.frame,
    required this.onClose,
    required this.onDrag,
  });

  final String cardId;
  final TelemetryFrame? frame;
  final VoidCallback onClose;
  final VoidCallback onDrag;

  @override
  Widget build(BuildContext context) {
    final title = TelemetryLayout.titles[cardId] ?? '遥测';
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduceMotion ? 1 : 0, end: 1),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        if (reduceMotion) return child!;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 12),
            child: Transform.scale(scale: 0.97 + 0.03 * value, child: child),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.panel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.accent.withValues(alpha: 0.34)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.38),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (_) => onDrag(),
              child: SizedBox(
                height: 36,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 4, 0),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.drag_indicator,
                        size: 15,
                        color: AppTheme.textTertiary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      IconButton(
                        tooltip: '关闭悬浮窗',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 26,
                          minHeight: 26,
                        ),
                        onPressed: onClose,
                        icon: const Icon(Icons.close, size: 15),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppTheme.hairline),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(13, 10, 13, 12),
                child: frame == null
                    ? Center(
                        child: Text(
                          '等待遥测数据…',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      )
                    : _body(context, frame!),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, TelemetryFrame frame) {
    switch (cardId) {
      case TelemetryLayout.sessionCard:
        return _SessionBody(frame: frame);
      case TelemetryLayout.lapCard:
        return _LapBody(frame: frame);
      case TelemetryLayout.rpmCard:
        return _RpmBody(frame: frame);
      case TelemetryLayout.pedalsCard:
        return _PedalsBody(frame: frame);
      case TelemetryLayout.steeringCard:
        return _SteeringBody(frame: frame);
      case TelemetryLayout.gforceCard:
        return _GForceBody(frame: frame);
      case TelemetryLayout.tyrePressureCard:
        return _TyrePressureBody(frame: frame);
      case TelemetryLayout.tyreTempCard:
        return _TyreTempBody(frame: frame);
      case TelemetryLayout.tyreWearCard:
        return _TyreWearBody(frame: frame);
      case TelemetryLayout.fuelCard:
        return _FuelBody(frame: frame);
      case TelemetryLayout.trackCard:
        return _TrackBody(frame: frame);
      default:
        return const SizedBox.shrink();
    }
  }
}

class _SessionBody extends StatelessWidget {
  const _SessionBody({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _InfoRow(
          label: '游戏 / 场次',
          value: '${_text(frame.game)} · ${_text(frame.sessionType)}',
        ),
        _InfoRow(label: '赛道', value: _text(frame.trackName)),
        _InfoRow(label: '车型', value: _text(frame.carName)),
      ],
    );
  }

  static String _text(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? '—' : text;
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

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
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _LapBody extends StatelessWidget {
  const _LapBody({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _LapRow(
          label: '当前圈',
          milliseconds: frame.currentLapMs,
          emphasized: true,
        ),
        _LapRow(label: '上一圈', milliseconds: frame.lastLapMs),
        _LapRow(
          label: '最快圈',
          milliseconds: frame.bestLapMs,
          color: AppTheme.success,
        ),
      ],
    );
  }
}

class _LapRow extends StatelessWidget {
  const _LapRow({
    required this.label,
    required this.milliseconds,
    this.emphasized = false,
    this.color,
  });

  final String label;
  final int? milliseconds;
  final bool emphasized;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style =
        (emphasized ? theme.textTheme.titleLarge : theme.textTheme.bodyLarge)
            ?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const Spacer(),
        if (milliseconds == null)
          Text('—', style: style)
        else
          _AnimatedNumber(
            value: milliseconds!.toDouble(),
            format: (value) => fmtLap(value.round()),
            style: style,
            duration: const Duration(milliseconds: 140),
          ),
      ],
    );
  }
}

class _RpmBody extends StatelessWidget {
  const _RpmBody({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = frame.maxRpm > 0
        ? (frame.rpm / frame.maxRpm).clamp(0.0, 1.0)
        : 0.0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            _AnimatedNumber(
              value: frame.rpm.toDouble(),
              format: (value) => value.round().toString(),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
                height: 1,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              frame.maxRpm > 0 ? '/ ${frame.maxRpm} rpm' : 'rpm',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _RatioBar(
          ratio: ratio,
          color: ratio >= 0.92 ? AppTheme.signal : AppTheme.accent,
          height: 10,
        ),
      ],
    );
  }
}

class _PedalsBody extends StatelessWidget {
  const _PedalsBody({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _PedalRow(label: '油门', value: frame.throttle, color: AppTheme.accent),
        _PedalRow(label: '刹车', value: frame.brake, color: AppTheme.signal),
        _PedalRow(label: '离合', value: frame.clutch, color: AppTheme.info),
      ],
    );
  }
}

class _PedalRow extends StatelessWidget {
  const _PedalRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    return Row(
      children: [
        SizedBox(
          width: 30,
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: _RatioBar(ratio: ratio, color: color, height: 8),
        ),
        SizedBox(
          width: 40,
          child: Text(
            '${(ratio * 100).round()}%',
            textAlign: TextAlign.right,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _SteeringBody extends StatelessWidget {
  const _SteeringBody({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final steer = frame.steer.isFinite
        ? frame.steer.clamp(-1.0, 1.0).toDouble()
        : 0.0;
    final percent = (steer * 100).round();
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          percent == 0 ? '0%' : '${percent > 0 ? '右' : '左'} ${percent.abs()}%',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 14,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 5,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Container(width: 1.5, height: 12, color: AppTheme.hairline),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: steer),
                duration: _motionDuration(
                  context,
                  const Duration(milliseconds: 160),
                ),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) =>
                    Align(alignment: Alignment(value, 0), child: child),
                child: Container(
                  width: 9,
                  height: 14,
                  decoration: BoxDecoration(
                    color: AppTheme.accent,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GForceBody extends StatelessWidget {
  const _GForceBody({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _GValue(label: '横向 G', value: frame.gLat),
              const SizedBox(height: 10),
              _GValue(label: '纵向 G', value: frame.gLon),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 72,
          height: 66,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.45,
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.hairline),
          ),
          child: Stack(
            children: [
              Center(
                child: Container(
                  width: 1,
                  height: double.infinity,
                  color: AppTheme.hairline,
                ),
              ),
              Center(
                child: Container(
                  width: double.infinity,
                  height: 1,
                  color: AppTheme.hairline,
                ),
              ),
              TweenAnimationBuilder<Offset>(
                tween: Tween<Offset>(
                  end: Offset(
                    frame.gLat.isFinite ? frame.gLat.clamp(-1.0, 1.0) : 0,
                    frame.gLon.isFinite ? frame.gLon.clamp(-1.0, 1.0) : 0,
                  ),
                ),
                duration: _motionDuration(
                  context,
                  const Duration(milliseconds: 180),
                ),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) => Align(
                  alignment: Alignment(value.dx, value.dy),
                  child: child,
                ),
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: AppTheme.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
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
        const SizedBox(width: 8),
        _AnimatedNumber(
          value: value.isFinite ? value : 0,
          format: (value) => '${value.toStringAsFixed(1)} G',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _TyrePressureBody extends StatelessWidget {
  const _TyrePressureBody({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    return _TyreGrid(
      frame: frame,
      valueOf: (index) =>
          frame.tyrePressures.length > index ? frame.tyrePressures[index] : 0,
      format: (value) => value.toStringAsFixed(1),
      unit: 'psi',
    );
  }
}

class _TyreTempBody extends StatelessWidget {
  const _TyreTempBody({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    return _TyreGrid(
      frame: frame,
      valueOf: (index) => _averageTemp(frame, index),
      format: (value) => value.toStringAsFixed(0),
      unit: '℃',
      colorOf: _tempColor,
    );
  }

  static double _averageTemp(TelemetryFrame frame, int index) {
    double valueAt(List<double> values) =>
        values.length > index && values[index].isFinite ? values[index] : 0;
    final inner = valueAt(frame.tyreInnerTemps);
    final middle = valueAt(frame.tyreMiddleTemps);
    final outer = valueAt(frame.tyreOuterTemps);
    if (inner == 0 && middle == 0 && outer == 0) {
      return valueAt(frame.tyreTemps);
    }
    return (inner + middle + outer) / 3;
  }
}

class _TyreWearBody extends StatelessWidget {
  const _TyreWearBody({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const labels = ['FL', 'FR', 'RL', 'RR'];
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (var i = 0; i < 4; i++)
          Row(
            children: [
              SizedBox(
                width: 24,
                child: Text(
                  labels[i],
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: _RatioBar(
                  ratio: (1 - _wearAt(i)).clamp(0.0, 1.0),
                  color: i < 2 ? AppTheme.accent : AppTheme.info,
                  height: 7,
                ),
              ),
              SizedBox(
                width: 40,
                child: Text(
                  '${((1 - _wearAt(i)) * 100).round()}%',
                  textAlign: TextAlign.right,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  double _wearAt(int index) {
    if (frame.tyreWear.length <= index) return 0;
    final value = frame.tyreWear[index];
    return value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
  }
}

class _FuelBody extends StatelessWidget {
  const _FuelBody({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fuel = frame.fuelL.isFinite ? frame.fuelL.clamp(0.0, 200.0) : 0.0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            _AnimatedNumber(
              value: fuel,
              format: (value) => value.toStringAsFixed(1),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
                height: 1,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'L',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _RatioBar(ratio: fuel / 100, color: AppTheme.info, height: 9),
      ],
    );
  }
}

class _TrackBody extends StatelessWidget {
  const _TrackBody({required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final position = frame.trackPosition;
    final ratio = position == null || !position.isFinite
        ? 0.0
        : position.clamp(0.0, 1.0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            _AnimatedNumber(
              value: ratio * 100,
              format: (value) => value.toStringAsFixed(1),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
                height: 1,
              ),
            ),
            const SizedBox(width: 3),
            Text(
              '%',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            if (frame.lapNumber != null)
              Text(
                '第 ${frame.lapNumber} 圈',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _RatioBar(ratio: ratio, color: AppTheme.accent, height: 9),
      ],
    );
  }
}

class _TyreGrid extends StatelessWidget {
  const _TyreGrid({
    required this.frame,
    required this.valueOf,
    required this.format,
    required this.unit,
    this.colorOf,
  });

  final TelemetryFrame frame;
  final double Function(int index) valueOf;
  final String Function(double value) format;
  final String unit;
  final Color Function(double value)? colorOf;

  @override
  Widget build(BuildContext context) {
    const labels = ['FL', 'FR', 'RL', 'RR'];
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Row(
          children: [
            Expanded(child: _cell(context, labels[0], 0)),
            const SizedBox(width: 8),
            Expanded(child: _cell(context, labels[1], 1)),
          ],
        ),
        Row(
          children: [
            Expanded(child: _cell(context, labels[2], 2)),
            const SizedBox(width: 8),
            Expanded(child: _cell(context, labels[3], 3)),
          ],
        ),
      ],
    );
  }

  Widget _cell(BuildContext context, String label, int index) {
    final theme = Theme.of(context);
    final value = valueOf(index);
    final accent = colorOf?.call(value);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppTheme.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: accent ?? theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              _AnimatedNumber(
                value: value,
                format: format,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 3),
              Text(
                unit,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RatioBar extends StatelessWidget {
  const _RatioBar({
    required this.ratio,
    required this.color,
    required this.height,
  });

  final double ratio;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: ratio.clamp(0.0, 1.0)),
          duration: _motionDuration(context, const Duration(milliseconds: 170)),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: value,
              heightFactor: 1,
              child: child,
            ),
          ),
          child: ColoredBox(color: color),
        ),
      ),
    );
  }
}

class _AnimatedNumber extends StatelessWidget {
  const _AnimatedNumber({
    required this.value,
    required this.format,
    this.style,
    this.duration = const Duration(milliseconds: 170),
  });

  final double value;
  final String Function(double value) format;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.isFinite ? value : 0),
      duration: _motionDuration(context, duration),
      curve: Curves.easeOutCubic,
      builder: (context, animated, child) => Text(
        format(animated),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }
}

/// 系统开启「减少动态效果」时，动画立即完成而不是播放。
Duration _motionDuration(BuildContext context, Duration duration) {
  return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

Color _tempColor(double celsius) {
  const cold = Color(0xFF57A9FF);
  const ideal = Color(0xFF4CD47A);
  const hot = Color(0xFFFF5A4E);
  if (celsius <= 60) return cold;
  if (celsius < 85) {
    return Color.lerp(cold, ideal, (celsius - 60) / 25) ?? ideal;
  }
  if (celsius <= 105) {
    return Color.lerp(ideal, hot, (celsius - 85) / 20) ?? ideal;
  }
  return hot;
}
