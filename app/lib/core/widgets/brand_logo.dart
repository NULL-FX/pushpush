import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 品牌 logo：圆角方形、细描边、内层高光。
///
/// 不再使用琥珀外发光，改为一点很弱的环境光，避免在深色界面里发糊。
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 40, this.glow = true});

  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.28);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: size * 0.5,
                  offset: Offset(0, size * 0.12),
                ),
                BoxShadow(
                  color: AppTheme.accent.withValues(alpha: 0.12),
                  blurRadius: size * 0.5,
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/logo.png', fit: BoxFit.cover),
          // 顶部高光，让图标有玻璃质感而不是一块贴图。
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [
                  Colors.white.withValues(alpha: 0.16),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 文字商标：push 白 + push 琥珀，无斜体，字距收紧。
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.fontSize = 18});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'push',
            style: TextStyle(color: AppTheme.text, fontSize: fontSize),
          ),
          TextSpan(
            text: 'push',
            style: TextStyle(color: AppTheme.accent, fontSize: fontSize),
          ),
        ],
      ),
      style: TextStyle(
        fontFamily: 'Bahnschrift',
        fontFamilyFallback: const ['Segoe UI', 'Microsoft YaHei'],
        fontWeight: FontWeight.w700,
        letterSpacing: fontSize * 0.01,
        height: 1,
      ),
    );
  }
}
