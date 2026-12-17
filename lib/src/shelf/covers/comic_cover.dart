/// The cover picture of a comic (#1522).
library;

import 'dart:typed_data';

import 'package:niman/src/comic/comic_archive.dart';
import 'package:niman/src/comic/comic_refused.dart';
import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/shelf/covers/cover_geometry.dart';

/// The bytes of the cover picture of the comic at [path]: the page its
/// `ComicInfo.xml` marks as the front cover, or else its first page. Null
/// when that is no picture the engine decodes. Throws a
/// `FileSystemException` for a file that cannot be read.
Future<Uint8List?> comicCoverPicture(String path) async {
  final ComicArchive archive;
  try {
    archive = await ComicArchive.open(path);
  } on ComicRefused {
    return null;
  }
  try {
    final marked = [
      for (final index in archive.info?.frontCovers ?? const <int>{})
        if (index >= 0 && index < archive.pages.length) index,
    ]..sort();
    for (final index in {if (marked.isNotEmpty) marked.first, 0}) {
      final picture = await _page(archive, index);
      if (picture != null) return picture;
    }
    return null;
  } finally {
    await archive.close();
  }
}

Future<Uint8List?> _page(ComicArchive archive, int index) async {
  final Uint8List bytes;
  try {
    bytes = await archive.pageBytes(index);
  } on ComicRefused {
    return null;
  }
  final size = pictureSizeOf(bytes);
  return size != null && coverDeclaredSizeOk(size) ? bytes : null;
}
