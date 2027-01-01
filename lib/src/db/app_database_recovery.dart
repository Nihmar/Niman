import 'dart:io';

import 'package:drift/native.dart';
import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/sqlite_cause.dart';
import 'package:sqlite3/sqlite3.dart' show OpenMode, sqlite3;

const AppLogger _log = AppLogger(name: 'appdb');

/// Opens the app settings database at [file], on drift's background isolate,
/// setting a damaged file aside and starting a fresh one when sqlite reports
/// it unreadable.
///
/// Off the UI isolate like the index: sqlite is synchronous, and the sync's
/// tables are here. Reading the 12,800 agreed rows of a real library held a
/// phone's frames for 146 ms at each run, and every queued hint was a commit
/// between two keystrokes (2026-12-24).
///
/// Unlike the library index, the settings database holds what disk cannot
/// give back (the libraries, the sync destinations and their state), so the
/// damaged file is renamed to `<name>.corrupt-<stamp>` rather than deleted:
/// whatever can still be read from it is not lost to the retry. Without
/// this a file with a few zeroed pages opened without a word and failed at
/// the first query that reached one — every minute, from the sync
/// scheduler, and the sync never ran.
///
/// The first query reads the app's settings, and runs the migration, so a
/// file neither can read is caught here. The whole of it is not read: a
/// `quick_check` goes through every page, the sync's rows among them, and a
/// phone that had the app closed waited 256 to 480 ms for it before its first
/// setting (2027-01-01). [checkAppDatabase] does that once the app is up, and
/// what it finds damaged is checked here at the next open. Only sqlite's
/// `SQLITE_CORRUPT` and `SQLITE_NOTADB` count as damage; any other failure
/// (a lock, a full disk) is not a reason to discard settings and is
/// rethrown.
Future<AppDatabase> openAppDatabaseRecovering(
  File file, {
  DateTime? now,
}) async {
  final clock = Stopwatch()..start();
  final mark = _markOf(file);
  final suspect = await mark.exists();
  final db = _open(file);
  try {
    await (suspect ? _verify(db) : db.select(db.appSettings).get());
    if (suspect) await mark.delete();
    _log.debug('settings database open in ${clock.elapsedMilliseconds} ms');
    return db;
  } on Object catch (error) {
    await _closeQuietly(db);
    final cause = sqliteCauseOf(error);
    if (cause == null || !isDamagedFile(cause)) rethrow;
    _log.warning('settings database ${file.path} is damaged: $cause');
    final aside = await _setAside(file, now ?? DateTime.now());
    if (suspect) await mark.delete();
    _log.warning('settings database set aside as $aside; starting a new one');
  }
  final fresh = _open(file);
  try {
    await _verify(fresh);
    return fresh;
  } on Object {
    await _closeQuietly(fresh);
    rethrow;
  }
}

/// Reads the whole settings database at [file] for damage, on an isolate and
/// a connection of its own: the app goes on reading and writing meanwhile.
///
/// A damaged file is marked, and the next [openAppDatabaseRecovering] sets it
/// aside: this run has it open.
Future<void> checkAppDatabase(File file) async {
  final path = file.path;
  try {
    final damage = await IsolateGauge.run(
      () => _damageOf(path),
      'settings database check',
    );
    if (damage == null) return;
    _log.warning(
      'settings database $path is damaged: $damage; '
      'set aside at the next start',
    );
    await _markOf(file).writeAsString('');
  } on Object catch (error) {
    _log.warning('settings database not checked ($error)');
  }
}

/// What is wrong with the database at [path], or null when it is sound.
String? _damageOf(String path) {
  final db = sqlite3.open(path, mode: OpenMode.readOnly);
  try {
    db.execute('PRAGMA busy_timeout = 5000');
    final verdict = db.select('PRAGMA quick_check(1)').single.values.first;
    return verdict == 'ok' ? null : '$verdict';
  } on SqliteException catch (error) {
    if (!isDamagedFile(error)) rethrow;
    return '$error';
  } finally {
    db.close();
  }
}

/// The file that says the last check found [file] damaged.
File _markOf(File file) => File('${file.path}.damaged');

AppDatabase _open(File file) => AppDatabase(
  NativeDatabase.createInBackground(file, setup: appDatabaseSetup),
);

/// Fails with the sqlite error when the file is damaged.
///
/// `quick_check` answers with rows of problems, or the single row `ok`;
/// damage deep enough to stop the check itself arrives as an exception.
Future<void> _verify(AppDatabase db) async {
  final rows = await db.customSelect('PRAGMA quick_check(1)').get();
  final verdict = rows.single.read<String>('quick_check');
  if (verdict != 'ok') {
    throw SqliteException(
      extendedResultCode: 11,
      message: 'quick_check: $verdict',
    );
  }
}

Future<void> _closeQuietly(AppDatabase db) async {
  try {
    await db.close();
  } on Object catch (error) {
    _log.debug('damaged settings connection not closed cleanly ($error)');
  }
}

/// Renames the file and its WAL sidecars to `.corrupt-<stamp>`, and returns
/// the new name of the file itself.
Future<String> _setAside(File file, DateTime now) async {
  final stamp = _stamp(now);
  final aside = '${file.path}.corrupt-$stamp';
  for (final sidecar in const ['', '-wal', '-shm']) {
    final part = File('${file.path}$sidecar');
    if (await part.exists()) {
      await part.rename('$aside$sidecar');
    }
  }
  return aside;
}

String _stamp(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}${two(t.month)}${two(t.day)}-'
      '${two(t.hour)}${two(t.minute)}${two(t.second)}';
}
