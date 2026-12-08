// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'garage_dao.dart';

// ignore_for_file: type=lint
mixin _$GarageDaoMixin on DatabaseAccessor<AppDatabase> {
  $GameSessionsTable get gameSessions => attachedDatabase.gameSessions;
  $GameLapsTable get gameLaps => attachedDatabase.gameLaps;
  $SessionParticipantsTable get sessionParticipants =>
      attachedDatabase.sessionParticipants;
  GarageDaoManager get managers => GarageDaoManager(this);
}

class GarageDaoManager {
  final _$GarageDaoMixin _db;
  GarageDaoManager(this._db);
  $$GameSessionsTableTableManager get gameSessions =>
      $$GameSessionsTableTableManager(_db.attachedDatabase, _db.gameSessions);
  $$GameLapsTableTableManager get gameLaps =>
      $$GameLapsTableTableManager(_db.attachedDatabase, _db.gameLaps);
  $$SessionParticipantsTableTableManager get sessionParticipants =>
      $$SessionParticipantsTableTableManager(
        _db.attachedDatabase,
        _db.sessionParticipants,
      );
}
