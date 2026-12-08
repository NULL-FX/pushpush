import 'dart:io';

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import '../theme/app_theme.dart';

/// 桌面端是否使用应用自绘窗口（系统边框已隐藏）。
bool get windowChromeSupported =>
    Platform.isWindows || Platform.isLinux || Platform.isMacOS;

/// 切换窗口最大化 / 还原。
Future<void> toggleMaximizeWindow() async {
  try {
    if (await windowManager.isMaximized()) {
      await windowManager.unmaximize();
    } else {
      await windowManager.maximize();
    }
  } catch (_) {
    // 窗口操作失败不应影响界面。
  }
}

/// 可拖动区域：按住拖动窗口；[onDoubleTapMaximize] 为真时双击切换最大化。
class WindowDragArea extends StatelessWidget {
  const WindowDragArea({
    super.key,
    required this.child,
    this.onDoubleTapMaximize = false,
  });

  final Widget child;
  final bool onDoubleTapMaximize;

  @override
  Widget build(BuildContext context) {
    if (!windowChromeSupported) return child;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      // 双击只绑定在没有点击行为的区域（如品牌区），避免影响导航按钮响应。
      onDoubleTap: onDoubleTapMaximize ? toggleMaximizeWindow : null,
      onPanStart: (_) {
        windowManager.startDragging().catchError((_) {});
      },
      child: child,
    );
  }
}

/// 窗口控制按钮组：最小化 / 最大化（还原）/ 关闭。
///
/// 不再单独占一行标题栏，而是嵌入桌面端顶部 banner 的右上角。
class WindowControls extends StatefulWidget {
  const WindowControls({super.key, this.compact = false});

  /// 窄窗口下的紧凑尺寸。
  final bool compact;

  @override
  State<WindowControls> createState() => _WindowControlsState();
}

class _WindowControlsState extends State<WindowControls> with WindowListener {
  bool _maximized = false;

  @override
  void initState() {
    super.initState();
    if (!windowChromeSupported) return;
    try {
      windowManager.addListener(this);
      windowManager.isMaximized().then((value) {
        if (mounted) setState(() => _maximized = value);
      }).catchError((_) {});
    } catch (_) {
      // 测试环境或非桌面平台忽略。
    }
  }

  @override
  void dispose() {
    if (windowChromeSupported) {
      try {
        windowManager.removeListener(this);
      } catch (_) {}
    }
    super.dispose();
  }

  @override
  void onWindowMaximize() {
    if (mounted) setState(() => _maximized = true);
  }

  @override
  void onWindowUnmaximize() {
    if (mounted) setState(() => _maximized = false);
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // 窗口操作失败时忽略，避免影响前台交互。
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!windowChromeSupported) return const SizedBox.shrink();

    final height = widget.compact ? 28.0 : 32.0;
    final width = widget.compact ? 34.0 : 40.0;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _WindowButton(
            width: width,
            height: height,
            icon: Icons.remove,
            tooltip: '最小化',
            onTap: () => _run(windowManager.minimize),
          ),
          _WindowButton(
            width: width,
            height: height,
            icon: _maximized ? Icons.filter_none : Icons.crop_square,
            iconSize: _maximized ? 12 : 11,
            tooltip: _maximized ? '还原' : '最大化',
            onTap: toggleMaximizeWindow,
          ),
          _WindowButton(
            width: width,
            height: height,
            icon: Icons.close,
            iconSize: 13,
            tooltip: '关闭',
            danger: true,
            onTap: () => _run(windowManager.close),
          ),
        ],
      ),
    );
  }
}

/// 窄窗口（< 900px）下的极简窗口条：左侧可拖动，右侧窗口按钮。
class CompactWindowBar extends StatelessWidget {
  const CompactWindowBar({super.key});

  @override
  Widget build(BuildContext context) {
    if (!windowChromeSupported) return const SizedBox.shrink();
    return const Padding(
      padding: EdgeInsets.fromLTRB(8, 6, 8, 0),
      child: SizedBox(
        height: 30,
        child: Row(
          children: [
            Expanded(child: WindowDragArea(child: SizedBox.expand())),
            SizedBox(width: 8),
            WindowControls(compact: true),
          ],
        ),
      ),
    );
  }
}

class _WindowButton extends StatefulWidget {
  const _WindowButton({
    required this.width,
    required this.height,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconSize = 12,
    this.danger = false,
  });

  final double width;
  final double height;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double iconSize;
  final bool danger;

  @override
  State<_WindowButton> createState() => _WindowButtonState();
}

class _WindowButtonState extends State<_WindowButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final background = _hovered
        ? (widget.danger ? AppTheme.signal : Colors.white.withValues(alpha: 0.12))
        : Colors.transparent;

    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 500),
      child: MouseRegion(
        cursor: SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: widget.width,
            height: widget.height,
            alignment: Alignment.center,
            color: background,
            child: Icon(
              widget.icon,
              size: widget.iconSize,
              color: Colors.white.withValues(alpha: _hovered ? 1 : 0.60),
            ),
          ),
        ),
      ),
    );
  }
}
