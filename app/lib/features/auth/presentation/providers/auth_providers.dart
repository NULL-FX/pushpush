import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/providers.dart';
import '../../../../core/sync/sync_service.dart';
import '../../data/auth_repository.dart';
import '../../data/password_hasher.dart';
import '../../domain/entities/auth_account.dart';

enum AuthStatus { loading, signedOut, guest, signedIn }

class AuthState {
  const AuthState({this.status = AuthStatus.loading, this.account});

  final AuthStatus status;
  final AuthAccount? account;

  bool get loading => status == AuthStatus.loading;

  bool get signedIn => status == AuthStatus.signedIn || status == AuthStatus.guest;

  bool get isGuest => status == AuthStatus.guest;

  String get label => account?.label ?? (isGuest ? '离线访客' : '未登录');
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(databaseProvider));
});

final syncServiceProvider = Provider<SyncService>((ref) => const NoopSyncService());

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends Notifier<AuthState> {
  static const _emailKey = 'auth.email';

  @override
  AuthState build() {
    Future.microtask(_restore);
    return const AuthState();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString(_emailKey);
      if (email == null || email.isEmpty) {
        state = const AuthState(status: AuthStatus.signedOut);
        return;
      }
      final row = await ref.read(authRepositoryProvider).byEmail(email);
      if (row == null) {
        state = const AuthState(status: AuthStatus.signedOut);
        return;
      }
      state = AuthState(status: AuthStatus.signedIn, account: _toAccount(row));
    } catch (_) {
      state = const AuthState(status: AuthStatus.signedOut);
    }
  }

  /// 返回 null 表示成功，否则为错误提示。
  Future<String?> signIn({required String email, required String password}) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || password.isEmpty) return '请输入邮箱与密码';
    if (password.length > PasswordHasher.maxLength) {
      return '密码不能超过 ${PasswordHasher.maxLength} 位';
    }

    final repository = ref.read(authRepositoryProvider);
    final row = await repository.byEmail(normalized);
    if (row == null) return '该邮箱尚未注册，请先注册';

    // PBKDF2 放到后台 isolate 计算，再以恒定时间比较哈希。
    final hash = await PasswordHasher.hashAsync(password, row.salt);
    if (!PasswordHasher.secureEquals(hash, row.passwordHash)) {
      return '密码不正确';
    }

    await repository.touchLogin(row.id);
    await _persist(normalized);
    state = AuthState(status: AuthStatus.signedIn, account: _toAccount(row));
    return null;
  }

  /// 返回 null 表示成功，否则为错误提示。
  Future<String?> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (!_isEmail(normalized)) return '请输入有效的邮箱地址';
    if (password.length < 6) return '密码至少 6 位';
    if (password.length > PasswordHasher.maxLength) {
      return '密码不能超过 ${PasswordHasher.maxLength} 位';
    }

    final repository = ref.read(authRepositoryProvider);
    if (await repository.byEmail(normalized) != null) return '该邮箱已注册，请直接登录';

    final salt = PasswordHasher.newSalt();
    final hash = await PasswordHasher.hashAsync(password, salt);
    final account = await repository.create(
      email: normalized,
      passwordHash: hash,
      salt: salt,
      displayName: displayName,
    );

    await _persist(normalized);
    state = AuthState(status: AuthStatus.signedIn, account: account);
    return null;
  }

  void continueAsGuest() {
    state = const AuthState(status: AuthStatus.guest);
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    state = const AuthState(status: AuthStatus.signedOut);
  }

  Future<void> _persist(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emailKey, email);
  }

  static bool _isEmail(String value) {
    return RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(value);
  }

  static AuthAccount _toAccount(LocalAccountRow row) {
    return AuthAccount(
      id: row.id,
      email: row.email,
      displayName: row.displayName,
      createdAt: DateTime.tryParse(row.createdAt) ?? DateTime.now().toUtc(),
      lastLoginAt: row.lastLoginAt == null ? null : DateTime.tryParse(row.lastLoginAt!),
    );
  }
}
