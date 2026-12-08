import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_logger.dart';
import '../../../settings/providers/settings_providers.dart';
import '../../data/recording/telemetry_record_store.dart';
import '../../data/recording/telemetry_recorder.dart';
import '../../data/recording/telemetry_sample.dart';
import '../../data/sources/acc_telemetry_source.dart';
import '../../domain/entities/telemetry_frame.dart';
import '../../domain/entities/telemetry_status.dart';
import '../../domain/repositories/telemetry_source.dart';
import '../../overlay/telemetry_overlay_manager.dart';

/// 录制存储：默认目录为应用支持目录下的 telemetry/records。
final telemetryRecordStoreProvider = Provider<TelemetryRecordStore>((ref) {
  return TelemetryRecordStore();
});

/// 独立悬浮窗进程管理：每张选中卡片一个窗口，主窗口可正常最小化到任务栏。
final telemetryOverlayManagerProvider = Provider<TelemetryOverlayManager>((
  ref,
) {
  final manager = TelemetryOverlayManager(
    onClosed: (cardId) {
      ref.read(settingsProvider.notifier).setTelemetryFloatCard(cardId, false);
    },
  );
  ref.onDispose(manager.disposeAll);
  return manager;
});

/// 实时遥测源：固定读取 ACC / AC 共享内存。
///
/// 非 Windows 平台由 [AccTelemetrySource] 的共享内存封装安全返回未连接。
final telemetrySourceProvider = Provider<TelemetrySource>((ref) {
  final source = AccTelemetrySource();
  // 源随 Provider 生命周期释放；retry 时旧源会被关闭。
  ref.onDispose(() => unawaited(source.dispose()));
  return source;
});

/// 遥测页状态快照。
class TelemetryState {
  const TelemetryState({
    this.status = const TelemetryStatus(
      status: TelemetryConnectionStatus.disconnected,
    ),
    this.latest,
    this.recent = const <TelemetryFrame>[],
    this.trackMap = const <TelemetryFrame>[],
    this.lapAverageKph,
    this.lapMaxKph,
    this.recording = false,
    this.recordingStartedAt,
    this.recordName,
    this.error,
  });

  /// 数据源连接状态。
  final TelemetryStatus status;

  /// 最新一帧。
  final TelemetryFrame? latest;

  /// 最近 3000 帧（约 30 秒，100 Hz），供折线图使用。
  final List<TelemetryFrame> recent;

  /// 本局累计的位置采样，用于按车辆世界坐标整合赛道图。
  final List<TelemetryFrame> trackMap;

  /// 本圈截至当前时间点的平均车速。
  final double? lapAverageKph;

  /// 本圈截至当前时间点的最高车速。
  final double? lapMaxKph;

  /// 是否正在录制。
  final bool recording;

  /// 本局录制的开始时间；未录制时为 null。
  final DateTime? recordingStartedAt;

  /// 最近一次录制的文件名。
  final String? recordName;

  /// 最近一次错误信息。
  final String? error;

  bool get hasData => latest != null;

  /// 没有最新帧时给用户看的可读提示。
  String get hint {
    final message = error;
    if (message != null) return message;
    switch (status.status) {
      case TelemetryConnectionStatus.error:
        return status.message ?? '读取遥测失败';
      case TelemetryConnectionStatus.connecting:
        return '正在检测遥测源…';
      case TelemetryConnectionStatus.connected:
        return '已连接，等待遥测数据…';
      case TelemetryConnectionStatus.disconnected:
        return status.message ?? '未检测到游戏，启动 ACC 或 AC 并进入赛道后自动读取';
    }
  }

  TelemetryState copyWith({
    TelemetryStatus? status,
    TelemetryFrame? latest,
    List<TelemetryFrame>? recent,
    List<TelemetryFrame>? trackMap,
    double? lapAverageKph,
    double? lapMaxKph,
    bool? recording,
    DateTime? recordingStartedAt,
    String? recordName,
    String? error,
    bool clearError = false,
    bool clearRecordingStartedAt = false,
    bool clearRecordName = false,
    bool clearLapStats = false,
  }) {
    return TelemetryState(
      status: status ?? this.status,
      latest: latest ?? this.latest,
      recent: recent ?? this.recent,
      trackMap: trackMap ?? this.trackMap,
      lapAverageKph: clearLapStats
          ? null
          : (lapAverageKph ?? this.lapAverageKph),
      lapMaxKph: clearLapStats ? null : (lapMaxKph ?? this.lapMaxKph),
      recording: recording ?? this.recording,
      recordingStartedAt: clearRecordingStartedAt
          ? null
          : (recordingStartedAt ?? this.recordingStartedAt),
      recordName: clearRecordName ? null : (recordName ?? this.recordName),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final telemetryProvider = NotifierProvider<TelemetryNotifier, TelemetryState>(
  TelemetryNotifier.new,
);

class TelemetryNotifier extends Notifier<TelemetryState> {
  /// 保留的最近帧数：100 Hz × 30 秒。
  static const int maxRecentFrames = 3000;

  /// 实车采样间隔（毫秒），写入录制 header。
  static const int recordIntervalMs = 10;

  /// 实时页 UI 刷新间隔（毫秒）。
  ///
  /// 数据以 100 Hz 到达，但界面 25 Hz 已足够流畅；限制状态推送频率，
  /// 避免整页重建与重型绘制占满 UI 线程，导致无法滚动或切换页面。
  static const int uiIntervalMs = 40;

  final List<TelemetryFrame> _recent = <TelemetryFrame>[];

  /// 本局累计的位置采样；超过上限时抽稀，避免状态过大。
  final List<TelemetryFrame> _trackMap = <TelemetryFrame>[];
  static const int maxTrackMapPoints = 4000;
  double _trackMapMinDistance = 2.5;
  String? _trackMapTrack;
  bool _trackMapDirty = false;

  /// 最近一帧；由节流器统一推送到 UI 状态。
  TelemetryFrame? _latestFrame;

  final Stopwatch _uiClock = Stopwatch()..start();
  int _lastUiEmitMs = -uiIntervalMs;
  Timer? _uiTimer;

  /// 本圈速度统计。
  int? _lapNumber;
  double _lapSpeedSum = 0;
  int _lapSpeedCount = 0;
  double _lapMaxKph = 0;

  /// 录制器尚未就绪（启动/切换场次）期间到达的帧，按顺序补写。
  final List<TelemetryFrame> _pendingFrames = <TelemetryFrame>[];

  StreamSubscription<TelemetryFrame>? _frameSub;
  StreamSubscription<TelemetryStatus>? _statusSub;
  TelemetryRecorder? _recorder;

  /// 本局录制的开始时间。
  DateTime? _recordStartedAt;

  /// 当前录制对应的场次标识；任一项变化即视为新的一局。
  String? _sessionGame;
  String? _sessionTrack;
  String? _sessionCar;
  String? _sessionSessionType;

  /// 是否正在异步创建录制器；用于缓冲此期间的帧并防止重复启动。
  bool _starting = false;

  /// 用户手动停止后本次连接内不再自动开始录制。
  bool _autoPaused = false;

  /// 录制代号：停止/释放时自增，用于丢弃过期的异步启动回调。
  int _recordEpoch = 0;

  /// 生命周期代号：源重建后自增，用于丢弃旧源的异步回调。
  int _generation = 0;

  /// 是否已释放；用于避免释放后继续写状态或访问 ref。
  bool _closed = false;

  @override
  TelemetryState build() {
    final generation = ++_generation;
    _closed = false;
    _recent.clear();
    _trackMap.clear();
    _trackMapMinDistance = 2.5;
    _trackMapTrack = null;
    _trackMapDirty = false;
    _pendingFrames.clear();
    _latestFrame = null;
    _uiTimer?.cancel();
    _uiTimer = null;
    _lastUiEmitMs = -uiIntervalMs;
    _uiClock
      ..reset()
      ..start();
    _lapNumber = null;
    _lapSpeedSum = 0;
    _lapSpeedCount = 0;
    _lapMaxKph = 0;
    _starting = false;
    _autoPaused = false;
    _recordStartedAt = null;
    _clearSession();
    _recordEpoch++;

    // 源重建时旧录制应正常结束，确保录制文件有 end 尾行。
    final staleRecorder = _recorder;
    _recorder = null;
    if (staleRecorder != null) {
      unawaited(_stopRecorder(staleRecorder));
    }

    // 先取消旧源的订阅，避免旧事件污染新状态。
    _frameSub?.cancel();
    _frameSub = null;
    _statusSub?.cancel();
    _statusSub = null;

    final source = ref.watch(telemetrySourceProvider);
    _frameSub = source.frames.listen(
      (frame) => _handleFrame(generation, frame),
      onError: (Object error, StackTrace stackTrace) =>
          _handleStreamError(generation, error, stackTrace),
    );
    _statusSub = source.status.listen(
      (status) => _handleStatus(generation, status),
      onError: (Object error, StackTrace stackTrace) =>
          _handleStreamError(generation, error, stackTrace),
    );

    ref.onDispose(() => _disposeGeneration(generation));
    // 自动启动采集；失败只记录到状态，不打断页面。
    unawaited(_startSource(generation, source));
    return const TelemetryState();
  }

  /// 手动开始录制；关闭自动保存时使用。
  Future<void> startRecording() async {
    if (state.recording || _starting || _recorder != null) return;
    final frame = state.latest;
    if (frame == null) {
      state = state.copyWith(error: '暂无实时数据，无法开始录制');
      return;
    }
    // 显式手动开始视为退出暂停，后续仍按自动保存设置执行。
    _autoPaused = false;
    await _startRecorder(_generation, frame);
  }

  /// 手动停止录制并写入 end 尾行；本次连接内不再自动开始。
  Future<void> stopRecording() async {
    _autoPaused = true;
    await _finishRecording(_generation);
  }

  /// 重建数据源并重新开始采集；旧源释放时录制会正常结束。
  void retry() {
    ref.invalidate(telemetrySourceProvider);
  }

  Future<void> _startSource(int generation, TelemetrySource source) async {
    try {
      await source.start();
    } catch (error, stackTrace) {
      if (_closed || generation != _generation) return;
      AppLogger.error('启动遥测源失败', error, stackTrace);
      state = state.copyWith(
        status: TelemetryStatus(
          status: TelemetryConnectionStatus.error,
          message: '启动遥测失败：$error',
        ),
        error: '启动遥测失败：$error',
      );
    }
  }

  void _handleFrame(int generation, TelemetryFrame frame) {
    if (_closed || generation != _generation) return;
    _recent.add(frame);
    if (_recent.length > maxRecentFrames) {
      _recent.removeRange(0, _recent.length - maxRecentFrames);
    }
    _accumulateLap(frame);
    _accumulateTrackMap(frame);
    _latestFrame = frame;

    final recorder = _recorder;
    if (recorder != null) {
      if (_sessionChanged(frame)) {
        // 换赛道 / 车 / 场次即视为新的一局，旧文件立即收尾。
        _recorder = null;
        _recordStartedAt = null;
        _starting = true;
        final epoch = _recordEpoch;
        unawaited(_switchSession(generation, recorder, frame, epoch));
      } else {
        // 录制器按帧顺序追加，停止时统一写入 end 尾行。
        recorder.add(frame);
      }
    } else if (_starting) {
      // 录制器创建/切换期间先缓冲，避免丢帧。
      _pendingFrames.add(frame);
    } else if (_shouldAutoRecord) {
      if (_isRecordable(frame)) {
        // 连续若干帧处于真实比赛状态后才开始录制，避免菜单/回放/
        // 刚退出游戏时共享内存只吐一两帧就生成空文件。
        if (_pendingFrames.length < 600) _pendingFrames.add(frame);
        if (_pendingFrames.length >= 10) {
          _starting = true;
          unawaited(_startRecorder(generation, _pendingFrames.first));
        }
      } else {
        _pendingFrames.clear();
      }
    }

    _scheduleUiUpdate();
  }

  /// 按 [uiIntervalMs] 节流推送 UI 状态；最后一帧也会补一次推送。
  void _scheduleUiUpdate() {
    if (_closed) return;
    final elapsed = _uiClock.elapsedMilliseconds;
    final wait = uiIntervalMs - (elapsed - _lastUiEmitMs);
    if (wait <= 0) {
      _emitUiState();
      return;
    }
    _uiTimer ??= Timer(Duration(milliseconds: wait), () {
      _uiTimer = null;
      if (_closed) return;
      _emitUiState();
    });
  }

  void _emitUiState() {
    final frame = _latestFrame;
    if (_closed || frame == null) return;
    _lastUiEmitMs = _uiClock.elapsedMilliseconds;
    final hasLapStats = _lapSpeedCount > 0;
    final trackMapDirty = _trackMapDirty;
    _trackMapDirty = false;
    state = state.copyWith(
      latest: frame,
      recent: List<TelemetryFrame>.unmodifiable(_recent),
      trackMap: trackMapDirty
          ? List<TelemetryFrame>.unmodifiable(_trackMap)
          : null,
      lapAverageKph: hasLapStats ? _lapSpeedSum / _lapSpeedCount : null,
      lapMaxKph: hasLapStats ? _lapMaxKph : null,
      clearLapStats: !hasLapStats,
      clearError: true,
    );
  }

  /// 累计本圈速度统计；圈号变化时重新开始。
  /// 按最小间距累计车辆位置；切换赛道时清空，用于生成赛道图。
  void _accumulateTrackMap(TelemetryFrame frame) {
    final x = frame.carX;
    final z = frame.carZ;
    if (x == null || z == null || !x.isFinite || !z.isFinite) return;
    final track = frame.trackName;
    if (track != null && _trackMapTrack != null && track != _trackMapTrack) {
      _trackMap.clear();
      _trackMapMinDistance = 2.5;
      _trackMapDirty = true;
    }
    if (track != null) _trackMapTrack = track;
    if (_trackMap.isNotEmpty) {
      final last = _trackMap.last;
      final dx = x - (last.carX ?? x);
      final dz = z - (last.carZ ?? z);
      if (dx * dx + dz * dz < _trackMapMinDistance * _trackMapMinDistance) {
        return;
      }
    }
    _trackMap.add(frame);
    if (_trackMap.length > maxTrackMapPoints) {
      final decimated = <TelemetryFrame>[];
      for (var i = 0; i < _trackMap.length; i += 2) {
        decimated.add(_trackMap[i]);
      }
      _trackMap
        ..clear()
        ..addAll(decimated);
      _trackMapMinDistance *= 2;
    }
    _trackMapDirty = true;
  }

  void _accumulateLap(TelemetryFrame frame) {
    final lap = frame.lapNumber;
    if (lap == null) return;
    if (_lapNumber != lap) {
      _lapNumber = lap;
      _lapSpeedSum = 0;
      _lapSpeedCount = 0;
      _lapMaxKph = 0;
    }
    final speed = frame.speedKph;
    if (!speed.isFinite || speed < 0) return;
    _lapSpeedSum += speed;
    _lapSpeedCount++;
    if (speed > _lapMaxKph) _lapMaxKph = speed;
  }

  /// 是否应自动开始录制：设置开启（默认开启）且未被手动暂停。
  bool get _shouldAutoRecord {
    if (_autoPaused) return false;
    final settings = ref.read(settingsProvider).valueOrNull;
    return settings?.autoSaveTelemetry ?? true;
  }

  /// 当前帧是否处于可录制的真实比赛状态。
  ///
  /// 必须同时满足：游戏已准确识别、图形页为实时、赛道与车型已知、
  /// 场次类型有效。菜单、回放、暂停以及静态页未就绪时一律不录制。
  bool _isRecordable(TelemetryFrame frame) {
    if (frame.game != 'ACC' && frame.game != 'AC') return false;
    // 回放 / 观战状态下画面可能是其他玩家的车，仅在设置允许时保存。
    final allowOtherPlayers =
        ref.read(settingsProvider).valueOrNull?.saveOtherPlayersTelemetry ??
        false;
    if (!frame.live && !(allowOtherPlayers && frame.replay)) return false;
    final track = frame.trackName?.trim();
    final car = frame.carName?.trim();
    if (track == null || track.isEmpty || car == null || car.isEmpty) {
      return false;
    }
    final session = frame.sessionType?.trim();
    if (session == null || session.isEmpty || session == '未知') {
      return false;
    }
    return true;
  }

  /// 创建录制器；成功后按顺序补写缓冲帧。
  Future<void> _startRecorder(int generation, TelemetryFrame firstFrame) async {
    final epoch = ++_recordEpoch;
    _starting = true;
    try {
      final recorder = await ref
          .read(telemetryRecordStoreProvider)
          .start(firstFrame: firstFrame, intervalMs: recordIntervalMs);
      if (_closed || generation != _generation || epoch != _recordEpoch) {
        await recorder.abort();
        return;
      }
      _recorder = recorder;
      _recordStartedAt = firstFrame.timestamp;
      _rememberSession(firstFrame);
      final pending = List<TelemetryFrame>.of(_pendingFrames);
      _pendingFrames.clear();
      _starting = false;
      for (var i = 0; i < pending.length; i++) {
        // 第一帧已由录制器构造函数写入。
        if (i == 0 && identical(pending[i], firstFrame)) continue;
        recorder.add(pending[i]);
      }
      state = state.copyWith(
        recording: true,
        recordingStartedAt: _recordStartedAt,
        recordName: _baseName(recorder.path),
        clearError: true,
      );
    } catch (error, stackTrace) {
      AppLogger.error('开始遥测录制失败', error, stackTrace);
      if (_closed || generation != _generation) return;
      _starting = false;
      _pendingFrames.clear();
      state = state.copyWith(error: '开始录制失败：$error');
    }
  }

  /// 当前帧是否属于新的一局。
  ///
  /// 只在两侧都有有效值时比较，避免静态页刚加载时字段从空变为有值就误建文件。
  bool _sessionChanged(TelemetryFrame frame) {
    bool differs(String? stored, String? next) {
      if (stored == null || stored.isEmpty || next == null || next.isEmpty) {
        return false;
      }
      return stored != next;
    }

    return differs(_sessionGame, frame.game) ||
        differs(_sessionTrack, frame.trackName) ||
        differs(_sessionCar, frame.carName) ||
        differs(_sessionSessionType, frame.sessionType);
  }

  void _rememberSession(TelemetryFrame frame) {
    _sessionGame = frame.game;
    _sessionTrack = frame.trackName;
    _sessionCar = frame.carName;
    _sessionSessionType = frame.sessionType;
  }

  void _clearSession() {
    _sessionGame = null;
    _sessionTrack = null;
    _sessionCar = null;
    _sessionSessionType = null;
  }

  /// 结束上一局文件，并以当前帧开启新一局文件。
  Future<void> _switchSession(
    int generation,
    TelemetryRecorder previous,
    TelemetryFrame frame,
    int epoch,
  ) async {
    await _stopRecorder(previous);
    // 切换期间若已停止录制或源重建，则不再开启新文件。
    if (_closed || generation != _generation || epoch != _recordEpoch) {
      _starting = false;
      _pendingFrames.clear();
      return;
    }
    // 上一局结束后刷新历史列表。
    ref.invalidate(telemetryRecordsProvider);
    await _startRecorder(generation, frame);
  }

  void _handleStatus(int generation, TelemetryStatus next) {
    if (_closed || generation != _generation) return;
    final isError = next.status == TelemetryConnectionStatus.error;
    state = state.copyWith(
      status: next,
      error: isError ? (next.message ?? '读取遥测失败') : null,
      clearError: !isError,
    );
    if (next.status == TelemetryConnectionStatus.disconnected) {
      // 新连接重置手动暂停状态，允许再次自动录制。
      _autoPaused = false;
      if (state.recording || _recorder != null || _starting) {
        // 源断开时结束录制，确保录制文件有 end 尾行。
        unawaited(_finishRecording(generation));
      }
    }
  }

  void _handleStreamError(int generation, Object error, StackTrace stackTrace) {
    if (_closed || generation != _generation) return;
    AppLogger.error('遥测流异常', error, stackTrace);
    final message = '遥测流异常：$error';
    state = state.copyWith(
      status: TelemetryStatus(
        status: TelemetryConnectionStatus.error,
        game: state.status.game,
        message: message,
      ),
      error: message,
    );
  }

  /// 结束录制并写 end 尾行；[generation] 用于丢弃过期回调。
  Future<void> _finishRecording(int generation) async {
    // 使进行中的异步启动失效，并清空缓冲。
    _recordEpoch++;
    _starting = false;
    _pendingFrames.clear();
    _recordStartedAt = null;
    _clearSession();

    final recorder = _recorder;
    _recorder = null;
    if (recorder == null) {
      if (!_closed && generation == _generation && state.recording) {
        state = state.copyWith(recording: false, clearRecordingStartedAt: true);
      }
      return;
    }
    final saved = await _stopRecorder(recorder);
    if (_closed || generation != _generation) return;
    state = state.copyWith(
      recording: false,
      clearRecordingStartedAt: true,
      // 空录制在 stop 时已被删除，避免界面继续显示一个不存在的文件名。
      clearRecordName: !saved,
    );
    // 录制结束后刷新历史列表。
    ref.invalidate(telemetryRecordsProvider);
  }

  /// 结束录制，返回是否生成有意义的正式文件。
  Future<bool> _stopRecorder(TelemetryRecorder recorder) async {
    try {
      return await recorder.stop();
    } catch (error, stackTrace) {
      AppLogger.error('结束遥测录制失败', error, stackTrace);
      return false;
    }
  }

  void _disposeGeneration(int generation) {
    if (generation != _generation) return;
    _closed = true;
    _recordEpoch++;
    _starting = false;
    _pendingFrames.clear();
    _latestFrame = null;
    _uiTimer?.cancel();
    _uiTimer = null;
    _recordStartedAt = null;
    _clearSession();
    _frameSub?.cancel();
    _frameSub = null;
    _statusSub?.cancel();
    _statusSub = null;
    final recorder = _recorder;
    _recorder = null;
    if (recorder != null) {
      // 源重建或 notifier 释放时结束录制，写 end 尾行。
      unawaited(_stopRecorder(recorder));
    }
  }

  String _baseName(String path) {
    final normalized = path.replaceAll('\\', '/');
    return normalized.split('/').last;
  }
}

/// 历史录制列表，扫描录制目录；删除或录制结束后 invalidate 即可刷新。
final telemetryRecordsProvider = FutureProvider<List<TelemetryRecordInfo>>((
  ref,
) async {
  final store = ref.watch(telemetryRecordStoreProvider);
  await TelemetrySampleFactory.ensureSample(store);
  return store.list();
});
