import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../strings/app_strings.dart';
import '../theme/app_theme.dart';
import 'brand_logo.dart';
import 'racing_background.dart';
import 'window_controls.dart';

/// 顶部导航目的地（桌面端 banner 与手机端底部导航共用）。
typedef RaceNavDestination = ({
  String path,
  String label,
  IconData icon,
  IconData selectedIcon,
});

const List<RaceNavDestination> raceNavDestinations = [
  (path: '/', label: AppStrings.navHome, icon: Icons.home_outlined, selectedIcon: Icons.home),
  (path: '/garage', label: AppStrings.navGarage, icon: Icons.sports_motorsports_outlined, selectedIcon: Icons.sports_motorsports),
  (path: '/telemetry', label: AppStrings.navTelemetry, icon: Icons.speed_outlined, selectedIcon: Icons.speed),
  (path: '/library', label: AppStrings.navLibrary, icon: Icons.route_outlined, selectedIcon: Icons.route),
  (path: '/help', label: AppStrings.navHelp, icon: Icons.school_outlined, selectedIcon: Icons.school),
  (path: '/settings', label: AppStrings.navSettings, icon: Icons.settings_outlined, selectedIcon: Icons.settings),
];

/// 根据当前路由计算高亮项索引。
int raceNavIndex(String location) {
  if (location.startsWith('/garage')) return 1;
  if (location.startsWith('/telemetry')) return 2;
  if (location.startsWith('/library')) return 3;
  if (location.startsWith('/help')) return 4;
  if (location.startsWith('/settings')) return 5;
  return 0;
}

/// 桌面端命令栏：品牌 + 分段式导航 + 窗口按钮。
///
/// 导航做成 macOS 分段控件的样子：一条胶囊底座里放文字项，
/// 选中项用更亮的表面和琥珀文字标记，不再使用图标 + 下划线的组合。
class RacingTopBar extends StatelessWidget {
  const RacingTopBar({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final index = raceNavIndex(location);
    final dark = theme.brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 68,
          decoration: BoxDecoration(
            color: (dark ? AppTheme.darkSurface : AppTheme.lightSurface)
                .withValues(alpha: dark ? 0.82 : 0.92),
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 20),
              const WindowDragArea(
                onDoubleTapMaximize: true,
                child: _BrandMark(),
              ),
              const SizedBox(width: 22),
              Expanded(
                child: WindowDragArea(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: _NavSegments(index: index),
                    ),
                  ),
                ),
              ),
              if (windowChromeSupported) ...[
                const SizedBox(width: 12),
                const WindowControls(),
                const SizedBox(width: 16),
              ] else
                const SizedBox(width: 20),
            ],
          ),
        ),
        // 品牌签名：一条 2px 的计时段线。
        const SectorStrip(height: 2),
      ],
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandLogo(size: 28, glow: false),
        const SizedBox(width: 10),
        const BrandWordmark(fontSize: 17),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Text(
            'v3.2',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 0.6,
              fontSize: 9,
            ),
          ),
        ),
      ],
    );
  }
}

class _NavSegments extends StatelessWidget {
  const _NavSegments({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < raceNavDestinations.length; i++)
            _NavSegment(
              destination: raceNavDestinations[i],
              selected: i == index,
              onTap: () => context.go(raceNavDestinations[i].path),
            ),
        ],
      ),
    );
  }
}

class _NavSegment extends StatefulWidget {
  const _NavSegment({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final RaceNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_NavSegment> createState() => _NavSegmentState();
}

class _NavSegmentState extends State<_NavSegment> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = widget.selected;
    final foreground = selected
        ? AppTheme.accent
        : (_hovered ? theme.colorScheme.onSurface : theme.colorScheme.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(
              color: selected
                  ? (theme.brightness == Brightness.dark
                      ? AppTheme.darkSurfaceAlt
                      : AppTheme.lightSurface)
                  : (_hovered
                      ? theme.colorScheme.onSurface.withValues(alpha: 0.04)
                      : Colors.transparent),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: selected
                    ? theme.colorScheme.outline
                    : Colors.transparent,
              ),
            ),
            child: Text(
              widget.destination.label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: foreground,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
