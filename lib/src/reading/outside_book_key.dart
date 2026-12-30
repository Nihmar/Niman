/// The key an EPUB or a comic opened from outside any library is known by on
/// this device (`OutsideBooks`).
///
/// Not its path: on Android each open of a shared book is a fresh copy in
/// the cache, under a new name. The book's own identifier when it names
/// one, so the same book keeps its place wherever its copy is; otherwise
/// the hash of its bytes. A badly authored book may carry an identifier as
/// trivial as `1` or `calibre`, which other books share, so the title the
/// package names goes with it. A comic has no identifier of its own: its key
/// is the one its pages make (`comicKey`), which never reads the file's bytes.
library;

import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:niman/src/comic/comic_archive.dart';
import 'package:niman/src/comic/comic_files.dart';
import 'package:niman/src/comic/comic_key.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_info.dart';

/// The key of the EPUB at [path]: `id:<identifier>|<title>` when its package
/// names an identifier (`id:<identifier>` when it names no title), else
/// `sha256:<hex>` of the file. The key of the comic at [path] is `comicKey` of
/// its pages (`sha256:<hex>`), and the archive's refusal is thrown. Read on a
/// background isolate.
Future<String> outsideBookKey(String path) =>
    runApart(() => isComicFile(path) ? _comicKeyOf(path) : _keyOf(path));

Future<String> _comicKeyOf(String path) async {
  final archive = await ComicArchive.open(path);
  try {
    return comicKey(archive.pages);
  } finally {
    await archive.close();
  }
}

Future<String> _keyOf(String path) async {
  final named = _namedBy(path);
  if (named != null) return 'id:$named';
  final digest = await sha256.bind(File(path).openRead()).first;
  return 'sha256:$digest';
}

/// The identifier the package of the book at [path] gives, then `|` and its
/// title when it gives one; null when it gives no identifier or the file
/// does not read as a book.
String? _namedBy(String path) {
  final input = InputFileStream(path);
  try {
    final archive = EpubArchive.open(input);
    final info = epubInfoOf(archive.xml(archive.packagePath()), (_) => null);
    final identifier = (info.identifier ?? info.isbn)?.trim();
    if (identifier == null || identifier.isEmpty) return null;
    // The first title written, whichever of them is the main one: what the
    // books already known by a key were named by.
    final title = info.titles.firstOrNull;
    return title == null ? identifier : '$identifier|$title';
  } on FormatException {
    return null;
  } finally {
    input.closeSync();
  }
}
