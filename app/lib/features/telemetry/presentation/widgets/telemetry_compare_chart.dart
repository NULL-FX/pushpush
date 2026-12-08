import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/telemetry_frame.dart';

/// 对比指标。
enum TelemetryCompareMetric {
  speed('速度'),
  throttle('油门'),
  brake('刹车');

  const TelemetryCompareMetric(this.label);

  final String label;
}

/// 双录制叠加曲线：按各自所选圈的起点对齐，横轴为圈内时间。
class TelemetryCompareChart extends StatelessWidget {
  const TelemetryCompareChart({
    super.key,
    required this.framesA,
    required this.framesB,
    required this.durationMs,
    required this.metric,
    required this.colorA,
    required this.colorB,
    this.cursorMs,
    this.height = 240,
  });

  final List<TelemetryFrame> framesA;
  final List<TelemetryFrame> framesB;
  final double durationMs;
  final TelemetryCompareMetric metric;
  final Color colorA;
  final Color colorB;
  final double? cursorMs;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.panel,
        borderRadius: BorderRadius.circular(AppTheme.tileRadius),
        border: Border.all(color: AppTheme.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: _CompareChartPainter(
          framesA: framesA,
          framesB: framesB,
          durationMs: durationMs,
          metric: metric,
          colorA: colorA,
          colorB: colorB,
          cursorMs: cursorMs,
          gridColor: Colors.white.withValues(alpha: 0.05),
          labelColor: AppTheme.textTertiary,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _CompareChartPainter extends CustomPainter {
  const _CompareChartPainter({
    required this.framesA,
    required this.framesB,
    required this.durationMs,
    required this.metric,
    required this.colorA,
    required this.colorB,
    required this.cursorMs,
    required this.gridColor,
    required this.labelColor,
  });

  final List<TelemetryFrame> framesA;
  final List<TelemetryFrame> framesB;
  final double durationMs;
  final TelemetryCompareMetric metric;
  final Color colorA;
  final Color colorB;
  final double? cursorMs;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final plot = Rect.fromLTRB(
      34,
      10,
      size.width - 12,
      math.max(10.0, size.height - 20),
    );
    if (plot.width <= 0 || plot.height <= 0) return;

    final totalMs = durationMs.isFinite && durationMs > 0 ? durationMs : 1000.0;
    final maxValue = _maxValue();

    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = plot.top + plot.height * i / 4;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
    }

    // 纵轴刻度：速度显示 km/h，踏板显示百分比。
    final topLabel = _text(
      metric == TelemetryCompareMetric.speed
          ? maxValue.round().toString()
          : '100%',
      9,
    );
    topLabel.paint(canvas, Offset(2, plot.top - 3));
    final bottomLabel = _text(
      metric == TelemetryCompareMetric.speed ? '0' : '0%',
      9,
    );
    bottomLabel.paint(canvas, Offset(2, plot.bottom - bottomLabel.height + 3));

    void drawSeries(List<TelemetryFrame> frames, Color color) {
      if (frames.isEmpty) return;
      final base = frames.first.timestamp.millisecondsSinceEpoch;
      final step = math.max(
        1,
        (frames.length / math.max(plot.width, 1)).ceil(),
      );
      final path = Path();
      var started = false;

      void add(TelemetryFrame frame) {
        final rel =
            frame.timestamp.millisecondsSinceEpoch.toDouble() - base.toDouble();
        final x =
            plot.left + (rel / totalMs).clamp(0.0, 1.0).toDouble() * plot.width;
        final value = _valueOf(frame);
        final y =
            plot.bottom - (value / maxValue).clamp(0.0, 1.0) * plot.height;
        if (!started) {
          path.moveTo(x, y);
          started = true;
        } else {
          path.lineTo(x, y);
        }
      }

      for (var i = 0; i < frames.length; i += step) {
        add(frames[i]);
      }
      if ((frames.length - 1) % step != 0) add(frames.last);
      if (!started) return;

      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }

    drawSeries(framesB, colorB);
    drawSeries(framesA, colorA);

    // 定位游标。
    final cursor = cursorMs;
    if (cursor != null && cursor.isFinite) {
      final x =
          plot.left +
          (cursor / totalMs).clamp(0.0, 1.0).toDouble() * plot.width;
      canvas.drawLine(
        Offset(x, plot.top),
        Offset(x, plot.bottom),
        Paint()
          ..color = AppTheme.text.withValues(alpha: 0.45)
          ..strokeWidth = 1,
      );
      final label = _text(_fmtSeconds(cursor / 1000), 9);
      final labelWidth = label.width + 8;
      final left = x + 4 + labelWidth <= plot.right
          ? x + 4
          : math.max(plot.left, x - 4 - labelWidth);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, plot.top, labelWidth, 14),
          const Radius.circular(3),
        ),
        Paint()..color = AppTheme.panel.withValues(alpha: 0.95),
      );
      label.paint(canvas, Offset(left + 4, plot.top + 2));
    }

    // 时间轴。
    final start = _text('0.000s', 9);
    start.paint(canvas, Offset(plot.left, plot.bottom + 4));
    final end = _text(_fmtSeconds(totalMs / 1000), 9);
    end.paint(canvas, Offset(plot.right - end.width, plot.bottom + 4));
  }

  double _maxValue() {
    if (metric != TelemetryCompareMetric.speed) return 1.0;
    var maxSpeed = 0.0;
    for (final frames in [framesA, framesB]) {
      final step = math.max(1, (frames.length / 600).ceil());
      for (var i = 0; i < frames.length; i += step) {
        final speed = frames[i].speedKph;
        if (speed.isFinite && speed > maxSpeed) maxSpeed = speed;
      }
    }
    return maxSpeed < 60 ? 60 : maxSpeed;
  }

  double _valueOf(TelemetryFrame frame) {
    return switch (metric) {
      TelemetryCompareMetric.speed =>
        frame.speedKph.isFinite ? math.max(0.0, frame.speedKph) : 0.0,
      TelemetryCompareMetric.throttle =>
        frame.throttle.isFinite ? frame.throttle : 0.0,
      TelemetryCompareMetric.brake => frame.brake.isFinite ? frame.brake : 0.0,
    };
  }

  TextPainter _text(String value, double size) {
    return TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: labelColor,
          fontSize: size,
          fontWeight: FontWeight.w500,
          fontFamily: 'Bahnschrift',
          fontFamilyFallback: const ['Segoe UI', 'Microsoft YaHei'],
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  String _fmtSeconds(double seconds) {
    final value = seconds.isFinite && seconds > 0 ? seconds : 0.0;
    return '${value.toStringAsFixed(3)}s';
  }

  @override
  bool shouldRepaint(covariant _CompareChartPainter oldDelegate) {
    return oldDelegate.framesA != framesA ||
        oldDelegate.framesB != framesB ||
        oldDelegate.durationMs != durationMs ||
        oldDelegate.metric != metric ||
        oldDelegate.colorA != colorA ||
        oldDelegate.colorB != colorB ||
        oldDelegate.cursorMs != cursorMs;
  }
}
