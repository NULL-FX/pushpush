/// 资料库实体。
library;

class LibraryTrack {
  const LibraryTrack({
    required this.id,
    required this.name,
    this.shortName,
    this.country,
    this.circuitType,
    this.lengthM,
  });

  final String id;
  final String name;
  final String? shortName;
  final String? country;
  final String? circuitType;
  final int? lengthM;
}
