import 'dart:convert';
import 'dart:math' show Random;
import 'dart:typed_data' show Uint8List;

import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureAppPrefs {
  static const String _dbKey = 'db-key';

  static final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static final Random _secureRandom = Random.secure();

  static final SecureAppPrefs _instance = SecureAppPrefs._internal();

  factory SecureAppPrefs() => _instance;

  SecureAppPrefs._internal();

  /// Returns the existing key or generates a new one if it doesn't exist.
  static Future<String> getOrCreateDbKey() async {
    final String? existingKey = await _secureStorage.read(key: _dbKey);
    if (existingKey != null) {
      return existingKey;
    }

    // create
    final Uint8List rawBytes = generateSecureKey();
    final String newKey = base64.encode(rawBytes);
    await _secureStorage.write(key: _dbKey, value: newKey);

    return newKey;
  }

  @visibleForTesting
  static Uint8List generateSecureKey() => _generateSecureRandomBytes(32);

  static Uint8List _generateSecureRandomBytes(int bytes) {
    final Uint8List buffer = Uint8List(bytes);
    for (int i = 0; i < bytes; i++) {
      buffer[i] = _secureRandom.nextInt(256);
    }
    return buffer;
  }
}
