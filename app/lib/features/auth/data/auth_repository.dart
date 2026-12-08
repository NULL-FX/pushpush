import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../domain/entities/auth_account.dart';

/// 本地账号读写。
class AuthRepository {
  AuthRepository(this._db);

  final AppDatabase _db;
  final Uuid _uuid = const Uuid();

  Future<LocalAccountRow?> byEmail(String email) {
    final normalized = email.trim().toLowerCase();
    return (_db.select(_db.localAccounts)..where((t) => t.email.equals(normalized))).getSingleOrNull();
  }

  Future<AuthAccount> create({
    required String email,
    required String passwordHash,
    required String salt,
    String? displayName,
  }) async {
    final normalized = email.trim().toLowerCase();
    final now = DateTime.now().toUtc().toIso8601String();
    final id = _uuid.v4();
    await _db.into(_db.localAccounts).insert(
          LocalAccountsCompanion.insert(
            id: id,
            email: normalized,
            passwordHash: passwordHash,
            salt: salt,
            displayName: Value(_trimToNull(displayName)),
            createdAt: now,
          ),
        );
    return AuthAccount(
      id: id,
      email: normalized,
      displayName: _trimToNull(displayName),
      createdAt: DateTime.parse(now),
    );
  }

  Future<void> touchLogin(String id) async {
    await (_db.update(_db.localAccounts)..where((t) => t.id.equals(id))).write(
      LocalAccountsCompanion(
        lastLoginAt: Value(DateTime.now().toUtc().toIso8601String()),
      ),
    );
  }

  static String? _trimToNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}
