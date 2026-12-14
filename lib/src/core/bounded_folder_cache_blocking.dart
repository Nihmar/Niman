/// The walks of a bounded cache's folder, for an isolate of their own
/// (#1521, #1526).
library;

import 'dart:io';

import 'package:niman/src/core/files.dart';
import 'package:path/path.dart' as p;

/// What the cache's folder at [path] holds, in bytes.
int folderSize(String path) {
  var total = 0;
  for (final file in _files(path)) {
    total += file.lengthSync();
  }
  return total;
}

/// Deletes the least recently used files of [path] until at most [goal]
/// bytes are held; answers what is left.
int trimFolder(String path, int goal) {
  final files = _files(path)
    ..sort((a, b) => a.statSync().modified.compareTo(b.statSync().modified));
  var total = 0;
  for (final file in files) {
    total += file.lengthSync();
  }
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
}

/// The files of [path]: but for the temp files of a write in
/// flight, which are dropped once stale (a crash left them).
List<File> _files(String path) {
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

/// The names of the files of [path] that start with [prefix].
List<String> namesWithPrefix(String path, String prefix) => [
  for (final file in _files(path))
    if (p.basename(file.path).startsWith(prefix)) p.basename(file.path),
];

/// Deletes the files of [path] whose name starts with [prefix]; answers how
/// many bytes that freed.
int removePrefixed(String path, String prefix) {
  var freed = 0;
  for (final file in _files(path)) {
    if (!p.basename(file.path).startsWith(prefix)) continue;
    final size = file.lengthSync();
    try {
      file.deleteSync();
      freed += size;
    } on FileSystemException {
      // Held by a reader, or already gone: it ages out with the rest.
    }
  }
  return freed;
}
