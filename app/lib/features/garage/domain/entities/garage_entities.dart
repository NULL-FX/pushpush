/// 模拟赛车战绩领域实体。
library;

enum GarageSort { recent, bestLap, position }

enum ConflictPolicy { skip, overwrite }

class GameSession {
  const GameSession({
    required this.id,
    required this.game,
    required this.trackName,
    required this.carName,
    required this.sessionType,
    required this.startedAt,
    required this.source,
    required this.createdAt,
    required this.updatedAt,
    this.endedAt,
    this.trackId,
    this.carId,
    this.lapCount,
    this.bestLapMs,
    this.averageLapMs,
    this.position,
    this.totalTimeMs,
    this.trackLengthM,
    this.distanceM,
    this.maxSpeedKph,
    this.avgSpeedKph,
    this.notes,
    this.sourceHash,
    this.sourceFile,
  });

  final String id;
  final String game;
  final String trackName;
  final String? trackId;
  final String carName;
  final String? carId;
  final String sessionType;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int? lapCount;
  final int? bestLapMs;
  final int? averageLapMs;
  final int? position;
  final int? totalTimeMs;
  final int? trackLengthM;

  /// 单场实际里程（米），来源记录里程时优先使用。
  final double? distanceM;

  final double? maxSpeedKph;
  final double? avgSpeedKph;
  final String? notes;
  final String source;
  final String? sourceHash;
  final String? sourceFile;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get sessionTypeLabel => sessionTypeLabelOf(sessionType);

  String get sourceLabel => sourceLabelOf(source);

  /// 圈数不完整（有圈速明细但数量不一致）。
  bool lapsIncomplete(List<GameLap> laps) => lapCount != null && laps.isNotEmpty && lapCount != laps.length;
}

String sessionTypeLabelOf(String value) {
  switch (value.toLowerCase()) {
    case 'practice':
      return '练习';
    case 'qualifying':
      return '排位';
    case 'race':
      return '正赛';
    default:
      return '其他';
  }
}

String sourceLabelOf(String value) {
  switch (value) {
    case 'simhub':
    case 'simhub_datastore':
      return '历史录制';
    case 'ac_cm':
      return '内容管理器统计';
    case 'csv':
    case 'acc_json':
    case 'lmu_xml':
    case 'ac_json':
      return '文件成绩';
    default:
      return '手动录入';
  }
}

/// 数据来源的短标签（数据页列表徽标）。
String sourceBadgeOf(String value) {
  switch (value) {
    case 'simhub':
    case 'simhub_datastore':
      return '历史录制';
    case 'ac_cm':
      return 'CM';
    case 'csv':
    case 'acc_json':
    case 'lmu_xml':
    case 'ac_json':
      return '文件';
    default:
      return '手动';
  }
}

class GameLap {
  const GameLap({
    required this.id,
    required this.lapNumber,
    required this.lapTimeMs,
    this.isValid = true,
    this.fuelLiters,
    this.tyreCompound,
    this.sector1Ms,
    this.sector2Ms,
    this.sector3Ms,
    this.maxSpeedKph,
    this.avgSpeedKph,
    this.sector1MaxSpeedKph,
    this.sector2MaxSpeedKph,
    this.sector3MaxSpeedKph,
  });

  final String id;
  final int lapNumber;
  final int lapTimeMs;
  final bool isValid;
  final double? fuelLiters;
  final String? tyreCompound;
  final int? sector1Ms;
  final int? sector2Ms;
  final int? sector3Ms;
  final double? maxSpeedKph;
  final double? avgSpeedKph;
  final double? sector1MaxSpeedKph;
  final double? sector2MaxSpeedKph;
  final double? sector3MaxSpeedKph;

  bool get hasSectors => sector1Ms != null || sector2Ms != null || sector3Ms != null;
}

/// 同场次的其他车手（多人比赛的速度参考）。
class GameParticipant {
  const GameParticipant({
    required this.id,
    required this.name,
    this.carName,
    this.position,
    this.lapCount,
    this.bestLapMs,
    this.averageLapMs,
    this.maxSpeedKph,
    this.avgSpeedKph,
    this.sector1Ms,
    this.sector2Ms,
    this.sector3Ms,
    this.isPlayer = false,
  });

  final String id;
  final String name;
  final String? carName;
  final int? position;
  final int? lapCount;
  final int? bestLapMs;
  final int? averageLapMs;
  final double? maxSpeedKph;
  final double? avgSpeedKph;
  final int? sector1Ms;
  final int? sector2Ms;
  final int? sector3Ms;
  final bool isPlayer;
}

class GameParticipantDraft {
  const GameParticipantDraft({
    required this.name,
    this.carName,
    this.position,
    this.lapCount,
    this.bestLapMs,
    this.averageLapMs,
    this.maxSpeedKph,
    this.avgSpeedKph,
    this.sector1Ms,
    this.sector2Ms,
    this.sector3Ms,
    this.isPlayer = false,
  });

  final String name;
  final String? carName;
  final int? position;
  final int? lapCount;
  final int? bestLapMs;
  final int? averageLapMs;
  final double? maxSpeedKph;
  final double? avgSpeedKph;
  final int? sector1Ms;
  final int? sector2Ms;
  final int? sector3Ms;
  final bool isPlayer;
}

class GameSessionDetail {
  const GameSessionDetail({
    required this.session,
    required this.laps,
    this.participants = const [],
  });

  final GameSession session;
  final List<GameLap> laps;
  final List<GameParticipant> participants;
}

class GameLapDraft {
  const GameLapDraft({
    required this.lapNumber,
    required this.lapTimeMs,
    this.isValid = true,
    this.fuelLiters,
    this.tyreCompound,
    this.sector1Ms,
    this.sector2Ms,
    this.sector3Ms,
    this.maxSpeedKph,
    this.avgSpeedKph,
    this.sector1MaxSpeedKph,
    this.sector2MaxSpeedKph,
    this.sector3MaxSpeedKph,
  });

  final int lapNumber;
  final int lapTimeMs;
  final bool isValid;
  final double? fuelLiters;
  final String? tyreCompound;
  final int? sector1Ms;
  final int? sector2Ms;
  final int? sector3Ms;
  final double? maxSpeedKph;
  final double? avgSpeedKph;
  final double? sector1MaxSpeedKph;
  final double? sector2MaxSpeedKph;
  final double? sector3MaxSpeedKph;
}

class GameSessionDraft {
  const GameSessionDraft({
    required this.game,
    required this.trackName,
    required this.carName,
    required this.sessionType,
    required this.startedAt,
    required this.source,
    this.endedAt,
    this.trackId,
    this.carId,
    this.lapCount,
    this.bestLapMs,
    this.averageLapMs,
    this.position,
    this.totalTimeMs,
    this.notes,
    this.sourceHash,
    this.sourceFile,
    this.trackLengthM,
    this.distanceM,
    this.maxSpeedKph,
    this.avgSpeedKph,
    this.laps = const [],
    this.participants = const [],
  });

  final String game;
  final String trackName;
  final String? trackId;
  final String carName;
  final String? carId;
  final String sessionType;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int? lapCount;
  final int? bestLapMs;
  final int? averageLapMs;
  final int? position;
  final int? totalTimeMs;
  final String? notes;
  final String source;
  final String? sourceHash;
  final String? sourceFile;

  /// 赛道单圈长度（米），用于估算里程；未知时为 null。
  final double? trackLengthM;

  /// 单场实际里程（米），来自 Content Manager 等直接记录里程的来源。
  final double? distanceM;

  /// 全场最高速度 / 平均速度（来自实时采样或文件成绩）。
  final double? maxSpeedKph;
  final double? avgSpeedKph;
  final List<GameLapDraft> laps;

  /// 同场次其他车手（多人比赛速度参考）。
  final List<GameParticipantDraft> participants;

  int? get effectiveBestLapMs {
    if (bestLapMs != null) return bestLapMs;
    final valid = laps.where((lap) => lap.isValid).map((lap) => lap.lapTimeMs).toList();
    if (valid.isEmpty) return null;
    valid.sort();
    return valid.first;
  }

  /// 补全赛道信息（ACC 成绩文件不含赛道名，用菜单配置兜底）。
  GameSessionDraft withTrack(String newTrackName, {double? trackLengthM}) {
    return GameSessionDraft(
      game: game,
      trackName: newTrackName,
      trackId: trackId,
      carName: carName,
      carId: carId,
      sessionType: sessionType,
      startedAt: startedAt,
      endedAt: endedAt,
      lapCount: lapCount,
      bestLapMs: bestLapMs,
      averageLapMs: averageLapMs,
      position: position,
      totalTimeMs: totalTimeMs,
      notes: notes,
      source: source,
      sourceHash: sourceHash,
      sourceFile: sourceFile,
      trackLengthM: trackLengthM ?? this.trackLengthM,
      distanceM: distanceM,
      maxSpeedKph: maxSpeedKph,
      avgSpeedKph: avgSpeedKph,
      laps: laps,
      participants: participants,
    );
  }
}

class SessionFilter {
  const SessionFilter({
    this.game,
    this.trackName,
    this.carName,
    this.from,
    this.to,
    this.sort = GarageSort.recent,
    this.limit = 50,
    this.offset = 0,
  });

  final String? game;
  final String? trackName;
  final String? carName;
  final DateTime? from;
  final DateTime? to;
  final GarageSort sort;
  final int limit;
  final int offset;

  SessionFilter copyWith({
    String? game,
    String? trackName,
    String? carName,
    DateTime? from,
    DateTime? to,
    GarageSort? sort,
    int? limit,
    int? offset,
    bool clearGame = false,
    bool clearTrack = false,
    bool clearCar = false,
    bool clearRange = false,
  }) {
    return SessionFilter(
      game: clearGame ? null : (game ?? this.game),
      trackName: clearTrack ? null : (trackName ?? this.trackName),
      carName: clearCar ? null : (carName ?? this.carName),
      from: clearRange ? null : (from ?? this.from),
      to: clearRange ? null : (to ?? this.to),
      sort: sort ?? this.sort,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
    );
  }

  String get sortKey {
    switch (sort) {
      case GarageSort.bestLap:
        return 'bestLap';
      case GarageSort.position:
        return 'position';
      case GarageSort.recent:
        return 'recent';
    }
  }

  @override
  bool operator ==(Object other) =>
      other is SessionFilter &&
      other.game == game &&
      other.trackName == trackName &&
      other.carName == carName &&
      other.from == from &&
      other.to == to &&
      other.sort == sort &&
      other.limit == limit &&
      other.offset == offset;

  @override
  int get hashCode => Object.hash(game, trackName, carName, from, to, sort, limit, offset);
}

class GarageSummary {
  const GarageSummary({
    required this.sessionCount,
    required this.lapCount,
    this.bestLapMs,
    this.recent,
  });

  final int sessionCount;
  final int lapCount;
  final int? bestLapMs;
  final GameSession? recent;
}

class ImportIssue {
  const ImportIssue({required this.code, required this.message, this.row});

  final String code;
  final String message;
  final int? row;

  String get display => row == null ? message : '第 $row 行：$message';
}

class ImportPreview {
  const ImportPreview({
    required this.format,
    this.sessions = const [],
    this.warnings = const [],
    this.errors = const [],
  });

  final String format;
  final List<GameSessionDraft> sessions;
  final List<String> warnings;
  final List<ImportIssue> errors;

  bool get canImport => sessions.isNotEmpty;
}

class ImportResult {
  const ImportResult({
    required this.success,
    required this.skipped,
    required this.failed,
    this.merged = 0,
    this.issues = const [],
  });

  final int success;
  final int skipped;
  final int failed;

  /// 交叉校验后、用文件数据覆盖历史录制的条数（已计入 success 之外的合并数）。
  final int merged;
  final List<ImportIssue> issues;

  String get summary => merged > 0
      ? '成功 $success 条，合并 $merged 条，跳过 $skipped 条，失败 $failed 条'
      : '成功 $success 条，跳过 $skipped 条，失败 $failed 条';
}
