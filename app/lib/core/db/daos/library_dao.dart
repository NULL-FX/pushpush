import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'library_dao.g.dart';

/// 资料库：赛道。
@DriftAccessor(tables: [LibraryTracks])
class LibraryDao extends DatabaseAccessor<AppDatabase> with _$LibraryDaoMixin {
  LibraryDao(super.db);

  Future<void> saveTracks(List<LibraryTracksCompanion> rows) async {
    if (rows.isEmpty) return;
    await batch((Batch b) => b.insertAllOnConflictUpdate(libraryTracks, rows));
  }

  Future<List<LibraryTrackRow>> searchTracks(String query) {
    final pattern = '%${query.toLowerCase()}%';
    return (select(libraryTracks)
          ..where((t) =>
              t.name.lower().like(pattern) |
              t.shortName.lower().like(pattern) |
              t.country.lower().like(pattern))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<LibraryTrackRow?> trackById(String id) {
    return (select(libraryTracks)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<LibraryTrackRow?> trackByName(String name) {
    final lowered = name.toLowerCase();
    return (select(libraryTracks)
          ..where((t) => t.name.lower().equals(lowered) | t.shortName.lower().equals(lowered))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<int> countTracks() async {
    final count = countAll();
    final query = selectOnly(libraryTracks)..addColumns([count]);
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }
}
