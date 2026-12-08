/// 多端同步预留接口。
///
/// 当前版本为本地账号：数据保存在本机 SQLite，登录态用于区分账号。
/// 接入云端后实现该接口即可把本地场次推送到服务端并在其他设备拉取。
abstract class SyncService {
  bool get available;

  Future<void> pushPending();

  Future<void> pull();
}

/// 未配置云端时的空实现。
class NoopSyncService implements SyncService {
  const NoopSyncService();

  @override
  bool get available => false;

  @override
  Future<void> pushPending() async {}

  @override
  Future<void> pull() async {}
}
