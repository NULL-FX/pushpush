import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 全局背景：石墨夜底 + 顶部计时琥珀微光 + 极细网格 + 底部压暗。
///
/// 相比上一版的斜向速度线与格子旗，这一版只保留一个光源和一个纹理层，
/// 让内容卡片成为画面里唯一需要被注意的东西。
class RacingBackground extends StatelessWidget {
  const RacingBackground({super.key, required this.child, this.repaintToken});

  final Widget child;

  /// 路由标识。变化时只让整窗底色层重绘，覆盖上一页残留像素。
  final Object? repaintToken;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!isDark) {
      return ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: child,
      );
    }
    return ColoredBox(
      color: AppTheme.darkBackground,
      child: Stack(
        children: [
          // 整窗底色层：Window 端只提交脏区域，切页时主动重绘整窗。
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _BackdropPainter(repaintToken)),
            ),
          ),
          // 顶部偏右的计时暖光。
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.72, -1.05),
                  radius: 1.15,
                  colors: [Color(0x1AFFB020), Color(0x00000000)],
                  stops: [0, 0.72],
                ),
              ),
            ),
          ),
          // 左下极弱的冷色反射，避免画面只有一种色温。
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.95, 0.95),
                  radius: 0.95,
                  colors: [Color(0x0F6AA9FF), Color(0x00000000)],
                  stops: [0, 0.7],
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _GridPainter())),
          ),
          // 底部压暗，保证长列表滚动时文字始终压得住。
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0x59000000)],
                  stops: [0.6, 1],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// 铺满整窗的底色层，仅在 [repaintToken] 变化时重绘。
class _BackdropPainter extends CustomPainter {
  const _BackdropPainter(this.repaintToken);

  final Object? repaintToken;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppTheme.darkBackground,
    );
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) =>
      oldDelegate.repaintToken != repaintToken;
}

/// 72px 细网格，只覆盖上半屏，向下渐隐。
class _GridPainter extends CustomPainter {
  const _GridPainter();

  static const double _step = 72;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.016)
      ..strokeWidth = 1;
    final fadeEnd = size.height * 0.62;
    for (double x = 0; x <= size.width; x += _step) {
      canvas.drawLine(Offset(x, 0), Offset(x, fadeEnd), paint);
    }
    for (double y = 0; y <= fadeEnd; y += _step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 小节标题前的计时竖条：3px 圆角、琥珀渐变。
class RacingAccentBar extends StatelessWidget {
  const RacingAccentBar({super.key, this.height = 16, this.width = 3});

  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppTheme.accentBright, AppTheme.accentDeep],
        ),
        borderRadius: BorderRadius.circular(width),
      ),
    );
  }
}

/// 品牌签名元素：三段式计时线（amber / white / signal）。
///
/// 用细圆角线段代替上一版的实心色块，保留“三个计时段”的语义，
/// 但把视觉噪音降到最低，只在 hero 与重点标题下出现。
class SectorStrip extends StatelessWidget {
  const SectorStrip({
    super.key,
    this.height = 3,
    this.width,
    this.borderRadius = BorderRadius.zero,
  });

  final double height;
  final double? width;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    Widget segment(Color color, int flex) => Expanded(
          flex: flex,
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, borderRadius: radius),
          ),
        );

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Row(
          children: [
            segment(AppTheme.accent, 5),
            const SizedBox(width: 3),
            segment(AppTheme.text.withValues(alpha: 0.82), 3),
            const SizedBox(width: 3),
            segment(AppTheme.signal, 2),
          ],
        ),
      ),
    );
  }
}
