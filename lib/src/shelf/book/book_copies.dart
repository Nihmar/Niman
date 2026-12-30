/// Copies of the library's books put somewhere else.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/core/run_apart.dart';
import 'package:path/path.dart' as p;

/// The largest book that goes through the system's save dialog. Every
/// platform's dialog takes the bytes themselves rather than a file, so the
/// whole book is in memory while it is up, on a phone several times over; a
/// larger one is copied into a folder instead, a piece at a time.
int get largestThroughDialog =>
    (Platform.isAndroid || Platform.isIOS ? 64 : 512) * 1024 * 1024;

/// The bytes of the file at [path] (absolute), or null when it holds more
/// than [atMost]. Read on an isolate.
Future<Uint8List?> bytesToSave(String path, {required int atMost}) =>
    runApart(() {
      final file = File(path);
      return file.lengthSync() > atMost ? null : file.readAsBytesSync();
    });

/// Copies the files at [paths] (absolute) into [folder], on an isolate; for
/// each, in order, where its copy is, or null when it could not be made.
///
/// Nothing in [folder] is written over: a copy whose name is taken gets a
/// number, as a new note's does (`Dune_1.epub`).
Future<List<String?>> copyBooksInto(List<String> paths, String folder) =>
    runApart(() => [for (final path in paths) _copyInto(path, folder)]);

String? _copyInto(String path, String folder) {
  File? copy;
  try {
    final source = File(path);
    // Before a name is taken for it: a file that is gone leaves nothing.
    if (!source.existsSync()) return null;
    copy = _claim(folder, p.basename(path));
    source.copySync(copy.path);
    return copy.path;
  } on FileSystemException {
    try {
      copy?.deleteSync();
    } on FileSystemException {
      // What is left of it stays, empty or in part.
    }
    return null;
  }
}

/// An empty file in [folder] called [name], or [name] with the first free
/// number: made, not only looked for, so that a file that comes meanwhile is
/// not written over.
File _claim(String folder, String name) {
  final base = p.basenameWithoutExtension(name);
  final extension = p.extension(name);
  for (var i = 0; ; i++) {
    final file = File(p.join(folder, i == 0 ? name : '${base}_$i$extension'));
    if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
        FileSystemEntityType.notFound) {
      continue;
    }
    try {
      file.createSync(exclusive: true);
      return file;
    } on PathExistsException {
      continue;
    }
  }
}
