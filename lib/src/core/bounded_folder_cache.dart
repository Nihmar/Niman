/// A bounded cache of files in a folder of the device (#1521, #1526): what
/// the catalog thumbnails and the pages of a comic read online are kept in.
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/core/bounded_folder_cache_blocking.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:path/path.dart' as p;

/// Files kept in a folder of the device, outside any library and never
/// synced, one file per key: the caller names them, by what it keeps in them.
///
/// The folder is bounded: when what it holds passes [maxBytes], the files
/// least recently used go until it is down to [trimmedTo] of that. A file's
/// modification time is when it was last used: a write sets it, and a read
/// renews it when it is older than [renewAfter], so a file looked at every
/// day is never the one dropped, and a read is not a write each time.
///
/// Files are written to a hidden name and renamed in, so a reader never sees
/// half a file; the work that walks the folder runs on a background isolate.
final class BoundedFolderCache {
  /// A cache in [directory], bounded to [maxBytes]; [name] is what its log
  /// lines are called.
  new(
    this.directory, {
    this.maxBytes = defaultMaxBytes,
    this.name = 'folder-cache',
  }) : _log = AppLogger(name: name);

  /// 64 MiB: a few thousand thumbnails.
  static const int defaultMaxBytes = 64 * 1024 * 1024;

  /// The share of [maxBytes] a trim leaves.
  static const double trimmedTo = 0.8;

  /// How old a file's stamp is before a read renews it.
  static const Duration renewAfter = Duration(hours: 1);

  /// The folder.
  final Directory directory;

  /// What the folder may hold.
  final int maxBytes;

  /// What the log lines are called.
  final String name;

  int? _bytes;
  Future<void> _queue = Future<void>.value();

  final AppLogger _log;

  /// The file kept for [key], or null when there is none or it cannot be
  /// read.
  Future<Uint8List?> read(String key) async {
    final file = File(p.join(directory.path, key));
    try {
      final stat = await file.stat();
      if (stat.type != FileSystemEntityType.file) return null;
      final bytes = await file.readAsBytes();
      if (DateTime.now().difference(stat.modified) > renewAfter) {
        await _renew(file);
      }
      return bytes;
    } on FileSystemException {
      return null;
    }
  }

  static Future<void> _renew(File file) async {
    try {
      await file.setLastModified(DateTime.now());
    } on FileSystemException {
      // The file was read all the same; it only ages sooner.
    }
  }

  /// Keeps [bytes] for [key], and trims the folder when it has grown past
  /// its bound. A failure to write is logged and costs only the cache.
  Future<void> write(String key, Uint8List bytes) {
    final job = _queue.then((_) => _write(key, bytes));
    _queue = job.catchError((Object _) {});
    return job;
  }

  Future<void> _write(String key, Uint8List bytes) async {
    try {
      await directory.create(recursive: true);
      var held = _bytes ?? await _size(directory.path);
      final target = File(p.join(directory.path, key));
      if (await target.exists()) held -= await target.length();
      await writeFileAtomically(target, bytes);
      held += bytes.length;
      _bytes = held;
      if (held > maxBytes) _bytes = await _trim(directory.path, maxBytes);
    } on FileSystemException catch (error) {
      _bytes = null;
      _log.warning('could not keep a file: ${error.message}');
    }
  }

  /// Empties the folder.
  Future<void> clear() {
    final job = _queue.then((_) async {
      _bytes = 0;
      try {
        if (await directory.exists()) await directory.delete(recursive: true);
      } on FileSystemException catch (error) {
        _bytes = null;
        _log.warning('could not clear the cache: ${error.message}');
      }
    });
    _queue = job.catchError((Object _) {});
    return job;
  }

  /// Deletes the files whose key starts with [prefix]: what one owner of the
  /// folder's files kept, when that is no longer good.
  Future<void> removeWithPrefix(String prefix) {
    final path = directory.path;
    final job = _queue.then((_) async {
      try {
        final held = await _removePrefixed(path, prefix);
        final known = _bytes;
        if (known != null) _bytes = known - held;
      } on FileSystemException catch (error) {
        _bytes = null;
        _log.warning('could not drop files: ${error.message}');
      }
    });
    _queue = job.catchError((Object _) {});
    return job;
  }

  /// The keys of the files that start with [prefix], read from the folder on a
  /// background isolate.
  Future<List<String>> keysWithPrefix(String prefix) =>
      _keysWithPrefix(directory.path, prefix);

  static Future<List<String>> _keysWithPrefix(String path, String prefix) =>
      runApart(() => namesWithPrefix(path, prefix));

  static Future<int> _removePrefixed(String path, String prefix) =>
      runApart(() => removePrefixed(path, prefix));

  /// What the folder holds, in bytes, counted afresh.
  Future<int> size() => _size(directory.path);

  static Future<int> _size(String path) => runApart(() => folderSize(path));

  /// Deletes the least recently used files until at most [trimmedTo] of
  /// [limit] is held; answers what is left.
  static Future<int> _trim(String path, int limit) {
    final goal = (limit * trimmedTo).floor();
    return runApart(() => trimFolder(path, goal));
  }
}
