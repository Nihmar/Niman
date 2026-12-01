/// The key an EPUB opened from outside any library is known by on this
/// device (`OutsideBooks`).
///
/// Not its path: on Android each open of a shared book is a fresh copy in
/// the cache, under a new name. The book's own identifier when it names
/// one, so the same book keeps its place wherever its copy is; otherwise
/// the hash of its bytes.
library;

import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_info.dart';

/// The key of the EPUB at [path]: `id:<identifier>` when its package names
/// one, else `sha256:<hex>` of the file. Read on a background isolate.
Future<String> outsideBookKey(String path) => Isolate.run(() => _keyOf(path));

Future<String> _keyOf(String path) async {
  final identifier = _identifierOf(path);
  if (identifier != null) return 'id:$identifier';
  final digest = await sha256.bind(File(path).openRead()).first;
  return 'sha256:$digest';
}

/// The identifier the package of the book at [path] gives, or null when it
/// gives none or the file does not read as a book.
String? _identifierOf(String path) {
  final input = InputFileStream(path);
  try {
    final archive = EpubArchive.open(input);
    final info = epubInfoOf(archive.xml(archive.packagePath()), (_) => null);
    final identifier = (info.identifier ?? info.isbn)?.trim();
    return identifier == null || identifier.isEmpty ? null : identifier;
  } on FormatException {
    return null;
  } finally {
    input.closeSync();
  }
}
