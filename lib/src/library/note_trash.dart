import 'dart:io';

import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/history/note_history.dart';
import 'package:niman/src/library/file_changed_on_disk.dart';
import 'package:niman/src/library/note_op_seams.dart';
import 'package:niman/src/library/trash_manifest.dart';
import 'package:niman/src/sync/sync_store.dart';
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

  /// Deletes [path]: into `.trash/` when the trash toggle is on, hard
  /// delete otherwise.
  Future<void> delete(String path) {
    return serialize(() async {
      final row = await find(path);
      final oldAbs = _abs(path);
      final trash = (await config.config).trashEnabled;
      String? trashAbs;
      if (trash) {
        trashAbs = await moveIntoTrash(path, isDir: row.isDir);
      } else {
        if (row.isDir) {
          await Directory(oldAbs).delete(recursive: true);
        } else {
          await File(oldAbs).delete();
        }
        // No trash to come back from: the history goes with the note.
        await history.deleted(path, isDir: row.isDir);
      }
      hint(path, SyncOpKind.deleted);
      final events = <String>[oldAbs];
      if (trashAbs != null) events.add(trashAbs);
      await indexer.applyEvents(root, events);
    });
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
          ? await moveIntoTrash(path, isDir: false, copy: true)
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
  Future<String> moveIntoTrash(
    String path, {
    required bool isDir,
    bool copy = false,
  }) async {
    final trashDir = Directory(_abs('.trash'));
    await trashDir.create(recursive: true);
    final name = p.basename(path);
    String target;
    if (isDir) {
      target = await trashDirName(trashDir, name);
    } else {
      final parts = splitFileName(name);
      target = await trashFileName(trashDir, parts.base, parts.ext);
    }
    final trashAbs = _abs('.trash/$target');
    if (isDir) {
      await Directory(_abs(path)).rename(trashAbs);
    } else if (copy) {
      await File(_abs(path)).copy(trashAbs);
    } else {
      await File(_abs(path)).rename(trashAbs);
    }
    await _manifest.add(target, path);
    return trashAbs;
  }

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
  Future<Note> restore(String trashName) {
    return serialize(() async {
      final entry = (await _manifest.state()).manifest[trashName];
      if (entry == null) {
        throw StateError('Not a managed trash item: "$trashName"');
      }
      final trashAbs = _abs('.trash/$trashName');
      final isDir = await FileSystemEntity.isDirectory(trashAbs);
      final originalName = p.basename(entry.originalPath);
      final originalParent = parentOf(entry.originalPath);
      final originalDir = Directory(_abs(originalParent));
      final restoreParent = await originalDir.exists() ? originalParent : '';
      final parentDirObj = Directory(_abs(restoreParent));
      String target;
      if (isDir) {
        target = await uniqueFolderName(parentDirObj, originalName);
      } else {
        final parts = splitFileName(originalName);
        target = await uniqueFileName(parentDirObj, parts.base, parts.ext);
      }
      final newRel = resolvePath(restoreParent, target);
      if (isDir) {
        await Directory(trashAbs).rename(_abs(newRel));
      } else {
        await File(trashAbs).rename(_abs(newRel));
      }
      await _manifest.remove([trashName]);
      hint(newRel, SyncOpKind.changed);
      // The history stayed at the original path while the item was in the
      // trash; it follows only when the item came back somewhere else.
      await history.moved(entry.originalPath, newRel, isDir: isDir);
      await indexer.applyEvents(root, [trashAbs, _abs(newRel)]);
      return await find(newRel);
    });
  }

  /// Permanently deletes the trash item [trashName] (no restore possible).
  Future<void> deletePermanently(String trashName) {
    return serialize(() async {
      final entry = (await _manifest.state()).manifest[trashName];
      if (entry == null) {
        throw StateError('Not a managed trash item: "$trashName"');
      }
      final trashAbs = _abs('.trash/$trashName');
      final isDir = await FileSystemEntity.isDirectory(trashAbs);
      if (isDir) {
        await Directory(trashAbs).delete(recursive: true);
      } else if (await File(trashAbs).exists()) {
        await File(trashAbs).delete();
      }
      await _manifest.remove([trashName]);
      await _dropTrashedHistory(entry.originalPath, isDir: isDir);
    });
  }

  /// Deletes every entry in `.trash/`, not just the items Niman put
  /// there: the trash screen promises to empty the folder, and that
  /// includes anything a user moved into it by hand. Ends with an empty
  /// manifest.
  Future<void> empty() {
    return serialize(() async {
      final (:manifest, :held) = await _manifest.state();
      // Read before the items go: the manifest is what knows where each
      // one came from, and so whose history is now orphaned.
      final origins = [
        for (final entry in manifest.entries)
          (entry.value.originalPath, held[entry.key] ?? false),
      ];
      for (final MapEntry(key: name, value: isDir) in held.entries) {
        final abs = _abs('.trash/$name');
        if (isDir) {
          await Directory(abs).delete(recursive: true);
        } else {
          await File(abs).delete();
        }
      }
      await _manifest.remove(manifest.keys);
      for (final (originalPath, isDir) in origins) {
        await _dropTrashedHistory(originalPath, isDir: isDir);
      }
    });
  }

  /// Removes the history a permanently deleted trash item left at
  /// [originalPath] — unless a note lives there again, whose history it
  /// now is.
  Future<void> _dropTrashedHistory(
    String originalPath, {
    required bool isDir,
  }) async {
    final abs = _abs(originalPath);
    if (await FileSystemEntity.type(abs) != FileSystemEntityType.notFound) {
      return;
    }
    await history.deleted(originalPath, isDir: isDir);
  }
}
