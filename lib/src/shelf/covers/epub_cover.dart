/// The cover picture of an EPUB (#1522).
library;

import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/core/percent.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_info.dart';
import 'package:niman/src/epub/epub_text_bytes.dart';
import 'package:niman/src/shelf/covers/cover_geometry.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

/// The most a cover picture of a book may unpack to.
const int epubCoverMaxBytes = 32 << 20;

/// The most the first document of the spine may unpack to for its first
/// picture to be looked for: a cover page is a few lines of markup.
const int epubCoverPageMaxBytes = 256 << 10;

/// The bytes of the cover picture of the EPUB at [path]: its package's cover
/// item, or when that is none or no picture the engine decodes, the first
/// picture of the first document of the spine, if that document is small.
/// Null when the book has neither. Throws a `FileSystemException` for a
/// file that cannot be read.
Future<Uint8List?> epubCoverPicture(String path) async {
  final input = InputFileStream(path);
  try {
    return _coverOf(EpubArchive.open(input));
  } on EpubRefused {
    return null;
  } finally {
    await input.close();
  }
}

Uint8List? _coverOf(EpubArchive archive) {
  final opfPath = archive.packagePath();
  final opf = archive.xml(opfPath);
  final opfDir = p.posix.dirname(opfPath);
  final manifest = <String, String>{
    for (final item in opf.descendantElements)
      if (item.localName == 'item')
        if (item.getAttribute('id') case final id?)
          if (item.getAttribute('href') case final href?)
            id: _resolve(opfDir, href),
  };
  final named = epubInfoOf(opf, (id) => manifest[id]).cover;
  if (named != null) {
    final picture = _picture(archive, named);
    if (picture != null) return picture;
  }
  final first = _firstSpinePage(opf, manifest);
  return first == null ? null : _firstPicture(archive, first);
}

/// The path of the spine's first document.
String? _firstSpinePage(XmlDocument opf, Map<String, String> manifest) {
  for (final ref in opf.descendantElements) {
    if (ref.localName != 'itemref') continue;
    return manifest[ref.getAttribute('idref')];
  }
  return null;
}

/// The first picture [page] shows, when the page is small.
Uint8List? _firstPicture(EpubArchive archive, String page) {
  final Uint8List? bytes;
  try {
    bytes = archive.bytes(page, limit: epubCoverPageMaxBytes);
  } on EpubRefused {
    return null;
  }
  if (bytes == null) return null;
  final match = _pictureSrc.firstMatch(decodeEpubText(bytes));
  final target = match == null
      ? null
      : [for (var i = 1; i <= 4; i++) match.group(i)].nonNulls.firstOrNull;
  if (target == null || _scheme.hasMatch(target)) return null;
  return _picture(archive, _resolve(p.posix.dirname(page), target));
}

/// The bytes of [path] when they are a picture the engine decodes, and not
/// one that declares more pixels than a cover is worth.
Uint8List? _picture(EpubArchive archive, String path) {
  final Uint8List? bytes;
  try {
    bytes = archive.bytes(path, limit: epubCoverMaxBytes);
  } on EpubRefused {
    return null;
  }
  if (bytes == null) return null;
  final size = pictureSizeOf(bytes);
  return size != null && coverDeclaredSizeOk(size) ? bytes : null;
}

String _resolve(String dir, String href) {
  final hash = href.indexOf('#');
  final bare = hash < 0 ? href : href.substring(0, hash);
  return p.posix.normalize(
    dir == '.' || dir.isEmpty
        ? percentDecoded(bare)
        : p.posix.join(dir, percentDecoded(bare)),
  );
}

/// An `<img src>` or an SVG `<image href>`.
final RegExp _pictureSrc = RegExp(
  r'''<img\b[^>]*?\bsrc\s*=\s*(?:"([^"]*)"|'([^']*)')'''
  r'''|<image\b[^>]*?\bhref\s*=\s*(?:"([^"]*)"|'([^']*)')''',
  caseSensitive: false,
);

final RegExp _scheme = RegExp('^[A-Za-z][A-Za-z0-9+.-]*:');
