import 'package:drift/drift.dart';

/// 我的比赛记录。
@DataClassName('GameSessionRow')
@TableIndex(name: 'idx_game_sessions_list', columns: {#game, #startedAt})
@TableIndex(name: 'idx_game_sessions_hash', columns: {#sourceHash}, unique: true)
class GameSessions extends Table {
  @override
  String get tableName => 'game_sessions';

  TextColumn get id => text()();
  TextColumn get game => text()();
  TextColumn get trackName => text()();
  TextColumn get trackId => text().nullable()();
  TextColumn get carName => text()();
  TextColumn get carId => text().nullable()();
  TextColumn get sessionType => text()();
  TextColumn get startedAt => text()();
  TextColumn get endedAt => text().nullable()();
  IntColumn get lapCount => integer().nullable()();
  IntColumn get bestLapMs => integer().nullable()();
  IntColumn get averageLapMs => integer().nullable()();
  IntColumn get position => integer().nullable()();
  IntColumn get totalTimeMs => integer().nullable()();
  IntColumn get trackLengthM => integer().nullable()();
  /// 单场实际里程（米）。Content Manager 等来源直接记录里程时优先使用。
  RealColumn get distanceM => real().nullable()();
  RealColumn get maxSpeedKph => real().nullable()();
  RealColumn get avgSpeedKph => real().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get source => text()();
  TextColumn get sourceHash => text().nullable()();
  TextColumn get sourceFile => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  TextColumn get remoteId => text().nullable()();
  TextColumn get syncState => text().withDefault(const Constant('local'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// 单场圈速。
@DataClassName('GameLapRow')
@TableIndex(name: 'idx_game_laps_session', columns: {#sessionId, #lapNumber})
class GameLaps extends Table {
  @override
  String get tableName => 'game_laps';

  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(GameSessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get lapNumber => integer()();
  IntColumn get lapTimeMs => integer()();
  BoolColumn get isValid => boolean().withDefault(const Constant(true))();
  RealColumn get fuelLiters => real().nullable()();
  TextColumn get tyreCompound => text().nullable()();
  IntColumn get sector1Ms => integer().nullable()();
  IntColumn get sector2Ms => integer().nullable()();
  IntColumn get sector3Ms => integer().nullable()();
  RealColumn get maxSpeedKph => real().nullable()();
  RealColumn get avgSpeedKph => real().nullable()();
  RealColumn get sector1MaxSpeedKph => real().nullable()();
  RealColumn get sector2MaxSpeedKph => real().nullable()();
  RealColumn get sector3MaxSpeedKph => real().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {sessionId, lapNumber},
      ];
}

/// 同场次的其他车手（多人比赛的速度/分段参考）。
@DataClassName('SessionParticipantRow')
@TableIndex(name: 'idx_session_participants_session', columns: {#sessionId, #position})
class SessionParticipants extends Table {
  @override
  String get tableName => 'session_participants';

  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(GameSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get carName => text().nullable()();
  IntColumn get position => integer().nullable()();
  IntColumn get lapCount => integer().nullable()();
  IntColumn get bestLapMs => integer().nullable()();
  IntColumn get averageLapMs => integer().nullable()();
  RealColumn get maxSpeedKph => real().nullable()();
  RealColumn get avgSpeedKph => real().nullable()();
  IntColumn get sector1Ms => integer().nullable()();
  IntColumn get sector2Ms => integer().nullable()();
  IntColumn get sector3Ms => integer().nullable()();
  BoolColumn get isPlayer => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LibraryTrackRow')
@TableIndex(name: 'idx_library_tracks_name', columns: {#name})
class LibraryTracks extends Table {
  @override
  String get tableName => 'library_tracks';

  TextColumn get id => text()();
  TextColumn get source => text()();
  TextColumn get name => text()();
  TextColumn get shortName => text().nullable()();
  TextColumn get country => text().nullable()();
  TextColumn get circuitType => text().nullable()();
  IntColumn get lengthM => integer().nullable()();
  TextColumn get layoutUrl => text().nullable()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AppSettingRow')
class AppSettings extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('SyncOutboxRow')
class SyncOutbox extends Table {
  @override
  String get tableName => 'sync_outbox';

  TextColumn get id => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get operation => text()();
  TextColumn get payload => text().nullable()();
  TextColumn get createdAt => text()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// 本地账号（邮箱 + PBKDF2 密码哈希）。
///
/// 多端同步需要云端后端，当前仅本地校验，登录态用于区分数据归属。
@DataClassName('LocalAccountRow')
class LocalAccounts extends Table {
  @override
  String get tableName => 'local_accounts';

  TextColumn get id => text()();
  TextColumn get email => text()();
  TextColumn get passwordHash => text()();
  TextColumn get salt => text()();
  TextColumn get displayName => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get lastLoginAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {email},
      ];
}
