/// What the editor draws over the lines of a chapter (#1535): the words
/// changed, and the locks with their reasons in words.
library;

import 'package:niman/src/epub/editing/chapter_editing.dart';
import 'package:niman/src/markdown/edit/source_decorations.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_words.dart';

/// The decorations of [editing].
final class EpubEditDecorations implements SourceDecorations {
  /// Decorations over a chapter being edited.
  const new(this.editing);

  /// The chapter.
  final ChapterEditing editing;

  @override
  List<(int, int)> changedIn(int line) => editing.changedIn(line);

  @override
  String? lockOf(int line) {
    final lock = editing.lockOf(line);
    return lock == null ? null : epubLockWords(lock);
  }

  @override
  bool opensLock(int line) => editing.opensLock(line);
}
