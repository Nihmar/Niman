/// The device's cache of catalog thumbnails (#1521).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:path/path.dart' as p;

/// Thumbnails kept in a folder of the device, outside any library and never
/// synced, one file per address, named by the SHA-256 of the address.
///
/// The folder is bounded: when what it holds passes [maxBytes], the files
/// least recently used go until it is down to [trimmedTo] of that. A file's
/// modification time is when it was last used: a write sets it, and a read
/// renews it when it is older than [renewAfter], so a thumbnail looked at
/// every day is never the one dropped, and a read is not a write each time.
///
/// Files are written to a hidden name and renamed in, so a reader never sees
/// half an image; the work that walks the folder runs on a background
/// isolate.
final class ThumbnailCache {
  /// A cache in [directory], bounded to [maxBytes].
  new(this.directory, {this.maxBytes = defaultMaxBytes});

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

  int? _bytes;
  Future<void> _queue = Future<void>.value();

  static const AppLogger _log = AppLogger(name: 'opds-thumbnails');

  /// The name a thumbnail of [url] is kept under.
  static String keyOf(Uri url) =>
      sha256.convert(utf8.encode(url.toString())).toString();

  /// The thumbnail kept for [key], or null when there is none or it cannot be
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
      // The image was read all the same; it only ages sooner.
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
      _log.warning('could not keep a thumbnail: ${error.message}');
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
        _log.warning('could not clear the thumbnails: ${error.message}');
      }
    });
    _queue = job.catchError((Object _) {});
    return job;
  }

  /// What the folder holds, in bytes, counted afresh.
  Future<int> size() => _size(directory.path);

  static Future<int> _size(String path) => Isolate.run(() {
    var total = 0;
    for (final file in _files(path)) {
      total += file.lengthSync();
    }
    return total;
  });

  /// Deletes the least recently used files until at most [trimmedTo] of
  /// [limit] is held; answers what is left.
  static Future<int> _trim(String path, int limit) => Isolate.run(() {
    final files = _files(path)
      ..sort((a, b) => a.statSync().modified.compareTo(b.statSync().modified));
    var total = 0;
    for (final file in files) {
      total += file.lengthSync();
    }
    final goal = (limit * trimmedTo).floor();
    for (final file in files) {
      if (total <= goal) break;
      final size = file.lengthSync();
      try {
        file.deleteSync();
        total -= size;
      } on FileSystemException {
        // Held by a reader, or already gone: not counted as freed.
      }
    }
    return total;
  });

  /// The thumbnails of [path]: its files, but for the temp files of a write
  /// in flight, which are dropped once stale (a crash left them).
  static List<File> _files(String path) {
    final folder = Directory(path);
    if (!folder.existsSync()) return [];
    final files = <File>[];
    for (final entry in folder.listSync(followLinks: false)) {
      if (entry is! File) continue;
      if (isTempFileName(p.basename(entry.path))) {
        final age = DateTime.now().difference(entry.statSync().modified);
        if (age > staleTempMinimumAge) {
          try {
            entry.deleteSync();
          } on FileSystemException {
            // Held, or gone: left for the next time.
          }
        }
        continue;
      }
      files.add(entry);
    }
    return files;
  }
}
