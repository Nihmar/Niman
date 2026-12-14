/// What the index remembers of the languages its stems were made with
/// (#1508).
///
/// A note's stems depend on the languages in effect when it was read, and the
/// stem table is contentless: a stem cannot be changed without reading the
/// note again. So the index records which set of stemmers (`stemSignature`)
/// every note was stemmed with, and a pass that makes them again records where
/// it is, so that an interrupted pass resumes at the next open and is never
/// taken for a finished one.
///
/// Three values in a small table of the index file, made with it:
/// `stems_done`, the signature every row was written with — present only when
/// no pass is under way; `stems_pending`, the signature a pass is making them
/// with; and `stems_cursor`, the last note id the pass has finished.
///
/// Not a drift table: a schema bump is a wipe, and the state goes with the
/// rows it describes.
library;

import 'package:drift/drift.dart';

/// The table's name.
const String indexStateTable = 'index_state';

/// The statement that makes the table.
const String createIndexState =
    'CREATE TABLE IF NOT EXISTS $indexStateTable '
    '(key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL)';

const String _done = 'stems_done';
const String _pending = 'stems_pending';
const String _cursor = 'stems_cursor';

/// The state of the stems, over the index [_db].
final class StemState {
  /// Reads and writes the state in [_db].
  const new(this._db);

  final DatabaseConnectionUser _db;

  Future<String?> _get(String key) async {
    final rows = await _db
        .customSelect(
          'SELECT value FROM $indexStateTable WHERE key = ?',
          variables: [Variable<String>(key)],
        )
        .get();
    return rows.isEmpty ? null : rows.single.read<String>('value');
  }

  Future<void> _set(String key, String? value) => _db.customStatement(
    value == null
        ? 'DELETE FROM $indexStateTable WHERE key = ?'
        : 'INSERT OR REPLACE INTO $indexStateTable (value, key) VALUES (?, ?)',
    [?value, key],
  );

  /// The signature every row was stemmed with, or null while a pass is under
  /// way or before anything was written.
  Future<String?> get done => _get(_done);

  /// The signature a pass is making the rows with, or null when none is.
  Future<String?> get pending => _get(_pending);

  /// The last note id the pass under way has finished: the pass goes up the
  /// ids, so every note up to it has the pending signature.
  Future<int> get cursor async => int.tryParse(await _get(_cursor) ?? '') ?? 0;

  /// The pass under way as one reading: the signature it is making and its
  /// cursor, null when none is.
  Future<({String signature, int cursor})?> get pass async {
    final signature = await pending;
    return signature == null
        ? null
        : (signature: signature, cursor: await cursor);
  }

  /// Records that the notes are to be stemmed with [signature], and answers
  /// whether a pass is owed.
  ///
  /// Nothing is owed when every row already has it, and none when the index
  /// holds no note yet (a first index writes every row with the signature in
  /// effect, so there is nothing to remake). Otherwise a pass is pending: a
  /// new one starts at the first note, and one for the same signature that was
  /// interrupted goes on from its cursor. All of it in one transaction: a
  /// process killed between two of its writes would leave a new signature with
  /// the cursor of the old pass.
  Future<bool> arm(String signature) => _db.transaction(() async {
    final pending = await this.pending;
    if (pending == null) {
      final done = await this.done;
      if (done == signature) return false;
      if (done == null && !await _hasContent()) {
        await _set(_done, signature);
        return false;
      }
    }
    if (pending != signature) {
      await _set(_done, null);
      await _set(_pending, signature);
      await _set(_cursor, '0');
    }
    return true;
  });

  /// Records that the pass made every row with the signature it was pending.
  Future<void> finish() => _db.transaction(() async {
    final pending = await this.pending;
    if (pending == null) return;
    await _set(_done, pending);
    await _set(_pending, null);
    await _set(_cursor, null);
  });

  /// Records that the pass has finished the notes up to [id].
  Future<void> advance(int id) => _set(_cursor, '$id');

  /// Records that the note [id] was written with a signature other than the
  /// one now in effect — a read that began before the languages changed — so
  /// that a pass makes it again.
  Future<void> stale(int id, String signature) => _db.transaction(() async {
    final pending = await this.pending;
    if (pending == signature) {
      final cursor = await this.cursor;
      if (id <= cursor) await _set(_cursor, '${id - 1}');
      return;
    }
    await _set(_done, null);
    await _set(_pending, signature);
    await _set(_cursor, '${id - 1}');
  });

  Future<bool> _hasContent() async =>
      (await _db.customSelect('SELECT 1 FROM notes_fts LIMIT 1').get())
          .isNotEmpty;
}
