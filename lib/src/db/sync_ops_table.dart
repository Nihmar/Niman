/// The queue of a library's sync, a table of `AppDatabase`.
library;

import 'package:drift/drift.dart';

/// A hint that something happened to a path since the last sync
/// (docs/records/sync.md, "Queue and triggers"): a persisted, coalescing
/// queue that survives restarts and carries the retry backoff.
class SyncOps extends Table {
  /// Row id.
  IntColumn get id => integer().autoIncrement()();

  /// Absolute, normalized library root.
  TextColumn get libraryPath => text().named('library_path')();

  /// Library-relative, `/`-separated path (a file, or a folder for a
  /// folder move or delete).
  TextColumn get path => text()();

  /// `changed`, `deleted` or `moved` (`SyncOpKind`).
  TextColumn get kind => text()();

  /// Where a `moved` path came from.
  TextColumn get fromPath => text().named('from_path').nullable()();

  /// Failed runs so far.
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  /// Not retried before this time, ms; 0 = due now.
  IntColumn get nextAttemptAtMs =>
      integer().named('next_attempt_at_ms').withDefault(const Constant(0))();

  /// The last failure, short; never a secret.
  TextColumn get lastError => text().named('last_error').nullable()();

  /// When the hint was last written, ms. Strictly increases on every
  /// rewrite, so a sync that finishes an older hint can tell it was
  /// replaced meanwhile and leave the new one alone.
  IntColumn get createdAtMs => integer().named('created_at_ms')();

  @override
  List<Set<Column>> get uniqueKeys => [
    {libraryPath, path},
  ];
}
