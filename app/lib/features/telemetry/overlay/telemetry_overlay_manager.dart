import 'dart:async';
import 'dart:io';

import '../../../core/utils/app_logger.dart';
import '../domain/entities/telemetry_layout.dart';

/// 为每张选中的遥测卡片启动一个独立进程窗口。
///
/// 悬浮窗是独立窗口，可以移动到主窗口之外、铺满整个屏幕；
/// 主软件可以正常最小化到任务栏，悬浮窗仍保持置顶。
class TelemetryOverlayManager {
  TelemetryOverlayManager({this.onClosed});

  /// 用户手动关闭某个悬浮窗时回调，用于同步取消图钉状态。
  final void Function(String cardId)? onClosed;

  final Map<String, Process> _processes = <String, Process>{};
  final Set<String> _closing = <String>{};
  bool _disposed = false;

  bool get isSupported => Platform.isWindows;

  /// 让正在运行的悬浮窗与选中的卡片列表一致。
  Future<void> sync(List<String> cards) async {
    if (!isSupported || _disposed) return;
    final desired = <String>{
      for (final card in cards)
        if (TelemetryLayout.defaultOrder.contains(card)) card,
    };

    for (final card in _processes.keys.toList()) {
      if (desired.contains(card)) continue;
      _closing.add(card);
      final process = _processes.remove(card);
      process?.kill();
    }

    for (var i = 0; i < cards.length; i++) {
      final card = cards[i];
      if (!desired.contains(card) || _processes.containsKey(card)) continue;
      await _spawn(card, i);
    }
  }

  Future<void> _spawn(String card, int slot) async {
    try {
      final executable = Platform.resolvedExecutable;
      final process = await Process.start(executable, <String>[
        '--telemetry-overlay=$card',
        '--parent-pid=$pid',
        '--slot=$slot',
      ], workingDirectory: File(executable).parent.path);
      // 悬浮窗不产生输出，但必须消费管道，避免子进程被阻塞。
      unawaited(process.stdout.drain<void>());
      unawaited(process.stderr.drain<void>());
      _processes[card] = process;
      unawaited(
        process.exitCode.then((_) {
          _processes.remove(card);
          if (_closing.remove(card)) return;
          if (!_disposed) onClosed?.call(card);
        }),
      );
    } catch (error, stackTrace) {
      AppLogger.error('启动遥测悬浮窗失败：$card', error, stackTrace);
    }
  }

  /// 主进程退出前关闭全部悬浮窗。
  Future<void> disposeAll() async {
    _disposed = true;
    for (final process in _processes.values) {
      process.kill();
    }
    _processes.clear();
  }
}
