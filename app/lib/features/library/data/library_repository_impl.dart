import 'package:drift/drift.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/daos/library_dao.dart';
import '../domain/entities/library_entities.dart';
import '../domain/repositories/library_repository.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  LibraryRepositoryImpl({required LibraryDao dao}) : _dao = dao;

  final LibraryDao _dao;

  @override
  Future<List<LibraryTrack>> tracks({String query = ''}) async {
    final text = query.trim();
    final rows = await _dao.searchTracks(text);
    final tracks = rows.map(_toTrack).toList();
    if (text.isEmpty || tracks.isNotEmpty) return tracks;
    final all = (await _dao.searchTracks('')).map(_toTrack).toList();
    final keyword = text.toLowerCase();
    return all
        .where((track) =>
            track.name.toLowerCase().contains(keyword) ||
            (track.shortName?.toLowerCase().contains(keyword) ?? false) ||
            (track.country?.toLowerCase().contains(keyword) ?? false))
        .toList();
  }

  LibraryTrack _toTrack(LibraryTrackRow row) => LibraryTrack(
        id: row.id,
        name: row.name,
        shortName: row.shortName,
        country: row.country,
        circuitType: row.circuitType,
        lengthM: row.lengthM,
      );

  @override
  Future<void> ensureSeeded() async {
    final existing = await _dao.countTracks();
    if (existing > 0) return;
    final now = DateTime.now().toUtc().toIso8601String();
    await _dao.saveTracks([
      for (final seed in _seedTracks)
        LibraryTracksCompanion(
          id: Value('sim:${seed.$1}'),
          source: const Value('sim'),
          name: Value(seed.$2),
          shortName: Value(seed.$3),
          country: Value(seed.$4),
          updatedAt: Value(now),
        ),
    ]);
  }

  /// (id, 名称, 简称, 国家) —— 常见模拟赛道映射，用于战绩与资料库对齐。
  static const List<(String, String, String, String)> _seedTracks = [
    ('monza', 'Autodromo Nazionale Monza', 'Monza', 'Italy'),
    ('spa', 'Circuit de Spa-Francorchamps', 'Spa', 'Belgium'),
    ('imola', 'Autodromo Enzo e Dino Ferrari', 'Imola', 'Italy'),
    ('misano', 'Misano World Circuit Marco Simoncelli', 'Misano', 'Italy'),
    ('nurburgring', 'Nürburgring GP', 'Nürburgring', 'Germany'),
    ('paul_ricard', 'Circuit Paul Ricard', 'Paul Ricard', 'France'),
    ('barcelona', 'Circuit de Barcelona-Catalunya', 'Barcelona', 'Spain'),
    ('silverstone', 'Silverstone Circuit', 'Silverstone', 'United Kingdom'),
    ('brands_hatch', 'Brands Hatch', 'Brands Hatch', 'United Kingdom'),
    ('donington', 'Donington Park', 'Donington', 'United Kingdom'),
    ('zandvoort', 'Circuit Zandvoort', 'Zandvoort', 'Netherlands'),
    ('hungaroring', 'Hungaroring', 'Hungaroring', 'Hungary'),
    ('zolder', 'Circuit Zolder', 'Zolder', 'Belgium'),
    ('suzuka', 'Suzuka International Racing Course', 'Suzuka', 'Japan'),
    ('sebring', 'Sebring International Raceway', 'Sebring', 'United States'),
    ('watkins_glen', 'Watkins Glen International', 'Watkins Glen', 'United States'),
    ('sakhir', 'Bahrain International Circuit', 'Bahrain', 'Bahrain'),
    ('yas_marina', 'Yas Marina Circuit', 'Yas Marina', 'United Arab Emirates'),
  ];
}
