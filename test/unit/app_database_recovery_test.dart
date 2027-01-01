import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
// ignore: experimental_member_use, what a connection on its own isolate throws
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/app_database_recovery.dart';
import 'package:path/path.dart' as p;

// The settings database of a machine that lost pages of niman.db opened
// without a word and failed at the first query that reached one: the sync
// scheduler's, every minute, so the sync never ran. The open now checks the
// file and starts a new one when sqlite calls it unreadable.
void main() {
  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('niman_appdb_recovery_');
    addTearDown(() => dir.delete(recursive: true));
    file = File(p.join(dir.path, 'niman.db'));
  });

  Future<void> seed() async {
    final db = await openAppDatabaseRecovering(file);
    await db.customStatement(
      "INSERT INTO app_settings (id, library_path) VALUES (1, 'kept')",
    );
    await db.close();
  }

  List<File> asides() => dir
      .listSync()
      .whereType<File>()
      .where((f) => p.basename(f.path).contains('.corrupt-'))
      .toList();

  Future<String?> libraryPathOf(File f) async {
    final db = await openAppDatabaseRecovering(f);
    try {
      final rows = await db.select(db.appSettings).get();
      return rows.isEmpty ? null : rows.single.libraryPath;
    } finally {
      await db.close();
    }
  }

  test('a healthy file is opened as it is and nothing is set aside', () async {
    await seed();

    expect(await libraryPathOf(file), 'kept');
    expect(asides(), isEmpty);
  });

  // sqlite is synchronous: on the app's own isolate the sync's reads and
  // every queued hint held its frames. What fails there comes back as
  // drift's remote exception, which is how this can tell where it ran.
  test('sqlite runs on an isolate of its own', () async {
    final db = await openAppDatabaseRecovering(file);
    addTearDown(db.close);

    await expectLater(
      db.customSelect('SELECT nothing FROM nowhere').get(),
      throwsA(isA<DriftRemoteException>()),
    );
  });

  test('two opens of a file to upgrade wait for each other', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(
      () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
    );
    await seed();
    final old = await openAppDatabaseRecovering(file);
    // What the last migration adds, taken back.
    await old.customStatement('DROP TABLE sync_folders');
    await old.customStatement('PRAGMA user_version = 34');
    await old.close();

    final both = await Future.wait([
      openAppDatabaseRecovering(file),
      openAppDatabaseRecovering(file),
    ]);
    for (final db in both) {
      expect(await db.select(db.syncFolders).get(), isEmpty);
      await db.close();
    }
    expect(await libraryPathOf(file), 'kept');
    expect(asides(), isEmpty);
  });

  test('a file with zeroed pages is set aside and a new one started', () async {
    await seed();
    final bytes = await file.readAsBytes();
    // Everything after the first page, as the lost pages of the report.
    await file.writeAsBytes([
      ...bytes.sublist(0, 4096),
      ...List<int>.filled(bytes.length - 4096, 0),
    ]);

    final db = await openAppDatabaseRecovering(
      file,
      now: DateTime(2026, 10, 21, 12, 30, 5),
    );
    // The sync scheduler's own query.
    expect(await db.select(db.syncItems).get(), isEmpty);
    await db.close();

    final aside = asides();
    expect(aside, hasLength(1));
    expect(p.basename(aside.single.path), 'niman.db.corrupt-20261021-123005');
    expect(await aside.single.length(), bytes.length);
    expect(await libraryPathOf(file), isNull);
  });

  test('a file that is not a database is set aside', () async {
    await file.writeAsString('this is not a sqlite file, ' * 400);

    final db = await openAppDatabaseRecovering(file);
    expect(await db.select(db.appSettings).get(), isEmpty);
    await db.close();

    expect(asides(), hasLength(1));
  });

  // The sync's rows are not read at the open, so the app does not wait for
  // them: the check that runs later finds their damage.
  test('damage past the settings is set aside at the next open', () async {
    final db = await openAppDatabaseRecovering(file);
    await db.customStatement(
      "INSERT INTO app_settings (id, library_path) VALUES (1, 'kept')",
    );
    await db.customStatement(
      'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
      'WHERE i < 2000) INSERT INTO sync_folders '
      "(library_path, path, etag, listing) SELECT '/l', 'p' || i, 'e', "
      "'a listing long enough to fill pages' FROM n",
    );
    await db.close();
    await checkAppDatabase(file);
    expect(await libraryPathOf(file), 'kept');
    expect(asides(), isEmpty, reason: 'a sound file is left alone');

    final bytes = await file.readAsBytes();
    bytes.fillRange(bytes.length - 20 * 4096, bytes.length, 0);
    await file.writeAsBytes(bytes);
    expect(await libraryPathOf(file), 'kept');
    expect(asides(), isEmpty, reason: 'the settings themselves are readable');

    await checkAppDatabase(file);
    expect(await libraryPathOf(file), isNull);
    expect(asides(), hasLength(1));

    // The new file is not suspected of the old one's damage.
    await seed();
    expect(await libraryPathOf(file), 'kept');
    expect(asides(), hasLength(1));
  });
}
