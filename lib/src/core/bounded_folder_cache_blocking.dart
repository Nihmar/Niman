/// The walks of a bounded cache's folder, for an isolate of their own
/// (#1521, #1526).
library;

import 'dart:io';

import 'package:niman/src/core/files.dart';
import 'package:path/path.dart' as p;

/// A file of the cache as one look at it found it.
typedef _Held = ({File file, String name, int size, DateTime modified});

/// What the cache's folder at [path] holds, in bytes.
int folderSize(String path) =>
    _files(path).fold(0, (total, held) => total + held.size);

/// Deletes the least recently used files of [path] until at most [goal]
/// bytes are held; answers what is left.
int trimFolder(String path, int goal) {
  final files = _files(path)..sort((a, b) => a.modified.compareTo(b.modified));
  var total = files.fold(0, (total, held) => total + held.size);
  for (final held in files) {
    if (total <= goal) break;
    if (_delete(held.file)) total -= held.size;
  }
  return total;
}

/// The files of [path]: but for the temp files of a write in
/// flight, which are dropped once stale (a crash left them).
///
/// The folder changes while it is walked: a page is dropped with its account,
/// the cache is emptied, another comic writes. A file that went after it was
/// listed is not there, and neither is a folder that did.
List<_Held> _files(String path) {
  final List<FileSystemEntity> entries;
  try {
    entries = Directory(path).listSync(followLinks: false);
  } on PathNotFoundException {
    return [];
  }
  final files = <_Held>[];
  for (final entry in entries) {
    if (entry is! File) continue;
    final stat = entry.statSync();
    if (stat.type == FileSystemEntityType.notFound) continue;
    final name = p.basename(entry.path);
    if (isTempFileName(name)) {
      final age = DateTime.now().difference(stat.modified);
      if (age > staleTempMinimumAge) _delete(entry);
      continue;
    }
    files.add((
      file: entry,
      name: name,
      size: stat.size,
      modified: stat.modified,
    ));
  }
  return files;
}

/// Deletes [file]; false when a reader holds it, which leaves it for the next
/// time. One already gone takes no room either.
bool _delete(File file) {
  try {
    file.deleteSync();
    return true;
  } on PathNotFoundException {
    return true;
  } on FileSystemException {
    return false;
  }
}

/// The names of the files of [path] that start with [prefix].
List<String> namesWithPrefix(String path, String prefix) => [
  for (final held in _files(path))
    if (held.name.startsWith(prefix)) held.name,
];

/// Deletes the files of [path] whose name starts with [prefix]; answers how
/// many bytes that freed.
int removePrefixed(String path, String prefix) {
  var freed = 0;
  for (final held in _files(path)) {
    if (held.name.startsWith(prefix) && _delete(held.file)) freed += held.size;
  }
  return freed;
}
