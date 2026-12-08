import '../entities/telemetry_frame.dart';
import '../entities/telemetry_status.dart';

/// 遥测数据源接口。
abstract class TelemetrySource {
  /// 遥测帧流。
  Stream<TelemetryFrame> get frames;

  /// 连接状态流。
  Stream<TelemetryStatus> get status;

  /// 开始采集。
  Future<void> start();

  /// 停止采集并释放底层资源。
  Future<void> stop();

  /// 释放全部资源。
  Future<void> dispose();
}
