/// 本地账号实体。
class AuthAccount {
  const AuthAccount({
    required this.id,
    required this.email,
    required this.createdAt,
    this.displayName,
    this.lastLoginAt,
  });

  final String id;
  final String email;
  final String? displayName;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  String get label {
    final name = displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return email.split('@').first;
  }
}
