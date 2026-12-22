/// Whether a picture of a book is used by more than its cover.
library;

import 'package:niman/src/epub/cover/epub_cover_markup.dart';
import 'package:niman/src/epub/cover/epub_cover_package.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:path/path.dart' as p;

/// The extensions of the files of a book that can name another.
const Set<String> _naming = {
  '.xhtml',
  '.html',
  '.htm',
  '.xml',
  '.svg',
  '.css',
  '.ncx',
  '.smil',
  '.js',
  '.json',
};

/// Those of [pictures] (paths in the zip) that something of the book names,
/// its package document apart: the pages of [read], which are given with the
/// references a new cover rewrites already taken out, and every other text
/// file.
///
/// A file is looked for by its name alone, anywhere in the text
/// ([mayName]), and a text that is too large to be read counts as naming
/// them all: a picture kept for nothing is a few bytes, one taken away from
/// a page is a hole in it.
Set<String> picturesUsed(
  EpubArchive archive,
  CoverPackage package,
  Set<String> pictures, {
  required Map<String, String> read,
}) {
  final used = <String>{};
  final listed = {
    for (final item in package.items)
      if (item.mediaType.startsWith('text/') ||
          item.mediaType.endsWith('xml') ||
          item.mediaType.endsWith('javascript'))
        item.path,
  };
  for (final name in archive.names) {
    if (used.length == pictures.length) break;
    if (name == package.path || pictures.contains(name)) continue;
    if (!listed.contains(name) &&
        !_naming.contains(p.posix.extension(name).toLowerCase())) {
      continue;
    }
    final String? text;
    try {
      text = read[name] ?? archive.text(name);
    } on EpubRefused {
      return pictures;
    }
    if (text == null) continue;
    for (final picture in pictures) {
      if (mayName(text, p.posix.basename(picture))) used.add(picture);
    }
  }
  return used;
}
