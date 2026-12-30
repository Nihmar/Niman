import 'dart:convert';

import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:niman/src/sync/server/server_file.dart';
import 'package:sqlite3/sqlite3.dart';

/// What a device remembers of a space between one run and the next: the list
/// of its files, and the last commit seen. All of it comes from the server
/// and can be asked again; only the last commit's hash cannot, and it is what
/// tells that the server went back in time.
final class ServerIndex {
  /// The index in the file at [path], or in memory.
  new(String? path)
    : _db = path == null ? sqlite3.openInMemory() : sqlite3.open(path) {
    void setup(Database db) =>
        db.execute('PRAGMA journal_mode = WAL; PRAGMA synchronous = NORMAL;');
    (path == null ? setup : databaseSetup(path, setup))(_db);
    if (_db.userVersion != _version) {
      _db
        ..execute(
          'DROP TABLE IF EXISTS state; DROP TABLE IF EXISTS heads; '
          'CREATE TABLE state(key TEXT PRIMARY KEY, value) WITHOUT ROWID; '
          'CREATE TABLE heads(id TEXT PRIMARY KEY, seq INTEGER NOT NULL, '
          'personal INTEGER NOT NULL, content TEXT NOT NULL, proof TEXT) '
          'WITHOUT ROWID;',
        )
        ..userVersion = _version;
    }
  }

  /// Raised when the tables change: they are then made and filled again.
  static const _version = 1;

  final Database _db;

  /// The last commit seen and its hash; null before the first list.
  ({int seq, String hash})? get last {
    final rows = _db.select("SELECT value FROM state WHERE key = 'last'");
    if (rows.isEmpty) return null;
    final [seq, hash] = (rows.first['value'] as String).split(' ');
    return (seq: int.parse(seq), hash: hash);
  }

  /// Every file.
  Iterable<ServerHead> heads() sync* {
    for (final row in _db.select('SELECT * FROM heads')) {
      yield ServerHead(
        id: row['id'] as String,
        seq: row['seq'] as int,
        personal: row['personal'] == 1,
        content: ServerContent.fromJson(
          jsonDecode(row['content'] as String) as Map<String, Object?>,
        ),
        proof: switch (row['proof']) {
          final String proof => ServerProof.decode(proof),
          _ => null,
        },
      );
    }
  }

  /// Records the files of [changes], null for one that is gone, as of the
  /// commit [last]; with [all] there are no others.
  void write(
    Map<String, ServerHead?> changes, {
    ({int seq, String hash})? last,
    bool all = false,
  }) {
    _db.execute('BEGIN');
    try {
      if (all) _db.execute('DELETE FROM heads');
      final put = _db.prepare(
        'INSERT OR REPLACE INTO heads VALUES(?, ?, ?, ?, ?)',
      );
      final drop = _db.prepare('DELETE FROM heads WHERE id = ?');
      try {
        changes.forEach((id, head) {
          if (head == null) {
            drop.execute([id]);
          } else {
            put.execute([
              id,
              head.seq,
              if (head.personal) 1 else 0,
              jsonEncode(head.content.toJson()),
              head.proof?.encode(),
            ]);
          }
        });
      } finally {
        put.close();
        drop.close();
      }
      if (last != null) {
        _db.execute("INSERT OR REPLACE INTO state VALUES('last', ?)", [
          '${last.seq} ${last.hash}',
        ]);
      }
      _db.execute('COMMIT');
    } on Object {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  /// Closes the file.
  void close() => _db.close();
}
