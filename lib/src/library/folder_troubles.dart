import 'dart:io';

import 'package:niman/src/core/run_apart.dart';
import 'package:path/path.dart' as p;

/// What keeps a folder a setting names from being used.
enum FolderTrouble {
  /// A file has the folder's name, or that of a folder above it.
  isFile,

  /// The folder is there and cannot be listed.
  unreadable,
}

/// Which of [folders], relative to [root], are in trouble. One that is not
/// there yet is not: it is created the first time something goes in it.
Future<Map<String, FolderTrouble>> folderTroubles(
  String root,
  Iterable<String> folders,
) {
  final asked = {...folders};
  return runApart(() async {
    final troubles = <String, FolderTrouble>{};
    for (final folder in asked) {
      final trouble = await _troubleOf(root, folder);
      if (trouble != null) troubles[folder] = trouble;
    }
    return troubles;
  });
}

Future<FolderTrouble?> _troubleOf(String root, String folder) async {
  var path = root;
  for (final name in p.posix.split(folder)) {
    path = p.join(path, name);
    final type = await FileSystemEntity.type(path);
    if (type == FileSystemEntityType.notFound) return null;
    if (type != FileSystemEntityType.directory) return FolderTrouble.isFile;
  }
  try {
    await Directory(path).list().isEmpty;
    return null;
  } on FileSystemException {
    return FolderTrouble.unreadable;
  }
}
