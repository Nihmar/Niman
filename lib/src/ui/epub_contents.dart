/// A book's table of contents as its reader lists it.
library;

import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';

/// The contents of [document], each entry with how much of the book comes
/// before it, as its [progress] measures it.
List<ReaderContentsEntry> epubContents(
  EpubDocument document,
  EpubProgress progress,
) {
  final counts = progress.counts;
  return [
    for (final entry in document.contents)
      ReaderContentsEntry(
        title: entry.title,
        depth: entry.depth,
        at: progress.isEmpty
            ? ''
            : '${(counts.charsAt(entry.line) / counts.chars * 100).floor()}%',
      ),
  ];
}
