/// The key an EPUB opened from outside any library is known by on this
/// device (`OutsideBooks`).
///
/// Not its path: on Android each open of a shared book is a fresh copy in
/// the cache, under a new name. The book's own identifier when it names
/// one, so the same book keeps its place wherever its copy is; otherwise
/// the hash of its bytes. A badly authored book may carry an identifier as
/// trivial as `1` or `calibre`, which other books share, so the title the
/// package names goes with it.
library;

import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_info.dart';

/// The key of the EPUB at [path]: `id:<identifier>|<title>` when its package
/// names an identifier (`id:<identifier>` when it names no title), else
/// `sha256:<hex>` of the file. Read on a background isolate.
Future<String> outsideBookKey(String path) => Isolate.run(() => _keyOf(path));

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
    final title = info.title?.trim();
    return title == null || title.isEmpty ? identifier : '$identifier|$title';
  } on FormatException {
    return null;
  } finally {
    input.closeSync();
  }
}
