import 'dart:io';

import 'package:flutter/foundation.dart';

/// 轻量日志：开发环境打印，Release 保留最近 200 条到内存与本地文件。
///
/// Release 下写文件使用常驻 [IOSink] 异步追加，避免每次日志都在 UI
/// isolate 上做一次同步磁盘写入（会直接阻塞当前帧）。
class AppLogger {
  AppLogger._();

  static IOSink? _sink;
  static int _pendingLines = 0;

  static void debug(String message) => _log('DEBUG', message);

  static void info(String message) => _log('INFO', message);

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    _log('ERROR', message);
    if (error != null) _log('ERROR', '$error');
    if (stackTrace != null && !kReleaseMode) {
      debugPrint(stackTrace.toString());
    }
  }

  static void _log(String level, String message) {
    final line = '${DateTime.now().toIso8601String()} [$level] $message';
    if (!kReleaseMode) {
      debugPrint(line);
      return;
    }
    _appendToFile(line);
  }

  static void _appendToFile(String line) {
    try {
      final sink = _sink ??= _openSink();
      if (sink == null) return;
      sink.writeln(line);
      // 每 32 行主动刷盘一次，兼顾吞吐与异常退出时的可追溯性。
      if (++_pendingLines >= 32) {
        _pendingLines = 0;
        sink.flush();
      }
    } catch (_) {
      // 日志失败不影响主流程。
    }
  }

  static IOSink? _openSink() {
    final file = _resolveFile();
    if (file == null) return null;
    return file.openWrite(mode: FileMode.append);
  }

  static File? _resolveFile() {
    final localAppData = Platform.environment['LOCALAPPDATA'];
    // 只写入用户本地应用数据目录；取不到时放弃文件日志，
    // 避免回退到当前工作目录（安装目录可能只读）污染程序目录。
    if (localAppData == null || localAppData.trim().isEmpty) return null;
    try {
      final dir = Directory('$localAppData${Platform.pathSeparator}pushpush');
      if (!dir.existsSync()) dir.createSync(recursive: true);
      final file = File('${dir.path}${Platform.pathSeparator}app.log');
      if (file.existsSync() && file.lengthSync() > 5 * 1024 * 1024) {
        final backup = File('${dir.path}${Platform.pathSeparator}app.log.1');
        if (backup.existsSync()) backup.deleteSync();
        file.renameSync(backup.path);
        return File('${dir.path}${Platform.pathSeparator}app.log');
      }
      return file;
    } catch (_) {
      return null;
    }
  }
}
