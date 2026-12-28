import 'dart:io';

import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/history/note_history.dart';
import 'package:niman/src/library/file_changed_on_disk.dart';
import 'package:niman/src/library/note_op_seams.dart';
import 'package:niman/src/library/trash_erase_blocking.dart';
import 'package:niman/src/library/trash_manifest.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/whiteboard/whiteboard_merges.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:path/path.dart' as p;

/// One item in `.trash/`, mapped back to its library-relative origin.
final class TrashItem {
  /// Creates a trash listing entry.
  const new({
    required this.name,
    required this.originalPath,
    required this.deletedAt,
  });

  /// Name inside `.trash/` (timestamped when a collision was resolved).
  final String name;

  /// Library-relative path before the delete.
  final String originalPath;

  /// When the item was deleted.
  final DateTime deletedAt;
}

/// The library's `.trash/`: deletes, restores and empties it, and keeps
/// the manifest that maps each item back to where it came from.
///
/// Deletes move into `.trash/` while the trash toggle is on; with it off
/// they hard-delete. Every operation runs in the op chain [serialize]
/// hands it, and reports what it changed to [hint].
final class NoteTrash {
  /// Creates the trash of the library at [root].
  new({
    required this.root,
    required this.indexer,
    required this.history,
    required this.config,
    required this.serialize,
    required this.hint,
    required this.find,
  });

  /// The name of the trash manifest inside `.trash/`.
  static const String manifestFileName = TrashManifest.fileName;

  /// Absolute path of the library root.
  final String root;

  /// The shared indexer; every change to the trash goes through it.
  final Indexer indexer;

  /// The library's `.history/`, dropped with an item deleted for good.
  final NoteHistory history;

  /// The library settings, holding the trash toggle.
  final LibraryConfigRepo config;

  /// The op chain of the library's operations.
  final Serializer serialize;

  /// Where the trash reports the paths it changed.
  final SyncHintSink hint;

  /// The indexed row at a path; throws when there is none.
  final Future<Note> Function(String path) find;

  /// The absolute path for library-relative [rel] ('' = root).
  String _abs(String rel) => p.join(root, rel);

  late final TrashManifest _manifest = TrashManifest(root);

  /// How many items go in one step of [deleteAll]: enough that the manifest
  /// and the index are written few times, few enough that a save or a rename
  /// waiting its turn gets it soon.
  static const _batch = 200;

  /// Deletes [path]: into `.trash/` when the trash toggle is on, hard
  /// delete otherwise.
  Future<void> delete(String path) async =>
      _throwFirst(await deleteAll([path]));

  /// [delete] for each of [paths], none of them under another: the disk, the
  /// manifest and the index are gone through once for many of them, not once
  /// each. One that will not go does not stop the others: answers what stopped
  /// it, by path. One that is gone already, index and disk, is as asked.
  Future<Map<String, Object>> deleteAll(List<String> paths) async {
    final failed = <String, Object>{};
    for (var at = 0; at < paths.length; at += _batch) {
      final batch = paths.skip(at).take(_batch).toList();
      await serialize(() => _deleteBatch(batch, failed));
    }
    return failed;
  }

  Future<void> _deleteBatch(
    List<String> paths,
    Map<String, Object> failed,
  ) async {
    final rows = <TrashItemRef>[];
    for (final path in paths) {
      try {
        rows.add((path: path, isDir: (await find(path)).isDir));
      } on Object catch (error) {
        if (await FileSystemEntity.type(_abs(path)) !=
            FileSystemEntityType.notFound) {
          failed[path] = error;
        }
      }
    }
    if (rows.isEmpty) return;
    try {
      final trash = (await config.config).trashEnabled;
      final stopped = trash
          ? (await _manifest.take([for (final row in rows) row.path])).failed
          : await eraseItems(root, rows);
      failed.addAll(stopped);
      final gone = [
        for (final row in rows)
          if (!stopped.containsKey(row.path)) row,
      ];
      if (gone.isEmpty) return;
      // No trash to come back from: the history goes with the note.
      if (!trash) await history.deletedAll(gone);
      if (gone.any((row) => row.isDir || isWhiteboardPath(row.path))) {
        WhiteboardMerges.clean();
      }
      for (final row in gone) {
        hint(row.path, SyncOpKind.deleted);
      }
      await indexer.applyEvents(root, [for (final row in gone) _abs(row.path)]);
    } on Object catch (error) {
      for (final row in rows) {
        failed[row.path] ??= error;
      }
    }
  }

  static void _throwFirst(Map<String, Object> failed) {
    if (failed.isEmpty) return;
    Error.throwWithStackTrace(failed.values.first, StackTrace.current);
  }

  /// Puts [bytes] in the place of the file at [path]: the file as it was goes
  /// to the trash under its own name (a copy of it, so restoring brings it
  /// back to [path], not to a second file) while the trash toggle is on, and
  /// the new bytes are written in place, whole or not at all. The sync sees
  /// one file changed.
  Future<void> replaceFile(String path, List<int> bytes) =>
      _replace(path, (abs) => writeFileAtomically(File(abs), bytes));

  /// [replaceFile], with the new file already written: [temp] is the whole
  /// of it, in the same folder as the file at [path] (or as the file a link
  /// there points to), and takes its place by a flush and a rename. The temp
  /// is the caller's to delete when this throws.
  ///
  /// When [unchanged] is given, the file at [path] must still be the one it
  /// stamped when the operation gets to run, after the ones queued before
  /// it, right before the copy to the trash, or [FileChangedOnDisk] is
  /// thrown and nothing is touched.
  Future<FileReplacement> replaceFileWith(
    String path,
    File temp, {
    DiskStamp? unchanged,
  }) =>
      _replace(path, (abs) => publishTempFile(temp, abs), unchanged: unchanged);

  Future<FileReplacement> _replace(
    String path,
    Future<DiskStamp?> Function(String abs) write, {
    DiskStamp? unchanged,
  }) {
    return serialize(() async {
      final row = await find(path);
      if (row.isDir) {
        throw ArgumentError('replaceFile was given a folder: "$path"');
      }
      final abs = _abs(path);
      if (unchanged != null && !await unchanged.matchesAsync(abs)) {
        throw FileChangedOnDisk(abs);
      }
      final trashAbs = (await config.config).trashEnabled
          ? await moveIntoTrash(path, copy: true)
          : null;
      final stamp = await write(abs);
      hint(path, SyncOpKind.changed);
      await indexer.applyEvents(root, [abs, ?trashAbs]);
      return (trashed: trashAbs != null, stamp: stamp);
    });
  }

  /// Moves [path] into `.trash/` under a collision-safe name and records
  /// it in the manifest; returns the absolute trash path. The history
  /// stays at [path] (a restore brings it back); a [copy] leaves the file
  /// where it is (#1480).
  ///
  /// Not serialized itself: the caller runs it inside the op chain.
  Future<String> moveIntoTrash(String path, {bool copy = false}) async {
    final taken = await takeIntoTrash([path], copy: copy);
    _throwFirst(taken.failed);
    return _abs('.trash/${taken.names[path]}');
  }

  /// [moveIntoTrash] for many paths at once ([TrashManifest.take]).
  Future<TrashTaken> takeIntoTrash(List<String> paths, {bool copy = false}) =>
      _manifest.take(paths, copy: copy);

  /// Lists the managed trash items (manifest-backed), in deletion order.
  Future<List<TrashItem>> items() {
    return serialize(() async {
      final (:manifest, :held) = await _manifest.state();
      return [
        for (final entry in manifest.entries)
          if (held.containsKey(entry.key))
            TrashItem(
              name: entry.key,
              originalPath: entry.value.originalPath,
              deletedAt: entry.value.deletedAt,
            ),
      ];
    });
  }

  /// Restores the trash item [trashName] to its original parent when that
  /// folder still exists, otherwise to the library root.
  ///
  /// The item comes back under its original name (uniquified only on a
  /// real collision), which is taken from the manifest's `originalPath` —
  /// never from the name inside `.trash/`, which carries a collision
  /// timestamp and would survive the restore.
  Future<Note> restore(String trashName) async {
    final restored = <String, String>{};
    _throwFirst(await _restoreAll([trashName], restored));
    return await find(restored[trashName]!);
  }

  /// [restore] for each of [trashNames], the disk, the manifest and the index
  /// gone through once for many of them: answers what stopped the ones still
  /// in the trash, by name.
  Future<Map<String, Object>> restoreAll(List<String> trashNames) =>
      _restoreAll(trashNames, {});

  /// [restoreAll], with where each one is now put in [restored].
  Future<Map<String, Object>> _restoreAll(
    List<String> trashNames,
    Map<String, String> restored,
  ) async {
    final failed = <String, Object>{};
    for (var at = 0; at < trashNames.length; at += _batch) {
      final batch = trashNames.skip(at).take(_batch).toList();
      await serialize(() async {
        final (:back, failed: stopped) = await _manifest.putBack(batch);
        failed.addAll(stopped);
        for (final MapEntry(key: name, value: item) in back.entries) {
          restored[name] = item.to;
          hint(item.to, SyncOpKind.changed);
          // The history stayed at the original path while the item was in the
          // trash; it follows only when the item came back somewhere else.
          await history.moved(item.from, item.to, isDir: item.isDir);
        }
        await indexer.applyEvents(root, [
          for (final item in back.values) _abs(item.to),
        ]);
      });
    }
    return failed;
  }

  /// Permanently deletes the trash item [trashName] (no restore possible).
  Future<void> deletePermanently(String trashName) async =>
      _throwFirst(await deleteAllPermanently([trashName]));

  /// [deletePermanently] for each of [trashNames], in one go: answers what
  /// stopped the ones that did not go, by name.
  Future<Map<String, Object>> deleteAllPermanently(List<String> trashNames) {
    return serialize(() async {
      final (:manifest, :held) = await _manifest.state();
      final managed = trashNames.where(manifest.containsKey).toSet();
      return {
        for (final name in trashNames)
          if (!managed.contains(name))
            name: StateError('Not a managed trash item: "$name"'),
        ...await _eraseTrashed(managed, manifest, held),
      };
    });
  }

  /// Deletes every entry in `.trash/`, not just the items Niman put
  /// there: the trash screen promises to empty the folder, and that
  /// includes anything a user moved into it by hand. Ends with an empty
  /// manifest.
  Future<void> empty() {
    return serialize(() async {
      final (:manifest, :held) = await _manifest.state();
      _throwFirst(
        await _eraseTrashed({...held.keys, ...manifest.keys}, manifest, held),
      );
    });
  }

  /// Deletes the items [names] of the trash for good, with the history each
  /// left where it was — unless a note lives there again, whose history it now
  /// is. Answers what stopped the ones still there, by name.
  Future<Map<String, Object>> _eraseTrashed(
    Set<String> names,
    Map<String, TrashEntry> manifest,
    Map<String, bool> held,
  ) async {
    final trash = _abs('.trash');
    final items = [
      for (final name in names)
        if (held[name] case final isDir?) (path: name, isDir: isDir),
    ];
    final failed = await eraseItems(trash, items);
    final gone = names.difference(failed.keys.toSet());
    await _manifest.remove(gone);
    final origins = [
      for (final name in gone)
        if (manifest[name] case final entry?)
          (path: entry.originalPath, isDir: held[name] ?? false),
    ];
    final root = this.root;
    await history.deletedAll(await absentItems(root, origins));
    return failed;
  }
}
