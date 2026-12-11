/// What the book's pane holds of a reading aloud (#1276): the reading aloud
/// of a text (`ReadAloudHost`), over a book's chapters and the blocks of its
/// read view. The pane only wires it in.
library;

import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/read_aloud_text.dart';
import 'package:niman/src/ui/read_aloud_host.dart';
import 'package:niman/src/ui/strings.dart';

/// The reading aloud of one book on screen.
final class EpubReadAloudHost extends ReadAloudHost {
  /// Reads [document] with [engine], off the blocks of the view [view]
  /// gives, telling [onSpoken] each paragraph's line as the voice reaches
  /// it.
  new({
    required super.engine,
    required this.document,
    required super.view,
    required super.onSpoken,
  }) : super(
         language: document.language,
         title: document.title,
         chapterLines: [for (final chapter in document.chapters) chapter.line],
         lineCount: document.counts.lines,
         paragraphsOf: (start, end) =>
             readAloudParagraphs(view()?.readBlocks(start, end) ?? const []),
         chapterTitle: (chapter) => _chapterTitle(document, chapter),
       );

  /// The book.
  final EpubDocument document;

  static String _chapterTitle(EpubDocument document, int chapter) {
    final line = document.chapters.isEmpty
        ? 0
        : document.chapters[chapter].line;
    final entry = document.entryAt(line);
    return entry == -1
        ? AppStrings.convertChapterName.replaceAll('{n}', '${chapter + 1}')
        : document.contents[entry].title;
  }
}
