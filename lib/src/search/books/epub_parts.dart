/// An EPUB as the parts of the books' index (#1510): its chapters, each cut at
/// a paragraph when it is long, and the text of each as the reader's find
/// searches it.
///
/// One function makes the parts of a book, and both the index and the excerpt
/// use it: the excerpt of a hit is read from the same cut, so the words found
/// are the words shown, and the place of a part is where its first paragraph
/// opens in the chapter.
library;

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/book_text.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_document_cache.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:path/path.dart' as p;

/// How long a part is at most, in characters: a chapter longer than this is
/// cut at a paragraph, so a hit's place is near its words. A paragraph longer
/// than this is a part by itself.
const int epubPartLength = 64 * 1024;

/// A part of a book: where it opens (a link's fragment), what it is called,
/// and its text.
typedef BookPartText = ({String place, String label, String text});

/// A book read for the index: what it says of itself, and its parts.
typedef EpubShelfRead = ({
  String? title,
  String? language,
  List<BookPartText> parts,
});

/// The parts of [document], chapter by chapter.
List<BookPartText> epubPartsOf(EpubDocument document) {
  final lines = document.markdown.split('\n');
  return [
    for (var i = 0; i < document.chapters.length; i++)
      ...epubChapterParts(document, i, lines),
  ];
}

/// The parts of the chapter at [index] of [document], whose text is [lines].
///
/// The chapter's own lines are read as the reader reads them (`buildBookText`),
/// so a paragraph is a block's text and a line is the chapter's own.
List<BookPartText> epubChapterParts(
  EpubDocument document,
  int index,
  List<String> lines,
) {
  final chapter = document.chapters[index];
  final end = index + 1 < document.chapters.length
      ? document.chapters[index + 1].line
      : lines.length;
  final start = chapter.line.clamp(0, lines.length);
  final slice = lines.sublist(start, end.clamp(start, lines.length));
  final text = buildBookText('${slice.join('\n')}\n');
  final parts = <BookPartText>[];
  var first = -1;
  var length = 0;
  void flush(int last) {
    if (first < 0) return;
    parts.add((
      place: EpubLocation(
        chapter: chapter.file,
        line: text.lines[first],
      ).toFragment(),
      label: _label(document, chapter.file, start + text.lines[first]),
      text: text.text.substring(text.starts[first], text.endOf(last)),
    ));
    first = -1;
    length = 0;
  }

  for (var i = 0; i < text.count; i++) {
    final size = text.endOf(i) - text.starts[i];
    if (first >= 0 && length + size > epubPartLength) flush(i - 1);
    if (first < 0) first = i;
    length += size + 1;
  }
  flush(text.count - 1);
  return parts;
}

String _label(EpubDocument document, String file, int line) {
  final entry = document.entryAt(line);
  if (entry >= 0) return document.contents[entry].title;
  return p.posix.basenameWithoutExtension(file);
}

/// The text of the part at [place] of [document]: what a row's excerpt is cut
/// from; null when the book has no such part now.
String? epubPartText(EpubDocument document, String place) {
  final at = BookLocation.fromFragment(place);
  if (at is! EpubLocation) return null;
  final index = document.chapters.indexWhere((c) => c.file == at.chapter);
  if (index < 0) return null;
  final lines = document.markdown.split('\n');
  for (final part in epubChapterParts(document, index, lines)) {
    if (part.place == place) return part.text;
  }
  return null;
}

/// The book at [path] as its parts, read on an isolate.
///
/// A book the reader has opened is taken from the cache (`readCachedEpub`),
/// whose folder is [cacheDir]'s; otherwise it is converted with no pictures
/// extracted, and not kept: the reader's own open keeps it with its pictures.
Future<EpubShelfRead> readEpubParts(String path, String cacheDir) =>
    runApart(() => readEpubPartsHere(path, cacheDir));

/// [readEpubParts], here.
EpubShelfRead readEpubPartsHere(String path, String cacheDir) {
  final document = epubForIndex(path, cacheDir);
  return (
    title: document.title,
    language: document.language,
    parts: epubPartsOf(document),
  );
}

/// The book at [path], from the reader's cache when it has been opened, else
/// converted with no pictures.
EpubDocument epubForIndex(String path, String cacheDir) {
  final cached = readCachedEpub(pictureDirOf(path, cacheDir));
  return cached ?? readEpub(path, '', pictures: false);
}
