import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

/// Utility for generating random salts and hashing/verifying passwords with SHA-256.
class PasswordHasher {
  PasswordHasher._();

  static final Random _secureRandom = Random.secure();

  /// Generates a 16-byte cryptographically random salt encoded as hex.
  static String generateSalt() {
    final bytes = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Hashes [password] combined with [salt] using SHA-256.
  static String hash(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }

  /// Returns true if [password] + [salt] matches [expectedHash].
  static bool verify(String password, String salt, String expectedHash) {
    if (salt.isEmpty || expectedHash.isEmpty) return false;
    return hash(password, salt) == expectedHash;
  }
}
