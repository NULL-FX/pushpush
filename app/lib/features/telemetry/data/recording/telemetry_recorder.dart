import 'dart:convert';
import 'dart:io';

import '../../domain/entities/telemetry_frame.dart';

/// 把一局遥测帧写成一个 JSONL 文件的录制器。
///
/// 录制期间只写入同目录的 `.pending` 临时文件，不产生历史记录；
/// [stop] 时补上 end 尾行并重命名为正式文件，做到“本局结束才保存”。
/// [abort] 只关闭并删除临时文件。
class TelemetryRecorder {
  factory TelemetryRecorder({
    required File file,
    required TelemetryFrame firstFrame,
    int intervalMs = 50,
    Map<String, dynamic>? extraHeader,
  }) {
    return TelemetryRecorder._(
      file: file,
      pendingFile: File('${file.path}.pending'),
      firstFrame: firstFrame,
      intervalMs: intervalMs,
      extraHeader: extraHeader,
    );
  }

  TelemetryRecorder._({
    required File file,
    required File pendingFile,
    required TelemetryFrame firstFrame,
    required this.intervalMs,
    required this.extraHeader,
  }) : _file = file,
       _pendingFile = pendingFile,
       _sink = pendingFile.openWrite(),
       _startedAt = firstFrame.timestamp {
    _sink.writeln(
      jsonEncode(<String, dynamic>{
        'type': 'header',
        'version': 1,
        'startedAt': _startedAt.toIso8601String(),
        'game': firstFrame.game,
        'trackName': firstFrame.trackName,
        'carName': firstFrame.carName,
        'sessionType': firstFrame.sessionType,
        'intervalMs': intervalMs,
        ...?extraHeader,
      }),
    );
    add(firstFrame);
  }

  final File _file;
  final File _pendingFile;
  final IOSink _sink;
  final DateTime _startedAt;

  /// 采样间隔（毫秒），写入 header 供列表估算未完整录制的帧数。
  final int intervalMs;

  /// 额外合并进 header 的字段，例如示例数据的 `sample: true`。
  final Map<String, dynamic>? extraHeader;

  int _frameCount = 0;
  int _lastT = 0;
  double _maxSpeedKph = 0;
  bool _closed = false;

  /// 本局结束后生成的正式文件；录制期间尚不存在。
  File get file => _file;

  /// 录制期间写入的临时文件。
  File get pendingFile => _pendingFile;

  String get path => _file.path;

  DateTime get startedAt => _startedAt;

  int get frameCount => _frameCount;

  bool get isClosed => _closed;

  /// 这段录制是否有保存价值：至少 3 帧且车辆确实行驶过（≥5 km/h）。
  ///
  /// 菜单、回放与暂停状态下共享内存仍会吐出静止帧，
  /// 这类文件没有回放/对比价值，不应写入历史列表。
  bool get isMeaningful => _frameCount >= 3 && _maxSpeedKph >= 5;

  /// 追加一帧；时间戳相对录制开始时间换算为毫秒。
  void add(TelemetryFrame frame) {
    if (_closed) return;
    final delta = frame.timestamp.difference(_startedAt).inMilliseconds;
    final t = delta < 0 ? 0 : delta;
    final payload = frame.toJson()..remove('timestamp');
    _sink.writeln(
      jsonEncode(<String, dynamic>{'type': 'frame', 't': t, ...payload}),
    );
    _frameCount++;
    _lastT = t;
    final speed = frame.speedKph;
    if (speed.isFinite && speed > _maxSpeedKph) _maxSpeedKph = speed;
  }

  /// 本局结束：有内容时补 end 尾行并重命名为正式文件，返回是否保存；
  /// 无意义的空录制直接删除临时文件并返回 false。
  Future<bool> stop() async {
    if (_closed) return false;
    _closed = true;
    if (isMeaningful) {
      _sink.writeln(
        jsonEncode(<String, dynamic>{
          'type': 'end',
          't': _lastT,
          'frames': _frameCount,
        }),
      );
      await _sink.flush();
      await _sink.close();
      if (await _file.exists()) {
        await _file.delete();
      }
      await _pendingFile.rename(_file.path);
      return true;
    }
    await _sink.flush();
    await _sink.close();
    try {
      if (await _pendingFile.exists()) {
        await _pendingFile.delete();
      }
    } catch (_) {
      // 临时文件被占用时留给下次启动清理。
    }
    return false;
  }

  /// 中止录制：关闭并删除临时文件，不留历史记录。
  Future<void> abort() async {
    if (_closed) return;
    _closed = true;
    await _sink.flush();
    await _sink.close();
    try {
      if (await _pendingFile.exists()) {
        await _pendingFile.delete();
      }
    } catch (_) {
      // 临时文件被占用时留给下次启动清理。
    }
  }
}
