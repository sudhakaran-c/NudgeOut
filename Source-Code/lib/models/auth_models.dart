import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

const int kDefaultPasswordIterations = 50000;
const int kDerivedKeyLength = 32;

class StoredCredential {
  const StoredCredential({
    required this.username,
    required this.salt,
    required this.passwordHash,
    required this.iterations,
  });

  final String username;
  final String salt;
  final String passwordHash;
  final int iterations;

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'salt': salt,
      'passwordHash': passwordHash,
      'iterations': iterations,
    };
  }

  factory StoredCredential.fromJson(Map<String, dynamic> json) {
    final username = json['username'];
    final salt = json['salt'];
    final passwordHash = json['passwordHash'];
    final iterations = json['iterations'];
    if (username is! String ||
        salt is! String ||
        passwordHash is! String ||
        iterations is! int ||
        username.isEmpty ||
        salt.isEmpty ||
        passwordHash.isEmpty ||
        iterations < 1) {
      throw const FormatException('Invalid stored credential');
    }
    return StoredCredential(
      username: username,
      salt: salt,
      passwordHash: passwordHash,
      iterations: iterations,
    );
  }
}

class PasswordHasher {
  const PasswordHasher._();

  static String generateSalt([Random? random]) {
    final rng = random ?? Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64Encode(bytes);
  }

  static String deriveHash({
    required String password,
    required String salt,
    required int iterations,
  }) {
    if (iterations < 1) {
      throw ArgumentError.value(iterations, 'iterations', 'Must be positive');
    }
    final derived = _pbkdf2(
      utf8.encode(password),
      base64Decode(salt),
      iterations,
      kDerivedKeyLength,
    );
    return base64Encode(derived);
  }

  static bool verify({
    required String password,
    required String salt,
    required String expectedHash,
    required int iterations,
  }) {
    try {
      final computed = base64Decode(
        deriveHash(password: password, salt: salt, iterations: iterations),
      );
      final expected = base64Decode(expectedHash);
      return _constantTimeEquals(computed, expected);
    } catch (_) {
      return false;
    }
  }

  static List<int> _pbkdf2(
    List<int> password,
    List<int> salt,
    int iterations,
    int keyLength,
  ) {
    final hmac = Hmac(sha256, password);
    final output = <int>[];
    var blockIndex = 1;

    while (output.length < keyLength) {
      final block = <int>[
        ...salt,
        (blockIndex >> 24) & 0xff,
        (blockIndex >> 16) & 0xff,
        (blockIndex >> 8) & 0xff,
        blockIndex & 0xff,
      ];
      var u = hmac.convert(block).bytes;
      final t = List<int>.from(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      output.addAll(t);
      blockIndex++;
    }

    return output.sublist(0, keyLength);
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) {
      return false;
    }
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }
}
