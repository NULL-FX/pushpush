// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $GameSessionsTable extends GameSessions
    with TableInfo<$GameSessionsTable, GameSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameMeta = const VerificationMeta('game');
  @override
  late final GeneratedColumn<String> game = GeneratedColumn<String>(
    'game',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackNameMeta = const VerificationMeta(
    'trackName',
  );
  @override
  late final GeneratedColumn<String> trackName = GeneratedColumn<String>(
    'track_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carNameMeta = const VerificationMeta(
    'carName',
  );
  @override
  late final GeneratedColumn<String> carName = GeneratedColumn<String>(
    'car_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carIdMeta = const VerificationMeta('carId');
  @override
  late final GeneratedColumn<String> carId = GeneratedColumn<String>(
    'car_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionTypeMeta = const VerificationMeta(
    'sessionType',
  );
  @override
  late final GeneratedColumn<String> sessionType = GeneratedColumn<String>(
    'session_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<String> startedAt = GeneratedColumn<String>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<String> endedAt = GeneratedColumn<String>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lapCountMeta = const VerificationMeta(
    'lapCount',
  );
  @override
  late final GeneratedColumn<int> lapCount = GeneratedColumn<int>(
    'lap_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bestLapMsMeta = const VerificationMeta(
    'bestLapMs',
  );
  @override
  late final GeneratedColumn<int> bestLapMs = GeneratedColumn<int>(
    'best_lap_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _averageLapMsMeta = const VerificationMeta(
    'averageLapMs',
  );
  @override
  late final GeneratedColumn<int> averageLapMs = GeneratedColumn<int>(
    'average_lap_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalTimeMsMeta = const VerificationMeta(
    'totalTimeMs',
  );
  @override
  late final GeneratedColumn<int> totalTimeMs = GeneratedColumn<int>(
    'total_time_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trackLengthMMeta = const VerificationMeta(
    'trackLengthM',
  );
  @override
  late final GeneratedColumn<int> trackLengthM = GeneratedColumn<int>(
    'track_length_m',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _distanceMMeta = const VerificationMeta(
    'distanceM',
  );
  @override
  late final GeneratedColumn<double> distanceM = GeneratedColumn<double>(
    'distance_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxSpeedKphMeta = const VerificationMeta(
    'maxSpeedKph',
  );
  @override
  late final GeneratedColumn<double> maxSpeedKph = GeneratedColumn<double>(
    'max_speed_kph',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avgSpeedKphMeta = const VerificationMeta(
    'avgSpeedKph',
  );
  @override
  late final GeneratedColumn<double> avgSpeedKph = GeneratedColumn<double>(
    'avg_speed_kph',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceHashMeta = const VerificationMeta(
    'sourceHash',
  );
  @override
  late final GeneratedColumn<String> sourceHash = GeneratedColumn<String>(
    'source_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceFileMeta = const VerificationMeta(
    'sourceFile',
  );
  @override
  late final GeneratedColumn<String> sourceFile = GeneratedColumn<String>(
    'source_file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    game,
    trackName,
    trackId,
    carName,
    carId,
    sessionType,
    startedAt,
    endedAt,
    lapCount,
    bestLapMs,
    averageLapMs,
    position,
    totalTimeMs,
    trackLengthM,
    distanceM,
    maxSpeedKph,
    avgSpeedKph,
    notes,
    source,
    sourceHash,
    sourceFile,
    createdAt,
    updatedAt,
    deletedAt,
    remoteId,
    syncState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('game')) {
      context.handle(
        _gameMeta,
        game.isAcceptableOrUnknown(data['game']!, _gameMeta),
      );
    } else if (isInserting) {
      context.missing(_gameMeta);
    }
    if (data.containsKey('track_name')) {
      context.handle(
        _trackNameMeta,
        trackName.isAcceptableOrUnknown(data['track_name']!, _trackNameMeta),
      );
    } else if (isInserting) {
      context.missing(_trackNameMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    }
    if (data.containsKey('car_name')) {
      context.handle(
        _carNameMeta,
        carName.isAcceptableOrUnknown(data['car_name']!, _carNameMeta),
      );
    } else if (isInserting) {
      context.missing(_carNameMeta);
    }
    if (data.containsKey('car_id')) {
      context.handle(
        _carIdMeta,
        carId.isAcceptableOrUnknown(data['car_id']!, _carIdMeta),
      );
    }
    if (data.containsKey('session_type')) {
      context.handle(
        _sessionTypeMeta,
        sessionType.isAcceptableOrUnknown(
          data['session_type']!,
          _sessionTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionTypeMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('lap_count')) {
      context.handle(
        _lapCountMeta,
        lapCount.isAcceptableOrUnknown(data['lap_count']!, _lapCountMeta),
      );
    }
    if (data.containsKey('best_lap_ms')) {
      context.handle(
        _bestLapMsMeta,
        bestLapMs.isAcceptableOrUnknown(data['best_lap_ms']!, _bestLapMsMeta),
      );
    }
    if (data.containsKey('average_lap_ms')) {
      context.handle(
        _averageLapMsMeta,
        averageLapMs.isAcceptableOrUnknown(
          data['average_lap_ms']!,
          _averageLapMsMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('total_time_ms')) {
      context.handle(
        _totalTimeMsMeta,
        totalTimeMs.isAcceptableOrUnknown(
          data['total_time_ms']!,
          _totalTimeMsMeta,
        ),
      );
    }
    if (data.containsKey('track_length_m')) {
      context.handle(
        _trackLengthMMeta,
        trackLengthM.isAcceptableOrUnknown(
          data['track_length_m']!,
          _trackLengthMMeta,
        ),
      );
    }
    if (data.containsKey('distance_m')) {
      context.handle(
        _distanceMMeta,
        distanceM.isAcceptableOrUnknown(data['distance_m']!, _distanceMMeta),
      );
    }
    if (data.containsKey('max_speed_kph')) {
      context.handle(
        _maxSpeedKphMeta,
        maxSpeedKph.isAcceptableOrUnknown(
          data['max_speed_kph']!,
          _maxSpeedKphMeta,
        ),
      );
    }
    if (data.containsKey('avg_speed_kph')) {
      context.handle(
        _avgSpeedKphMeta,
        avgSpeedKph.isAcceptableOrUnknown(
          data['avg_speed_kph']!,
          _avgSpeedKphMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('source_hash')) {
      context.handle(
        _sourceHashMeta,
        sourceHash.isAcceptableOrUnknown(data['source_hash']!, _sourceHashMeta),
      );
    }
    if (data.containsKey('source_file')) {
      context.handle(
        _sourceFileMeta,
        sourceFile.isAcceptableOrUnknown(data['source_file']!, _sourceFileMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GameSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      game: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game'],
      )!,
      trackName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_name'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      ),
      carName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}car_name'],
      )!,
      carId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}car_id'],
      ),
      sessionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_type'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ended_at'],
      ),
      lapCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lap_count'],
      ),
      bestLapMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_lap_ms'],
      ),
      averageLapMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}average_lap_ms'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      ),
      totalTimeMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_time_ms'],
      ),
      trackLengthM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_length_m'],
      ),
      distanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_m'],
      ),
      maxSpeedKph: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_speed_kph'],
      ),
      avgSpeedKph: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_speed_kph'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      sourceHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_hash'],
      ),
      sourceFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_file'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_state'],
      )!,
    );
  }

  @override
  $GameSessionsTable createAlias(String alias) {
    return $GameSessionsTable(attachedDatabase, alias);
  }
}

class GameSessionRow extends DataClass implements Insertable<GameSessionRow> {
  final String id;
  final String game;
  final String trackName;
  final String? trackId;
  final String carName;
  final String? carId;
  final String sessionType;
  final String startedAt;
  final String? endedAt;
  final int? lapCount;
  final int? bestLapMs;
  final int? averageLapMs;
  final int? position;
  final int? totalTimeMs;
  final int? trackLengthM;

  /// 单场实际里程（米）。Content Manager 等来源直接记录里程时优先使用。
  final double? distanceM;
  final double? maxSpeedKph;
  final double? avgSpeedKph;
  final String? notes;
  final String source;
  final String? sourceHash;
  final String? sourceFile;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  final String? remoteId;
  final String syncState;
  const GameSessionRow({
    required this.id,
    required this.game,
    required this.trackName,
    this.trackId,
    required this.carName,
    this.carId,
    required this.sessionType,
    required this.startedAt,
    this.endedAt,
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
    required this.source,
    this.sourceHash,
    this.sourceFile,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.remoteId,
    required this.syncState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['game'] = Variable<String>(game);
    map['track_name'] = Variable<String>(trackName);
    if (!nullToAbsent || trackId != null) {
      map['track_id'] = Variable<String>(trackId);
    }
    map['car_name'] = Variable<String>(carName);
    if (!nullToAbsent || carId != null) {
      map['car_id'] = Variable<String>(carId);
    }
    map['session_type'] = Variable<String>(sessionType);
    map['started_at'] = Variable<String>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<String>(endedAt);
    }
    if (!nullToAbsent || lapCount != null) {
      map['lap_count'] = Variable<int>(lapCount);
    }
    if (!nullToAbsent || bestLapMs != null) {
      map['best_lap_ms'] = Variable<int>(bestLapMs);
    }
    if (!nullToAbsent || averageLapMs != null) {
      map['average_lap_ms'] = Variable<int>(averageLapMs);
    }
    if (!nullToAbsent || position != null) {
      map['position'] = Variable<int>(position);
    }
    if (!nullToAbsent || totalTimeMs != null) {
      map['total_time_ms'] = Variable<int>(totalTimeMs);
    }
    if (!nullToAbsent || trackLengthM != null) {
      map['track_length_m'] = Variable<int>(trackLengthM);
    }
    if (!nullToAbsent || distanceM != null) {
      map['distance_m'] = Variable<double>(distanceM);
    }
    if (!nullToAbsent || maxSpeedKph != null) {
      map['max_speed_kph'] = Variable<double>(maxSpeedKph);
    }
    if (!nullToAbsent || avgSpeedKph != null) {
      map['avg_speed_kph'] = Variable<double>(avgSpeedKph);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || sourceHash != null) {
      map['source_hash'] = Variable<String>(sourceHash);
    }
    if (!nullToAbsent || sourceFile != null) {
      map['source_file'] = Variable<String>(sourceFile);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['sync_state'] = Variable<String>(syncState);
    return map;
  }

  GameSessionsCompanion toCompanion(bool nullToAbsent) {
    return GameSessionsCompanion(
      id: Value(id),
      game: Value(game),
      trackName: Value(trackName),
      trackId: trackId == null && nullToAbsent
          ? const Value.absent()
          : Value(trackId),
      carName: Value(carName),
      carId: carId == null && nullToAbsent
          ? const Value.absent()
          : Value(carId),
      sessionType: Value(sessionType),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      lapCount: lapCount == null && nullToAbsent
          ? const Value.absent()
          : Value(lapCount),
      bestLapMs: bestLapMs == null && nullToAbsent
          ? const Value.absent()
          : Value(bestLapMs),
      averageLapMs: averageLapMs == null && nullToAbsent
          ? const Value.absent()
          : Value(averageLapMs),
      position: position == null && nullToAbsent
          ? const Value.absent()
          : Value(position),
      totalTimeMs: totalTimeMs == null && nullToAbsent
          ? const Value.absent()
          : Value(totalTimeMs),
      trackLengthM: trackLengthM == null && nullToAbsent
          ? const Value.absent()
          : Value(trackLengthM),
      distanceM: distanceM == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceM),
      maxSpeedKph: maxSpeedKph == null && nullToAbsent
          ? const Value.absent()
          : Value(maxSpeedKph),
      avgSpeedKph: avgSpeedKph == null && nullToAbsent
          ? const Value.absent()
          : Value(avgSpeedKph),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      source: Value(source),
      sourceHash: sourceHash == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceHash),
      sourceFile: sourceFile == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceFile),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      syncState: Value(syncState),
    );
  }

  factory GameSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameSessionRow(
      id: serializer.fromJson<String>(json['id']),
      game: serializer.fromJson<String>(json['game']),
      trackName: serializer.fromJson<String>(json['trackName']),
      trackId: serializer.fromJson<String?>(json['trackId']),
      carName: serializer.fromJson<String>(json['carName']),
      carId: serializer.fromJson<String?>(json['carId']),
      sessionType: serializer.fromJson<String>(json['sessionType']),
      startedAt: serializer.fromJson<String>(json['startedAt']),
      endedAt: serializer.fromJson<String?>(json['endedAt']),
      lapCount: serializer.fromJson<int?>(json['lapCount']),
      bestLapMs: serializer.fromJson<int?>(json['bestLapMs']),
      averageLapMs: serializer.fromJson<int?>(json['averageLapMs']),
      position: serializer.fromJson<int?>(json['position']),
      totalTimeMs: serializer.fromJson<int?>(json['totalTimeMs']),
      trackLengthM: serializer.fromJson<int?>(json['trackLengthM']),
      distanceM: serializer.fromJson<double?>(json['distanceM']),
      maxSpeedKph: serializer.fromJson<double?>(json['maxSpeedKph']),
      avgSpeedKph: serializer.fromJson<double?>(json['avgSpeedKph']),
      notes: serializer.fromJson<String?>(json['notes']),
      source: serializer.fromJson<String>(json['source']),
      sourceHash: serializer.fromJson<String?>(json['sourceHash']),
      sourceFile: serializer.fromJson<String?>(json['sourceFile']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      syncState: serializer.fromJson<String>(json['syncState']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'game': serializer.toJson<String>(game),
      'trackName': serializer.toJson<String>(trackName),
      'trackId': serializer.toJson<String?>(trackId),
      'carName': serializer.toJson<String>(carName),
      'carId': serializer.toJson<String?>(carId),
      'sessionType': serializer.toJson<String>(sessionType),
      'startedAt': serializer.toJson<String>(startedAt),
      'endedAt': serializer.toJson<String?>(endedAt),
      'lapCount': serializer.toJson<int?>(lapCount),
      'bestLapMs': serializer.toJson<int?>(bestLapMs),
      'averageLapMs': serializer.toJson<int?>(averageLapMs),
      'position': serializer.toJson<int?>(position),
      'totalTimeMs': serializer.toJson<int?>(totalTimeMs),
      'trackLengthM': serializer.toJson<int?>(trackLengthM),
      'distanceM': serializer.toJson<double?>(distanceM),
      'maxSpeedKph': serializer.toJson<double?>(maxSpeedKph),
      'avgSpeedKph': serializer.toJson<double?>(avgSpeedKph),
      'notes': serializer.toJson<String?>(notes),
      'source': serializer.toJson<String>(source),
      'sourceHash': serializer.toJson<String?>(sourceHash),
      'sourceFile': serializer.toJson<String?>(sourceFile),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'remoteId': serializer.toJson<String?>(remoteId),
      'syncState': serializer.toJson<String>(syncState),
    };
  }

  GameSessionRow copyWith({
    String? id,
    String? game,
    String? trackName,
    Value<String?> trackId = const Value.absent(),
    String? carName,
    Value<String?> carId = const Value.absent(),
    String? sessionType,
    String? startedAt,
    Value<String?> endedAt = const Value.absent(),
    Value<int?> lapCount = const Value.absent(),
    Value<int?> bestLapMs = const Value.absent(),
    Value<int?> averageLapMs = const Value.absent(),
    Value<int?> position = const Value.absent(),
    Value<int?> totalTimeMs = const Value.absent(),
    Value<int?> trackLengthM = const Value.absent(),
    Value<double?> distanceM = const Value.absent(),
    Value<double?> maxSpeedKph = const Value.absent(),
    Value<double?> avgSpeedKph = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    String? source,
    Value<String?> sourceHash = const Value.absent(),
    Value<String?> sourceFile = const Value.absent(),
    String? createdAt,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    Value<String?> remoteId = const Value.absent(),
    String? syncState,
  }) => GameSessionRow(
    id: id ?? this.id,
    game: game ?? this.game,
    trackName: trackName ?? this.trackName,
    trackId: trackId.present ? trackId.value : this.trackId,
    carName: carName ?? this.carName,
    carId: carId.present ? carId.value : this.carId,
    sessionType: sessionType ?? this.sessionType,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    lapCount: lapCount.present ? lapCount.value : this.lapCount,
    bestLapMs: bestLapMs.present ? bestLapMs.value : this.bestLapMs,
    averageLapMs: averageLapMs.present ? averageLapMs.value : this.averageLapMs,
    position: position.present ? position.value : this.position,
    totalTimeMs: totalTimeMs.present ? totalTimeMs.value : this.totalTimeMs,
    trackLengthM: trackLengthM.present ? trackLengthM.value : this.trackLengthM,
    distanceM: distanceM.present ? distanceM.value : this.distanceM,
    maxSpeedKph: maxSpeedKph.present ? maxSpeedKph.value : this.maxSpeedKph,
    avgSpeedKph: avgSpeedKph.present ? avgSpeedKph.value : this.avgSpeedKph,
    notes: notes.present ? notes.value : this.notes,
    source: source ?? this.source,
    sourceHash: sourceHash.present ? sourceHash.value : this.sourceHash,
    sourceFile: sourceFile.present ? sourceFile.value : this.sourceFile,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    syncState: syncState ?? this.syncState,
  );
  GameSessionRow copyWithCompanion(GameSessionsCompanion data) {
    return GameSessionRow(
      id: data.id.present ? data.id.value : this.id,
      game: data.game.present ? data.game.value : this.game,
      trackName: data.trackName.present ? data.trackName.value : this.trackName,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      carName: data.carName.present ? data.carName.value : this.carName,
      carId: data.carId.present ? data.carId.value : this.carId,
      sessionType: data.sessionType.present
          ? data.sessionType.value
          : this.sessionType,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      lapCount: data.lapCount.present ? data.lapCount.value : this.lapCount,
      bestLapMs: data.bestLapMs.present ? data.bestLapMs.value : this.bestLapMs,
      averageLapMs: data.averageLapMs.present
          ? data.averageLapMs.value
          : this.averageLapMs,
      position: data.position.present ? data.position.value : this.position,
      totalTimeMs: data.totalTimeMs.present
          ? data.totalTimeMs.value
          : this.totalTimeMs,
      trackLengthM: data.trackLengthM.present
          ? data.trackLengthM.value
          : this.trackLengthM,
      distanceM: data.distanceM.present ? data.distanceM.value : this.distanceM,
      maxSpeedKph: data.maxSpeedKph.present
          ? data.maxSpeedKph.value
          : this.maxSpeedKph,
      avgSpeedKph: data.avgSpeedKph.present
          ? data.avgSpeedKph.value
          : this.avgSpeedKph,
      notes: data.notes.present ? data.notes.value : this.notes,
      source: data.source.present ? data.source.value : this.source,
      sourceHash: data.sourceHash.present
          ? data.sourceHash.value
          : this.sourceHash,
      sourceFile: data.sourceFile.present
          ? data.sourceFile.value
          : this.sourceFile,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameSessionRow(')
          ..write('id: $id, ')
          ..write('game: $game, ')
          ..write('trackName: $trackName, ')
          ..write('trackId: $trackId, ')
          ..write('carName: $carName, ')
          ..write('carId: $carId, ')
          ..write('sessionType: $sessionType, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('lapCount: $lapCount, ')
          ..write('bestLapMs: $bestLapMs, ')
          ..write('averageLapMs: $averageLapMs, ')
          ..write('position: $position, ')
          ..write('totalTimeMs: $totalTimeMs, ')
          ..write('trackLengthM: $trackLengthM, ')
          ..write('distanceM: $distanceM, ')
          ..write('maxSpeedKph: $maxSpeedKph, ')
          ..write('avgSpeedKph: $avgSpeedKph, ')
          ..write('notes: $notes, ')
          ..write('source: $source, ')
          ..write('sourceHash: $sourceHash, ')
          ..write('sourceFile: $sourceFile, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('remoteId: $remoteId, ')
          ..write('syncState: $syncState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    game,
    trackName,
    trackId,
    carName,
    carId,
    sessionType,
    startedAt,
    endedAt,
    lapCount,
    bestLapMs,
    averageLapMs,
    position,
    totalTimeMs,
    trackLengthM,
    distanceM,
    maxSpeedKph,
    avgSpeedKph,
    notes,
    source,
    sourceHash,
    sourceFile,
    createdAt,
    updatedAt,
    deletedAt,
    remoteId,
    syncState,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameSessionRow &&
          other.id == this.id &&
          other.game == this.game &&
          other.trackName == this.trackName &&
          other.trackId == this.trackId &&
          other.carName == this.carName &&
          other.carId == this.carId &&
          other.sessionType == this.sessionType &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.lapCount == this.lapCount &&
          other.bestLapMs == this.bestLapMs &&
          other.averageLapMs == this.averageLapMs &&
          other.position == this.position &&
          other.totalTimeMs == this.totalTimeMs &&
          other.trackLengthM == this.trackLengthM &&
          other.distanceM == this.distanceM &&
          other.maxSpeedKph == this.maxSpeedKph &&
          other.avgSpeedKph == this.avgSpeedKph &&
          other.notes == this.notes &&
          other.source == this.source &&
          other.sourceHash == this.sourceHash &&
          other.sourceFile == this.sourceFile &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.remoteId == this.remoteId &&
          other.syncState == this.syncState);
}

class GameSessionsCompanion extends UpdateCompanion<GameSessionRow> {
  final Value<String> id;
  final Value<String> game;
  final Value<String> trackName;
  final Value<String?> trackId;
  final Value<String> carName;
  final Value<String?> carId;
  final Value<String> sessionType;
  final Value<String> startedAt;
  final Value<String?> endedAt;
  final Value<int?> lapCount;
  final Value<int?> bestLapMs;
  final Value<int?> averageLapMs;
  final Value<int?> position;
  final Value<int?> totalTimeMs;
  final Value<int?> trackLengthM;
  final Value<double?> distanceM;
  final Value<double?> maxSpeedKph;
  final Value<double?> avgSpeedKph;
  final Value<String?> notes;
  final Value<String> source;
  final Value<String?> sourceHash;
  final Value<String?> sourceFile;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<String?> remoteId;
  final Value<String> syncState;
  final Value<int> rowid;
  const GameSessionsCompanion({
    this.id = const Value.absent(),
    this.game = const Value.absent(),
    this.trackName = const Value.absent(),
    this.trackId = const Value.absent(),
    this.carName = const Value.absent(),
    this.carId = const Value.absent(),
    this.sessionType = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.lapCount = const Value.absent(),
    this.bestLapMs = const Value.absent(),
    this.averageLapMs = const Value.absent(),
    this.position = const Value.absent(),
    this.totalTimeMs = const Value.absent(),
    this.trackLengthM = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.maxSpeedKph = const Value.absent(),
    this.avgSpeedKph = const Value.absent(),
    this.notes = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceHash = const Value.absent(),
    this.sourceFile = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.syncState = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GameSessionsCompanion.insert({
    required String id,
    required String game,
    required String trackName,
    this.trackId = const Value.absent(),
    required String carName,
    this.carId = const Value.absent(),
    required String sessionType,
    required String startedAt,
    this.endedAt = const Value.absent(),
    this.lapCount = const Value.absent(),
    this.bestLapMs = const Value.absent(),
    this.averageLapMs = const Value.absent(),
    this.position = const Value.absent(),
    this.totalTimeMs = const Value.absent(),
    this.trackLengthM = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.maxSpeedKph = const Value.absent(),
    this.avgSpeedKph = const Value.absent(),
    this.notes = const Value.absent(),
    required String source,
    this.sourceHash = const Value.absent(),
    this.sourceFile = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.syncState = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       game = Value(game),
       trackName = Value(trackName),
       carName = Value(carName),
       sessionType = Value(sessionType),
       startedAt = Value(startedAt),
       source = Value(source),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<GameSessionRow> custom({
    Expression<String>? id,
    Expression<String>? game,
    Expression<String>? trackName,
    Expression<String>? trackId,
    Expression<String>? carName,
    Expression<String>? carId,
    Expression<String>? sessionType,
    Expression<String>? startedAt,
    Expression<String>? endedAt,
    Expression<int>? lapCount,
    Expression<int>? bestLapMs,
    Expression<int>? averageLapMs,
    Expression<int>? position,
    Expression<int>? totalTimeMs,
    Expression<int>? trackLengthM,
    Expression<double>? distanceM,
    Expression<double>? maxSpeedKph,
    Expression<double>? avgSpeedKph,
    Expression<String>? notes,
    Expression<String>? source,
    Expression<String>? sourceHash,
    Expression<String>? sourceFile,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<String>? remoteId,
    Expression<String>? syncState,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (game != null) 'game': game,
      if (trackName != null) 'track_name': trackName,
      if (trackId != null) 'track_id': trackId,
      if (carName != null) 'car_name': carName,
      if (carId != null) 'car_id': carId,
      if (sessionType != null) 'session_type': sessionType,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (lapCount != null) 'lap_count': lapCount,
      if (bestLapMs != null) 'best_lap_ms': bestLapMs,
      if (averageLapMs != null) 'average_lap_ms': averageLapMs,
      if (position != null) 'position': position,
      if (totalTimeMs != null) 'total_time_ms': totalTimeMs,
      if (trackLengthM != null) 'track_length_m': trackLengthM,
      if (distanceM != null) 'distance_m': distanceM,
      if (maxSpeedKph != null) 'max_speed_kph': maxSpeedKph,
      if (avgSpeedKph != null) 'avg_speed_kph': avgSpeedKph,
      if (notes != null) 'notes': notes,
      if (source != null) 'source': source,
      if (sourceHash != null) 'source_hash': sourceHash,
      if (sourceFile != null) 'source_file': sourceFile,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (remoteId != null) 'remote_id': remoteId,
      if (syncState != null) 'sync_state': syncState,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GameSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? game,
    Value<String>? trackName,
    Value<String?>? trackId,
    Value<String>? carName,
    Value<String?>? carId,
    Value<String>? sessionType,
    Value<String>? startedAt,
    Value<String?>? endedAt,
    Value<int?>? lapCount,
    Value<int?>? bestLapMs,
    Value<int?>? averageLapMs,
    Value<int?>? position,
    Value<int?>? totalTimeMs,
    Value<int?>? trackLengthM,
    Value<double?>? distanceM,
    Value<double?>? maxSpeedKph,
    Value<double?>? avgSpeedKph,
    Value<String?>? notes,
    Value<String>? source,
    Value<String?>? sourceHash,
    Value<String?>? sourceFile,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<String?>? remoteId,
    Value<String>? syncState,
    Value<int>? rowid,
  }) {
    return GameSessionsCompanion(
      id: id ?? this.id,
      game: game ?? this.game,
      trackName: trackName ?? this.trackName,
      trackId: trackId ?? this.trackId,
      carName: carName ?? this.carName,
      carId: carId ?? this.carId,
      sessionType: sessionType ?? this.sessionType,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      lapCount: lapCount ?? this.lapCount,
      bestLapMs: bestLapMs ?? this.bestLapMs,
      averageLapMs: averageLapMs ?? this.averageLapMs,
      position: position ?? this.position,
      totalTimeMs: totalTimeMs ?? this.totalTimeMs,
      trackLengthM: trackLengthM ?? this.trackLengthM,
      distanceM: distanceM ?? this.distanceM,
      maxSpeedKph: maxSpeedKph ?? this.maxSpeedKph,
      avgSpeedKph: avgSpeedKph ?? this.avgSpeedKph,
      notes: notes ?? this.notes,
      source: source ?? this.source,
      sourceHash: sourceHash ?? this.sourceHash,
      sourceFile: sourceFile ?? this.sourceFile,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      remoteId: remoteId ?? this.remoteId,
      syncState: syncState ?? this.syncState,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (game.present) {
      map['game'] = Variable<String>(game.value);
    }
    if (trackName.present) {
      map['track_name'] = Variable<String>(trackName.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (carName.present) {
      map['car_name'] = Variable<String>(carName.value);
    }
    if (carId.present) {
      map['car_id'] = Variable<String>(carId.value);
    }
    if (sessionType.present) {
      map['session_type'] = Variable<String>(sessionType.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<String>(endedAt.value);
    }
    if (lapCount.present) {
      map['lap_count'] = Variable<int>(lapCount.value);
    }
    if (bestLapMs.present) {
      map['best_lap_ms'] = Variable<int>(bestLapMs.value);
    }
    if (averageLapMs.present) {
      map['average_lap_ms'] = Variable<int>(averageLapMs.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (totalTimeMs.present) {
      map['total_time_ms'] = Variable<int>(totalTimeMs.value);
    }
    if (trackLengthM.present) {
      map['track_length_m'] = Variable<int>(trackLengthM.value);
    }
    if (distanceM.present) {
      map['distance_m'] = Variable<double>(distanceM.value);
    }
    if (maxSpeedKph.present) {
      map['max_speed_kph'] = Variable<double>(maxSpeedKph.value);
    }
    if (avgSpeedKph.present) {
      map['avg_speed_kph'] = Variable<double>(avgSpeedKph.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sourceHash.present) {
      map['source_hash'] = Variable<String>(sourceHash.value);
    }
    if (sourceFile.present) {
      map['source_file'] = Variable<String>(sourceFile.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GameSessionsCompanion(')
          ..write('id: $id, ')
          ..write('game: $game, ')
          ..write('trackName: $trackName, ')
          ..write('trackId: $trackId, ')
          ..write('carName: $carName, ')
          ..write('carId: $carId, ')
          ..write('sessionType: $sessionType, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('lapCount: $lapCount, ')
          ..write('bestLapMs: $bestLapMs, ')
          ..write('averageLapMs: $averageLapMs, ')
          ..write('position: $position, ')
          ..write('totalTimeMs: $totalTimeMs, ')
          ..write('trackLengthM: $trackLengthM, ')
          ..write('distanceM: $distanceM, ')
          ..write('maxSpeedKph: $maxSpeedKph, ')
          ..write('avgSpeedKph: $avgSpeedKph, ')
          ..write('notes: $notes, ')
          ..write('source: $source, ')
          ..write('sourceHash: $sourceHash, ')
          ..write('sourceFile: $sourceFile, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('remoteId: $remoteId, ')
          ..write('syncState: $syncState, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GameLapsTable extends GameLaps
    with TableInfo<$GameLapsTable, GameLapRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameLapsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lapNumberMeta = const VerificationMeta(
    'lapNumber',
  );
  @override
  late final GeneratedColumn<int> lapNumber = GeneratedColumn<int>(
    'lap_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lapTimeMsMeta = const VerificationMeta(
    'lapTimeMs',
  );
  @override
  late final GeneratedColumn<int> lapTimeMs = GeneratedColumn<int>(
    'lap_time_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isValidMeta = const VerificationMeta(
    'isValid',
  );
  @override
  late final GeneratedColumn<bool> isValid = GeneratedColumn<bool>(
    'is_valid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_valid" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _fuelLitersMeta = const VerificationMeta(
    'fuelLiters',
  );
  @override
  late final GeneratedColumn<double> fuelLiters = GeneratedColumn<double>(
    'fuel_liters',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tyreCompoundMeta = const VerificationMeta(
    'tyreCompound',
  );
  @override
  late final GeneratedColumn<String> tyreCompound = GeneratedColumn<String>(
    'tyre_compound',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sector1MsMeta = const VerificationMeta(
    'sector1Ms',
  );
  @override
  late final GeneratedColumn<int> sector1Ms = GeneratedColumn<int>(
    'sector1_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sector2MsMeta = const VerificationMeta(
    'sector2Ms',
  );
  @override
  late final GeneratedColumn<int> sector2Ms = GeneratedColumn<int>(
    'sector2_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sector3MsMeta = const VerificationMeta(
    'sector3Ms',
  );
  @override
  late final GeneratedColumn<int> sector3Ms = GeneratedColumn<int>(
    'sector3_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxSpeedKphMeta = const VerificationMeta(
    'maxSpeedKph',
  );
  @override
  late final GeneratedColumn<double> maxSpeedKph = GeneratedColumn<double>(
    'max_speed_kph',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avgSpeedKphMeta = const VerificationMeta(
    'avgSpeedKph',
  );
  @override
  late final GeneratedColumn<double> avgSpeedKph = GeneratedColumn<double>(
    'avg_speed_kph',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sector1MaxSpeedKphMeta =
      const VerificationMeta('sector1MaxSpeedKph');
  @override
  late final GeneratedColumn<double> sector1MaxSpeedKph =
      GeneratedColumn<double>(
        'sector1_max_speed_kph',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sector2MaxSpeedKphMeta =
      const VerificationMeta('sector2MaxSpeedKph');
  @override
  late final GeneratedColumn<double> sector2MaxSpeedKph =
      GeneratedColumn<double>(
        'sector2_max_speed_kph',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sector3MaxSpeedKphMeta =
      const VerificationMeta('sector3MaxSpeedKph');
  @override
  late final GeneratedColumn<double> sector3MaxSpeedKph =
      GeneratedColumn<double>(
        'sector3_max_speed_kph',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    lapNumber,
    lapTimeMs,
    isValid,
    fuelLiters,
    tyreCompound,
    sector1Ms,
    sector2Ms,
    sector3Ms,
    maxSpeedKph,
    avgSpeedKph,
    sector1MaxSpeedKph,
    sector2MaxSpeedKph,
    sector3MaxSpeedKph,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_laps';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameLapRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('lap_number')) {
      context.handle(
        _lapNumberMeta,
        lapNumber.isAcceptableOrUnknown(data['lap_number']!, _lapNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_lapNumberMeta);
    }
    if (data.containsKey('lap_time_ms')) {
      context.handle(
        _lapTimeMsMeta,
        lapTimeMs.isAcceptableOrUnknown(data['lap_time_ms']!, _lapTimeMsMeta),
      );
    } else if (isInserting) {
      context.missing(_lapTimeMsMeta);
    }
    if (data.containsKey('is_valid')) {
      context.handle(
        _isValidMeta,
        isValid.isAcceptableOrUnknown(data['is_valid']!, _isValidMeta),
      );
    }
    if (data.containsKey('fuel_liters')) {
      context.handle(
        _fuelLitersMeta,
        fuelLiters.isAcceptableOrUnknown(data['fuel_liters']!, _fuelLitersMeta),
      );
    }
    if (data.containsKey('tyre_compound')) {
      context.handle(
        _tyreCompoundMeta,
        tyreCompound.isAcceptableOrUnknown(
          data['tyre_compound']!,
          _tyreCompoundMeta,
        ),
      );
    }
    if (data.containsKey('sector1_ms')) {
      context.handle(
        _sector1MsMeta,
        sector1Ms.isAcceptableOrUnknown(data['sector1_ms']!, _sector1MsMeta),
      );
    }
    if (data.containsKey('sector2_ms')) {
      context.handle(
        _sector2MsMeta,
        sector2Ms.isAcceptableOrUnknown(data['sector2_ms']!, _sector2MsMeta),
      );
    }
    if (data.containsKey('sector3_ms')) {
      context.handle(
        _sector3MsMeta,
        sector3Ms.isAcceptableOrUnknown(data['sector3_ms']!, _sector3MsMeta),
      );
    }
    if (data.containsKey('max_speed_kph')) {
      context.handle(
        _maxSpeedKphMeta,
        maxSpeedKph.isAcceptableOrUnknown(
          data['max_speed_kph']!,
          _maxSpeedKphMeta,
        ),
      );
    }
    if (data.containsKey('avg_speed_kph')) {
      context.handle(
        _avgSpeedKphMeta,
        avgSpeedKph.isAcceptableOrUnknown(
          data['avg_speed_kph']!,
          _avgSpeedKphMeta,
        ),
      );
    }
    if (data.containsKey('sector1_max_speed_kph')) {
      context.handle(
        _sector1MaxSpeedKphMeta,
        sector1MaxSpeedKph.isAcceptableOrUnknown(
          data['sector1_max_speed_kph']!,
          _sector1MaxSpeedKphMeta,
        ),
      );
    }
    if (data.containsKey('sector2_max_speed_kph')) {
      context.handle(
        _sector2MaxSpeedKphMeta,
        sector2MaxSpeedKph.isAcceptableOrUnknown(
          data['sector2_max_speed_kph']!,
          _sector2MaxSpeedKphMeta,
        ),
      );
    }
    if (data.containsKey('sector3_max_speed_kph')) {
      context.handle(
        _sector3MaxSpeedKphMeta,
        sector3MaxSpeedKph.isAcceptableOrUnknown(
          data['sector3_max_speed_kph']!,
          _sector3MaxSpeedKphMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sessionId, lapNumber},
  ];
  @override
  GameLapRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameLapRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      lapNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lap_number'],
      )!,
      lapTimeMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lap_time_ms'],
      )!,
      isValid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_valid'],
      )!,
      fuelLiters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fuel_liters'],
      ),
      tyreCompound: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tyre_compound'],
      ),
      sector1Ms: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sector1_ms'],
      ),
      sector2Ms: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sector2_ms'],
      ),
      sector3Ms: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sector3_ms'],
      ),
      maxSpeedKph: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_speed_kph'],
      ),
      avgSpeedKph: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_speed_kph'],
      ),
      sector1MaxSpeedKph: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sector1_max_speed_kph'],
      ),
      sector2MaxSpeedKph: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sector2_max_speed_kph'],
      ),
      sector3MaxSpeedKph: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sector3_max_speed_kph'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $GameLapsTable createAlias(String alias) {
    return $GameLapsTable(attachedDatabase, alias);
  }
}

class GameLapRow extends DataClass implements Insertable<GameLapRow> {
  final String id;
  final String sessionId;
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
  final String createdAt;
  final String updatedAt;
  const GameLapRow({
    required this.id,
    required this.sessionId,
    required this.lapNumber,
    required this.lapTimeMs,
    required this.isValid,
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
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['lap_number'] = Variable<int>(lapNumber);
    map['lap_time_ms'] = Variable<int>(lapTimeMs);
    map['is_valid'] = Variable<bool>(isValid);
    if (!nullToAbsent || fuelLiters != null) {
      map['fuel_liters'] = Variable<double>(fuelLiters);
    }
    if (!nullToAbsent || tyreCompound != null) {
      map['tyre_compound'] = Variable<String>(tyreCompound);
    }
    if (!nullToAbsent || sector1Ms != null) {
      map['sector1_ms'] = Variable<int>(sector1Ms);
    }
    if (!nullToAbsent || sector2Ms != null) {
      map['sector2_ms'] = Variable<int>(sector2Ms);
    }
    if (!nullToAbsent || sector3Ms != null) {
      map['sector3_ms'] = Variable<int>(sector3Ms);
    }
    if (!nullToAbsent || maxSpeedKph != null) {
      map['max_speed_kph'] = Variable<double>(maxSpeedKph);
    }
    if (!nullToAbsent || avgSpeedKph != null) {
      map['avg_speed_kph'] = Variable<double>(avgSpeedKph);
    }
    if (!nullToAbsent || sector1MaxSpeedKph != null) {
      map['sector1_max_speed_kph'] = Variable<double>(sector1MaxSpeedKph);
    }
    if (!nullToAbsent || sector2MaxSpeedKph != null) {
      map['sector2_max_speed_kph'] = Variable<double>(sector2MaxSpeedKph);
    }
    if (!nullToAbsent || sector3MaxSpeedKph != null) {
      map['sector3_max_speed_kph'] = Variable<double>(sector3MaxSpeedKph);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  GameLapsCompanion toCompanion(bool nullToAbsent) {
    return GameLapsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      lapNumber: Value(lapNumber),
      lapTimeMs: Value(lapTimeMs),
      isValid: Value(isValid),
      fuelLiters: fuelLiters == null && nullToAbsent
          ? const Value.absent()
          : Value(fuelLiters),
      tyreCompound: tyreCompound == null && nullToAbsent
          ? const Value.absent()
          : Value(tyreCompound),
      sector1Ms: sector1Ms == null && nullToAbsent
          ? const Value.absent()
          : Value(sector1Ms),
      sector2Ms: sector2Ms == null && nullToAbsent
          ? const Value.absent()
          : Value(sector2Ms),
      sector3Ms: sector3Ms == null && nullToAbsent
          ? const Value.absent()
          : Value(sector3Ms),
      maxSpeedKph: maxSpeedKph == null && nullToAbsent
          ? const Value.absent()
          : Value(maxSpeedKph),
      avgSpeedKph: avgSpeedKph == null && nullToAbsent
          ? const Value.absent()
          : Value(avgSpeedKph),
      sector1MaxSpeedKph: sector1MaxSpeedKph == null && nullToAbsent
          ? const Value.absent()
          : Value(sector1MaxSpeedKph),
      sector2MaxSpeedKph: sector2MaxSpeedKph == null && nullToAbsent
          ? const Value.absent()
          : Value(sector2MaxSpeedKph),
      sector3MaxSpeedKph: sector3MaxSpeedKph == null && nullToAbsent
          ? const Value.absent()
          : Value(sector3MaxSpeedKph),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory GameLapRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameLapRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      lapNumber: serializer.fromJson<int>(json['lapNumber']),
      lapTimeMs: serializer.fromJson<int>(json['lapTimeMs']),
      isValid: serializer.fromJson<bool>(json['isValid']),
      fuelLiters: serializer.fromJson<double?>(json['fuelLiters']),
      tyreCompound: serializer.fromJson<String?>(json['tyreCompound']),
      sector1Ms: serializer.fromJson<int?>(json['sector1Ms']),
      sector2Ms: serializer.fromJson<int?>(json['sector2Ms']),
      sector3Ms: serializer.fromJson<int?>(json['sector3Ms']),
      maxSpeedKph: serializer.fromJson<double?>(json['maxSpeedKph']),
      avgSpeedKph: serializer.fromJson<double?>(json['avgSpeedKph']),
      sector1MaxSpeedKph: serializer.fromJson<double?>(
        json['sector1MaxSpeedKph'],
      ),
      sector2MaxSpeedKph: serializer.fromJson<double?>(
        json['sector2MaxSpeedKph'],
      ),
      sector3MaxSpeedKph: serializer.fromJson<double?>(
        json['sector3MaxSpeedKph'],
      ),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'lapNumber': serializer.toJson<int>(lapNumber),
      'lapTimeMs': serializer.toJson<int>(lapTimeMs),
      'isValid': serializer.toJson<bool>(isValid),
      'fuelLiters': serializer.toJson<double?>(fuelLiters),
      'tyreCompound': serializer.toJson<String?>(tyreCompound),
      'sector1Ms': serializer.toJson<int?>(sector1Ms),
      'sector2Ms': serializer.toJson<int?>(sector2Ms),
      'sector3Ms': serializer.toJson<int?>(sector3Ms),
      'maxSpeedKph': serializer.toJson<double?>(maxSpeedKph),
      'avgSpeedKph': serializer.toJson<double?>(avgSpeedKph),
      'sector1MaxSpeedKph': serializer.toJson<double?>(sector1MaxSpeedKph),
      'sector2MaxSpeedKph': serializer.toJson<double?>(sector2MaxSpeedKph),
      'sector3MaxSpeedKph': serializer.toJson<double?>(sector3MaxSpeedKph),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  GameLapRow copyWith({
    String? id,
    String? sessionId,
    int? lapNumber,
    int? lapTimeMs,
    bool? isValid,
    Value<double?> fuelLiters = const Value.absent(),
    Value<String?> tyreCompound = const Value.absent(),
    Value<int?> sector1Ms = const Value.absent(),
    Value<int?> sector2Ms = const Value.absent(),
    Value<int?> sector3Ms = const Value.absent(),
    Value<double?> maxSpeedKph = const Value.absent(),
    Value<double?> avgSpeedKph = const Value.absent(),
    Value<double?> sector1MaxSpeedKph = const Value.absent(),
    Value<double?> sector2MaxSpeedKph = const Value.absent(),
    Value<double?> sector3MaxSpeedKph = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => GameLapRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    lapNumber: lapNumber ?? this.lapNumber,
    lapTimeMs: lapTimeMs ?? this.lapTimeMs,
    isValid: isValid ?? this.isValid,
    fuelLiters: fuelLiters.present ? fuelLiters.value : this.fuelLiters,
    tyreCompound: tyreCompound.present ? tyreCompound.value : this.tyreCompound,
    sector1Ms: sector1Ms.present ? sector1Ms.value : this.sector1Ms,
    sector2Ms: sector2Ms.present ? sector2Ms.value : this.sector2Ms,
    sector3Ms: sector3Ms.present ? sector3Ms.value : this.sector3Ms,
    maxSpeedKph: maxSpeedKph.present ? maxSpeedKph.value : this.maxSpeedKph,
    avgSpeedKph: avgSpeedKph.present ? avgSpeedKph.value : this.avgSpeedKph,
    sector1MaxSpeedKph: sector1MaxSpeedKph.present
        ? sector1MaxSpeedKph.value
        : this.sector1MaxSpeedKph,
    sector2MaxSpeedKph: sector2MaxSpeedKph.present
        ? sector2MaxSpeedKph.value
        : this.sector2MaxSpeedKph,
    sector3MaxSpeedKph: sector3MaxSpeedKph.present
        ? sector3MaxSpeedKph.value
        : this.sector3MaxSpeedKph,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  GameLapRow copyWithCompanion(GameLapsCompanion data) {
    return GameLapRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      lapNumber: data.lapNumber.present ? data.lapNumber.value : this.lapNumber,
      lapTimeMs: data.lapTimeMs.present ? data.lapTimeMs.value : this.lapTimeMs,
      isValid: data.isValid.present ? data.isValid.value : this.isValid,
      fuelLiters: data.fuelLiters.present
          ? data.fuelLiters.value
          : this.fuelLiters,
      tyreCompound: data.tyreCompound.present
          ? data.tyreCompound.value
          : this.tyreCompound,
      sector1Ms: data.sector1Ms.present ? data.sector1Ms.value : this.sector1Ms,
      sector2Ms: data.sector2Ms.present ? data.sector2Ms.value : this.sector2Ms,
      sector3Ms: data.sector3Ms.present ? data.sector3Ms.value : this.sector3Ms,
      maxSpeedKph: data.maxSpeedKph.present
          ? data.maxSpeedKph.value
          : this.maxSpeedKph,
      avgSpeedKph: data.avgSpeedKph.present
          ? data.avgSpeedKph.value
          : this.avgSpeedKph,
      sector1MaxSpeedKph: data.sector1MaxSpeedKph.present
          ? data.sector1MaxSpeedKph.value
          : this.sector1MaxSpeedKph,
      sector2MaxSpeedKph: data.sector2MaxSpeedKph.present
          ? data.sector2MaxSpeedKph.value
          : this.sector2MaxSpeedKph,
      sector3MaxSpeedKph: data.sector3MaxSpeedKph.present
          ? data.sector3MaxSpeedKph.value
          : this.sector3MaxSpeedKph,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameLapRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('lapNumber: $lapNumber, ')
          ..write('lapTimeMs: $lapTimeMs, ')
          ..write('isValid: $isValid, ')
          ..write('fuelLiters: $fuelLiters, ')
          ..write('tyreCompound: $tyreCompound, ')
          ..write('sector1Ms: $sector1Ms, ')
          ..write('sector2Ms: $sector2Ms, ')
          ..write('sector3Ms: $sector3Ms, ')
          ..write('maxSpeedKph: $maxSpeedKph, ')
          ..write('avgSpeedKph: $avgSpeedKph, ')
          ..write('sector1MaxSpeedKph: $sector1MaxSpeedKph, ')
          ..write('sector2MaxSpeedKph: $sector2MaxSpeedKph, ')
          ..write('sector3MaxSpeedKph: $sector3MaxSpeedKph, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    lapNumber,
    lapTimeMs,
    isValid,
    fuelLiters,
    tyreCompound,
    sector1Ms,
    sector2Ms,
    sector3Ms,
    maxSpeedKph,
    avgSpeedKph,
    sector1MaxSpeedKph,
    sector2MaxSpeedKph,
    sector3MaxSpeedKph,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameLapRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.lapNumber == this.lapNumber &&
          other.lapTimeMs == this.lapTimeMs &&
          other.isValid == this.isValid &&
          other.fuelLiters == this.fuelLiters &&
          other.tyreCompound == this.tyreCompound &&
          other.sector1Ms == this.sector1Ms &&
          other.sector2Ms == this.sector2Ms &&
          other.sector3Ms == this.sector3Ms &&
          other.maxSpeedKph == this.maxSpeedKph &&
          other.avgSpeedKph == this.avgSpeedKph &&
          other.sector1MaxSpeedKph == this.sector1MaxSpeedKph &&
          other.sector2MaxSpeedKph == this.sector2MaxSpeedKph &&
          other.sector3MaxSpeedKph == this.sector3MaxSpeedKph &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class GameLapsCompanion extends UpdateCompanion<GameLapRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<int> lapNumber;
  final Value<int> lapTimeMs;
  final Value<bool> isValid;
  final Value<double?> fuelLiters;
  final Value<String?> tyreCompound;
  final Value<int?> sector1Ms;
  final Value<int?> sector2Ms;
  final Value<int?> sector3Ms;
  final Value<double?> maxSpeedKph;
  final Value<double?> avgSpeedKph;
  final Value<double?> sector1MaxSpeedKph;
  final Value<double?> sector2MaxSpeedKph;
  final Value<double?> sector3MaxSpeedKph;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const GameLapsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.lapNumber = const Value.absent(),
    this.lapTimeMs = const Value.absent(),
    this.isValid = const Value.absent(),
    this.fuelLiters = const Value.absent(),
    this.tyreCompound = const Value.absent(),
    this.sector1Ms = const Value.absent(),
    this.sector2Ms = const Value.absent(),
    this.sector3Ms = const Value.absent(),
    this.maxSpeedKph = const Value.absent(),
    this.avgSpeedKph = const Value.absent(),
    this.sector1MaxSpeedKph = const Value.absent(),
    this.sector2MaxSpeedKph = const Value.absent(),
    this.sector3MaxSpeedKph = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GameLapsCompanion.insert({
    required String id,
    required String sessionId,
    required int lapNumber,
    required int lapTimeMs,
    this.isValid = const Value.absent(),
    this.fuelLiters = const Value.absent(),
    this.tyreCompound = const Value.absent(),
    this.sector1Ms = const Value.absent(),
    this.sector2Ms = const Value.absent(),
    this.sector3Ms = const Value.absent(),
    this.maxSpeedKph = const Value.absent(),
    this.avgSpeedKph = const Value.absent(),
    this.sector1MaxSpeedKph = const Value.absent(),
    this.sector2MaxSpeedKph = const Value.absent(),
    this.sector3MaxSpeedKph = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       lapNumber = Value(lapNumber),
       lapTimeMs = Value(lapTimeMs),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<GameLapRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<int>? lapNumber,
    Expression<int>? lapTimeMs,
    Expression<bool>? isValid,
    Expression<double>? fuelLiters,
    Expression<String>? tyreCompound,
    Expression<int>? sector1Ms,
    Expression<int>? sector2Ms,
    Expression<int>? sector3Ms,
    Expression<double>? maxSpeedKph,
    Expression<double>? avgSpeedKph,
    Expression<double>? sector1MaxSpeedKph,
    Expression<double>? sector2MaxSpeedKph,
    Expression<double>? sector3MaxSpeedKph,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (lapNumber != null) 'lap_number': lapNumber,
      if (lapTimeMs != null) 'lap_time_ms': lapTimeMs,
      if (isValid != null) 'is_valid': isValid,
      if (fuelLiters != null) 'fuel_liters': fuelLiters,
      if (tyreCompound != null) 'tyre_compound': tyreCompound,
      if (sector1Ms != null) 'sector1_ms': sector1Ms,
      if (sector2Ms != null) 'sector2_ms': sector2Ms,
      if (sector3Ms != null) 'sector3_ms': sector3Ms,
      if (maxSpeedKph != null) 'max_speed_kph': maxSpeedKph,
      if (avgSpeedKph != null) 'avg_speed_kph': avgSpeedKph,
      if (sector1MaxSpeedKph != null)
        'sector1_max_speed_kph': sector1MaxSpeedKph,
      if (sector2MaxSpeedKph != null)
        'sector2_max_speed_kph': sector2MaxSpeedKph,
      if (sector3MaxSpeedKph != null)
        'sector3_max_speed_kph': sector3MaxSpeedKph,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GameLapsCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<int>? lapNumber,
    Value<int>? lapTimeMs,
    Value<bool>? isValid,
    Value<double?>? fuelLiters,
    Value<String?>? tyreCompound,
    Value<int?>? sector1Ms,
    Value<int?>? sector2Ms,
    Value<int?>? sector3Ms,
    Value<double?>? maxSpeedKph,
    Value<double?>? avgSpeedKph,
    Value<double?>? sector1MaxSpeedKph,
    Value<double?>? sector2MaxSpeedKph,
    Value<double?>? sector3MaxSpeedKph,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return GameLapsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      lapNumber: lapNumber ?? this.lapNumber,
      lapTimeMs: lapTimeMs ?? this.lapTimeMs,
      isValid: isValid ?? this.isValid,
      fuelLiters: fuelLiters ?? this.fuelLiters,
      tyreCompound: tyreCompound ?? this.tyreCompound,
      sector1Ms: sector1Ms ?? this.sector1Ms,
      sector2Ms: sector2Ms ?? this.sector2Ms,
      sector3Ms: sector3Ms ?? this.sector3Ms,
      maxSpeedKph: maxSpeedKph ?? this.maxSpeedKph,
      avgSpeedKph: avgSpeedKph ?? this.avgSpeedKph,
      sector1MaxSpeedKph: sector1MaxSpeedKph ?? this.sector1MaxSpeedKph,
      sector2MaxSpeedKph: sector2MaxSpeedKph ?? this.sector2MaxSpeedKph,
      sector3MaxSpeedKph: sector3MaxSpeedKph ?? this.sector3MaxSpeedKph,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (lapNumber.present) {
      map['lap_number'] = Variable<int>(lapNumber.value);
    }
    if (lapTimeMs.present) {
      map['lap_time_ms'] = Variable<int>(lapTimeMs.value);
    }
    if (isValid.present) {
      map['is_valid'] = Variable<bool>(isValid.value);
    }
    if (fuelLiters.present) {
      map['fuel_liters'] = Variable<double>(fuelLiters.value);
    }
    if (tyreCompound.present) {
      map['tyre_compound'] = Variable<String>(tyreCompound.value);
    }
    if (sector1Ms.present) {
      map['sector1_ms'] = Variable<int>(sector1Ms.value);
    }
    if (sector2Ms.present) {
      map['sector2_ms'] = Variable<int>(sector2Ms.value);
    }
    if (sector3Ms.present) {
      map['sector3_ms'] = Variable<int>(sector3Ms.value);
    }
    if (maxSpeedKph.present) {
      map['max_speed_kph'] = Variable<double>(maxSpeedKph.value);
    }
    if (avgSpeedKph.present) {
      map['avg_speed_kph'] = Variable<double>(avgSpeedKph.value);
    }
    if (sector1MaxSpeedKph.present) {
      map['sector1_max_speed_kph'] = Variable<double>(sector1MaxSpeedKph.value);
    }
    if (sector2MaxSpeedKph.present) {
      map['sector2_max_speed_kph'] = Variable<double>(sector2MaxSpeedKph.value);
    }
    if (sector3MaxSpeedKph.present) {
      map['sector3_max_speed_kph'] = Variable<double>(sector3MaxSpeedKph.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GameLapsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('lapNumber: $lapNumber, ')
          ..write('lapTimeMs: $lapTimeMs, ')
          ..write('isValid: $isValid, ')
          ..write('fuelLiters: $fuelLiters, ')
          ..write('tyreCompound: $tyreCompound, ')
          ..write('sector1Ms: $sector1Ms, ')
          ..write('sector2Ms: $sector2Ms, ')
          ..write('sector3Ms: $sector3Ms, ')
          ..write('maxSpeedKph: $maxSpeedKph, ')
          ..write('avgSpeedKph: $avgSpeedKph, ')
          ..write('sector1MaxSpeedKph: $sector1MaxSpeedKph, ')
          ..write('sector2MaxSpeedKph: $sector2MaxSpeedKph, ')
          ..write('sector3MaxSpeedKph: $sector3MaxSpeedKph, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionParticipantsTable extends SessionParticipants
    with TableInfo<$SessionParticipantsTable, SessionParticipantRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionParticipantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carNameMeta = const VerificationMeta(
    'carName',
  );
  @override
  late final GeneratedColumn<String> carName = GeneratedColumn<String>(
    'car_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lapCountMeta = const VerificationMeta(
    'lapCount',
  );
  @override
  late final GeneratedColumn<int> lapCount = GeneratedColumn<int>(
    'lap_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bestLapMsMeta = const VerificationMeta(
    'bestLapMs',
  );
  @override
  late final GeneratedColumn<int> bestLapMs = GeneratedColumn<int>(
    'best_lap_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _averageLapMsMeta = const VerificationMeta(
    'averageLapMs',
  );
  @override
  late final GeneratedColumn<int> averageLapMs = GeneratedColumn<int>(
    'average_lap_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxSpeedKphMeta = const VerificationMeta(
    'maxSpeedKph',
  );
  @override
  late final GeneratedColumn<double> maxSpeedKph = GeneratedColumn<double>(
    'max_speed_kph',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avgSpeedKphMeta = const VerificationMeta(
    'avgSpeedKph',
  );
  @override
  late final GeneratedColumn<double> avgSpeedKph = GeneratedColumn<double>(
    'avg_speed_kph',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sector1MsMeta = const VerificationMeta(
    'sector1Ms',
  );
  @override
  late final GeneratedColumn<int> sector1Ms = GeneratedColumn<int>(
    'sector1_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sector2MsMeta = const VerificationMeta(
    'sector2Ms',
  );
  @override
  late final GeneratedColumn<int> sector2Ms = GeneratedColumn<int>(
    'sector2_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sector3MsMeta = const VerificationMeta(
    'sector3Ms',
  );
  @override
  late final GeneratedColumn<int> sector3Ms = GeneratedColumn<int>(
    'sector3_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPlayerMeta = const VerificationMeta(
    'isPlayer',
  );
  @override
  late final GeneratedColumn<bool> isPlayer = GeneratedColumn<bool>(
    'is_player',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_player" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    name,
    carName,
    position,
    lapCount,
    bestLapMs,
    averageLapMs,
    maxSpeedKph,
    avgSpeedKph,
    sector1Ms,
    sector2Ms,
    sector3Ms,
    isPlayer,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_participants';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionParticipantRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('car_name')) {
      context.handle(
        _carNameMeta,
        carName.isAcceptableOrUnknown(data['car_name']!, _carNameMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('lap_count')) {
      context.handle(
        _lapCountMeta,
        lapCount.isAcceptableOrUnknown(data['lap_count']!, _lapCountMeta),
      );
    }
    if (data.containsKey('best_lap_ms')) {
      context.handle(
        _bestLapMsMeta,
        bestLapMs.isAcceptableOrUnknown(data['best_lap_ms']!, _bestLapMsMeta),
      );
    }
    if (data.containsKey('average_lap_ms')) {
      context.handle(
        _averageLapMsMeta,
        averageLapMs.isAcceptableOrUnknown(
          data['average_lap_ms']!,
          _averageLapMsMeta,
        ),
      );
    }
    if (data.containsKey('max_speed_kph')) {
      context.handle(
        _maxSpeedKphMeta,
        maxSpeedKph.isAcceptableOrUnknown(
          data['max_speed_kph']!,
          _maxSpeedKphMeta,
        ),
      );
    }
    if (data.containsKey('avg_speed_kph')) {
      context.handle(
        _avgSpeedKphMeta,
        avgSpeedKph.isAcceptableOrUnknown(
          data['avg_speed_kph']!,
          _avgSpeedKphMeta,
        ),
      );
    }
    if (data.containsKey('sector1_ms')) {
      context.handle(
        _sector1MsMeta,
        sector1Ms.isAcceptableOrUnknown(data['sector1_ms']!, _sector1MsMeta),
      );
    }
    if (data.containsKey('sector2_ms')) {
      context.handle(
        _sector2MsMeta,
        sector2Ms.isAcceptableOrUnknown(data['sector2_ms']!, _sector2MsMeta),
      );
    }
    if (data.containsKey('sector3_ms')) {
      context.handle(
        _sector3MsMeta,
        sector3Ms.isAcceptableOrUnknown(data['sector3_ms']!, _sector3MsMeta),
      );
    }
    if (data.containsKey('is_player')) {
      context.handle(
        _isPlayerMeta,
        isPlayer.isAcceptableOrUnknown(data['is_player']!, _isPlayerMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionParticipantRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionParticipantRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      carName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}car_name'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      ),
      lapCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lap_count'],
      ),
      bestLapMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_lap_ms'],
      ),
      averageLapMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}average_lap_ms'],
      ),
      maxSpeedKph: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_speed_kph'],
      ),
      avgSpeedKph: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_speed_kph'],
      ),
      sector1Ms: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sector1_ms'],
      ),
      sector2Ms: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sector2_ms'],
      ),
      sector3Ms: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sector3_ms'],
      ),
      isPlayer: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_player'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SessionParticipantsTable createAlias(String alias) {
    return $SessionParticipantsTable(attachedDatabase, alias);
  }
}

class SessionParticipantRow extends DataClass
    implements Insertable<SessionParticipantRow> {
  final String id;
  final String sessionId;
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
  final String createdAt;
  const SessionParticipantRow({
    required this.id,
    required this.sessionId,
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
    required this.isPlayer,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || carName != null) {
      map['car_name'] = Variable<String>(carName);
    }
    if (!nullToAbsent || position != null) {
      map['position'] = Variable<int>(position);
    }
    if (!nullToAbsent || lapCount != null) {
      map['lap_count'] = Variable<int>(lapCount);
    }
    if (!nullToAbsent || bestLapMs != null) {
      map['best_lap_ms'] = Variable<int>(bestLapMs);
    }
    if (!nullToAbsent || averageLapMs != null) {
      map['average_lap_ms'] = Variable<int>(averageLapMs);
    }
    if (!nullToAbsent || maxSpeedKph != null) {
      map['max_speed_kph'] = Variable<double>(maxSpeedKph);
    }
    if (!nullToAbsent || avgSpeedKph != null) {
      map['avg_speed_kph'] = Variable<double>(avgSpeedKph);
    }
    if (!nullToAbsent || sector1Ms != null) {
      map['sector1_ms'] = Variable<int>(sector1Ms);
    }
    if (!nullToAbsent || sector2Ms != null) {
      map['sector2_ms'] = Variable<int>(sector2Ms);
    }
    if (!nullToAbsent || sector3Ms != null) {
      map['sector3_ms'] = Variable<int>(sector3Ms);
    }
    map['is_player'] = Variable<bool>(isPlayer);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  SessionParticipantsCompanion toCompanion(bool nullToAbsent) {
    return SessionParticipantsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      name: Value(name),
      carName: carName == null && nullToAbsent
          ? const Value.absent()
          : Value(carName),
      position: position == null && nullToAbsent
          ? const Value.absent()
          : Value(position),
      lapCount: lapCount == null && nullToAbsent
          ? const Value.absent()
          : Value(lapCount),
      bestLapMs: bestLapMs == null && nullToAbsent
          ? const Value.absent()
          : Value(bestLapMs),
      averageLapMs: averageLapMs == null && nullToAbsent
          ? const Value.absent()
          : Value(averageLapMs),
      maxSpeedKph: maxSpeedKph == null && nullToAbsent
          ? const Value.absent()
          : Value(maxSpeedKph),
      avgSpeedKph: avgSpeedKph == null && nullToAbsent
          ? const Value.absent()
          : Value(avgSpeedKph),
      sector1Ms: sector1Ms == null && nullToAbsent
          ? const Value.absent()
          : Value(sector1Ms),
      sector2Ms: sector2Ms == null && nullToAbsent
          ? const Value.absent()
          : Value(sector2Ms),
      sector3Ms: sector3Ms == null && nullToAbsent
          ? const Value.absent()
          : Value(sector3Ms),
      isPlayer: Value(isPlayer),
      createdAt: Value(createdAt),
    );
  }

  factory SessionParticipantRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionParticipantRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      name: serializer.fromJson<String>(json['name']),
      carName: serializer.fromJson<String?>(json['carName']),
      position: serializer.fromJson<int?>(json['position']),
      lapCount: serializer.fromJson<int?>(json['lapCount']),
      bestLapMs: serializer.fromJson<int?>(json['bestLapMs']),
      averageLapMs: serializer.fromJson<int?>(json['averageLapMs']),
      maxSpeedKph: serializer.fromJson<double?>(json['maxSpeedKph']),
      avgSpeedKph: serializer.fromJson<double?>(json['avgSpeedKph']),
      sector1Ms: serializer.fromJson<int?>(json['sector1Ms']),
      sector2Ms: serializer.fromJson<int?>(json['sector2Ms']),
      sector3Ms: serializer.fromJson<int?>(json['sector3Ms']),
      isPlayer: serializer.fromJson<bool>(json['isPlayer']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'name': serializer.toJson<String>(name),
      'carName': serializer.toJson<String?>(carName),
      'position': serializer.toJson<int?>(position),
      'lapCount': serializer.toJson<int?>(lapCount),
      'bestLapMs': serializer.toJson<int?>(bestLapMs),
      'averageLapMs': serializer.toJson<int?>(averageLapMs),
      'maxSpeedKph': serializer.toJson<double?>(maxSpeedKph),
      'avgSpeedKph': serializer.toJson<double?>(avgSpeedKph),
      'sector1Ms': serializer.toJson<int?>(sector1Ms),
      'sector2Ms': serializer.toJson<int?>(sector2Ms),
      'sector3Ms': serializer.toJson<int?>(sector3Ms),
      'isPlayer': serializer.toJson<bool>(isPlayer),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  SessionParticipantRow copyWith({
    String? id,
    String? sessionId,
    String? name,
    Value<String?> carName = const Value.absent(),
    Value<int?> position = const Value.absent(),
    Value<int?> lapCount = const Value.absent(),
    Value<int?> bestLapMs = const Value.absent(),
    Value<int?> averageLapMs = const Value.absent(),
    Value<double?> maxSpeedKph = const Value.absent(),
    Value<double?> avgSpeedKph = const Value.absent(),
    Value<int?> sector1Ms = const Value.absent(),
    Value<int?> sector2Ms = const Value.absent(),
    Value<int?> sector3Ms = const Value.absent(),
    bool? isPlayer,
    String? createdAt,
  }) => SessionParticipantRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    name: name ?? this.name,
    carName: carName.present ? carName.value : this.carName,
    position: position.present ? position.value : this.position,
    lapCount: lapCount.present ? lapCount.value : this.lapCount,
    bestLapMs: bestLapMs.present ? bestLapMs.value : this.bestLapMs,
    averageLapMs: averageLapMs.present ? averageLapMs.value : this.averageLapMs,
    maxSpeedKph: maxSpeedKph.present ? maxSpeedKph.value : this.maxSpeedKph,
    avgSpeedKph: avgSpeedKph.present ? avgSpeedKph.value : this.avgSpeedKph,
    sector1Ms: sector1Ms.present ? sector1Ms.value : this.sector1Ms,
    sector2Ms: sector2Ms.present ? sector2Ms.value : this.sector2Ms,
    sector3Ms: sector3Ms.present ? sector3Ms.value : this.sector3Ms,
    isPlayer: isPlayer ?? this.isPlayer,
    createdAt: createdAt ?? this.createdAt,
  );
  SessionParticipantRow copyWithCompanion(SessionParticipantsCompanion data) {
    return SessionParticipantRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      name: data.name.present ? data.name.value : this.name,
      carName: data.carName.present ? data.carName.value : this.carName,
      position: data.position.present ? data.position.value : this.position,
      lapCount: data.lapCount.present ? data.lapCount.value : this.lapCount,
      bestLapMs: data.bestLapMs.present ? data.bestLapMs.value : this.bestLapMs,
      averageLapMs: data.averageLapMs.present
          ? data.averageLapMs.value
          : this.averageLapMs,
      maxSpeedKph: data.maxSpeedKph.present
          ? data.maxSpeedKph.value
          : this.maxSpeedKph,
      avgSpeedKph: data.avgSpeedKph.present
          ? data.avgSpeedKph.value
          : this.avgSpeedKph,
      sector1Ms: data.sector1Ms.present ? data.sector1Ms.value : this.sector1Ms,
      sector2Ms: data.sector2Ms.present ? data.sector2Ms.value : this.sector2Ms,
      sector3Ms: data.sector3Ms.present ? data.sector3Ms.value : this.sector3Ms,
      isPlayer: data.isPlayer.present ? data.isPlayer.value : this.isPlayer,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionParticipantRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('name: $name, ')
          ..write('carName: $carName, ')
          ..write('position: $position, ')
          ..write('lapCount: $lapCount, ')
          ..write('bestLapMs: $bestLapMs, ')
          ..write('averageLapMs: $averageLapMs, ')
          ..write('maxSpeedKph: $maxSpeedKph, ')
          ..write('avgSpeedKph: $avgSpeedKph, ')
          ..write('sector1Ms: $sector1Ms, ')
          ..write('sector2Ms: $sector2Ms, ')
          ..write('sector3Ms: $sector3Ms, ')
          ..write('isPlayer: $isPlayer, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    name,
    carName,
    position,
    lapCount,
    bestLapMs,
    averageLapMs,
    maxSpeedKph,
    avgSpeedKph,
    sector1Ms,
    sector2Ms,
    sector3Ms,
    isPlayer,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionParticipantRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.name == this.name &&
          other.carName == this.carName &&
          other.position == this.position &&
          other.lapCount == this.lapCount &&
          other.bestLapMs == this.bestLapMs &&
          other.averageLapMs == this.averageLapMs &&
          other.maxSpeedKph == this.maxSpeedKph &&
          other.avgSpeedKph == this.avgSpeedKph &&
          other.sector1Ms == this.sector1Ms &&
          other.sector2Ms == this.sector2Ms &&
          other.sector3Ms == this.sector3Ms &&
          other.isPlayer == this.isPlayer &&
          other.createdAt == this.createdAt);
}

class SessionParticipantsCompanion
    extends UpdateCompanion<SessionParticipantRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> name;
  final Value<String?> carName;
  final Value<int?> position;
  final Value<int?> lapCount;
  final Value<int?> bestLapMs;
  final Value<int?> averageLapMs;
  final Value<double?> maxSpeedKph;
  final Value<double?> avgSpeedKph;
  final Value<int?> sector1Ms;
  final Value<int?> sector2Ms;
  final Value<int?> sector3Ms;
  final Value<bool> isPlayer;
  final Value<String> createdAt;
  final Value<int> rowid;
  const SessionParticipantsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.name = const Value.absent(),
    this.carName = const Value.absent(),
    this.position = const Value.absent(),
    this.lapCount = const Value.absent(),
    this.bestLapMs = const Value.absent(),
    this.averageLapMs = const Value.absent(),
    this.maxSpeedKph = const Value.absent(),
    this.avgSpeedKph = const Value.absent(),
    this.sector1Ms = const Value.absent(),
    this.sector2Ms = const Value.absent(),
    this.sector3Ms = const Value.absent(),
    this.isPlayer = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionParticipantsCompanion.insert({
    required String id,
    required String sessionId,
    required String name,
    this.carName = const Value.absent(),
    this.position = const Value.absent(),
    this.lapCount = const Value.absent(),
    this.bestLapMs = const Value.absent(),
    this.averageLapMs = const Value.absent(),
    this.maxSpeedKph = const Value.absent(),
    this.avgSpeedKph = const Value.absent(),
    this.sector1Ms = const Value.absent(),
    this.sector2Ms = const Value.absent(),
    this.sector3Ms = const Value.absent(),
    this.isPlayer = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<SessionParticipantRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? name,
    Expression<String>? carName,
    Expression<int>? position,
    Expression<int>? lapCount,
    Expression<int>? bestLapMs,
    Expression<int>? averageLapMs,
    Expression<double>? maxSpeedKph,
    Expression<double>? avgSpeedKph,
    Expression<int>? sector1Ms,
    Expression<int>? sector2Ms,
    Expression<int>? sector3Ms,
    Expression<bool>? isPlayer,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (name != null) 'name': name,
      if (carName != null) 'car_name': carName,
      if (position != null) 'position': position,
      if (lapCount != null) 'lap_count': lapCount,
      if (bestLapMs != null) 'best_lap_ms': bestLapMs,
      if (averageLapMs != null) 'average_lap_ms': averageLapMs,
      if (maxSpeedKph != null) 'max_speed_kph': maxSpeedKph,
      if (avgSpeedKph != null) 'avg_speed_kph': avgSpeedKph,
      if (sector1Ms != null) 'sector1_ms': sector1Ms,
      if (sector2Ms != null) 'sector2_ms': sector2Ms,
      if (sector3Ms != null) 'sector3_ms': sector3Ms,
      if (isPlayer != null) 'is_player': isPlayer,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionParticipantsCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? name,
    Value<String?>? carName,
    Value<int?>? position,
    Value<int?>? lapCount,
    Value<int?>? bestLapMs,
    Value<int?>? averageLapMs,
    Value<double?>? maxSpeedKph,
    Value<double?>? avgSpeedKph,
    Value<int?>? sector1Ms,
    Value<int?>? sector2Ms,
    Value<int?>? sector3Ms,
    Value<bool>? isPlayer,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return SessionParticipantsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      name: name ?? this.name,
      carName: carName ?? this.carName,
      position: position ?? this.position,
      lapCount: lapCount ?? this.lapCount,
      bestLapMs: bestLapMs ?? this.bestLapMs,
      averageLapMs: averageLapMs ?? this.averageLapMs,
      maxSpeedKph: maxSpeedKph ?? this.maxSpeedKph,
      avgSpeedKph: avgSpeedKph ?? this.avgSpeedKph,
      sector1Ms: sector1Ms ?? this.sector1Ms,
      sector2Ms: sector2Ms ?? this.sector2Ms,
      sector3Ms: sector3Ms ?? this.sector3Ms,
      isPlayer: isPlayer ?? this.isPlayer,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (carName.present) {
      map['car_name'] = Variable<String>(carName.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (lapCount.present) {
      map['lap_count'] = Variable<int>(lapCount.value);
    }
    if (bestLapMs.present) {
      map['best_lap_ms'] = Variable<int>(bestLapMs.value);
    }
    if (averageLapMs.present) {
      map['average_lap_ms'] = Variable<int>(averageLapMs.value);
    }
    if (maxSpeedKph.present) {
      map['max_speed_kph'] = Variable<double>(maxSpeedKph.value);
    }
    if (avgSpeedKph.present) {
      map['avg_speed_kph'] = Variable<double>(avgSpeedKph.value);
    }
    if (sector1Ms.present) {
      map['sector1_ms'] = Variable<int>(sector1Ms.value);
    }
    if (sector2Ms.present) {
      map['sector2_ms'] = Variable<int>(sector2Ms.value);
    }
    if (sector3Ms.present) {
      map['sector3_ms'] = Variable<int>(sector3Ms.value);
    }
    if (isPlayer.present) {
      map['is_player'] = Variable<bool>(isPlayer.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionParticipantsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('name: $name, ')
          ..write('carName: $carName, ')
          ..write('position: $position, ')
          ..write('lapCount: $lapCount, ')
          ..write('bestLapMs: $bestLapMs, ')
          ..write('averageLapMs: $averageLapMs, ')
          ..write('maxSpeedKph: $maxSpeedKph, ')
          ..write('avgSpeedKph: $avgSpeedKph, ')
          ..write('sector1Ms: $sector1Ms, ')
          ..write('sector2Ms: $sector2Ms, ')
          ..write('sector3Ms: $sector3Ms, ')
          ..write('isPlayer: $isPlayer, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LibraryTracksTable extends LibraryTracks
    with TableInfo<$LibraryTracksTable, LibraryTrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibraryTracksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shortNameMeta = const VerificationMeta(
    'shortName',
  );
  @override
  late final GeneratedColumn<String> shortName = GeneratedColumn<String>(
    'short_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _circuitTypeMeta = const VerificationMeta(
    'circuitType',
  );
  @override
  late final GeneratedColumn<String> circuitType = GeneratedColumn<String>(
    'circuit_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lengthMMeta = const VerificationMeta(
    'lengthM',
  );
  @override
  late final GeneratedColumn<int> lengthM = GeneratedColumn<int>(
    'length_m',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _layoutUrlMeta = const VerificationMeta(
    'layoutUrl',
  );
  @override
  late final GeneratedColumn<String> layoutUrl = GeneratedColumn<String>(
    'layout_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    source,
    name,
    shortName,
    country,
    circuitType,
    lengthM,
    layoutUrl,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'library_tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibraryTrackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('short_name')) {
      context.handle(
        _shortNameMeta,
        shortName.isAcceptableOrUnknown(data['short_name']!, _shortNameMeta),
      );
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    }
    if (data.containsKey('circuit_type')) {
      context.handle(
        _circuitTypeMeta,
        circuitType.isAcceptableOrUnknown(
          data['circuit_type']!,
          _circuitTypeMeta,
        ),
      );
    }
    if (data.containsKey('length_m')) {
      context.handle(
        _lengthMMeta,
        lengthM.isAcceptableOrUnknown(data['length_m']!, _lengthMMeta),
      );
    }
    if (data.containsKey('layout_url')) {
      context.handle(
        _layoutUrlMeta,
        layoutUrl.isAcceptableOrUnknown(data['layout_url']!, _layoutUrlMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LibraryTrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibraryTrackRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      shortName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_name'],
      ),
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      ),
      circuitType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}circuit_type'],
      ),
      lengthM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}length_m'],
      ),
      layoutUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}layout_url'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LibraryTracksTable createAlias(String alias) {
    return $LibraryTracksTable(attachedDatabase, alias);
  }
}

class LibraryTrackRow extends DataClass implements Insertable<LibraryTrackRow> {
  final String id;
  final String source;
  final String name;
  final String? shortName;
  final String? country;
  final String? circuitType;
  final int? lengthM;
  final String? layoutUrl;
  final String updatedAt;
  const LibraryTrackRow({
    required this.id,
    required this.source,
    required this.name,
    this.shortName,
    this.country,
    this.circuitType,
    this.lengthM,
    this.layoutUrl,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source'] = Variable<String>(source);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || shortName != null) {
      map['short_name'] = Variable<String>(shortName);
    }
    if (!nullToAbsent || country != null) {
      map['country'] = Variable<String>(country);
    }
    if (!nullToAbsent || circuitType != null) {
      map['circuit_type'] = Variable<String>(circuitType);
    }
    if (!nullToAbsent || lengthM != null) {
      map['length_m'] = Variable<int>(lengthM);
    }
    if (!nullToAbsent || layoutUrl != null) {
      map['layout_url'] = Variable<String>(layoutUrl);
    }
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  LibraryTracksCompanion toCompanion(bool nullToAbsent) {
    return LibraryTracksCompanion(
      id: Value(id),
      source: Value(source),
      name: Value(name),
      shortName: shortName == null && nullToAbsent
          ? const Value.absent()
          : Value(shortName),
      country: country == null && nullToAbsent
          ? const Value.absent()
          : Value(country),
      circuitType: circuitType == null && nullToAbsent
          ? const Value.absent()
          : Value(circuitType),
      lengthM: lengthM == null && nullToAbsent
          ? const Value.absent()
          : Value(lengthM),
      layoutUrl: layoutUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(layoutUrl),
      updatedAt: Value(updatedAt),
    );
  }

  factory LibraryTrackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibraryTrackRow(
      id: serializer.fromJson<String>(json['id']),
      source: serializer.fromJson<String>(json['source']),
      name: serializer.fromJson<String>(json['name']),
      shortName: serializer.fromJson<String?>(json['shortName']),
      country: serializer.fromJson<String?>(json['country']),
      circuitType: serializer.fromJson<String?>(json['circuitType']),
      lengthM: serializer.fromJson<int?>(json['lengthM']),
      layoutUrl: serializer.fromJson<String?>(json['layoutUrl']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'source': serializer.toJson<String>(source),
      'name': serializer.toJson<String>(name),
      'shortName': serializer.toJson<String?>(shortName),
      'country': serializer.toJson<String?>(country),
      'circuitType': serializer.toJson<String?>(circuitType),
      'lengthM': serializer.toJson<int?>(lengthM),
      'layoutUrl': serializer.toJson<String?>(layoutUrl),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  LibraryTrackRow copyWith({
    String? id,
    String? source,
    String? name,
    Value<String?> shortName = const Value.absent(),
    Value<String?> country = const Value.absent(),
    Value<String?> circuitType = const Value.absent(),
    Value<int?> lengthM = const Value.absent(),
    Value<String?> layoutUrl = const Value.absent(),
    String? updatedAt,
  }) => LibraryTrackRow(
    id: id ?? this.id,
    source: source ?? this.source,
    name: name ?? this.name,
    shortName: shortName.present ? shortName.value : this.shortName,
    country: country.present ? country.value : this.country,
    circuitType: circuitType.present ? circuitType.value : this.circuitType,
    lengthM: lengthM.present ? lengthM.value : this.lengthM,
    layoutUrl: layoutUrl.present ? layoutUrl.value : this.layoutUrl,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LibraryTrackRow copyWithCompanion(LibraryTracksCompanion data) {
    return LibraryTrackRow(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      name: data.name.present ? data.name.value : this.name,
      shortName: data.shortName.present ? data.shortName.value : this.shortName,
      country: data.country.present ? data.country.value : this.country,
      circuitType: data.circuitType.present
          ? data.circuitType.value
          : this.circuitType,
      lengthM: data.lengthM.present ? data.lengthM.value : this.lengthM,
      layoutUrl: data.layoutUrl.present ? data.layoutUrl.value : this.layoutUrl,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibraryTrackRow(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('name: $name, ')
          ..write('shortName: $shortName, ')
          ..write('country: $country, ')
          ..write('circuitType: $circuitType, ')
          ..write('lengthM: $lengthM, ')
          ..write('layoutUrl: $layoutUrl, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    source,
    name,
    shortName,
    country,
    circuitType,
    lengthM,
    layoutUrl,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibraryTrackRow &&
          other.id == this.id &&
          other.source == this.source &&
          other.name == this.name &&
          other.shortName == this.shortName &&
          other.country == this.country &&
          other.circuitType == this.circuitType &&
          other.lengthM == this.lengthM &&
          other.layoutUrl == this.layoutUrl &&
          other.updatedAt == this.updatedAt);
}

class LibraryTracksCompanion extends UpdateCompanion<LibraryTrackRow> {
  final Value<String> id;
  final Value<String> source;
  final Value<String> name;
  final Value<String?> shortName;
  final Value<String?> country;
  final Value<String?> circuitType;
  final Value<int?> lengthM;
  final Value<String?> layoutUrl;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const LibraryTracksCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.name = const Value.absent(),
    this.shortName = const Value.absent(),
    this.country = const Value.absent(),
    this.circuitType = const Value.absent(),
    this.lengthM = const Value.absent(),
    this.layoutUrl = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LibraryTracksCompanion.insert({
    required String id,
    required String source,
    required String name,
    this.shortName = const Value.absent(),
    this.country = const Value.absent(),
    this.circuitType = const Value.absent(),
    this.lengthM = const Value.absent(),
    this.layoutUrl = const Value.absent(),
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       source = Value(source),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<LibraryTrackRow> custom({
    Expression<String>? id,
    Expression<String>? source,
    Expression<String>? name,
    Expression<String>? shortName,
    Expression<String>? country,
    Expression<String>? circuitType,
    Expression<int>? lengthM,
    Expression<String>? layoutUrl,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (name != null) 'name': name,
      if (shortName != null) 'short_name': shortName,
      if (country != null) 'country': country,
      if (circuitType != null) 'circuit_type': circuitType,
      if (lengthM != null) 'length_m': lengthM,
      if (layoutUrl != null) 'layout_url': layoutUrl,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LibraryTracksCompanion copyWith({
    Value<String>? id,
    Value<String>? source,
    Value<String>? name,
    Value<String?>? shortName,
    Value<String?>? country,
    Value<String?>? circuitType,
    Value<int?>? lengthM,
    Value<String?>? layoutUrl,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return LibraryTracksCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      country: country ?? this.country,
      circuitType: circuitType ?? this.circuitType,
      lengthM: lengthM ?? this.lengthM,
      layoutUrl: layoutUrl ?? this.layoutUrl,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (shortName.present) {
      map['short_name'] = Variable<String>(shortName.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (circuitType.present) {
      map['circuit_type'] = Variable<String>(circuitType.value);
    }
    if (lengthM.present) {
      map['length_m'] = Variable<int>(lengthM.value);
    }
    if (layoutUrl.present) {
      map['layout_url'] = Variable<String>(layoutUrl.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibraryTracksCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('name: $name, ')
          ..write('shortName: $shortName, ')
          ..write('country: $country, ')
          ..write('circuitType: $circuitType, ')
          ..write('lengthM: $lengthM, ')
          ..write('layoutUrl: $layoutUrl, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  final String updatedAt;
  const AppSettingRow({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  AppSettingRow copyWith({String? key, String? value, String? updatedAt}) =>
      AppSettingRow(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    operation,
    payload,
    createdAt,
    retryCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxRow extends DataClass implements Insertable<SyncOutboxRow> {
  final String id;
  final String entityType;
  final String entityId;
  final String operation;
  final String? payload;
  final String createdAt;
  final int retryCount;
  const SyncOutboxRow({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    this.payload,
    required this.createdAt,
    required this.retryCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation'] = Variable<String>(operation);
    if (!nullToAbsent || payload != null) {
      map['payload'] = Variable<String>(payload);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['retry_count'] = Variable<int>(retryCount);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      payload: payload == null && nullToAbsent
          ? const Value.absent()
          : Value(payload),
      createdAt: Value(createdAt),
      retryCount: Value(retryCount),
    );
  }

  factory SyncOutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxRow(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operation: serializer.fromJson<String>(json['operation']),
      payload: serializer.fromJson<String?>(json['payload']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operation': serializer.toJson<String>(operation),
      'payload': serializer.toJson<String?>(payload),
      'createdAt': serializer.toJson<String>(createdAt),
      'retryCount': serializer.toJson<int>(retryCount),
    };
  }

  SyncOutboxRow copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? operation,
    Value<String?> payload = const Value.absent(),
    String? createdAt,
    int? retryCount,
  }) => SyncOutboxRow(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    operation: operation ?? this.operation,
    payload: payload.present ? payload.value : this.payload,
    createdAt: createdAt ?? this.createdAt,
    retryCount: retryCount ?? this.retryCount,
  );
  SyncOutboxRow copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxRow(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxRow(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    operation,
    payload,
    createdAt,
    retryCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxRow &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operation == this.operation &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt &&
          other.retryCount == this.retryCount);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxRow> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operation;
  final Value<String?> payload;
  final Value<String> createdAt;
  final Value<int> retryCount;
  final Value<int> rowid;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String operation,
    this.payload = const Value.absent(),
    required String createdAt,
    this.retryCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       operation = Value(operation),
       createdAt = Value(createdAt);
  static Insertable<SyncOutboxRow> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operation,
    Expression<String>? payload,
    Expression<String>? createdAt,
    Expression<int>? retryCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operation != null) 'operation': operation,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (retryCount != null) 'retry_count': retryCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<String>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? operation,
    Value<String?>? payload,
    Value<String>? createdAt,
    Value<int>? retryCount,
    Value<int>? rowid,
  }) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalAccountsTable extends LocalAccounts
    with TableInfo<$LocalAccountsTable, LocalAccountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'password_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saltMeta = const VerificationMeta('salt');
  @override
  late final GeneratedColumn<String> salt = GeneratedColumn<String>(
    'salt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastLoginAtMeta = const VerificationMeta(
    'lastLoginAt',
  );
  @override
  late final GeneratedColumn<String> lastLoginAt = GeneratedColumn<String>(
    'last_login_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    email,
    passwordHash,
    salt,
    displayName,
    createdAt,
    lastLoginAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalAccountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('password_hash')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['password_hash']!,
          _passwordHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordHashMeta);
    }
    if (data.containsKey('salt')) {
      context.handle(
        _saltMeta,
        salt.isAcceptableOrUnknown(data['salt']!, _saltMeta),
      );
    } else if (isInserting) {
      context.missing(_saltMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_login_at')) {
      context.handle(
        _lastLoginAtMeta,
        lastLoginAt.isAcceptableOrUnknown(
          data['last_login_at']!,
          _lastLoginAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {email},
  ];
  @override
  LocalAccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalAccountRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash'],
      )!,
      salt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}salt'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      lastLoginAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_login_at'],
      ),
    );
  }

  @override
  $LocalAccountsTable createAlias(String alias) {
    return $LocalAccountsTable(attachedDatabase, alias);
  }
}

class LocalAccountRow extends DataClass implements Insertable<LocalAccountRow> {
  final String id;
  final String email;
  final String passwordHash;
  final String salt;
  final String? displayName;
  final String createdAt;
  final String? lastLoginAt;
  const LocalAccountRow({
    required this.id,
    required this.email,
    required this.passwordHash,
    required this.salt,
    this.displayName,
    required this.createdAt,
    this.lastLoginAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['email'] = Variable<String>(email);
    map['password_hash'] = Variable<String>(passwordHash);
    map['salt'] = Variable<String>(salt);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || lastLoginAt != null) {
      map['last_login_at'] = Variable<String>(lastLoginAt);
    }
    return map;
  }

  LocalAccountsCompanion toCompanion(bool nullToAbsent) {
    return LocalAccountsCompanion(
      id: Value(id),
      email: Value(email),
      passwordHash: Value(passwordHash),
      salt: Value(salt),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      createdAt: Value(createdAt),
      lastLoginAt: lastLoginAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastLoginAt),
    );
  }

  factory LocalAccountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalAccountRow(
      id: serializer.fromJson<String>(json['id']),
      email: serializer.fromJson<String>(json['email']),
      passwordHash: serializer.fromJson<String>(json['passwordHash']),
      salt: serializer.fromJson<String>(json['salt']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      lastLoginAt: serializer.fromJson<String?>(json['lastLoginAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'email': serializer.toJson<String>(email),
      'passwordHash': serializer.toJson<String>(passwordHash),
      'salt': serializer.toJson<String>(salt),
      'displayName': serializer.toJson<String?>(displayName),
      'createdAt': serializer.toJson<String>(createdAt),
      'lastLoginAt': serializer.toJson<String?>(lastLoginAt),
    };
  }

  LocalAccountRow copyWith({
    String? id,
    String? email,
    String? passwordHash,
    String? salt,
    Value<String?> displayName = const Value.absent(),
    String? createdAt,
    Value<String?> lastLoginAt = const Value.absent(),
  }) => LocalAccountRow(
    id: id ?? this.id,
    email: email ?? this.email,
    passwordHash: passwordHash ?? this.passwordHash,
    salt: salt ?? this.salt,
    displayName: displayName.present ? displayName.value : this.displayName,
    createdAt: createdAt ?? this.createdAt,
    lastLoginAt: lastLoginAt.present ? lastLoginAt.value : this.lastLoginAt,
  );
  LocalAccountRow copyWithCompanion(LocalAccountsCompanion data) {
    return LocalAccountRow(
      id: data.id.present ? data.id.value : this.id,
      email: data.email.present ? data.email.value : this.email,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      salt: data.salt.present ? data.salt.value : this.salt,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastLoginAt: data.lastLoginAt.present
          ? data.lastLoginAt.value
          : this.lastLoginAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalAccountRow(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('salt: $salt, ')
          ..write('displayName: $displayName, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastLoginAt: $lastLoginAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    email,
    passwordHash,
    salt,
    displayName,
    createdAt,
    lastLoginAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalAccountRow &&
          other.id == this.id &&
          other.email == this.email &&
          other.passwordHash == this.passwordHash &&
          other.salt == this.salt &&
          other.displayName == this.displayName &&
          other.createdAt == this.createdAt &&
          other.lastLoginAt == this.lastLoginAt);
}

class LocalAccountsCompanion extends UpdateCompanion<LocalAccountRow> {
  final Value<String> id;
  final Value<String> email;
  final Value<String> passwordHash;
  final Value<String> salt;
  final Value<String?> displayName;
  final Value<String> createdAt;
  final Value<String?> lastLoginAt;
  final Value<int> rowid;
  const LocalAccountsCompanion({
    this.id = const Value.absent(),
    this.email = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.salt = const Value.absent(),
    this.displayName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastLoginAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalAccountsCompanion.insert({
    required String id,
    required String email,
    required String passwordHash,
    required String salt,
    this.displayName = const Value.absent(),
    required String createdAt,
    this.lastLoginAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       email = Value(email),
       passwordHash = Value(passwordHash),
       salt = Value(salt),
       createdAt = Value(createdAt);
  static Insertable<LocalAccountRow> custom({
    Expression<String>? id,
    Expression<String>? email,
    Expression<String>? passwordHash,
    Expression<String>? salt,
    Expression<String>? displayName,
    Expression<String>? createdAt,
    Expression<String>? lastLoginAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (email != null) 'email': email,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (salt != null) 'salt': salt,
      if (displayName != null) 'display_name': displayName,
      if (createdAt != null) 'created_at': createdAt,
      if (lastLoginAt != null) 'last_login_at': lastLoginAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalAccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? email,
    Value<String>? passwordHash,
    Value<String>? salt,
    Value<String?>? displayName,
    Value<String>? createdAt,
    Value<String?>? lastLoginAt,
    Value<int>? rowid,
  }) {
    return LocalAccountsCompanion(
      id: id ?? this.id,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      salt: salt ?? this.salt,
      displayName: displayName ?? this.displayName,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (salt.present) {
      map['salt'] = Variable<String>(salt.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (lastLoginAt.present) {
      map['last_login_at'] = Variable<String>(lastLoginAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalAccountsCompanion(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('salt: $salt, ')
          ..write('displayName: $displayName, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastLoginAt: $lastLoginAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $GameSessionsTable gameSessions = $GameSessionsTable(this);
  late final $GameLapsTable gameLaps = $GameLapsTable(this);
  late final $SessionParticipantsTable sessionParticipants =
      $SessionParticipantsTable(this);
  late final $LibraryTracksTable libraryTracks = $LibraryTracksTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $LocalAccountsTable localAccounts = $LocalAccountsTable(this);
  late final Index idxGameSessionsList = Index(
    'idx_game_sessions_list',
    'CREATE INDEX idx_game_sessions_list ON game_sessions (game, started_at)',
  );
  late final Index idxGameSessionsHash = Index(
    'idx_game_sessions_hash',
    'CREATE UNIQUE INDEX idx_game_sessions_hash ON game_sessions (source_hash)',
  );
  late final Index idxGameLapsSession = Index(
    'idx_game_laps_session',
    'CREATE INDEX idx_game_laps_session ON game_laps (session_id, lap_number)',
  );
  late final Index idxSessionParticipantsSession = Index(
    'idx_session_participants_session',
    'CREATE INDEX idx_session_participants_session ON session_participants (session_id, position)',
  );
  late final Index idxLibraryTracksName = Index(
    'idx_library_tracks_name',
    'CREATE INDEX idx_library_tracks_name ON library_tracks (name)',
  );
  late final GarageDao garageDao = GarageDao(this as AppDatabase);
  late final LibraryDao libraryDao = LibraryDao(this as AppDatabase);
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    gameSessions,
    gameLaps,
    sessionParticipants,
    libraryTracks,
    appSettings,
    syncOutbox,
    localAccounts,
    idxGameSessionsList,
    idxGameSessionsHash,
    idxGameLapsSession,
    idxSessionParticipantsSession,
    idxLibraryTracksName,
  ];
}

typedef $$GameSessionsTableCreateCompanionBuilder =
    GameSessionsCompanion Function({
      required String id,
      required String game,
      required String trackName,
      Value<String?> trackId,
      required String carName,
      Value<String?> carId,
      required String sessionType,
      required String startedAt,
      Value<String?> endedAt,
      Value<int?> lapCount,
      Value<int?> bestLapMs,
      Value<int?> averageLapMs,
      Value<int?> position,
      Value<int?> totalTimeMs,
      Value<int?> trackLengthM,
      Value<double?> distanceM,
      Value<double?> maxSpeedKph,
      Value<double?> avgSpeedKph,
      Value<String?> notes,
      required String source,
      Value<String?> sourceHash,
      Value<String?> sourceFile,
      required String createdAt,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<String?> remoteId,
      Value<String> syncState,
      Value<int> rowid,
    });
typedef $$GameSessionsTableUpdateCompanionBuilder =
    GameSessionsCompanion Function({
      Value<String> id,
      Value<String> game,
      Value<String> trackName,
      Value<String?> trackId,
      Value<String> carName,
      Value<String?> carId,
      Value<String> sessionType,
      Value<String> startedAt,
      Value<String?> endedAt,
      Value<int?> lapCount,
      Value<int?> bestLapMs,
      Value<int?> averageLapMs,
      Value<int?> position,
      Value<int?> totalTimeMs,
      Value<int?> trackLengthM,
      Value<double?> distanceM,
      Value<double?> maxSpeedKph,
      Value<double?> avgSpeedKph,
      Value<String?> notes,
      Value<String> source,
      Value<String?> sourceHash,
      Value<String?> sourceFile,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<String?> remoteId,
      Value<String> syncState,
      Value<int> rowid,
    });

class $$GameSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $GameSessionsTable> {
  $$GameSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get game => $composableBuilder(
    column: $table.game,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackName => $composableBuilder(
    column: $table.trackName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get carName => $composableBuilder(
    column: $table.carName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get carId => $composableBuilder(
    column: $table.carId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionType => $composableBuilder(
    column: $table.sessionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapCount => $composableBuilder(
    column: $table.lapCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestLapMs => $composableBuilder(
    column: $table.bestLapMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get averageLapMs => $composableBuilder(
    column: $table.averageLapMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalTimeMs => $composableBuilder(
    column: $table.totalTimeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackLengthM => $composableBuilder(
    column: $table.trackLengthM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxSpeedKph => $composableBuilder(
    column: $table.maxSpeedKph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgSpeedKph => $composableBuilder(
    column: $table.avgSpeedKph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceHash => $composableBuilder(
    column: $table.sourceHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GameSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $GameSessionsTable> {
  $$GameSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get game => $composableBuilder(
    column: $table.game,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackName => $composableBuilder(
    column: $table.trackName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get carName => $composableBuilder(
    column: $table.carName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get carId => $composableBuilder(
    column: $table.carId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionType => $composableBuilder(
    column: $table.sessionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapCount => $composableBuilder(
    column: $table.lapCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestLapMs => $composableBuilder(
    column: $table.bestLapMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get averageLapMs => $composableBuilder(
    column: $table.averageLapMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalTimeMs => $composableBuilder(
    column: $table.totalTimeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackLengthM => $composableBuilder(
    column: $table.trackLengthM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxSpeedKph => $composableBuilder(
    column: $table.maxSpeedKph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgSpeedKph => $composableBuilder(
    column: $table.avgSpeedKph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceHash => $composableBuilder(
    column: $table.sourceHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GameSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GameSessionsTable> {
  $$GameSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get game =>
      $composableBuilder(column: $table.game, builder: (column) => column);

  GeneratedColumn<String> get trackName =>
      $composableBuilder(column: $table.trackName, builder: (column) => column);

  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get carName =>
      $composableBuilder(column: $table.carName, builder: (column) => column);

  GeneratedColumn<String> get carId =>
      $composableBuilder(column: $table.carId, builder: (column) => column);

  GeneratedColumn<String> get sessionType => $composableBuilder(
    column: $table.sessionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get lapCount =>
      $composableBuilder(column: $table.lapCount, builder: (column) => column);

  GeneratedColumn<int> get bestLapMs =>
      $composableBuilder(column: $table.bestLapMs, builder: (column) => column);

  GeneratedColumn<int> get averageLapMs => $composableBuilder(
    column: $table.averageLapMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get totalTimeMs => $composableBuilder(
    column: $table.totalTimeMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trackLengthM => $composableBuilder(
    column: $table.trackLengthM,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceM =>
      $composableBuilder(column: $table.distanceM, builder: (column) => column);

  GeneratedColumn<double> get maxSpeedKph => $composableBuilder(
    column: $table.maxSpeedKph,
    builder: (column) => column,
  );

  GeneratedColumn<double> get avgSpeedKph => $composableBuilder(
    column: $table.avgSpeedKph,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceHash => $composableBuilder(
    column: $table.sourceHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);
}

class $$GameSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GameSessionsTable,
          GameSessionRow,
          $$GameSessionsTableFilterComposer,
          $$GameSessionsTableOrderingComposer,
          $$GameSessionsTableAnnotationComposer,
          $$GameSessionsTableCreateCompanionBuilder,
          $$GameSessionsTableUpdateCompanionBuilder,
          (
            GameSessionRow,
            BaseReferences<_$AppDatabase, $GameSessionsTable, GameSessionRow>,
          ),
          GameSessionRow,
          PrefetchHooks Function()
        > {
  $$GameSessionsTableTableManager(_$AppDatabase db, $GameSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GameSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> game = const Value.absent(),
                Value<String> trackName = const Value.absent(),
                Value<String?> trackId = const Value.absent(),
                Value<String> carName = const Value.absent(),
                Value<String?> carId = const Value.absent(),
                Value<String> sessionType = const Value.absent(),
                Value<String> startedAt = const Value.absent(),
                Value<String?> endedAt = const Value.absent(),
                Value<int?> lapCount = const Value.absent(),
                Value<int?> bestLapMs = const Value.absent(),
                Value<int?> averageLapMs = const Value.absent(),
                Value<int?> position = const Value.absent(),
                Value<int?> totalTimeMs = const Value.absent(),
                Value<int?> trackLengthM = const Value.absent(),
                Value<double?> distanceM = const Value.absent(),
                Value<double?> maxSpeedKph = const Value.absent(),
                Value<double?> avgSpeedKph = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> sourceHash = const Value.absent(),
                Value<String?> sourceFile = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GameSessionsCompanion(
                id: id,
                game: game,
                trackName: trackName,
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
                trackLengthM: trackLengthM,
                distanceM: distanceM,
                maxSpeedKph: maxSpeedKph,
                avgSpeedKph: avgSpeedKph,
                notes: notes,
                source: source,
                sourceHash: sourceHash,
                sourceFile: sourceFile,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                remoteId: remoteId,
                syncState: syncState,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String game,
                required String trackName,
                Value<String?> trackId = const Value.absent(),
                required String carName,
                Value<String?> carId = const Value.absent(),
                required String sessionType,
                required String startedAt,
                Value<String?> endedAt = const Value.absent(),
                Value<int?> lapCount = const Value.absent(),
                Value<int?> bestLapMs = const Value.absent(),
                Value<int?> averageLapMs = const Value.absent(),
                Value<int?> position = const Value.absent(),
                Value<int?> totalTimeMs = const Value.absent(),
                Value<int?> trackLengthM = const Value.absent(),
                Value<double?> distanceM = const Value.absent(),
                Value<double?> maxSpeedKph = const Value.absent(),
                Value<double?> avgSpeedKph = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required String source,
                Value<String?> sourceHash = const Value.absent(),
                Value<String?> sourceFile = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GameSessionsCompanion.insert(
                id: id,
                game: game,
                trackName: trackName,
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
                trackLengthM: trackLengthM,
                distanceM: distanceM,
                maxSpeedKph: maxSpeedKph,
                avgSpeedKph: avgSpeedKph,
                notes: notes,
                source: source,
                sourceHash: sourceHash,
                sourceFile: sourceFile,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                remoteId: remoteId,
                syncState: syncState,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GameSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GameSessionsTable,
      GameSessionRow,
      $$GameSessionsTableFilterComposer,
      $$GameSessionsTableOrderingComposer,
      $$GameSessionsTableAnnotationComposer,
      $$GameSessionsTableCreateCompanionBuilder,
      $$GameSessionsTableUpdateCompanionBuilder,
      (
        GameSessionRow,
        BaseReferences<_$AppDatabase, $GameSessionsTable, GameSessionRow>,
      ),
      GameSessionRow,
      PrefetchHooks Function()
    >;
typedef $$GameLapsTableCreateCompanionBuilder =
    GameLapsCompanion Function({
      required String id,
      required String sessionId,
      required int lapNumber,
      required int lapTimeMs,
      Value<bool> isValid,
      Value<double?> fuelLiters,
      Value<String?> tyreCompound,
      Value<int?> sector1Ms,
      Value<int?> sector2Ms,
      Value<int?> sector3Ms,
      Value<double?> maxSpeedKph,
      Value<double?> avgSpeedKph,
      Value<double?> sector1MaxSpeedKph,
      Value<double?> sector2MaxSpeedKph,
      Value<double?> sector3MaxSpeedKph,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$GameLapsTableUpdateCompanionBuilder =
    GameLapsCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<int> lapNumber,
      Value<int> lapTimeMs,
      Value<bool> isValid,
      Value<double?> fuelLiters,
      Value<String?> tyreCompound,
      Value<int?> sector1Ms,
      Value<int?> sector2Ms,
      Value<int?> sector3Ms,
      Value<double?> maxSpeedKph,
      Value<double?> avgSpeedKph,
      Value<double?> sector1MaxSpeedKph,
      Value<double?> sector2MaxSpeedKph,
      Value<double?> sector3MaxSpeedKph,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$GameLapsTableFilterComposer
    extends Composer<_$AppDatabase, $GameLapsTable> {
  $$GameLapsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapNumber => $composableBuilder(
    column: $table.lapNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapTimeMs => $composableBuilder(
    column: $table.lapTimeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isValid => $composableBuilder(
    column: $table.isValid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fuelLiters => $composableBuilder(
    column: $table.fuelLiters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tyreCompound => $composableBuilder(
    column: $table.tyreCompound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sector1Ms => $composableBuilder(
    column: $table.sector1Ms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sector2Ms => $composableBuilder(
    column: $table.sector2Ms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sector3Ms => $composableBuilder(
    column: $table.sector3Ms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxSpeedKph => $composableBuilder(
    column: $table.maxSpeedKph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgSpeedKph => $composableBuilder(
    column: $table.avgSpeedKph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sector1MaxSpeedKph => $composableBuilder(
    column: $table.sector1MaxSpeedKph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sector2MaxSpeedKph => $composableBuilder(
    column: $table.sector2MaxSpeedKph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sector3MaxSpeedKph => $composableBuilder(
    column: $table.sector3MaxSpeedKph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GameLapsTableOrderingComposer
    extends Composer<_$AppDatabase, $GameLapsTable> {
  $$GameLapsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapNumber => $composableBuilder(
    column: $table.lapNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapTimeMs => $composableBuilder(
    column: $table.lapTimeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isValid => $composableBuilder(
    column: $table.isValid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fuelLiters => $composableBuilder(
    column: $table.fuelLiters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tyreCompound => $composableBuilder(
    column: $table.tyreCompound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sector1Ms => $composableBuilder(
    column: $table.sector1Ms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sector2Ms => $composableBuilder(
    column: $table.sector2Ms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sector3Ms => $composableBuilder(
    column: $table.sector3Ms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxSpeedKph => $composableBuilder(
    column: $table.maxSpeedKph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgSpeedKph => $composableBuilder(
    column: $table.avgSpeedKph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sector1MaxSpeedKph => $composableBuilder(
    column: $table.sector1MaxSpeedKph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sector2MaxSpeedKph => $composableBuilder(
    column: $table.sector2MaxSpeedKph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sector3MaxSpeedKph => $composableBuilder(
    column: $table.sector3MaxSpeedKph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GameLapsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GameLapsTable> {
  $$GameLapsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<int> get lapNumber =>
      $composableBuilder(column: $table.lapNumber, builder: (column) => column);

  GeneratedColumn<int> get lapTimeMs =>
      $composableBuilder(column: $table.lapTimeMs, builder: (column) => column);

  GeneratedColumn<bool> get isValid =>
      $composableBuilder(column: $table.isValid, builder: (column) => column);

  GeneratedColumn<double> get fuelLiters => $composableBuilder(
    column: $table.fuelLiters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tyreCompound => $composableBuilder(
    column: $table.tyreCompound,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sector1Ms =>
      $composableBuilder(column: $table.sector1Ms, builder: (column) => column);

  GeneratedColumn<int> get sector2Ms =>
      $composableBuilder(column: $table.sector2Ms, builder: (column) => column);

  GeneratedColumn<int> get sector3Ms =>
      $composableBuilder(column: $table.sector3Ms, builder: (column) => column);

  GeneratedColumn<double> get maxSpeedKph => $composableBuilder(
    column: $table.maxSpeedKph,
    builder: (column) => column,
  );

  GeneratedColumn<double> get avgSpeedKph => $composableBuilder(
    column: $table.avgSpeedKph,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sector1MaxSpeedKph => $composableBuilder(
    column: $table.sector1MaxSpeedKph,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sector2MaxSpeedKph => $composableBuilder(
    column: $table.sector2MaxSpeedKph,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sector3MaxSpeedKph => $composableBuilder(
    column: $table.sector3MaxSpeedKph,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$GameLapsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GameLapsTable,
          GameLapRow,
          $$GameLapsTableFilterComposer,
          $$GameLapsTableOrderingComposer,
          $$GameLapsTableAnnotationComposer,
          $$GameLapsTableCreateCompanionBuilder,
          $$GameLapsTableUpdateCompanionBuilder,
          (
            GameLapRow,
            BaseReferences<_$AppDatabase, $GameLapsTable, GameLapRow>,
          ),
          GameLapRow,
          PrefetchHooks Function()
        > {
  $$GameLapsTableTableManager(_$AppDatabase db, $GameLapsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameLapsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameLapsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GameLapsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<int> lapNumber = const Value.absent(),
                Value<int> lapTimeMs = const Value.absent(),
                Value<bool> isValid = const Value.absent(),
                Value<double?> fuelLiters = const Value.absent(),
                Value<String?> tyreCompound = const Value.absent(),
                Value<int?> sector1Ms = const Value.absent(),
                Value<int?> sector2Ms = const Value.absent(),
                Value<int?> sector3Ms = const Value.absent(),
                Value<double?> maxSpeedKph = const Value.absent(),
                Value<double?> avgSpeedKph = const Value.absent(),
                Value<double?> sector1MaxSpeedKph = const Value.absent(),
                Value<double?> sector2MaxSpeedKph = const Value.absent(),
                Value<double?> sector3MaxSpeedKph = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GameLapsCompanion(
                id: id,
                sessionId: sessionId,
                lapNumber: lapNumber,
                lapTimeMs: lapTimeMs,
                isValid: isValid,
                fuelLiters: fuelLiters,
                tyreCompound: tyreCompound,
                sector1Ms: sector1Ms,
                sector2Ms: sector2Ms,
                sector3Ms: sector3Ms,
                maxSpeedKph: maxSpeedKph,
                avgSpeedKph: avgSpeedKph,
                sector1MaxSpeedKph: sector1MaxSpeedKph,
                sector2MaxSpeedKph: sector2MaxSpeedKph,
                sector3MaxSpeedKph: sector3MaxSpeedKph,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required int lapNumber,
                required int lapTimeMs,
                Value<bool> isValid = const Value.absent(),
                Value<double?> fuelLiters = const Value.absent(),
                Value<String?> tyreCompound = const Value.absent(),
                Value<int?> sector1Ms = const Value.absent(),
                Value<int?> sector2Ms = const Value.absent(),
                Value<int?> sector3Ms = const Value.absent(),
                Value<double?> maxSpeedKph = const Value.absent(),
                Value<double?> avgSpeedKph = const Value.absent(),
                Value<double?> sector1MaxSpeedKph = const Value.absent(),
                Value<double?> sector2MaxSpeedKph = const Value.absent(),
                Value<double?> sector3MaxSpeedKph = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => GameLapsCompanion.insert(
                id: id,
                sessionId: sessionId,
                lapNumber: lapNumber,
                lapTimeMs: lapTimeMs,
                isValid: isValid,
                fuelLiters: fuelLiters,
                tyreCompound: tyreCompound,
                sector1Ms: sector1Ms,
                sector2Ms: sector2Ms,
                sector3Ms: sector3Ms,
                maxSpeedKph: maxSpeedKph,
                avgSpeedKph: avgSpeedKph,
                sector1MaxSpeedKph: sector1MaxSpeedKph,
                sector2MaxSpeedKph: sector2MaxSpeedKph,
                sector3MaxSpeedKph: sector3MaxSpeedKph,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GameLapsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GameLapsTable,
      GameLapRow,
      $$GameLapsTableFilterComposer,
      $$GameLapsTableOrderingComposer,
      $$GameLapsTableAnnotationComposer,
      $$GameLapsTableCreateCompanionBuilder,
      $$GameLapsTableUpdateCompanionBuilder,
      (GameLapRow, BaseReferences<_$AppDatabase, $GameLapsTable, GameLapRow>),
      GameLapRow,
      PrefetchHooks Function()
    >;
typedef $$SessionParticipantsTableCreateCompanionBuilder =
    SessionParticipantsCompanion Function({
      required String id,
      required String sessionId,
      required String name,
      Value<String?> carName,
      Value<int?> position,
      Value<int?> lapCount,
      Value<int?> bestLapMs,
      Value<int?> averageLapMs,
      Value<double?> maxSpeedKph,
      Value<double?> avgSpeedKph,
      Value<int?> sector1Ms,
      Value<int?> sector2Ms,
      Value<int?> sector3Ms,
      Value<bool> isPlayer,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$SessionParticipantsTableUpdateCompanionBuilder =
    SessionParticipantsCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> name,
      Value<String?> carName,
      Value<int?> position,
      Value<int?> lapCount,
      Value<int?> bestLapMs,
      Value<int?> averageLapMs,
      Value<double?> maxSpeedKph,
      Value<double?> avgSpeedKph,
      Value<int?> sector1Ms,
      Value<int?> sector2Ms,
      Value<int?> sector3Ms,
      Value<bool> isPlayer,
      Value<String> createdAt,
      Value<int> rowid,
    });

class $$SessionParticipantsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionParticipantsTable> {
  $$SessionParticipantsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get carName => $composableBuilder(
    column: $table.carName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapCount => $composableBuilder(
    column: $table.lapCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestLapMs => $composableBuilder(
    column: $table.bestLapMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get averageLapMs => $composableBuilder(
    column: $table.averageLapMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxSpeedKph => $composableBuilder(
    column: $table.maxSpeedKph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgSpeedKph => $composableBuilder(
    column: $table.avgSpeedKph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sector1Ms => $composableBuilder(
    column: $table.sector1Ms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sector2Ms => $composableBuilder(
    column: $table.sector2Ms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sector3Ms => $composableBuilder(
    column: $table.sector3Ms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPlayer => $composableBuilder(
    column: $table.isPlayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SessionParticipantsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionParticipantsTable> {
  $$SessionParticipantsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get carName => $composableBuilder(
    column: $table.carName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapCount => $composableBuilder(
    column: $table.lapCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestLapMs => $composableBuilder(
    column: $table.bestLapMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get averageLapMs => $composableBuilder(
    column: $table.averageLapMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxSpeedKph => $composableBuilder(
    column: $table.maxSpeedKph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgSpeedKph => $composableBuilder(
    column: $table.avgSpeedKph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sector1Ms => $composableBuilder(
    column: $table.sector1Ms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sector2Ms => $composableBuilder(
    column: $table.sector2Ms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sector3Ms => $composableBuilder(
    column: $table.sector3Ms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPlayer => $composableBuilder(
    column: $table.isPlayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionParticipantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionParticipantsTable> {
  $$SessionParticipantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get carName =>
      $composableBuilder(column: $table.carName, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get lapCount =>
      $composableBuilder(column: $table.lapCount, builder: (column) => column);

  GeneratedColumn<int> get bestLapMs =>
      $composableBuilder(column: $table.bestLapMs, builder: (column) => column);

  GeneratedColumn<int> get averageLapMs => $composableBuilder(
    column: $table.averageLapMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxSpeedKph => $composableBuilder(
    column: $table.maxSpeedKph,
    builder: (column) => column,
  );

  GeneratedColumn<double> get avgSpeedKph => $composableBuilder(
    column: $table.avgSpeedKph,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sector1Ms =>
      $composableBuilder(column: $table.sector1Ms, builder: (column) => column);

  GeneratedColumn<int> get sector2Ms =>
      $composableBuilder(column: $table.sector2Ms, builder: (column) => column);

  GeneratedColumn<int> get sector3Ms =>
      $composableBuilder(column: $table.sector3Ms, builder: (column) => column);

  GeneratedColumn<bool> get isPlayer =>
      $composableBuilder(column: $table.isPlayer, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SessionParticipantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionParticipantsTable,
          SessionParticipantRow,
          $$SessionParticipantsTableFilterComposer,
          $$SessionParticipantsTableOrderingComposer,
          $$SessionParticipantsTableAnnotationComposer,
          $$SessionParticipantsTableCreateCompanionBuilder,
          $$SessionParticipantsTableUpdateCompanionBuilder,
          (
            SessionParticipantRow,
            BaseReferences<
              _$AppDatabase,
              $SessionParticipantsTable,
              SessionParticipantRow
            >,
          ),
          SessionParticipantRow,
          PrefetchHooks Function()
        > {
  $$SessionParticipantsTableTableManager(
    _$AppDatabase db,
    $SessionParticipantsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionParticipantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionParticipantsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SessionParticipantsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> carName = const Value.absent(),
                Value<int?> position = const Value.absent(),
                Value<int?> lapCount = const Value.absent(),
                Value<int?> bestLapMs = const Value.absent(),
                Value<int?> averageLapMs = const Value.absent(),
                Value<double?> maxSpeedKph = const Value.absent(),
                Value<double?> avgSpeedKph = const Value.absent(),
                Value<int?> sector1Ms = const Value.absent(),
                Value<int?> sector2Ms = const Value.absent(),
                Value<int?> sector3Ms = const Value.absent(),
                Value<bool> isPlayer = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionParticipantsCompanion(
                id: id,
                sessionId: sessionId,
                name: name,
                carName: carName,
                position: position,
                lapCount: lapCount,
                bestLapMs: bestLapMs,
                averageLapMs: averageLapMs,
                maxSpeedKph: maxSpeedKph,
                avgSpeedKph: avgSpeedKph,
                sector1Ms: sector1Ms,
                sector2Ms: sector2Ms,
                sector3Ms: sector3Ms,
                isPlayer: isPlayer,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String name,
                Value<String?> carName = const Value.absent(),
                Value<int?> position = const Value.absent(),
                Value<int?> lapCount = const Value.absent(),
                Value<int?> bestLapMs = const Value.absent(),
                Value<int?> averageLapMs = const Value.absent(),
                Value<double?> maxSpeedKph = const Value.absent(),
                Value<double?> avgSpeedKph = const Value.absent(),
                Value<int?> sector1Ms = const Value.absent(),
                Value<int?> sector2Ms = const Value.absent(),
                Value<int?> sector3Ms = const Value.absent(),
                Value<bool> isPlayer = const Value.absent(),
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SessionParticipantsCompanion.insert(
                id: id,
                sessionId: sessionId,
                name: name,
                carName: carName,
                position: position,
                lapCount: lapCount,
                bestLapMs: bestLapMs,
                averageLapMs: averageLapMs,
                maxSpeedKph: maxSpeedKph,
                avgSpeedKph: avgSpeedKph,
                sector1Ms: sector1Ms,
                sector2Ms: sector2Ms,
                sector3Ms: sector3Ms,
                isPlayer: isPlayer,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SessionParticipantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionParticipantsTable,
      SessionParticipantRow,
      $$SessionParticipantsTableFilterComposer,
      $$SessionParticipantsTableOrderingComposer,
      $$SessionParticipantsTableAnnotationComposer,
      $$SessionParticipantsTableCreateCompanionBuilder,
      $$SessionParticipantsTableUpdateCompanionBuilder,
      (
        SessionParticipantRow,
        BaseReferences<
          _$AppDatabase,
          $SessionParticipantsTable,
          SessionParticipantRow
        >,
      ),
      SessionParticipantRow,
      PrefetchHooks Function()
    >;
typedef $$LibraryTracksTableCreateCompanionBuilder =
    LibraryTracksCompanion Function({
      required String id,
      required String source,
      required String name,
      Value<String?> shortName,
      Value<String?> country,
      Value<String?> circuitType,
      Value<int?> lengthM,
      Value<String?> layoutUrl,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$LibraryTracksTableUpdateCompanionBuilder =
    LibraryTracksCompanion Function({
      Value<String> id,
      Value<String> source,
      Value<String> name,
      Value<String?> shortName,
      Value<String?> country,
      Value<String?> circuitType,
      Value<int?> lengthM,
      Value<String?> layoutUrl,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$LibraryTracksTableFilterComposer
    extends Composer<_$AppDatabase, $LibraryTracksTable> {
  $$LibraryTracksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortName => $composableBuilder(
    column: $table.shortName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get circuitType => $composableBuilder(
    column: $table.circuitType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lengthM => $composableBuilder(
    column: $table.lengthM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get layoutUrl => $composableBuilder(
    column: $table.layoutUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LibraryTracksTableOrderingComposer
    extends Composer<_$AppDatabase, $LibraryTracksTable> {
  $$LibraryTracksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortName => $composableBuilder(
    column: $table.shortName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get circuitType => $composableBuilder(
    column: $table.circuitType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lengthM => $composableBuilder(
    column: $table.lengthM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get layoutUrl => $composableBuilder(
    column: $table.layoutUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LibraryTracksTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibraryTracksTable> {
  $$LibraryTracksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get shortName =>
      $composableBuilder(column: $table.shortName, builder: (column) => column);

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get circuitType => $composableBuilder(
    column: $table.circuitType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lengthM =>
      $composableBuilder(column: $table.lengthM, builder: (column) => column);

  GeneratedColumn<String> get layoutUrl =>
      $composableBuilder(column: $table.layoutUrl, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LibraryTracksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibraryTracksTable,
          LibraryTrackRow,
          $$LibraryTracksTableFilterComposer,
          $$LibraryTracksTableOrderingComposer,
          $$LibraryTracksTableAnnotationComposer,
          $$LibraryTracksTableCreateCompanionBuilder,
          $$LibraryTracksTableUpdateCompanionBuilder,
          (
            LibraryTrackRow,
            BaseReferences<_$AppDatabase, $LibraryTracksTable, LibraryTrackRow>,
          ),
          LibraryTrackRow,
          PrefetchHooks Function()
        > {
  $$LibraryTracksTableTableManager(_$AppDatabase db, $LibraryTracksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibraryTracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibraryTracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibraryTracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> shortName = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> circuitType = const Value.absent(),
                Value<int?> lengthM = const Value.absent(),
                Value<String?> layoutUrl = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryTracksCompanion(
                id: id,
                source: source,
                name: name,
                shortName: shortName,
                country: country,
                circuitType: circuitType,
                lengthM: lengthM,
                layoutUrl: layoutUrl,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String source,
                required String name,
                Value<String?> shortName = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> circuitType = const Value.absent(),
                Value<int?> lengthM = const Value.absent(),
                Value<String?> layoutUrl = const Value.absent(),
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LibraryTracksCompanion.insert(
                id: id,
                source: source,
                name: name,
                shortName: shortName,
                country: country,
                circuitType: circuitType,
                lengthM: lengthM,
                layoutUrl: layoutUrl,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LibraryTracksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibraryTracksTable,
      LibraryTrackRow,
      $$LibraryTracksTableFilterComposer,
      $$LibraryTracksTableOrderingComposer,
      $$LibraryTracksTableAnnotationComposer,
      $$LibraryTracksTableCreateCompanionBuilder,
      $$LibraryTracksTableUpdateCompanionBuilder,
      (
        LibraryTrackRow,
        BaseReferences<_$AppDatabase, $LibraryTracksTable, LibraryTrackRow>,
      ),
      LibraryTrackRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder =
    SyncOutboxCompanion Function({
      required String id,
      required String entityType,
      required String entityId,
      required String operation,
      Value<String?> payload,
      required String createdAt,
      Value<int> retryCount,
      Value<int> rowid,
    });
typedef $$SyncOutboxTableUpdateCompanionBuilder =
    SyncOutboxCompanion Function({
      Value<String> id,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> operation,
      Value<String?> payload,
      Value<String> createdAt,
      Value<int> retryCount,
      Value<int> rowid,
    });

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTable,
          SyncOutboxRow,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (
            SyncOutboxRow,
            BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxRow>,
          ),
          SyncOutboxRow,
          PrefetchHooks Function()
        > {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String?> payload = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payload: payload,
                createdAt: createdAt,
                retryCount: retryCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entityType,
                required String entityId,
                required String operation,
                Value<String?> payload = const Value.absent(),
                required String createdAt,
                Value<int> retryCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payload: payload,
                createdAt: createdAt,
                retryCount: retryCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTable,
      SyncOutboxRow,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (
        SyncOutboxRow,
        BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxRow>,
      ),
      SyncOutboxRow,
      PrefetchHooks Function()
    >;
typedef $$LocalAccountsTableCreateCompanionBuilder =
    LocalAccountsCompanion Function({
      required String id,
      required String email,
      required String passwordHash,
      required String salt,
      Value<String?> displayName,
      required String createdAt,
      Value<String?> lastLoginAt,
      Value<int> rowid,
    });
typedef $$LocalAccountsTableUpdateCompanionBuilder =
    LocalAccountsCompanion Function({
      Value<String> id,
      Value<String> email,
      Value<String> passwordHash,
      Value<String> salt,
      Value<String?> displayName,
      Value<String> createdAt,
      Value<String?> lastLoginAt,
      Value<int> rowid,
    });

class $$LocalAccountsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalAccountsTable> {
  $$LocalAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get salt => $composableBuilder(
    column: $table.salt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastLoginAt => $composableBuilder(
    column: $table.lastLoginAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalAccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalAccountsTable> {
  $$LocalAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get salt => $composableBuilder(
    column: $table.salt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastLoginAt => $composableBuilder(
    column: $table.lastLoginAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalAccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalAccountsTable> {
  $$LocalAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get salt =>
      $composableBuilder(column: $table.salt, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get lastLoginAt => $composableBuilder(
    column: $table.lastLoginAt,
    builder: (column) => column,
  );
}

class $$LocalAccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalAccountsTable,
          LocalAccountRow,
          $$LocalAccountsTableFilterComposer,
          $$LocalAccountsTableOrderingComposer,
          $$LocalAccountsTableAnnotationComposer,
          $$LocalAccountsTableCreateCompanionBuilder,
          $$LocalAccountsTableUpdateCompanionBuilder,
          (
            LocalAccountRow,
            BaseReferences<_$AppDatabase, $LocalAccountsTable, LocalAccountRow>,
          ),
          LocalAccountRow,
          PrefetchHooks Function()
        > {
  $$LocalAccountsTableTableManager(_$AppDatabase db, $LocalAccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> passwordHash = const Value.absent(),
                Value<String> salt = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String?> lastLoginAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalAccountsCompanion(
                id: id,
                email: email,
                passwordHash: passwordHash,
                salt: salt,
                displayName: displayName,
                createdAt: createdAt,
                lastLoginAt: lastLoginAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String email,
                required String passwordHash,
                required String salt,
                Value<String?> displayName = const Value.absent(),
                required String createdAt,
                Value<String?> lastLoginAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalAccountsCompanion.insert(
                id: id,
                email: email,
                passwordHash: passwordHash,
                salt: salt,
                displayName: displayName,
                createdAt: createdAt,
                lastLoginAt: lastLoginAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalAccountsTable,
      LocalAccountRow,
      $$LocalAccountsTableFilterComposer,
      $$LocalAccountsTableOrderingComposer,
      $$LocalAccountsTableAnnotationComposer,
      $$LocalAccountsTableCreateCompanionBuilder,
      $$LocalAccountsTableUpdateCompanionBuilder,
      (
        LocalAccountRow,
        BaseReferences<_$AppDatabase, $LocalAccountsTable, LocalAccountRow>,
      ),
      LocalAccountRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$GameSessionsTableTableManager get gameSessions =>
      $$GameSessionsTableTableManager(_db, _db.gameSessions);
  $$GameLapsTableTableManager get gameLaps =>
      $$GameLapsTableTableManager(_db, _db.gameLaps);
  $$SessionParticipantsTableTableManager get sessionParticipants =>
      $$SessionParticipantsTableTableManager(_db, _db.sessionParticipants);
  $$LibraryTracksTableTableManager get libraryTracks =>
      $$LibraryTracksTableTableManager(_db, _db.libraryTracks);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$LocalAccountsTableTableManager get localAccounts =>
      $$LocalAccountsTableTableManager(_db, _db.localAccounts);
}
