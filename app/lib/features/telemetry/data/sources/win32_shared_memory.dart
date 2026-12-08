import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

/// FILE_MAP_READ：只读映射。
const int _fileMapRead = 0x0004;

typedef _OpenFileMappingWNative = IntPtr Function(
  Uint32 dwDesiredAccess,
  Int32 bInheritHandle,
  Pointer<Utf16> lpName,
);
typedef _OpenFileMappingWDart = int Function(
  int dwDesiredAccess,
  int bInheritHandle,
  Pointer<Utf16> lpName,
);

typedef _MapViewOfFileNative = Pointer<Void> Function(
  IntPtr hFileMappingObject,
  Uint32 dwDesiredAccess,
  Uint32 dwFileOffsetHigh,
  Uint32 dwFileOffsetLow,
  Size dwNumberOfBytesToMap,
);
typedef _MapViewOfFileDart = Pointer<Void> Function(
  int hFileMappingObject,
  int dwDesiredAccess,
  int dwFileOffsetHigh,
  int dwFileOffsetLow,
  int dwNumberOfBytesToMap,
);

typedef _UnmapViewOfFileNative = Int32 Function(Pointer<Void> lpBaseAddress);
typedef _UnmapViewOfFileDart = int Function(Pointer<Void> lpBaseAddress);

typedef _CloseHandleNative = Int32 Function(IntPtr hObject);
typedef _CloseHandleDart = int Function(int hObject);

/// kernel32.dll 的延迟绑定封装；仅 Windows 可用。
class _Kernel32 {
  _Kernel32(DynamicLibrary library)
    : _openFileMappingW = library
          .lookupFunction<_OpenFileMappingWNative, _OpenFileMappingWDart>(
            'OpenFileMappingW',
          ),
      _mapViewOfFile = library
          .lookupFunction<_MapViewOfFileNative, _MapViewOfFileDart>(
            'MapViewOfFile',
          ),
      _unmapViewOfFile = library
          .lookupFunction<_UnmapViewOfFileNative, _UnmapViewOfFileDart>(
            'UnmapViewOfFile',
          ),
      _closeHandle = library
          .lookupFunction<_CloseHandleNative, _CloseHandleDart>('CloseHandle');

  final _OpenFileMappingWDart _openFileMappingW;
  final _MapViewOfFileDart _mapViewOfFile;
  final _UnmapViewOfFileDart _unmapViewOfFile;
  final _CloseHandleDart _closeHandle;
}

_Kernel32? _kernel32;

/// 延迟加载 kernel32；非 Windows 或加载失败返回 null。
_Kernel32? _loadKernel32() {
  if (!Platform.isWindows) return null;
  final existing = _kernel32;
  if (existing != null) return existing;
  try {
    final created = _Kernel32(DynamicLibrary.open('kernel32.dll'));
    _kernel32 = created;
    return created;
  } catch (_) {
    return null;
  }
}

/// 一个已映射的共享内存页。
///
/// 通过 [open] 创建；不可用时返回 null，调用方按「未检测到游戏」处理。
class SharedMemoryPage {
  SharedMemoryPage._(this._handle, this._view, this.sizeBytes);

  final int _handle;
  final Pointer<Void> _view;
  final int sizeBytes;
  bool _closed = false;

  /// 打开并只读映射指定共享内存。
  ///
  /// 非 Windows、内存不存在或映射失败时返回 null。
  static SharedMemoryPage? open(String name, int sizeBytes) {
    final kernel = _loadKernel32();
    if (kernel == null || sizeBytes <= 0) return null;
    final namePointer = name.toNativeUtf16();
    try {
      final handle = kernel._openFileMappingW(_fileMapRead, 0, namePointer);
      if (handle == 0) return null;
      final view = kernel._mapViewOfFile(handle, _fileMapRead, 0, 0, sizeBytes);
      if (view == nullptr) {
        kernel._closeHandle(handle);
        return null;
      }
      return SharedMemoryPage._(handle, view, sizeBytes);
    } catch (_) {
      return null;
    } finally {
      malloc.free(namePointer);
    }
  }

  /// 复制映射页内容；已关闭时返回空缓冲。
  Uint8List readBytes() {
    if (_closed) return Uint8List(0);
    final typed = _view.cast<Uint8>().asTypedList(sizeBytes);
    return Uint8List.fromList(typed);
  }

  /// 解除映射并关闭句柄，可重复调用。
  void close() {
    if (_closed) return;
    _closed = true;
    final kernel = _loadKernel32();
    if (kernel == null) return;
    try {
      kernel._unmapViewOfFile(_view);
    } catch (_) {
      // 映射已失效时忽略。
    }
    try {
      kernel._closeHandle(_handle);
    } catch (_) {
      // 句柄已失效时忽略。
    }
  }
}
