/// What a cover is kept under (#1522).
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// Changes when covers are made differently (their size, their quality), so
/// the ones kept are left to age out and new ones are made.
const int coverFormat = 1;

/// The key of the cover of the book whose content is told apart by
/// [fingerprint]: the same after a rename, another after an edit.
String coverKeyOfFingerprint(String fingerprint) =>
    'f$coverFormat-${sha256.convert(utf8.encode(fingerprint))}';

/// The key of the cover of the file at [path] (absolute) for a book that has
/// no fingerprint yet: its path, size and modification time, in a namespace
/// of its own so it never meets a fingerprint's. Null when the file cannot
/// be stat'ed.
Future<String?> coverKeyOfFile(String path) async {
  try {
    final stat = await File(path).stat();
    if (stat.type != FileSystemEntityType.file) return null;
    final text = '$path\n${stat.size}\n${stat.modified.microsecondsSinceEpoch}';
    return 'p$coverFormat-${sha256.convert(utf8.encode(text))}';
  } on FileSystemException {
    return null;
  }
}
