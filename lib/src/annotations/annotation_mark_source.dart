/// What a file's pane asks to mark where the file was annotated (#285),
/// to highlight it (#626) and to bookmark it (#1573).
library;

import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/bookmark_notes.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';

/// The marks of the open library's files, the way to their notes, and
/// what changes a highlight or a bookmark.
abstract interface class AnnotationMarkSource {
  /// Where the file at library-relative [path] was annotated.
  Future<List<AnnotationMark>> marksOf(String path);

  /// Fires when a note may have changed: the marks are asked again.
  Stream<Object?> get changes;

  /// Opens the note [mark] is in, at the annotation.
  void open(AnnotationMark mark);

  /// The colour last chosen to highlight in.
  Future<HighlightColour> get colour;

  /// Highlights [annotation]'s passage in [colour], which becomes the one
  /// last chosen; without it, in the one last chosen.
  Future<void> highlight(Annotation annotation, {HighlightColour? colour});

  /// Gives the highlight [mark] [colour], which becomes the one last
  /// chosen.
  Future<void> recolour(AnnotationMark mark, HighlightColour colour);

  /// Takes the highlight [mark] out of its note.
  Future<void> removeHighlight(AnnotationMark mark);

  /// Keeps `section`, a file's marks gathered (`gatherMarks`), in the companion
  /// note of the file at `path`, library-relative (#1474); resolves to the
  /// note's path.
  Future<String> keepGathered(String path, String section);

  /// Turns the highlight [mark] into an annotation saying [comment].
  Future<void> annotateHighlight(AnnotationMark mark, String comment);

  /// Keeps [bookmark] in the companion note of its file.
  Future<void> addBookmark(Annotation bookmark);

  /// Names the bookmark [mark] [name].
  Future<void> renameBookmark(AnnotationMark mark, String name);

  /// Takes the bookmark [mark] out of its note; the answer is what puts it
  /// back ([putBackBookmark]).
  Future<RemovedBookmark> removeBookmark(AnnotationMark mark);

  /// Puts back a bookmark just taken out.
  Future<void> putBackBookmark(RemovedBookmark removed);
}
