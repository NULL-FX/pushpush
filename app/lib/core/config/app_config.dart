/// 全局常量。
class AppConfig {
  const AppConfig._();

  static const String appName = 'pushpush';

  /// 外部文件导入上限（20MB）。
  static const int maxImportFileBytes = 20 * 1024 * 1024;
}
