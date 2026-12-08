import 'dart:async';
import 'dart:ffi';
import 'dart:io';

typedef _OpenProcessNative = IntPtr Function(
  Uint32 dwDesiredAccess,
  Int32 bInheritHandle,
  Uint32 pid,
);
typedef _OpenProcessDart = int Function(int access, int inherit, int pid);

typedef _WaitNative = Uint32 Function(IntPtr handle, Uint32 milliseconds);
typedef _WaitDart = int Function(int handle, int milliseconds);

typedef _CloseHandleNative = Int32 Function(IntPtr handle);
typedef _CloseHandleDart = int Function(int handle);

/// 监听主进程是否退出：主程序关闭或崩溃后，悬浮窗进程自动退出，
/// 避免桌面上留下无法管理的孤儿窗口。
class ParentProcessWatch {
  ParentProcessWatch({
    required this.parentPid,
    required this.onExit,
    this.interval = const Duration(seconds: 2),
  });

  final int parentPid;
  final void Function() onExit;
  final Duration interval;

  Timer? _timer;
  bool _checked = false;

  static const int _synchronize = 0x00100000;
  static const int _waitObject0 = 0x00000000;

  static DynamicLibrary? _kernel32;
  static _OpenProcessDart? _openProcess;
  static _WaitDart? _waitForSingleObject;
  static _CloseHandleDart? _closeHandle;

  static bool _bind() {
    if (_openProcess != null) return true;
    try {
      final lib = _kernel32 ??= DynamicLibrary.open('kernel32.dll');
      _openProcess = lib.lookupFunction<_OpenProcessNative, _OpenProcessDart>(
        'OpenProcess',
      );
      _waitForSingleObject = lib.lookupFunction<_WaitNative, _WaitDart>(
        'WaitForSingleObject',
      );
      _closeHandle = lib.lookupFunction<_CloseHandleNative, _CloseHandleDart>(
        'CloseHandle',
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  void start() {
    if (!Platform.isWindows || parentPid <= 0) return;
    _timer = Timer.periodic(interval, (_) => check());
    check();
  }

  void check() {
    if (_checked || !_bind()) return;
    final openProcess = _openProcess;
    final wait = _waitForSingleObject;
    final close = _closeHandle;
    if (openProcess == null || wait == null || close == null) return;

    final handle = openProcess(_synchronize, 0, parentPid);
    if (handle == 0) {
      // 主进程已不存在（或无法打开），直接退出悬浮窗。
      _checked = true;
      stop();
      onExit();
      return;
    }
    try {
      final result = wait(handle, 0);
      if (result == _waitObject0) {
        _checked = true;
        stop();
        onExit();
      }
    } finally {
      close(handle);
    }
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
