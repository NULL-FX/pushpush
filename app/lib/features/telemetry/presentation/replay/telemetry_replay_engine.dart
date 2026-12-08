import 'package:flutter/foundation.dart';

import '../../domain/entities/telemetry_frame.dart';

/// 回放引擎：只负责时间轴与当前帧的计算，不依赖真实计时。
///
/// 页面用 `Timer.periodic(33ms)` 调用 [advance]；测试可直接调用 [advance]。
class TelemetryReplayEngine extends ChangeNotifier {
  TelemetryReplayEngine({required List<TelemetryFrame> frames})
    : _frames = List<TelemetryFrame>.unmodifiable(frames),
      _durationMs = _computeDurationMs(frames) {
    _index = _indexAt(0);
  }

  final List<TelemetryFrame> _frames;
  final int _durationMs;

  double _elapsedMs = 0;
  double _speed = 1;
  bool _playing = false;
  int _index = 0;

  /// 录制帧（按时间升序）。
  List<TelemetryFrame> get frames => _frames;

  /// 时间轴总长（毫秒），即最后一帧相对第一帧的偏移。
  int get durationMs => _durationMs;

  /// 当前播放位置（毫秒）。
  double get elapsedMs => _elapsedMs;

  bool get isPlaying => _playing;

  /// 播放倍速。
  double get speed => _speed;

  /// 当前帧下标。
  int get currentIndex => _index;

  /// 当前帧；无帧时为 null。
  TelemetryFrame? get currentFrame => _frames.isEmpty ? null : _frames[_index];

  /// 开始播放；已到末尾时从头开始。
  void play() {
    if (_frames.isEmpty || _playing) return;
    if (_elapsedMs >= _durationMs) {
      _elapsedMs = 0;
      _updateIndex();
    }
    _playing = true;
    notifyListeners();
  }

  void pause() {
    if (!_playing) return;
    _playing = false;
    notifyListeners();
  }

  /// 跳转到指定位置；超出范围时夹紧到 [0, durationMs]。
  void seek(Duration position) {
    final next = (position.inMicroseconds / 1000.0)
        .clamp(0.0, _durationMs.toDouble())
        .toDouble();
    if (next == _elapsedMs) return;
    _elapsedMs = next;
    _updateIndex();
    notifyListeners();
  }

  /// 设置倍速；非正数忽略。
  void setSpeed(double value) {
    if (value <= 0 || value == _speed) return;
    _speed = value;
    notifyListeners();
  }

  /// 按真实经过时间推进；内部乘以倍速，到达末尾自动暂停。
  void advance(Duration realDelta) {
    if (!_playing || _frames.isEmpty) return;
    final deltaMs = realDelta.inMicroseconds / 1000.0 * _speed;
    if (deltaMs <= 0) return;
    _elapsedMs += deltaMs;
    if (_elapsedMs >= _durationMs) {
      _elapsedMs = _durationMs.toDouble();
      _playing = false;
    }
    _updateIndex();
    notifyListeners();
  }

  void _updateIndex() {
    _index = _indexAt(_elapsedMs);
  }

  /// 二分查找最后一个不晚于当前播放位置的帧。
  int _indexAt(double elapsedMs) {
    if (_frames.isEmpty) return 0;
    final target = _frames.first.timestamp.add(
      Duration(microseconds: (elapsedMs * 1000).round()),
    );
    var low = 0;
    var high = _frames.length - 1;
    while (low < high) {
      final mid = (low + high + 1) >> 1;
      if (_frames[mid].timestamp.isAfter(target)) {
        high = mid - 1;
      } else {
        low = mid;
      }
    }
    return low;
  }

  static int _computeDurationMs(List<TelemetryFrame> frames) {
    if (frames.length < 2) return 0;
    final ms = frames.last.timestamp
        .difference(frames.first.timestamp)
        .inMilliseconds;
    return ms < 0 ? 0 : ms;
  }
}
