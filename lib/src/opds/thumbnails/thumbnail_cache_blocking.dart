/// The walks of the thumbnails' folder, for an isolate of their own (#1521).
library;

import 'dart:io';

import 'package:niman/src/core/files.dart';
import 'package:path/path.dart' as p;

/// What the thumbnails' folder at [path] holds, in bytes.
int thumbnailsSize(String path) {
  var total = 0;
  for (final file in _files(path)) {
    total += file.lengthSync();
  }
  return total;
}

/// Deletes the least recently used files of [path] until at most [goal]
/// bytes are held; answers what is left.
int trimThumbnails(String path, int goal) {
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

/// The thumbnails of [path]: its files, but for the temp files of a write in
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
