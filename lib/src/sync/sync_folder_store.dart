/// Where a full sync keeps what it listed of each remote folder (#1492):
/// `sync_folders`, one row per folder (`sync_folder_memory.dart` says what
/// the rows are for).
library;

import 'package:drift/drift.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:path/path.dart' as p;

/// The remembered folders of the destinations in [_db].
final class SyncFolderStore {
  /// A store over [_db].
  const new(this._db);

  final AppDatabase _db;

  /// The ETag kept for each folder of the library at [libraryPath], by
  /// path, without the listings.
  Future<Map<String, String>> etags(String libraryPath) async {
    final rows =
        await (_db.selectOnly(_db.syncFolders)
              ..addColumns([_db.syncFolders.path, _db.syncFolders.etag])
              ..where(
                _db.syncFolders.libraryPath.equals(p.normalize(libraryPath)),
              ))
            .get();
    return {
      for (final row in rows)
        row.read(_db.syncFolders.path)!: row.read(_db.syncFolders.etag)!,
    };
  }

  /// The listing kept for the folder at [path], or null.
  Future<String?> listing(String libraryPath, String path) async {
    final row =
        await (_db.select(_db.syncFolders)..where(
              (t) =>
                  t.libraryPath.equals(p.normalize(libraryPath)) &
                  t.path.equals(path),
            ))
            .getSingleOrNull();
    return row?.listing;
  }

  /// Writes [upserts], and drops every folder of the library not in [keep]:
  /// one transaction, so what is kept is always one walk's.
  Future<void> replace(
    String libraryPath, {
    required Map<String, ({String etag, String listing})> upserts,
    required Set<String> keep,
  }) {
    final root = p.normalize(libraryPath);
    return _db.transaction(() async {
      final known = await etags(root);
      for (final entry in upserts.entries) {
        await _db
            .into(_db.syncFolders)
            .insertOnConflictUpdate(
              SyncFoldersCompanion.insert(
                libraryPath: root,
                path: entry.key,
                etag: entry.value.etag,
                listing: entry.value.listing,
              ),
            );
      }
      for (final path in known.keys) {
        if (keep.contains(path) || upserts.containsKey(path)) continue;
        await (_db.delete(
          _db.syncFolders,
        )..where((t) => t.libraryPath.equals(root) & t.path.equals(path))).go();
      }
    });
  }

  /// Forgets every folder of the library at [libraryPath].
  Future<void> clear(String libraryPath) => (_db.delete(
    _db.syncFolders,
  )..where((t) => t.libraryPath.equals(p.normalize(libraryPath)))).go();
}
