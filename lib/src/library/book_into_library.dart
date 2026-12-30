/// A book or a comic brought into the library from outside it (#281, #1420):
/// copied, under the name it has, into a folder of the library.
///
/// Unlike a picture (`attachment_store.dart`), a book keeps its name: it is
/// a file to read and to find in the tree, not one a note's link points
/// at by its content. A name another file holds is made free as the library
/// does everywhere (`Dune_1.epub`), unless one of those is the same book, byte
/// for byte, which is used as it is. The copy is written under a hidden name
/// and renamed in, so the watcher and a sync see one complete file.
library;

import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:niman/src/comic/comic_files.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/library/note_writer.dart' show swapFileIn;
import 'package:path/path.dart' as p;

/// The file name a book is given in the library: the name it came with when
/// it has one (a share's own, whatever its copy in the cache is called),
/// else its file's, ending in `.epub`, or in the comic archive's own
/// extension, lower-cased (`.cbz`, `.cbr`, `.cb7`, `.cbt`): a comic is read by
/// its content, but the library finds it by its extension.
String bookFileName(String source, String? name) {
  final named = name == null || name.trim().isEmpty ? source : name;
  final shown = p.basename(named.replaceAll(r'\', '/'));
  final extension = _extensionOf(shown);
  final stem = shown.toLowerCase().endsWith(extension)
      ? shown.substring(0, shown.length - extension.length)
      : shown;
  return '${sanitizeName(stem, fallback: 'Book')}$extension';
}

/// The extension [name] is kept under: a comic's own, else `.epub`.
String _extensionOf(String name) {
  final extension = p.extension(name).toLowerCase();
  return comicExtensions.contains(extension) ? extension : '.epub';
}

/// Where a book went in the library: its library-relative path,
/// slash-separated, and whether the file was already there, the same book, so
/// that nothing was copied.
typedef BookAdded = ({String path, bool reused});

/// Copies the book at [source], an absolute path, into [folder]
/// (library-relative, '' for the top) of the library at [libraryRoot], called
/// [fileName] ([bookFileName]) or the first free name after it.
///
/// Done on a background isolate; the folder is made when it is not there. A
/// failure (no space, a folder that cannot be written) is thrown, and nothing
/// is left behind.
Future<BookAdded> addBookToLibrary({
  required String libraryRoot,
  required String folder,
  required String source,
  required String fileName,
}) => runApart(() => _add(libraryRoot, folder, source, fileName));

Future<BookAdded> _add(
  String libraryRoot,
  String folder,
  String source,
  String fileName,
) async {
  final directory = Directory(
    folder.isEmpty
        ? libraryRoot
        : p.joinAll([libraryRoot, ...folder.split('/')]),
  );
  await directory.create(recursive: true);
  String placed(String name) => folder.isEmpty ? name : '$folder/$name';
  final held = await _heldCopy(directory, fileName, File(source));
  if (held != null) return (path: placed(held), reused: true);
  final stem = p.basenameWithoutExtension(fileName);
  final extension = p.extension(fileName);
  final name = await uniqueFileName(directory, stem, extension);
  final target = File(p.join(directory.path, name));
  final temp = atomicTempPath(target, DateTime.now().microsecondsSinceEpoch);
  try {
    await File(source).copy(temp.path);
  } on Object {
    try {
      await temp.delete();
    } on FileSystemException {
      // Never written, or already gone: the failure is what is told.
    }
    rethrow;
  }
  await swapFileIn(target.path, temp.path);
  return (path: placed(name), reused: false);
}

/// Puts [temp], a finished book written as a hidden file of [directory] (the
/// folder [folder] of the library, library-relative, '' for the top), in the
/// library as [fileName] or the first free name after it, as
/// [addBookToLibrary] does with a copy: when one of those names already holds
/// the same book, byte for byte, [temp] is dropped and that file is the
/// answer. The rename is what makes the book appear, whole.
///
/// Thrown failures leave [temp] deleted.
Future<BookAdded> placeBookFile({
  required Directory directory,
  required String folder,
  required String fileName,
  required File temp,
}) async {
  String placed(String name) => folder.isEmpty ? name : '$folder/$name';
  try {
    final held = await _heldCopy(directory, fileName, temp);
    if (held != null) {
      await temp.delete();
      return (path: placed(held), reused: true);
    }
    final name = await uniqueFileName(
      directory,
      p.basenameWithoutExtension(fileName),
      p.extension(fileName),
    );
    await swapFileIn(p.join(directory.path, name), temp.path);
    return (path: placed(name), reused: false);
  } on Object {
    try {
      await temp.delete();
    } on FileSystemException {
      // Already gone: the failure is what is told.
    }
    rethrow;
  }
}

/// The name, among those the library would try for [fileName] in [directory]
/// in its order, that already holds the book [candidate] is: the book already
/// under one of them is the one wanted, and adding it twice adds it once.
/// Null when none does.
Future<String?> _heldCopy(
  Directory directory,
  String fileName,
  File candidate,
) async {
  final stem = p.basenameWithoutExtension(fileName);
  final extension = p.extension(fileName);
  for (var i = 0; i < _scanned; i++) {
    final name = i == 0 ? fileName : '${stem}_$i$extension';
    final held = File(p.join(directory.path, name));
    if (!await held.exists()) return null;
    if (await _sameBytes(held, candidate)) return name;
  }
  return null;
}

/// How many names are looked through for the book itself.
const int _scanned = 20;

/// Whether [a] and [b] hold the same bytes: the sizes first, a stat; the
/// digests only when they agree.
Future<bool> _sameBytes(File a, File b) async {
  if (await a.length() != await b.length()) return false;
  final first = await sha256.bind(a.openRead()).first;
  final second = await sha256.bind(b.openRead()).first;
  return first == second;
}
