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
  /// it, and [onVoice] as the voice goes on, or stops: the time read aloud
  /// counts (#1576).
  new({
    required super.engine,
    required this.document,
    required super.view,
    required super.onSpoken,
    this.onVoice,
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

  /// Told that the voice moved the book on, `aloud`, or that it stopped.
  final void Function({bool aloud})? onVoice;

  bool _speaking = false;

  @override
  void notifyListeners() {
    _tellActivity();
    super.notifyListeners();
  }

  /// The voice moves the book on as a scroll does, and goes on with the
  /// screen off; when it stops, the reader's own movements count again.
  void _tellActivity() {
    final speaking = active && (reading?.playing ?? false);
    if (speaking || _speaking) onVoice?.call(aloud: speaking);
    _speaking = speaking;
  }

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
