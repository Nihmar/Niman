/// The walk that counts a folder's notes (#1548); it blocks, so it runs only
/// inside `countNotesOnDisk`'s `Isolate.run`.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

/// The count of `countNotesOnDisk`, on the isolate that calls it.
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
