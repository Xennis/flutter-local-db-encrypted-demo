import 'package:flutter_test/flutter_test.dart';
import 'package:local_db_encrypted/secure_app_prefs.dart';

void main() {
  group('SecureAppPrefs', () {
    test('.generateSecureKey()', () {
      final key1 = SecureAppPrefs.generateSecureKey();
      final key2 = SecureAppPrefs.generateSecureKey();

      expect(key1.length, 32, reason: 'Key 1 length should be 32');
      expect(key2.length, 32, reason: 'Key 2 length should be 32');
      expect(key1, isNot(key2), reason: 'Keys should not be equal');
    });
  });
}
