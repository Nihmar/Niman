/// The converted book kept in the app's cache (#1481), so a long book
/// reopens without being read out of its zip and converted again.
///
/// It lives beside the book's pictures, in the folder `pictureDirOf` names by
/// the book's path, size and modification time: a book changed on disk finds
/// another folder, and nothing of the old one is read. It is outside the
/// library and never synced, and anything in it can be made again from the
/// book: a file that is missing, torn or written by another version of the
/// conversion reads as no cache, and the book is converted.
library;

import 'dart:convert';
import 'dart:io';

import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_picture_cache.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:path/path.dart' as p;

/// The version of the conversion the cache was written by: raise it when the
/// book's text, its contents or its links would come out different (the
/// conversion of a chapter, the way chapters are joined), so the books
/// already converted are converted again. A test pins what a book converts
/// to, to say when it changed.
const int epubConversionVersion = 1;

/// The file of the converted book, in the book's folder of the cache.
const String epubDocumentFile = 'document.json';

/// Writes [document], read from the book whose folder is [dir], there.
///
/// Never throws: a cache that cannot be written is a book converted again
/// next time, not a book that does not open.
void writeCachedEpub(String dir, EpubDocument document) {
  try {
    Directory(dir).createSync(recursive: true);
    markEpubFolderUsed(dir);
    final json = jsonEncode({
      'version': epubConversionVersion,
      'title': document.title,
      'markdown': document.markdown,
      'lineCount': document.lineCount,
      'contents': [
        for (final entry in document.contents)
          [entry.title, entry.line, entry.depth],
      ],
      // Where each picture is, by the name of its file in the folder.
      'pictures': {
        for (final MapEntry(:key, :value) in document.pictures.entries)
          key: p.basename(value),
      },
      'links': document.links,
      'chapters': [
        for (final chapter in document.chapters) [chapter.file, chapter.line],
      ],
      'language': document.language,
    });
    writePictureWhole(File(p.join(dir, epubDocumentFile)), utf8.encode(json));
  } on FileSystemException {
    // Nowhere to keep it: the book opens all the same.
  }
}

/// The book kept in [dir], or null when there is none that can be used: no
/// file, one another version wrote, one that does not read, or a picture
/// of it gone from the folder.
EpubDocument? readCachedEpub(String dir) {
  try {
    final file = File(p.join(dir, epubDocumentFile));
    if (!file.existsSync()) return null;
    final json = jsonDecode(utf8.decode(file.readAsBytesSync()));
    if (json is! Map || json['version'] != epubConversionVersion) return null;
    final markdown = json['markdown'] as String;
    final pictures = <String, String>{};
    for (final MapEntry(:key, :value)
        in (json['pictures'] as Map).cast<String, String>().entries) {
      final path = p.join(dir, value);
      if (!File(path).existsSync()) return null;
      pictures[key] = path;
    }
    final document = EpubDocument(
      title: json['title'] as String,
      markdown: markdown,
      lineCount: json['lineCount'] as int,
      contents: [
        for (final entry in json['contents'] as List)
          (
            title: (entry as List)[0] as String,
            line: entry[1] as int,
            depth: entry[2] as int,
          ),
      ],
      pictures: pictures,
      links: [for (final line in json['links'] as List) line as int?],
      chapters: [
        for (final chapter in json['chapters'] as List)
          (file: (chapter as List)[0] as String, line: chapter[1] as int),
      ],
      counts: EpubCounts.of(markdown),
      language: json['language'] as String?,
    );
    // Opened, so the cache keeps it longer than the books not opened.
    markEpubFolderUsed(dir);
    return document;
  } on Object {
    // Torn, or not what this version writes: converted again.
    return null;
  }
}
