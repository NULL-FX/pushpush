import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'racing_background.dart';

/// 三级卡片体系与通用排版件。
///
/// - [AppBoard]：页面里最重要的一块（hero / 实时图表面板），圆角最大、带渐变；
/// - [AppPanel]：标准内容面板，等价于主题里的 Card；
/// - [AppTile]：面板内部的读数瓦片，颜色再深一层。
///
/// 所有卡片共用 1px 描边与同一套圆角，层级只靠底色和留白区分，不叠阴影。

bool _isDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color _surface(BuildContext context) => Theme.of(context).colorScheme.surface;

Color _surfaceAlt(BuildContext context) =>
    Theme.of(context).colorScheme.surfaceContainerHighest;

Color _outline(BuildContext context) => Theme.of(context).colorScheme.outline;

class AppBoard extends StatelessWidget {
  const AppBoard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.glow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final dark = _isDark(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.boardRadius),
        border: Border.all(color: _outline(context)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF1A1F27), Color(0xFF101319)]
              : const [Color(0xFFFFFFFF), Color(0xFFFAFAFC)],
        ),
        boxShadow: dark
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.32),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.boardRadius),
        child: Stack(
          children: [
            if (glow)
              Positioned(
                right: -60,
                top: -80,
                child: IgnorePointer(
                  child: Container(
                    width: 240,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppTheme.accent.withValues(alpha: dark ? 0.11 : 0.10),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class AppPanel extends StatelessWidget {
  const AppPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(AppTheme.panelRadius),
        border: Border.all(color: _outline(context)),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class AppTile extends StatelessWidget {
  const AppTile({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.emphasized = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: emphasized
            ? scheme.primary.withValues(alpha: 0.08)
            : _surfaceAlt(context).withValues(alpha: _isDark(context) ? 0.6 : 0.7),
        borderRadius: BorderRadius.circular(AppTheme.tileRadius),
        border: Border.all(
          color: emphasized
              ? scheme.primary.withValues(alpha: 0.28)
              : _outline(context).withValues(alpha: 0.7),
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// 统一的小节标题：微标签 + 标题 + 副标题 + 尾部操作，下面一条信号线。
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.trailing,
    this.showRule = true,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? trailing;
  final bool showRule;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final eyebrowText = eyebrow;
    final subtitleText = subtitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (eyebrowText != null) ...[
                    Text(
                      eyebrowText.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppTheme.accent,
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                  ],
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitleText != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitleText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
        if (showRule) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              const SizedBox(width: 132, child: SectorStrip(height: 2)),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 1,
                  color: theme.colorScheme.outlineVariant,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// 读数：微标签 + 大号等宽数字 + 单位 + 说明。
class MetricReadout extends StatelessWidget {
  const MetricReadout({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.caption,
    this.color,
    this.valueSize = 30,
  });

  final String label;
  final String value;
  final String? unit;
  final String? caption;
  final Color? color;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final captionText = caption;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.displaySmall?.copyWith(
                  fontSize: valueSize,
                  fontWeight: FontWeight.w700,
                  color: color ?? theme.colorScheme.onSurface,
                  height: 1,
                ),
              ),
            ),
            if (unit != null) ...[
              const SizedBox(width: 5),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  unit!,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (captionText != null) ...[
          const SizedBox(height: 4),
          Text(
            captionText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// 实时状态点：2s 呼吸，系统减少动态效果时保持常亮。
class LiveDot extends StatefulWidget {
  const LiveDot({super.key, this.color = AppTheme.signal, this.size = 7});

  final Color color;
  final double size;

  @override
  State<LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<LiveDot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  bool? _reduceMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce == _reduceMotion) return;
    _reduceMotion = reduce;
    // “减少动态效果”下不启动常驻 ticker，避免无意义的逐帧回调。
    if (reduce) {
      _controller.stop();
    } else {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: widget.color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: widget.color.withValues(alpha: 0.4),
            blurRadius: widget.size,
          ),
        ],
      ),
    );
    if (_reduceMotion ?? false) return dot;
    return FadeTransition(
      opacity: Tween<double>(begin: 0.55, end: 1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: dot,
    );
  }
}
