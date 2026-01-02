import 'dart:developer' show log;
import 'dart:io' show File, Directory;

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';
import 'package:path/path.dart' show join;
import 'package:sqlite3/sqlite3.dart';

import '../secure_app_prefs.dart';

part 'database.g.dart';

class Activity extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(max: 100)();
}

class ActivityContributions extends Table {
  IntColumn get rewardId => integer().references(Activity, #id, onDelete: KeyAction.cascade)();
  IntColumn get value => integer()();
}

@DriftDatabase(tables: [Activity, ActivityContributions])
class AppDatabase extends _$AppDatabase {
  // After generating code, this class needs to define a `schemaVersion` getter
  // and a constructor telling drift where the database should be stored.
  // These are described in the getting started guide: https://drift.simonbinder.eu/setup/
  AppDatabase() : super(_openDatabase());

  @override
  int get schemaVersion => 1;
}

// see https://github.com/simolus3/drift/blob/d421f9d36d18840d1a30ab474dc31bd3e34af94f/examples/encryption/lib/main.dart
QueryExecutor _openDatabase() {
  return LazyDatabase(() async {
    final String key = await SecureAppPrefs.getOrCreateDbKey();
    final Directory dbDirectory = await getApplicationDocumentsDirectory();
    final File dbFile = File(join(dbDirectory.path, 'app.db.enc'));

    return NativeDatabase.createInBackground(
      dbFile,
      isolateSetup: () async {
        open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
        // ..overrideFor(OperatingSystem.linux, () => DynamicLibrary.open('libsqlcipher.so'))
        // ..overrideFor(OperatingSystem.windows, () => DynamicLibrary.open('sqlcipher.dll'));
      },
      setup: (Database db) {
        // Check that we're actually running with SQLCipher by quering the cipher_version pragma.
        final ResultSet result = db.select('pragma cipher_version');
        if (result.isEmpty) {
          throw UnsupportedError('This database needs to run with SQLCipher, but that library is not available!');
        }

        // Then, apply the key to encrypt the database. Unfortunately, this pragma doesn't seem to support prepared
        // statements so we inline the key.
        final String escapedKey = key.replaceAll("'", "''");
        db.execute("pragma key = '$escapedKey'");

        // Test that the key is correct by selecting from a table
        try {
          db.execute('select count(*) from sqlite_master');
        } catch (e) {
          log("Failed to decrypt database: $e");
          throw Exception('Database decryption failed: $e');
        }
      },
    );
  });
}
