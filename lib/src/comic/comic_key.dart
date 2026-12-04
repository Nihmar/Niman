/// The key a comic opened from outside any library is known by on this
/// device (#1420, `OutsideBooks`).
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:niman/src/comic/comic_page.dart';

/// The key of a comic whose pages are [pages]: `sha256:<hex>` of their paths,
/// sizes and checksums, in reading order.
///
/// Not of the file's bytes, which are 500 MB for a long comic: the archive
/// already declares what identifies its pages. The same comic keeps its
/// place wherever its copy is and whatever it is called; a comic that is
/// repacked with other pages is another one.
String comicKey(List<ComicPage> pages) {
  final text = StringBuffer();
  for (final page in pages) {
    text.writeln('${page.name}\u0000${page.size}\u0000${page.crc32 ?? ''}');
  }
  return 'sha256:${sha256.convert(utf8.encode(text.toString()))}';
}
