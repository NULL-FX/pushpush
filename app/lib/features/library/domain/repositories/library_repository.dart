import '../entities/library_entities.dart';

abstract class LibraryRepository {
  Future<List<LibraryTrack>> tracks({String query = ''});

  /// 首次启动写入内置模拟赛车赛道映射，可重复调用。
  Future<void> ensureSeeded();
}
