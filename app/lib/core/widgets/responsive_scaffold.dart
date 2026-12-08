import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';
import 'racing_background.dart';
import 'racing_top_bar.dart';
import 'window_controls.dart';

/// 响应式外壳：桌面顶部命令栏导航，窄窗口底部导航；统一石墨夜背景。
class ResponsiveScaffold extends StatelessWidget {
  const ResponsiveScaffold({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final index = raceNavIndex(location);
    // 页面自身的 Scaffold 保持透明，让全局黑红背景透出来。
    // 切路由时先清空旧页面（只留背景），下一帧再挂载新页面，避免新旧同屏。
    final content = Theme(
      data: Theme.of(context)
          .copyWith(scaffoldBackgroundColor: Colors.transparent),
      child: _RouteSwitcher(location: location, child: child),
    );

    if (width >= 900) {
      return RacingBackground(
        repaintToken: location,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(
            children: [
              RacingTopBar(location: location),
              Expanded(
                child: _constrain(
                  context,
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.gutter,
                      18,
                      AppTheme.gutter,
                      0,
                    ),
                    child: content,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 手机 / 平板：底部导航只放 4 个主入口，设置从首页右上角进入。
    final mobileDestinations = raceNavDestinations.take(4).toList();
    final mobileIndex = index.clamp(0, 3);
    return RacingBackground(
      repaintToken: location,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            // 窄窗口下没有桌面 banner，用极简窗口条保留拖动与最小化/关闭。
            if (windowChromeSupported) const CompactWindowBar(),
            Expanded(child: _constrain(context, content)),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: mobileIndex,
          onDestinationSelected: (target) =>
              context.go(mobileDestinations[target].path),
          destinations: [
            for (final destination in mobileDestinations)
              NavigationDestination(
                icon: Icon(destination.icon),
                selectedIcon: Icon(destination.selectedIcon),
                label: destination.label,
              ),
          ],
        ),
      ),
    );
  }

  Widget _constrain(BuildContext context, Widget child) {
    final width = MediaQuery.sizeOf(context).width;
    final double maxWidth;
    if (width < 600) {
      maxWidth = double.infinity;
    } else if (width < 900) {
      maxWidth = 760;
    } else if (width < 1280) {
      maxWidth = 1160;
    } else {
      maxWidth = 1320;
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// 切页时先卸载旧页面并空出一帧，再挂载新页面：
/// 保证“前页面先消失，后页面再出现”，不会出现新旧内容同屏。
class _RouteSwitcher extends StatefulWidget {
  const _RouteSwitcher({required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  State<_RouteSwitcher> createState() => _RouteSwitcherState();
}

class _RouteSwitcherState extends State<_RouteSwitcher> {
  String? _shownLocation;

  @override
  void initState() {
    super.initState();
    _shownLocation = widget.location;
  }

  @override
  void didUpdateWidget(covariant _RouteSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location == widget.location) return;
    // 第 1 帧：清空内容，只显示背景。
    _shownLocation = null;
    // 第 2 帧：挂载新页面。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _shownLocation = widget.location);
    });
  }

  @override
  Widget build(BuildContext context) {
    final location = _shownLocation;
    if (location == null) return const SizedBox.expand();
    final page = KeyedSubtree(key: ValueKey(location), child: widget.child);
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return page;
    // 新页面淡入 + 轻微上移，衔接“空一帧”的切换节奏。
    return TweenAnimationBuilder<double>(
      key: ValueKey('page-$location'),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 8 * (1 - value)),
          child: child,
        ),
      ),
      child: page,
    );
  }
}
