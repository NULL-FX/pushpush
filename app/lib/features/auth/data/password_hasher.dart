import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// PBKDF2-HMAC-SHA256 密码哈希。
///
/// 迭代次数较高，注册/登录时通过 [hashAsync] 放到后台 isolate 计算，
/// 避免阻塞 UI。
class PasswordHasher {
  const PasswordHasher._();

  static const int iterations = 100000;
  static const int keyLength = 32;

  /// 密码最大长度：限制 PBKDF2 输入规模，避免超长字符串拖慢登录/注册。
  static const int maxLength = 128;

  /// 生成 16 字节随机盐（base64）。
  static String newSalt() {
    final random = Random.secure();
    final bytes = Uint8List.fromList(List<int>.generate(16, (_) => random.nextInt(256)));
    return base64Encode(bytes);
  }

  static Future<String> hashAsync(String password, String salt) {
    return Isolate.run(() => hash(password, salt));
  }

  static String hash(String password, String salt) {
    final derived = _pbkdf2(
      password: utf8.encode(password),
      salt: base64Decode(salt),
    );
    return base64Encode(derived);
  }

  static bool matches(String password, String salt, String expectedHash) {
    return secureEquals(hash(password, salt), expectedHash);
  }

  /// 恒定时间字符串比较，供异步哈希结果复用。
  static bool secureEquals(String a, String b) => _constantTimeEquals(a, b);

  /// 恒定时间比较，避免按字节提前返回泄露哈希前缀信息。
  static bool _constantTimeEquals(String a, String b) {
    final left = utf8.encode(a);
    final right = utf8.encode(b);
    var diff = left.length ^ right.length;
    final length = left.length < right.length ? left.length : right.length;
    for (var index = 0; index < length; index++) {
      diff |= left[index] ^ right[index];
    }
    return diff == 0;
  }

  static Uint8List _pbkdf2({required List<int> password, required List<int> salt}) {
    final hmac = Hmac(sha256, password);
    final blocks = (keyLength / 32).ceil();
    final output = <int>[];

    for (var block = 1; block <= blocks; block++) {
      final blockIndex = <int>[
        (block >> 24) & 0xff,
        (block >> 16) & 0xff,
        (block >> 8) & 0xff,
        block & 0xff,
      ];
      var u = hmac.convert([...salt, ...blockIndex]).bytes;
      final t = List<int>.from(u);
      for (var round = 1; round < iterations; round++) {
        u = hmac.convert(u).bytes;
        for (var index = 0; index < t.length; index++) {
          t[index] ^= u[index];
        }
      }
      output.addAll(t);
    }
    return Uint8List.fromList(output.sublist(0, keyLength));
  }
}
