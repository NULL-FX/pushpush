import 'dart:async';

import '../../domain/entities/telemetry_frame.dart';
import '../../domain/entities/telemetry_status.dart';
import '../../domain/repositories/telemetry_source.dart';
import 'acc_shared_memory_decoder.dart';
import 'win32_shared_memory.dart';

/// 通过 Win32 共享内存读取 ACC / AC 实时遥测。
///
/// 每 10 ms 轮询一次（100 Hz）；只在物理页 packetId 变化时产出新帧。
/// 游戏未启动时状态为「未检测到游戏」，定时自动重试，不抛异常给 UI。
class AccTelemetrySource implements TelemetrySource {
  AccTelemetrySource({
    this.pollInterval = const Duration(milliseconds: 10),
    this.staleTimeout = const Duration(seconds: 5),
  });

  static const String _physicsName = r'Local\acpmf_physics';
  static const String _graphicsName = r'Local\acpmf_graphics';
  static const String _staticName = r'Local\acpmf_static';

  /// 映射大小均小于结构体实际大小，可按未连接处理。
  static const int _physicsSize = 512;
  static const int _graphicsSize = 512;
  static const int _staticSize = 512;

  final Duration pollInterval;

  /// packetId 长时间不变时视为游戏已退出。
  final Duration staleTimeout;

  final StreamController<TelemetryFrame> _frameController =
      StreamController<TelemetryFrame>.broadcast();
  final StreamController<TelemetryStatus> _statusController =
      StreamController<TelemetryStatus>.broadcast();

  final AccSharedMemoryDecoder _decoder = const AccSharedMemoryDecoder();

  SharedMemoryPage? _physicsPage;
  SharedMemoryPage? _graphicsPage;
  SharedMemoryPage? _staticPage;
  StaticPacket? _staticPacket;

  Timer? _timer;
  bool _running = false;
  bool _disposed = false;

  /// 高精度时间基准：Windows 上 DateTime.now 分辨率低，用 Stopwatch 平滑时间戳。
  final Stopwatch _stopwatch = Stopwatch();
  DateTime? _wallStart;

  int? _lastPacketId;
  DateTime? _lastChangeAt;
  TelemetryStatus? _lastStatus;

  @override
  Stream<TelemetryFrame> get frames => _frameController.stream;

  @override
  Stream<TelemetryStatus> get status => _statusController.stream;

  @override
  Future<void> start() async {
    if (_disposed || _running) return;
    _running = true;
    _wallStart = DateTime.now();
    _stopwatch
      ..reset()
      ..start();
    _emitStatus(
      const TelemetryStatus(
        status: TelemetryConnectionStatus.connecting,
        message: '正在检测 ACC / AC',
      ),
    );
    _tick();
    _timer = Timer.periodic(pollInterval, (_) => _tick());
  }

  @override
  Future<void> stop() async {
    _running = false;
    _timer?.cancel();
    _timer = null;
    _stopwatch
      ..stop()
      ..reset();
    _wallStart = null;
    _releasePages();
    _lastPacketId = null;
    _lastChangeAt = null;
    _emitStatus(
      const TelemetryStatus(status: TelemetryConnectionStatus.disconnected),
    );
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    await stop();
    _disposed = true;
    await _frameController.close();
    await _statusController.close();
  }

  void _tick() {
    if (!_running || _disposed) return;
    try {
      _ensurePages();
      final physicsPage = _physicsPage;
      final graphicsPage = _graphicsPage;
      if (physicsPage == null || graphicsPage == null) {
        _markDisconnected();
        return;
      }

      final physics = _decoder.decodePhysics(
        physicsPage.readBytes(),
        layout: _staticPacket?.layout ?? StaticLayout.acc,
      );
      final graphics = _decoder.decodeGraphics(graphicsPage.readBytes());
      final now = _now();
      final changed = _lastPacketId != physics.packetId;

      if (changed) {
        _lastPacketId = physics.packetId;
        _lastChangeAt = now;
        final frame = _decoder.buildFrame(
          physics: physics,
          graphics: graphics,
          staticPage: _staticPacket,
          timestamp: now,
        );
        if (!_frameController.isClosed) {
          _frameController.add(frame);
        }
        _emitStatus(
          TelemetryStatus(
            status: TelemetryConnectionStatus.connected,
            game: _staticPacket?.game ?? 'ACC / AC',
          ),
        );
        return;
      }

      final lastChangeAt = _lastChangeAt;
      if (lastChangeAt != null &&
          now.difference(lastChangeAt) >= staleTimeout) {
        // 游戏关闭后映射仍然有效，用 packetId 停滞判断是否已退出。
        _releasePages();
        _markDisconnected();
        return;
      }

      _emitStatus(
        TelemetryStatus(
          status: TelemetryConnectionStatus.connected,
          game: _staticPacket?.game ?? 'ACC / AC',
        ),
      );
    } catch (error) {
      _releasePages();
      _emitStatus(
        TelemetryStatus(
          status: TelemetryConnectionStatus.error,
          message: '读取遥测失败：$error',
        ),
      );
    }
  }

  DateTime _now() {
    final wallStart = _wallStart;
    if (wallStart == null) return DateTime.now();
    return wallStart.add(_stopwatch.elapsed);
  }

  void _ensurePages() {
    _physicsPage ??= SharedMemoryPage.open(_physicsName, _physicsSize);
    _graphicsPage ??= SharedMemoryPage.open(_graphicsName, _graphicsSize);
    _staticPage ??= SharedMemoryPage.open(_staticName, _staticSize);
    final staticPage = _staticPage;
    if (staticPage != null) {
      // 每轮都重读静态页：进入赛道、切车或切赛道后无需重连即可更新，
      // 同时避免把菜单里的旧车名/旧赛道带进新一局。
      final decoded = _decoder.decodeStatic(staticPage.readBytes());
      if (decoded.layout != StaticLayout.unknown || _staticPacket == null) {
        _staticPacket = decoded;
      }
    }
  }

  void _markDisconnected() {
    _lastPacketId = null;
    _lastChangeAt = null;
    _emitStatus(
      const TelemetryStatus(
        status: TelemetryConnectionStatus.disconnected,
        message: '未检测到游戏',
      ),
    );
  }

  void _releasePages() {
    _physicsPage?.close();
    _graphicsPage?.close();
    _staticPage?.close();
    _physicsPage = null;
    _graphicsPage = null;
    _staticPage = null;
    _staticPacket = null;
  }

  void _emitStatus(TelemetryStatus next) {
    final last = _lastStatus;
    if (last != null &&
        last.status == next.status &&
        last.game == next.game &&
        last.message == next.message) {
      return;
    }
    _lastStatus = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }
}
