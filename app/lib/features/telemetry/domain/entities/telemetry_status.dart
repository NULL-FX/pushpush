/// 遥测源的连接状态。
enum TelemetryConnectionStatus { disconnected, connecting, connected, error }

/// 遥测源的状态与元信息。
class TelemetryStatus {
  const TelemetryStatus({required this.status, this.game, this.message});

  final TelemetryConnectionStatus status;

  /// 识别到的游戏名称，例如 'ACC'、'AC'、'ACC / AC'。
  final String? game;

  /// 面向用户的附加说明，例如错误原因。
  final String? message;
}
