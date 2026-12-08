import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// 紧凑时间条：置顶显示，支持拖动定位，并在每圈开始处绘制标记。
class TelemetryTimeline extends StatelessWidget {
  const TelemetryTimeline({
    super.key,
    required this.durationMs,
    required this.valueMs,
    this.lapStartMs = const <double>[],
    this.onChanged,
    this.onScrubStart,
    this.height = 34,
  });

  final double durationMs;
  final double valueMs;

  /// 每圈开始时间（毫秒，相对第一帧）。
  final List<double> lapStartMs;
  final ValueChanged<double>? onChanged;
  final VoidCallback? onScrubStart;
  final double height;

  bool get _enabled => onChanged != null && durationMs > 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lapCount = lapStartMs.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              _fmtClock(valueMs),
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              ' / ${_fmtClock(durationMs)}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const Spacer(),
            if (lapCount > 1)
              Text(
                '$lapCount 圈 · 竖线为圈开始',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            double? msFor(Offset local) {
              if (width <= 0 || durationMs <= 0) return null;
              const pad = 10.0;
              final usable = width - pad * 2;
              if (usable <= 0) return null;
              final ratio = ((local.dx - pad) / usable).clamp(0.0, 1.0);
              return ratio * durationMs;
            }

            void seek(Offset local) {
              final target = msFor(local);
              if (target != null) onChanged?.call(target);
            }

            return Semantics(
              slider: true,
              label: '遥测时间轴',
              value: _fmtClock(valueMs),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: _enabled
                    ? (details) => seek(details.localPosition)
                    : null,
                onHorizontalDragStart: _enabled
                    ? (_) => onScrubStart?.call()
                    : null,
                onHorizontalDragUpdate: _enabled
                    ? (details) => seek(details.localPosition)
                    : null,
                child: SizedBox(
                  height: height,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _TimelinePainter(
                      durationMs: durationMs,
                      valueMs: valueMs,
                      lapStartMs: lapStartMs,
                      trackColor: AppTheme.line,
                      progressColor: AppTheme.accent,
                      markerColor: AppTheme.textTertiary,
                      textColor: theme.colorScheme.onSurfaceVariant,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _TimelinePainter extends CustomPainter {
  const _TimelinePainter({
    required this.durationMs,
    required this.valueMs,
    required this.lapStartMs,
    required this.trackColor,
    required this.progressColor,
    required this.markerColor,
    required this.textColor,
  });

  final double durationMs;
  final double valueMs;
  final List<double> lapStartMs;
  final Color trackColor;
  final Color progressColor;
  final Color markerColor;
  final Color textColor;

  static const double _pad = 10;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || durationMs <= 0) return;
    final usable = size.width - _pad * 2;
    if (usable <= 0) return;
    final trackY = size.height - 12;
    final trackRect = Rect.fromLTWH(_pad, trackY, usable, 4);
    const radius = Radius.circular(2);

    canvas.drawRRect(
      RRect.fromRectAndRadius(trackRect, radius),
      Paint()..color = trackColor,
    );

    final ratio = (valueMs / durationMs).clamp(0.0, 1.0).toDouble();
    if (ratio > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(_pad, trackY, usable * ratio, 4),
          radius,
        ),
        Paint()..color = progressColor,
      );
    }

    // 圈开始标记：竖线 + 圈号，间距足够时才写数字，避免重叠。
    final markPaint = Paint()
      ..color = markerColor.withValues(alpha: 0.85)
      ..strokeWidth = 1;
    var lastLabelX = double.negativeInfinity;
    for (var i = 0; i < lapStartMs.length; i++) {
      final ms = lapStartMs[i];
      if (!ms.isFinite || ms <= 0) continue;
      final x = _pad + (ms / durationMs).clamp(0.0, 1.0) * usable;
      canvas.drawLine(Offset(x, trackY - 8), Offset(x, trackY + 6), markPaint);
      if (x - lastLabelX >= 26) {
        final label = _text('<${i + 1}>', 9, textColor);
        label.paint(canvas, Offset(x - label.width / 2, trackY - 22));
        lastLabelX = x;
      }
    }

    // 当前进度游标。
    final thumbX = _pad + usable * ratio;
    canvas.drawCircle(
      Offset(thumbX, trackY + 2),
      8,
      Paint()..color = progressColor.withValues(alpha: 0.22),
    );
    canvas.drawCircle(
      Offset(thumbX, trackY + 2),
      5.5,
      Paint()..color = progressColor,
    );
    canvas.drawCircle(
      Offset(thumbX, trackY + 2),
      5.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.85),
    );
  }

  TextPainter _text(String value, double size, Color color) {
    return TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w600,
          fontFamily: 'Bahnschrift',
          fontFamilyFallback: const ['Segoe UI', 'Microsoft YaHei'],
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  bool shouldRepaint(covariant _TimelinePainter oldDelegate) {
    return oldDelegate.durationMs != durationMs ||
        oldDelegate.valueMs != valueMs ||
        !identical(oldDelegate.lapStartMs, lapStartMs) ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.markerColor != markerColor ||
        oldDelegate.textColor != textColor;
  }
}

String _fmtClock(double milliseconds) {
  final total = milliseconds.isFinite && milliseconds > 0
      ? milliseconds.round()
      : 0;
  final hours = total ~/ 3600000;
  final minutes = (total % 3600000) ~/ 60000;
  final seconds = (total % 60000) ~/ 1000;
  final millis = total % 1000;
  final secondText =
      '${seconds.toString().padLeft(2, '0')}.'
      '${millis.toString().padLeft(3, '0')}';
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$secondText';
  }
  return '${minutes.toString().padLeft(2, '0')}:$secondText';
}
