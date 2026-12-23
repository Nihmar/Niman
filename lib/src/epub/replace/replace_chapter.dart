/// What a replace in the whole book reads of each chapter (#1537): the text
/// the reader's find searches, chapter by chapter, as the book is edited now.
library;

import 'dart:isolate';

import 'package:niman/src/epub/book_text.dart';
import 'package:niman/src/epub/epub_document.dart' show EpubChapter;

/// One chapter as the replace searches it.
final class ReplaceChapter {
  /// The chapter [file], whose headings, paragraphs, list items and quotes
  /// are [text]. A footnote's words are not among them.
  const new({required this.file, required this.text});

  /// Its path in the book's zip.
  final String file;

  /// Its text, leaf by leaf.
  final BookText text;
}

/// Reads chapters for a replace, here.
///
/// [book] is the book's whole text as the reader has it and [chapters] where
/// each chapter opens in it. A chapter in [edited] is read from that text
/// instead: it was changed and not saved yet. Only the chapters in [only] are
/// read, when it is given.
List<ReplaceChapter> readReplaceChapters({
  required String book,
  required List<EpubChapter> chapters,
  Map<String, String> edited = const {},
  Set<String>? only,
}) {
  final texts = chapterTexts(book, chapters);
  return [
    for (final chapter in chapters)
      if (only == null || only.contains(chapter.file))
        ReplaceChapter(
          file: chapter.file,
          text: buildBookText(
            edited[chapter.file] ?? texts[chapter.file]!,
            footnotes: false,
          ),
        ),
  ];
}

/// [readReplaceChapters], on an isolate.
Future<List<ReplaceChapter>> readReplaceChaptersInBackground({
  required String book,
  required List<EpubChapter> chapters,
  Map<String, String> edited = const {},
  Set<String>? only,
}) => Isolate.run(
  () => readReplaceChapters(
    book: book,
    chapters: chapters,
    edited: edited,
    only: only,
  ),
);

/// Each chapter's own text in [book], without the rule `epubBookText` puts
/// between two chapters.
Map<String, String> chapterTexts(String book, List<EpubChapter> chapters) {
  // A file the spine names twice stands at its last reading, so the lines may
  // not be in the chapters' order.
  final inOrder = [...chapters]..sort((a, b) => a.line.compareTo(b.line));
  final lines = book.split('\n');
  return {
    for (var i = 0; i < inOrder.length; i++)
      inOrder[i].file: lines
          .sublist(
            inOrder[i].line,
            i + 1 < inOrder.length
                ? (inOrder[i + 1].line - 3).clamp(inOrder[i].line, lines.length)
                : lines.length,
          )
          .join('\n'),
  };
}
