import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/features/auth/data/password_hasher.dart';

void main() {
  test('生成的盐为 16 字节 base64', () {
    final salt = PasswordHasher.newSalt();
    expect(base64Decode(salt).length, 16);
    expect(PasswordHasher.newSalt(), isNot(salt));
  });

  test('同盐同密码哈希一致，不同盐结果不同', () {
    final salt = PasswordHasher.newSalt();
    final other = PasswordHasher.newSalt();
    final hash = PasswordHasher.hash('s3cret-pass', salt);

    expect(PasswordHasher.hash('s3cret-pass', salt), hash);
    expect(PasswordHasher.hash('s3cret-pass', other), isNot(hash));
    expect(hash, isNot('s3cret-pass'));
  });

  test('密码校验', () {
    final salt = PasswordHasher.newSalt();
    final hash = PasswordHasher.hash('s3cret-pass', salt);

    expect(PasswordHasher.matches('s3cret-pass', salt, hash), isTrue);
    expect(PasswordHasher.matches('s3cret-pas', salt, hash), isFalse);
    expect(PasswordHasher.matches('', salt, hash), isFalse);
  });
}
