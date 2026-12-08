import 'dart:async';

import 'package:flutter/material.dart';

/// 卡片入场：淡入 + 上移，同屏元素按 [index] 错峰。
///
/// 只播放一次；系统开启“减少动态效果”时直接显示内容。
/// 时长短、位移小，避免每次进入页面都被动画打断。
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 12,
  });

  final Widget child;

  /// 同屏元素的排序，用于错峰（超过 6 个不再继续累加延迟）。
  final int index;

  /// 起始位移（像素），向下为正值。
  final double offset;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    final delay = Duration(milliseconds: 32 * widget.index.clamp(0, 6));
    _delay = Timer(delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _progress.value,
        child: Transform.translate(
          offset: Offset(0, widget.offset * (1 - _progress.value)),
          child: child,
        ),
      ),
    );
  }
}
