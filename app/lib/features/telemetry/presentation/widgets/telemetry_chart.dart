import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/telemetry_frame.dart';

/// 遥测折线图：计时屏样式。
///
/// 只绘制油门与刹车两条曲线，车速改以顶部大号读数呈现。
/// [rangeStartMs] / [rangeEndMs] 为相对录制首帧的时间窗口，显式传入后
/// 横轴按固定区间映射，回放时当前游标不会左右抖动。
class TelemetryChart extends StatelessWidget {
  const TelemetryChart({
    super.key,
    required this.frames,
    this.activeFrame,
    this.cursorMs,
    this.height = 180,
    this.rangeStartMs,
    this.rangeEndMs,
    this.originMs,
    this.lapAverageKph,
    this.lapMaxKph,
    this.overview = false,
    this.onToggleOverview,
  });

  final List<TelemetryFrame> frames;

  /// 当前帧；用于在图表顶部显示车速、本圈速度、挡位与方向盘。
  final TelemetryFrame? activeFrame;
  final double? cursorMs;
  final double height;

  /// 显式横轴起点（毫秒，相对第一帧）。
  final double? rangeStartMs;

  /// 显式横轴终点（毫秒，相对第一帧）。
  final double? rangeEndMs;

  /// 时间基准（首帧的 epoch 毫秒）。回放窗口只包含录制的一段时，
  /// 必须传入整段录制的首帧时间，否则横轴会把所有点压到左边缘。
  final int? originMs;

  /// 本圈截至当前时间点的平均车速。
  final double? lapAverageKph;

  /// 本圈截至当前时间点的最高车速。
  final double? lapMaxKph;

  /// 是否处于总览模式。
  final bool overview;

  /// 总览按钮回调；为 null 时不显示按钮。
  final VoidCallback? onToggleOverview;

  static const Color throttleColor = AppTheme.accent;
  static const Color brakeColor = AppTheme.signal;

  static const BoxDecoration _screenDecoration = BoxDecoration(
    color: AppTheme.panel,
    borderRadius: BorderRadius.all(Radius.circular(AppTheme.tileRadius)),
    border: Border.fromBorderSide(BorderSide(color: AppTheme.hairline)),
  );

  @override
  Widget build(BuildContext context) {
    final header = activeFrame == null
        ? null
        : _ChartDrivingHeader(
            frame: activeFrame!,
            lapAverageKph: lapAverageKph,
            lapMaxKph: lapMaxKph,
          );
    if (frames.isEmpty) {
      return Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
        decoration: _screenDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (header != null) ...[header, const SizedBox(height: 8)],
            SizedBox(
              height: height,
              child: const Center(
                child: Text(
                  '暂无采样数据',
                  style: TextStyle(
                    color: AppTheme.textTertiary,
                    fontSize: 11,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
      decoration: _screenDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null) ...[header, const SizedBox(height: 8)],
          Row(
            children: [
              const Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  _LegendDot(color: TelemetryChart.throttleColor, label: '油门'),
                  _LegendDot(color: TelemetryChart.brakeColor, label: '刹车'),
                ],
              ),
              const Spacer(),
              if (onToggleOverview != null)
                TextButton.icon(
                  key: const Key('chart-overview-toggle'),
                  onPressed: onToggleOverview,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: Icon(
                    overview ? Icons.zoom_in : Icons.zoom_out,
                    size: 15,
                  ),
                  label: Text(overview ? '近 15 秒' : '总览'),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: height,
            width: double.infinity,
            // 图表每帧重绘，隔离到独立图层，避免波及同页的文字与卡片。
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _TelemetryChartPainter(
                  frames: frames,
                  cursorMs: cursorMs,
                  rangeStartMs: rangeStartMs,
                  rangeEndMs: rangeEndMs,
                  originMs: originMs,
                  gridColor: Colors.white.withValues(alpha: 0.05),
                  labelColor: AppTheme.textTertiary,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textTertiary,
            fontFamily: 'Segoe UI',
            fontFamilyFallback: ['Microsoft YaHei UI', 'Microsoft YaHei'],
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class _ChartDrivingHeader extends StatelessWidget {
  const _ChartDrivingHeader({
    required this.frame,
    this.lapAverageKph,
    this.lapMaxKph,
  });

  final TelemetryFrame frame;
  final double? lapAverageKph;
  final double? lapMaxKph;

  static const List<String> _fontFallback = ['Segoe UI', 'Microsoft YaHei'];

  @override
  Widget build(BuildContext context) {
    final speed = frame.speedKph.isFinite
        ? frame.speedKph.round().clamp(0, 999)
        : 0;
    final gearLabel = frame.gear < 0
        ? 'R'
        : (frame.gear == 0 ? 'N' : '${frame.gear}');
    final steer = frame.steer.isFinite
        ? frame.steer.clamp(-1.0, 1.0).toDouble()
        : 0.0;

    final speedBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '车速',
          style: TextStyle(
            color: AppTheme.textTertiary,
            fontFamily: 'Segoe UI',
            fontFamilyFallback: _fontFallback,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 1),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$speed',
              key: const Key('chart-speed-value'),
              style: const TextStyle(
                color: AppTheme.text,
                fontFamily: 'Bahnschrift',
                fontFamilyFallback: _fontFallback,
                fontSize: 38,
                height: 0.9,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 5),
            const Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Text(
                'km/h',
                style: TextStyle(
                  color: AppTheme.textTertiary,
                  fontFamily: 'Segoe UI',
                  fontFamilyFallback: _fontFallback,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ],
    );

    // 本圈速度参考：截至当前时间点的均值与最高值。
    final lapStatsBlock = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LapSpeedStat(
          label: '本圈均速',
          unit: 'km/h',
          value: lapAverageKph,
          valueKey: const Key('chart-lap-average'),
        ),
        const SizedBox(width: 14),
        _LapSpeedStat(
          label: '本圈最高',
          unit: 'km/h',
          value: lapMaxKph,
          valueKey: const Key('chart-lap-max'),
        ),
      ],
    );

    final gearBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '挡位',
          style: TextStyle(
            color: AppTheme.textTertiary,
            fontFamily: 'Segoe UI',
            fontFamilyFallback: _fontFallback,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 48,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.controlRadius),
            color: AppTheme.accent,
          ),
          child: Text(
            gearLabel,
            key: const Key('chart-gear-value'),
            style: const TextStyle(
              fontSize: 24,
              height: 1,
              fontWeight: FontWeight.w700,
              color: Color(0xFF171300),
              fontFamily: 'Bahnschrift',
              fontFamilyFallback: _fontFallback,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );

    final steerBlock = _MiniSteeringBar(steer: steer);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1319),
        borderRadius: BorderRadius.circular(AppTheme.tileRadius),
        border: Border.all(color: AppTheme.hairline),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 560) {
            return Row(
              children: [
                speedBlock,
                const SizedBox(width: 18),
                lapStatsBlock,
                const SizedBox(width: 22),
                gearBlock,
                const SizedBox(width: 24),
                Expanded(child: steerBlock),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  speedBlock,
                  const SizedBox(width: 18),
                  lapStatsBlock,
                  const Spacer(),
                  gearBlock,
                ],
              ),
              const SizedBox(height: 8),
              steerBlock,
            ],
          );
        },
      ),
    );
  }
}

/// 折线图顶部的小号圈速统计块。
class _LapSpeedStat extends StatelessWidget {
  const _LapSpeedStat({
    required this.label,
    required this.unit,
    required this.value,
    required this.valueKey,
  });

  final String label;
  final String unit;
  final double? value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    final valid = value != null && value!.isFinite;
    final text = valid ? value!.round().toString() : '—';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textTertiary,
            fontFamily: 'Segoe UI',
            fontFamilyFallback: ['Microsoft YaHei'],
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              key: valueKey,
              style: const TextStyle(
                color: AppTheme.text,
                fontFamily: 'Bahnschrift',
                fontFamilyFallback: ['Segoe UI', 'Microsoft YaHei'],
                fontSize: 20,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            if (valid) ...[
              const SizedBox(width: 3),
              Text(
                unit,
                style: const TextStyle(
                  color: AppTheme.textTertiary,
                  fontFamily: 'Segoe UI',
                  fontFamilyFallback: ['Microsoft YaHei'],
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _MiniSteeringBar extends StatelessWidget {
  const _MiniSteeringBar({required this.steer});

  final double steer;

  static const List<String> _fontFallback = ['Segoe UI', 'Microsoft YaHei'];

  @override
  Widget build(BuildContext context) {
    final label = steer.abs() < 0.02
        ? '居中'
        : '${steer < 0 ? '左' : '右'} ${(steer.abs() * 100).round()}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              '方向盘',
              style: TextStyle(
                color: AppTheme.textTertiary,
                fontFamily: 'Segoe UI',
                fontFamilyFallback: _fontFallback,
                fontSize: 11,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.4,
              ),
            ),
            const Spacer(),
            Text(
              label,
              key: const Key('chart-steer-label'),
              style: const TextStyle(
                color: AppTheme.text,
                fontFamily: 'Bahnschrift',
                fontFamilyFallback: _fontFallback,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            if (width <= 0) return const SizedBox(height: 16);
            final dotLeft = ((steer + 1) / 2 * width - 6).clamp(
              0.0,
              width - 12,
            );
            return SizedBox(
              height: 14,
              width: width,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 6,
                    child: Container(height: 2, color: AppTheme.hairline),
                  ),
                  Positioned(
                    left: width / 2 - 0.5,
                    top: 2,
                    child: Container(
                      width: 1,
                      height: 10,
                      color: AppTheme.textTertiary.withValues(alpha: 0.6),
                    ),
                  ),
                  Positioned(
                    left: dotLeft,
                    top: 1,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.accent,
                        border: Border.all(
                          color: const Color(0xFF0F1319),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accent.withValues(alpha: 0.35),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _TelemetryChartPainter extends CustomPainter {
  _TelemetryChartPainter({
    required this.frames,
    required this.cursorMs,
    required this.rangeStartMs,
    required this.rangeEndMs,
    required this.originMs,
    required this.gridColor,
    required this.labelColor,
  });

  final List<TelemetryFrame> frames;
  final double? cursorMs;
  final double? rangeStartMs;
  final double? rangeEndMs;
  final int? originMs;
  final Color gridColor;
  final Color labelColor;

  static const List<String> _fontFallback = ['Segoe UI', 'Microsoft YaHei'];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || frames.isEmpty) return;

    // 底部约 18px 预留给时间轴刻度。
    final plot = Rect.fromLTRB(
      2,
      2,
      size.width - 2,
      math.max(2.0, size.height - 18),
    );
    if (plot.width <= 0 || plot.height <= 0) return;

    // 横向网格（4 等分）。
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = plot.top + plot.height * i / 4;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
    }

    final firstMs = (originMs ?? frames.first.timestamp.millisecondsSinceEpoch)
        .toDouble();
    final dataEndMs =
        frames.last.timestamp.millisecondsSinceEpoch.toDouble() - firstMs;
    final startMs = rangeStartMs ?? 0.0;
    final endMs = rangeEndMs ?? math.max(dataEndMs, startMs + 1000);
    final spanMs = math.max(endMs - startMs, 1000.0);

    // 抽样：每像素最多取一帧，末尾补最后一帧。
    final step = math.max(1, (frames.length / math.max(size.width, 1)).ceil());
    final indexes = <int>[for (var i = 0; i < frames.length; i += step) i];
    if (indexes.last != frames.length - 1) {
      indexes.add(frames.length - 1);
    }

    double xOf(TelemetryFrame frame) {
      final t = frame.timestamp.millisecondsSinceEpoch.toDouble() - firstMs;
      final ratio = ((t - startMs) / spanMs).clamp(0.0, 1.0).toDouble();
      return plot.left + ratio * plot.width;
    }

    Path buildPath(double Function(TelemetryFrame frame) valueOf) {
      final path = Path();
      for (var i = 0; i < indexes.length; i++) {
        final frame = frames[indexes[i]];
        final x = xOf(frame);
        final y =
            plot.bottom -
            (valueOf(frame).clamp(0.0, 1.0).toDouble() * plot.height);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      return path;
    }

    void drawLine(Path path, Color color) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }

    drawLine(
      buildPath((frame) => frame.throttle.isFinite ? frame.throttle : 0),
      TelemetryChart.throttleColor,
    );
    drawLine(
      buildPath((frame) => frame.brake.isFinite ? frame.brake : 0),
      TelemetryChart.brakeColor,
    );

    // 当前时间游标：琥珀计时游标。
    final cursor = cursorMs;
    if (cursor != null && cursor.isFinite) {
      final x =
          plot.left + (cursor / spanMs).clamp(0.0, 1.0).toDouble() * plot.width;
      canvas.drawLine(
        Offset(x, plot.top),
        Offset(x, plot.bottom),
        Paint()
          ..color = AppTheme.accent.withValues(alpha: 0.9)
          ..strokeWidth = 1.2,
      );
      final absoluteMs = startMs + cursor;
      final cursorLabel = _textPainter(
        _fmtSeconds(absoluteMs / 1000),
        labelColor: AppTheme.accent,
        fontSize: 9,
        bold: true,
      );
      final labelWidth = cursorLabel.width + 8;
      final labelLeft = x + 4 + labelWidth <= plot.right
          ? x + 4
          : math.max(plot.left, x - 4 - labelWidth);
      final labelRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(labelLeft, plot.top + 2, labelWidth, 14),
        const Radius.circular(3),
      );
      canvas.drawRRect(
        labelRect,
        Paint()..color = AppTheme.panel.withValues(alpha: 0.96),
      );
      cursorLabel.paint(canvas, Offset(labelLeft + 4, plot.top + 3.5));
    }

    // 底部时间轴刻度：左 / 中 / 右，显示区间内的绝对时间。
    final axisY = plot.bottom + 4;
    final startLabel = _textPainter(
      _fmtSeconds(startMs / 1000),
      labelColor: labelColor,
      fontSize: 9,
    );
    startLabel.paint(canvas, Offset(plot.left, axisY));
    final middleLabel = _textPainter(
      _fmtSeconds((startMs + spanMs / 2) / 1000),
      labelColor: labelColor,
      fontSize: 9,
    );
    middleLabel.paint(
      canvas,
      Offset(plot.center.dx - middleLabel.width / 2, axisY),
    );
    final endLabel = _textPainter(
      _fmtSeconds(endMs / 1000),
      labelColor: labelColor,
      fontSize: 9,
    );
    endLabel.paint(canvas, Offset(plot.right - endLabel.width, axisY));
  }

  TextPainter _textPainter(
    String text, {
    required Color labelColor,
    required double fontSize,
    bool bold = false,
  }) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: labelColor,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          fontFamily: 'Bahnschrift',
          fontFamilyFallback: _fontFallback,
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
  bool shouldRepaint(covariant _TelemetryChartPainter oldDelegate) {
    return oldDelegate.frames != frames ||
        oldDelegate.cursorMs != cursorMs ||
        oldDelegate.rangeStartMs != rangeStartMs ||
        oldDelegate.rangeEndMs != rangeEndMs ||
        oldDelegate.originMs != originMs ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.labelColor != labelColor;
  }
}
