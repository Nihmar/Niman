import 'package:drift/native.dart' show SqliteException;
// A connection on its own isolate reports what failed over there wrapped in
// DriftRemoteException; the sqlite error behind it is what tells a damaged
// file or a lock from the rest (#368).
// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;

/// The sqlite error behind [error], or null when it holds none.
///
/// A connection on an isolate of its own (`NativeDatabase.createInBackground`)
/// reports what failed over there as drift's remote exception, with the
/// sqlite error itself as its cause.
SqliteException? sqliteCauseOf(Object error) => switch (error) {
  final SqliteException sqlite => sqlite,
  final DriftRemoteException remote
      when remote.remoteCause is SqliteException =>
    remote.remoteCause as SqliteException,
  _ => null,
};

/// Whether [error] says the file is unreadable: sqlite's `SQLITE_CORRUPT`
/// and `SQLITE_NOTADB` (sqlite.org/rescode.html).
///
/// What a disk that ran out of room or a killed migration leaves behind, as
/// against a transient I/O error, which passes.
bool isDamagedFile(SqliteException error) =>
    error.resultCode == 11 || error.resultCode == 26;
