/// What an edit of a book's chapters does to the places that name them
/// (#1536): read before the book is saved, so the review can say it, and
/// carried out after.
library;

import 'package:niman/src/annotations/epub_place_rewrite.dart';
import 'package:niman/src/epub/edit/epub_moves.dart';
import 'package:niman/src/library/note_relocation.dart'
    show FlushOpenNotes, LinkRewriteProgress;
import 'package:niman/src/reading/book_location.dart';

/// What the edit does in one note.
final class EpubNotePlan {
  /// The note at library-relative [path], whose links to the book do
  /// [changes].
  const new({
    required this.path,
    required this.companion,
    required this.changes,
    required this.writes,
  });

  /// The note.
  final String path;

  /// Whether it is a companion of the book: its quotes follow as well.
  final bool companion;

  /// Every link of the note to an edited chapter, and where its place went.
  final List<EpubPlaceChange> changes;

  /// Whether the note is written: something in it moves.
  final bool writes;

  /// The links that are not in a gathered section: a gathered section is a
  /// copy of the marks, and is followed without being counted.
  Iterable<EpubPlaceChange> get own => changes.where((c) => !c.spot.gathered);
}

/// What the edit does to where the book was left.
typedef EpubPositionMove = ({EpubLocation from, EpubLocation to});

/// How many places the edit moves, for the review before saving: of the
/// highlights, of the annotations (a link that closes a quote), of the
/// bookmarks, of the other links of the library to the book.
typedef EpubPlaceCounts = ({
  int highlights,
  int annotations,
  int bookmarks,
  int links,
});

/// A passage of a companion that has no place in the book any more.
typedef EpubLostPassage = ({
  String note,
  EpubLocation place,
  String quote,
  bool highlight,
});

/// What a book's edit does to its notes and its reading position, and the way
/// to do it.
abstract interface class EpubPlacePlan {
  /// The notes with a link to an edited chapter, in path order.
  List<EpubNotePlan> get notes;

  /// Where the book was left and where it will be, when the edit moves it.
  EpubPositionMove? get position;

  /// How many places of each kind change: the quote of a passage whose words
  /// were edited changes as well as one that moved.
  EpubPlaceCounts get changing;

  /// The passages of the companions that have no place left: the highlight
  /// and its link stay in the note, and the reader does not draw it any more
  /// (`epub_mark_places.dart`). The review says so.
  List<EpubLostPassage> get lost;

  /// How many marks the notes hold whose characters are not the words they
  /// quote, nor found by them once: they are left as they are.
  int get unplaced;

  /// How many quotes the user had touched — a title above the passage, a
  /// comment under it, words left out — whose passage was edited: the link
  /// follows, the quote is theirs and is left as it is. The review says so.
  int get quotesKept;

  /// The notes that could not be read when the plan was made, so nothing is
  /// known of what they hold: the review says so, and [apply] tries them
  /// again. They are not part of [notes].
  List<String> get unread;

  /// The notes not yet written, and whether the position is yet to move.
  List<String> get pending;

  /// Carries it out, after the book is saved: the links and quotes of the
  /// companions, the links of every other note, the reading position.
  ///
  /// Calling it again does the rest and nothing twice: a note written is not
  /// written again, and what a note holds by its quote is found by it. The
  /// report says which notes were not written; ask again for those.
  /// [flushOpen] saves the open notes' unsaved edits before each is read
  /// (`NoteOperations.rewriteNotes`).
  ///
  /// **Around it, the caller** closes or reloads the pane open on the book,
  /// before and after: a pane holds where the reader is and writes it back
  /// as the reader moves (`ReadingTracker`), so one left open would write the
  /// old line over the moved position and draw its marks from the old
  /// document. The open notes are saved by [flushOpen]; the book itself
  /// must already be saved, since the marks are read against its new text.
  Future<EpubFollowReport> apply({
    FlushOpenNotes? flushOpen,
    LinkRewriteProgress? onProgress,
  });
}

/// What [EpubPlacePlan.apply] did.
final class EpubFollowReport {
  /// A report.
  const new({
    required this.updated,
    required this.failed,
    required this.positionMoved,
    required this.positionFailed,
  });

  /// The notes written, by their paths.
  final List<String> updated;

  /// The notes that could not be read or written: ask the plan again.
  final List<String> failed;

  /// Whether the reading position moved.
  final bool positionMoved;

  /// Whether it should have and could not.
  final bool positionFailed;

  /// Whether everything is done.
  bool get complete => failed.isEmpty && !positionFailed;
}

/// [moves] by the name a link wrote its chapter as: the chapter's path as the
/// book spells it, else whatever its case (a Markdown link's fragment may be
/// lowercased).
ChapterMoves? movesOfChapter(Map<String, ChapterMoves> moves, String name) {
  final exact = moves[name];
  if (exact != null) return exact;
  final lower = name.toLowerCase();
  for (final MapEntry(:key, :value) in moves.entries) {
    if (key.toLowerCase() == lower) return value;
  }
  return null;
}
