/// How many notes folders hold (#1548), counted off the UI isolate.
library;

import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

/// How many Markdown notes the library-relative [folders] hold under the
/// library at [root] — '' being the whole library — at any depth.
///
/// Counted as the conversion walks: nothing whose name starts with a dot,
/// no link followed. It reads the disk on an isolate, so a library of a
/// million notes does not hold the UI; a folder that is gone holds none.
Future<int> countNotesOnDisk(String root, List<String> folders) =>
    Isolate.run(() => countNotesSync(root, folders));

/// [countNotesOnDisk], on the isolate that calls it.
int countNotesSync(String root, List<String> folders) {
  var count = 0;
  final pending = <String>[
    for (final folder in folders)
      if (folder.isEmpty) root else p.joinAll([root, ...folder.split('/')]),
  ];
  while (pending.isNotEmpty) {
    final List<FileSystemEntity> entries;
    try {
      entries = Directory(pending.removeLast()).listSync(followLinks: false);
    } on FileSystemException {
      continue;
    }
    for (final entry in entries) {
      final name = p.basename(entry.path);
      if (name.startsWith('.')) continue;
      if (entry is Directory) {
        pending.add(entry.path);
      } else if (entry is File && p.extension(name).toLowerCase() == '.md') {
        count++;
      }
    }
  }
  return count;
}
