import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/telemetry_frame.dart';

/// 大号车速数字 + km/h。
class SpeedGauge extends StatelessWidget {
  const SpeedGauge({super.key, required this.speedKph});

  final double speedKph;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = speedKph.isFinite ? speedKph.round().clamp(0, 999) : 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('车速', style: _labelStyle(context)),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                '$value',
                key: const Key('telemetry-speed-value'),
                maxLines: 1,
                style: _dataStyle(
                  fontSize: 58,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                'km/h',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 挡位：-1 → R，0 → N，其余显示数字。
class GearGauge extends StatelessWidget {
  const GearGauge({super.key, required this.gear});

  final int gear;

  @override
  Widget build(BuildContext context) {
    final label = gear < 0 ? 'R' : (gear == 0 ? 'N' : '$gear');
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('挡位', style: _labelStyle(context)),
        const SizedBox(height: 2),
        Container(
          width: 74,
          height: 74,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: AppTheme.accent,
            border: Border.all(color: AppTheme.accentDeep),
          ),
          child: Text(
            label,
            key: const Key('telemetry-gear-value'),
            style: _dataStyle(
              fontSize: 40,
              color: const Color(0xFF121417),
              letterSpacing: -1,
            ),
          ),
        ),
      ],
    );
  }
}

/// 分段式转速条，末段按 [maxRpm]（缺省 8000）标出红线区。
class RpmBar extends StatelessWidget {
  const RpmBar({super.key, required this.rpm, this.maxRpm = 0});

  final int rpm;
  final int maxRpm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final limit = maxRpm > 0 ? maxRpm : 8000;
    final raw = limit > 0 ? rpm / limit : 0.0;
    final ratio = raw.isFinite ? raw.clamp(0.0, 1.0).toDouble() : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('转速', style: _labelStyle(context)),
            const Spacer(),
            Text(
              '$rpm / $limit rpm',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 12,
          width: double.infinity,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _RpmBarPainter(
                ratio: ratio,
                redlineStart: 0.86,
                trackColor: AppTheme.line,
                fillColor: AppTheme.accent,
                redlineFillColor: AppTheme.signal,
                redlineColor: AppTheme.signalDeep.withValues(alpha: 0.45),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RpmBarPainter extends CustomPainter {
  const _RpmBarPainter({
    required this.ratio,
    required this.redlineStart,
    required this.trackColor,
    required this.fillColor,
    required this.redlineFillColor,
    required this.redlineColor,
  });

  final double ratio;
  final double redlineStart;
  final Color trackColor;
  final Color fillColor;
  final Color redlineFillColor;
  final Color redlineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    const segments = 44;
    const gap = 2.0;
    final segmentWidth = (size.width - gap * (segments - 1)) / segments;
    if (segmentWidth <= 0) return;
    final radius = Radius.circular(size.height / 3);
    for (var i = 0; i < segments; i++) {
      final left = i * (segmentWidth + gap);
      final rect = Rect.fromLTWH(left, 0, segmentWidth, size.height);
      final threshold = (i + 1) / segments;
      final filled = i < ratio * segments;
      final Color color;
      if (threshold > redlineStart) {
        color = filled ? redlineFillColor : redlineColor;
      } else {
        color = filled ? fillColor : trackColor;
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, radius),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RpmBarPainter oldDelegate) {
    return oldDelegate.ratio != ratio ||
        oldDelegate.redlineStart != redlineStart ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.redlineFillColor != redlineFillColor ||
        oldDelegate.redlineColor != redlineColor;
  }
}

/// 油门 / 刹车 / 离合三柱。
class PedalBars extends StatelessWidget {
  const PedalBars({
    super.key,
    required this.throttle,
    required this.brake,
    this.clutch = 0,
    this.height = 120,
  });

  final double throttle;
  final double brake;
  final double clutch;

  /// 单个踏板柱的高度。
  final double height;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('踏板', style: _labelStyle(context)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _PedalBar(
                label: '油门',
                value: throttle,
                color: AppTheme.accent,
                height: height,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _PedalBar(
                label: '刹车',
                value: brake,
                color: AppTheme.signal,
                height: height,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _PedalBar(
                label: '离合',
                value: clutch,
                color: AppTheme.info,
                height: height,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PedalBar extends StatelessWidget {
  const _PedalBar({
    required this.label,
    required this.value,
    required this.color,
    required this.height,
  });

  final String label;
  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = value.isFinite ? value.clamp(0.0, 1.0).toDouble() : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            Text(
              '${(ratio * 100).round()}%',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: AppTheme.line),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    heightFactor: ratio,
                    widthFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [color.withValues(alpha: 0.5), color],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 方向盘指示：中线 + 随转向移动的圆点。
class SteeringIndicator extends StatelessWidget {
  const SteeringIndicator({super.key, required this.steer});

  final double steer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = steer.isFinite ? steer.clamp(-1.0, 1.0).toDouble() : 0.0;
    final label = ratio == 0
        ? '居中'
        : (ratio < 0
              ? '左 ${(-ratio * 100).round()}%'
              : '右 ${(ratio * 100).round()}%');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('方向盘', style: _labelStyle(context)),
            const Spacer(),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 46,
          width: double.infinity,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _SteeringPainter(
                value: ratio,
                trackColor: AppTheme.line,
                knobColor: AppTheme.accent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SteeringPainter extends CustomPainter {
  const _SteeringPainter({
    required this.value,
    required this.trackColor,
    required this.knobColor,
  });

  final double value;
  final Color trackColor;
  final Color knobColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final trackRect = Rect.fromCenter(
      center: center,
      width: size.width - 8,
      height: 8,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(trackRect, const Radius.circular(4)),
      Paint()..color = trackColor,
    );
    // 中线
    canvas.drawLine(
      Offset(center.dx, 4),
      Offset(center.dx, size.height - 4),
      Paint()
        ..color = trackColor.withValues(alpha: 0.9)
        ..strokeWidth = 1,
    );
    final knobX =
        center.dx + value * (size.width / 2 - 12).clamp(0.0, double.infinity);
    final knob = Offset(knobX, center.dy);
    canvas.drawCircle(knob, 10, Paint()..color = knobColor);
    canvas.drawCircle(
      knob,
      10,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant _SteeringPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.knobColor != knobColor;
  }
}

/// G 值圆盘：横向 gLat / 纵向 gLon，范围 ±2G。
class GGauge extends StatelessWidget {
  const GGauge({super.key, required this.gLat, required this.gLon});

  final double gLat;
  final double gLon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 96,
          height: 96,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _GPainter(
                gLat: gLat,
                gLon: gLon,
                range: 2.0,
                gridColor: theme.colorScheme.outline,
                dotColor: AppTheme.accent,
              ),
              child: Center(
                child: Text(
                  'G',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '横 ${_fmtG(gLat)} / 纵 ${_fmtG(gLon)}',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

String _fmtG(double value) {
  if (!value.isFinite) return '—';
  return value.toStringAsFixed(1);
}

class _GPainter extends CustomPainter {
  const _GPainter({
    required this.gLat,
    required this.gLon,
    required this.range,
    required this.gridColor,
    required this.dotColor,
  });

  final double gLat;
  final double gLon;
  final double range;
  final Color gridColor;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || range <= 0) return;
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 2;
    if (radius <= 0) return;
    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = gridColor;
    canvas.drawCircle(center, radius, grid);
    canvas.drawCircle(center, radius / 2, grid);
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      grid,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      grid,
    );

    final dx = (gLat.isFinite ? gLat : 0.0) / range;
    final dy = (gLon.isFinite ? gLon : 0.0) / range;
    final dot = Offset(
      center.dx + dx.clamp(-1.0, 1.0) * radius * 0.86,
      center.dy - dy.clamp(-1.0, 1.0) * radius * 0.86,
    );
    canvas.drawCircle(dot, radius * 0.16, Paint()..color = dotColor);
    canvas.drawCircle(
      dot,
      radius * 0.16,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant _GPainter oldDelegate) {
    return oldDelegate.gLat != gLat ||
        oldDelegate.gLon != gLon ||
        oldDelegate.range != range ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.dotColor != dotColor;
  }
}

/// 四轮胎压 2×2：每轮一张瓦片。
class TyrePressureGrid extends StatelessWidget {
  const TyrePressureGrid({super.key, required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _pressureTile(context, '左前', 0)),
            const SizedBox(width: 10),
            Expanded(child: _pressureTile(context, '右前', 1)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _pressureTile(context, '左后', 2)),
            const SizedBox(width: 10),
            Expanded(child: _pressureTile(context, '右后', 3)),
          ],
        ),
      ],
    );
  }

  Widget _pressureTile(BuildContext context, String title, int index) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.55,
        ),
        borderRadius: BorderRadius.circular(AppTheme.tileRadius),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const Spacer(),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                '${_fmt(value: _at(frame.tyrePressures, index), digits: 1)} psi',
                maxLines: 1,
                style: _dataStyle(
                  fontSize: 17,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 四轮胎温 2×2：俯视胎面示意 + 内 / 中 / 外三列温度。
class TyreTempGrid extends StatelessWidget {
  const TyreTempGrid({super.key, required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _tempCard(context, '左前', 0)),
            const SizedBox(width: 10),
            Expanded(child: _tempCard(context, '右前', 1)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _tempCard(context, '左后', 2)),
            const SizedBox(width: 10),
            Expanded(child: _tempCard(context, '右后', 3)),
          ],
        ),
      ],
    );
  }

  Widget _tempCard(BuildContext context, String title, int index) {
    final theme = Theme.of(context);
    // 右侧车轮的“内”靠近车身中心，因此胎面从外向内显示。
    final outerFirst = index.isOdd;
    final innerTemp = _at(frame.tyreInnerTemps, index);
    final middleTemp = _at(frame.tyreMiddleTemps, index);
    final outerTemp = _at(frame.tyreOuterTemps, index);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.55,
        ),
        borderRadius: BorderRadius.circular(AppTheme.tileRadius),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          TyreTread(
            height: 52,
            outerFirst: outerFirst,
            innerTemp: innerTemp,
            middleTemp: middleTemp,
            outerTemp: outerTemp,
            wear: _at(frame.tyreWear, index),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _TempCell(
                label: outerFirst ? '外' : '内',
                value: outerFirst ? outerTemp : innerTemp,
              ),
              _TempCell(label: '中', value: middleTemp),
              _TempCell(
                label: outerFirst ? '内' : '外',
                value: outerFirst ? innerTemp : outerTemp,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 四轮磨损与刹车温度 2×2。
class TyreWearGrid extends StatelessWidget {
  const TyreWearGrid({super.key, required this.frame});

  final TelemetryFrame frame;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _wearCard(context, '左前', 0)),
            const SizedBox(width: 10),
            Expanded(child: _wearCard(context, '右前', 1)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _wearCard(context, '左后', 2)),
            const SizedBox(width: 10),
            Expanded(child: _wearCard(context, '右后', 3)),
          ],
        ),
      ],
    );
  }

  Widget _wearCard(BuildContext context, String title, int index) {
    final theme = Theme.of(context);
    final wear = _at(frame.tyreWear, index);
    final wearSupported = frame.game != 'ACC';
    final wearRatio = wearSupported && wear.isFinite
        ? (1 - wear).clamp(0.0, 1.0).toDouble()
        : 0.0;
    final brakeTemp = _at(frame.brakeTemps, index);
    final caption = theme.textTheme.labelSmall?.copyWith(
      fontSize: 10,
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.55,
        ),
        borderRadius: BorderRadius.circular(AppTheme.tileRadius),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${_fmt(value: brakeTemp)} ℃',
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _heatColor(context, brakeTemp, 80, 600),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text('剩余', style: caption),
              const Spacer(),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    wearSupported
                        ? '${(wearRatio * 100).round()}%'
                        : '—（ACC 不提供）',
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: wearSupported
                          ? _wearColor(context, wearRatio)
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: wearRatio,
                minHeight: 6,
                backgroundColor: theme.colorScheme.outlineVariant,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _wearColor(context, wearRatio),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TempCell extends StatelessWidget {
  const _TempCell({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 1),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _fmt(value: value),
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _heatColor(context, value, 40, 110),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 俯视胎面示意：内/中/外三条温度带 + 随磨损变浅的块状花纹沟槽。
class TyreTread extends StatelessWidget {
  const TyreTread({
    super.key,
    required this.innerTemp,
    required this.middleTemp,
    required this.outerTemp,
    required this.wear,
    this.width,
    this.height = 80,
    this.outerFirst = false,
  });

  final double innerTemp;
  final double middleTemp;
  final double outerTemp;
  final double wear;
  final double? width;
  final double height;
  final bool outerFirst;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: TyreTreadPainter(
            innerTemp: innerTemp,
            middleTemp: middleTemp,
            outerTemp: outerTemp,
            wear: wear,
            outerFirst: outerFirst,
            borderColor: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
    );
  }
}

class TyreTreadPainter extends CustomPainter {
  const TyreTreadPainter({
    required this.innerTemp,
    required this.middleTemp,
    required this.outerTemp,
    required this.wear,
    required this.borderColor,
    this.outerFirst = false,
  });

  final double innerTemp;
  final double middleTemp;
  final double outerTemp;
  final double wear;
  final Color borderColor;
  final bool outerFirst;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final rect = Offset.zero & size;
    final radius = Radius.circular(size.width * 0.16);
    final rrect = RRect.fromRectAndRadius(rect, radius);
    canvas.save();
    canvas.clipRRect(rrect);

    final temps = outerFirst
        ? <double>[outerTemp, middleTemp, innerTemp]
        : <double>[innerTemp, middleTemp, outerTemp];
    final bandWidth = size.width / 3;
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * bandWidth, 0, bandWidth + 0.5, size.height),
        Paint()..color = _tempBandColor(temps[i]),
      );
    }

    // 磨损越大，沟槽越浅、越窄、对比越弱。
    final remaining = wear.isFinite
        ? (1 - wear).clamp(0.0, 1.0).toDouble()
        : 1.0;
    final grooveHeight = 1.2 + 3.8 * remaining;
    final grooveColor = Colors.black.withValues(alpha: 0.16 + 0.4 * remaining);
    const rows = 7;
    final rowHeight = size.height / rows;
    for (var row = 0; row < rows; row++) {
      final centerY = (row + 0.5) * rowHeight;
      for (var band = 0; band < 3; band++) {
        // 奇偶行交错形成块状花纹。
        final inset = row.isEven ? 2.0 : bandWidth * 0.32;
        final blockWidth = bandWidth - inset - 2.0;
        if (blockWidth <= 0) continue;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              band * bandWidth + inset,
              centerY - grooveHeight / 2,
              blockWidth,
              grooveHeight,
            ),
            Radius.circular(grooveHeight / 2),
          ),
          Paint()..color = grooveColor,
        );
      }
    }
    canvas.restore();

    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = borderColor,
    );
  }

  @override
  bool shouldRepaint(covariant TyreTreadPainter oldDelegate) {
    return oldDelegate.innerTemp != innerTemp ||
        oldDelegate.middleTemp != middleTemp ||
        oldDelegate.outerTemp != outerTemp ||
        oldDelegate.wear != wear ||
        oldDelegate.outerFirst != outerFirst ||
        oldDelegate.borderColor != borderColor;
  }
}

/// 赛道位置图：用本局记录的车辆位置整合出赛道轮廓，只叠加实时位置。
///
/// 不依赖资料库赛道图，适用于资料库未收录的赛道；轮廓来自
/// `carCoordinates` 采样，车辆圆点跟随当前帧，不额外绘制行驶轨迹。
class TrackPositionMap extends StatelessWidget {
  const TrackPositionMap({
    super.key,
    required this.frames,
    this.currentFrame,
    this.trackName,
    this.height = 170,
  });

  /// 用于生成赛道轮廓的位置采样，按时间顺序排列。
  final List<TelemetryFrame> frames;

  /// 当前帧；为空时取 [frames] 的最后一帧。
  final TelemetryFrame? currentFrame;

  /// 赛道名；为空时取当前帧里的赛道名。
  final String? trackName;

  /// 赛道图区域高度。
  final double height;

  /// 位置跳变阈值（米）：超过视为传送/回维修区，断开轮廓不连线。
  static const double jumpThresholdM = 80;

  static String formatPercent(double? value) {
    if (value == null || !value.isFinite) return '—';
    return '${(value.clamp(0.0, 1.0) * 100).toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // 分段：进维修区（含一键回 P）、坐标缺失或位置跳变处断开，
    // 避免把这些位置连成一条穿过赛道的直线。
    final segments = <List<Offset>>[];
    var current = <Offset>[];
    Offset? previous;
    var validCount = 0;
    void flush() {
      if (current.length >= 2) segments.add(current);
      current = <Offset>[];
      previous = null;
    }

    for (final frame in frames) {
      final x = frame.carX;
      final z = frame.carZ;
      if (frame.inPit || x == null || z == null || !x.isFinite || !z.isFinite) {
        flush();
        continue;
      }
      validCount++;
      final point = Offset(x, z);
      if (previous != null && (point - previous!).distance > jumpThresholdM) {
        flush();
      }
      current.add(point);
      previous = point;
    }
    flush();

    final sampled = _sampleSegments(segments, 1600);
    final active = currentFrame ?? (frames.isEmpty ? null : frames.last);
    final currentPoint = _positionOf(active);
    final progress = active?.trackPosition;
    final validProgress = progress != null && progress.isFinite;
    final name = (trackName ?? active?.trackName)?.trim();
    final title = name == null || name.isEmpty ? '赛道 · 实时位置' : '$name · 实时位置';
    final placeholder = validCount == 0 ? '等待位置数据' : '采集实时位置中…';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '圈进度 ${TrackPositionMap.formatPercent(validProgress ? progress : null)}',
              key: const Key('telemetry-track-position'),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          '由本局位置生成赛道轮廓，仅显示实时位置',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppTheme.panel,
            borderRadius: BorderRadius.circular(AppTheme.tileRadius),
            border: Border.all(color: AppTheme.hairline),
          ),
          clipBehavior: Clip.antiAlias,
          child: sampled.isNotEmpty
              ? RepaintBoundary(
                  child: CustomPaint(
                    painter: _TrackPositionPainter(
                      segments: sampled,
                      current: currentPoint,
                      trackColor: AppTheme.textTertiary.withValues(alpha: 0.55),
                      dotColor: AppTheme.accent,
                    ),
                  ),
                )
              : Center(
                  child: Text(
                    placeholder,
                    style: const TextStyle(
                      color: AppTheme.textTertiary,
                      fontSize: 11,
                      letterSpacing: 0.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

Offset? _positionOf(TelemetryFrame? frame) {
  final x = frame?.carX;
  final z = frame?.carZ;
  if (x == null || z == null || !x.isFinite || !z.isFinite) return null;
  return Offset(x, z);
}

/// 等距抽样，保留首尾点，绘制点不超过 [maxPoints]。
List<Offset> _samplePoints(List<Offset> points, int maxPoints) {
  if (maxPoints < 2 || points.length <= maxPoints) return points;
  final result = <Offset>[];
  final step = (points.length - 1) / (maxPoints - 1);
  for (var i = 0; i < maxPoints; i++) {
    final index = (i * step).round().clamp(0, points.length - 1).toInt();
    result.add(points[index]);
  }
  return result;
}

/// 按各段长度分配采样额度，保留每段首尾。
List<List<Offset>> _sampleSegments(List<List<Offset>> segments, int maxPoints) {
  var total = 0;
  for (final segment in segments) {
    total += segment.length;
  }
  if (total <= maxPoints) return segments;
  final result = <List<Offset>>[];
  for (final segment in segments) {
    final quota = math.max(2, (maxPoints * segment.length / total).floor());
    result.add(_samplePoints(segment, quota));
  }
  return result;
}

/// 将记录的车辆位置绘制成赛道轮廓，并叠加当前位置圆点。
class _TrackPositionPainter extends CustomPainter {
  const _TrackPositionPainter({
    required this.segments,
    required this.current,
    required this.trackColor,
    required this.dotColor,
  });

  /// 分段后的赛道轮廓；段与段之间不连线。
  final List<List<Offset>> segments;
  final Offset? current;
  final Color trackColor;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || segments.isEmpty) return;

    var minX = double.infinity;
    var maxX = double.negativeInfinity;
    var minZ = double.infinity;
    var maxZ = double.negativeInfinity;
    for (final segment in segments) {
      for (final point in segment) {
        if (point.dx < minX) minX = point.dx;
        if (point.dx > maxX) maxX = point.dx;
        if (point.dy < minZ) minZ = point.dy;
        if (point.dy > maxZ) maxZ = point.dy;
      }
    }
    if (!minX.isFinite || !maxX.isFinite || !minZ.isFinite || !maxZ.isFinite) {
      return;
    }
    final spanX = maxX - minX;
    final spanZ = maxZ - minZ;

    // 保持等比：取两轴缩放系数的较小值，并留约 10% 边距。
    final padding = math.min(size.width, size.height) * 0.1;
    final drawWidth = math.max(size.width - padding * 2, 1.0);
    final drawHeight = math.max(size.height - padding * 2, 1.0);
    final scaleX = spanX > 0 ? drawWidth / spanX : double.infinity;
    final scaleZ = spanZ > 0 ? drawHeight / spanZ : double.infinity;
    var scale = math.min(scaleX, scaleZ);
    if (!scale.isFinite) scale = 0;
    final offsetX = (size.width - spanX * scale) / 2;
    final offsetY = (size.height - spanZ * scale) / 2;

    Offset toCanvas(Offset point) {
      // 世界坐标的 Z 轴直接映射到屏幕纵向，不再取反，避免赛道图上下颠倒。
      return Offset(
        offsetX + (point.dx - minX) * scale,
        offsetY + (point.dy - minZ) * scale,
      );
    }

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = trackColor;
    final closeThreshold = math.min(size.width, size.height) * 0.08;
    for (final segment in segments) {
      if (segment.length < 2) continue;
      final canvasPoints = <Offset>[
        for (final point in segment) toCanvas(point),
      ];
      final path = Path()..moveTo(canvasPoints.first.dx, canvasPoints.first.dy);
      for (var i = 1; i < canvasPoints.length; i++) {
        path.lineTo(canvasPoints[i].dx, canvasPoints[i].dy);
      }
      // 首尾足够接近时视为闭合圈。
      if ((canvasPoints.last - canvasPoints.first).distance <= closeThreshold) {
        path.close();
      }
      canvas.drawPath(path, paint);
    }

    final position = current == null ? null : toCanvas(current!);
    if (position == null) return;
    canvas.drawCircle(
      position,
      14,
      Paint()..color = dotColor.withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      position,
      8,
      Paint()..color = dotColor.withValues(alpha: 0.3),
    );
    canvas.drawCircle(position, 4.5, Paint()..color = dotColor);
    canvas.drawCircle(
      position,
      4.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(covariant _TrackPositionPainter oldDelegate) {
    return !identical(oldDelegate.segments, segments) ||
        oldDelegate.current != current ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.dotColor != dotColor;
  }
}

TextStyle? _labelStyle(BuildContext context) {
  return Theme.of(context).textTheme.labelSmall?.copyWith(
    color: Theme.of(context).colorScheme.onSurfaceVariant,
    letterSpacing: 1.4,
    fontWeight: FontWeight.w600,
  );
}

/// 计时数字：Bahnschrift + tabular figures。
TextStyle _dataStyle({
  required double fontSize,
  required Color color,
  FontWeight weight = FontWeight.w800,
  double letterSpacing = -0.5,
}) {
  return TextStyle(
    fontFamily: 'Bahnschrift',
    fontFamilyFallback: const ['Segoe UI', 'Microsoft YaHei'],
    fontSize: fontSize,
    height: 0.95,
    fontWeight: weight,
    letterSpacing: letterSpacing,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

double _at(List<double> values, int index) {
  return index < values.length ? values[index] : 0;
}

String _fmt({required double value, int digits = 0}) {
  if (!value.isFinite) return '—';
  return value.toStringAsFixed(digits);
}

/// 冷 → 暖 → 告警红的插值，让高温数值更醒目。
Color _heatColor(BuildContext context, double value, double cold, double hot) {
  final theme = Theme.of(context);
  final base = theme.colorScheme.onSurfaceVariant;
  final span = hot - cold;
  final raw = value.isFinite && span > 0 ? (value - cold) / span : 0.0;
  final t = raw.clamp(0.0, 1.0).toDouble();
  return Color.lerp(base, theme.colorScheme.error, t) ?? base;
}

/// 胎面温度带：蓝 → 绿 → 黄 → 红；无有效温度时用中性灰。
Color _tempBandColor(double temp) {
  if (!temp.isFinite || temp <= 0) {
    return const Color(0xFF8B95A0);
  }
  final t = ((temp - 40) / 70).clamp(0.0, 1.0).toDouble();
  const blue = Color(0xFF6AA9FF);
  const green = Color(0xFF4CD07D);
  const yellow = Color(0xFFFFB020);
  const red = Color(0xFFFF453A);
  if (t < 1 / 3) return Color.lerp(blue, green, t * 3) ?? green;
  if (t < 2 / 3) return Color.lerp(green, yellow, (t - 1 / 3) * 3) ?? yellow;
  return Color.lerp(yellow, red, (t - 2 / 3) * 3) ?? red;
}

/// 磨损剩余比例对应颜色：充足绿、临界琥珀、偏低告警红。
Color _wearColor(BuildContext context, double remaining) {
  if (remaining >= 0.6) return const Color(0xFF4CD07D);
  if (remaining >= 0.3) return Theme.of(context).colorScheme.primary;
  return Theme.of(context).colorScheme.error;
}
