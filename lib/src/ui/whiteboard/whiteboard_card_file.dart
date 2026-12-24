/// A file named by a whiteboard, as far as it is known (#1609).
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/whiteboard/whiteboard_note_content.dart';

/// Where the library has the file a card names, and what the card shows of
/// it.
@immutable
final class WhiteboardCardFile {
  /// The file at library-relative [path], with what was read of it.
  const new found(String this.path, {this.note, this.book}) : missing = false;

  /// Not looked for yet, or being looked for.
  const new looking() : path = null, note = null, book = null, missing = false;

  /// Not in the library.
  const new missing() : path = null, note = null, book = null, missing = true;

  /// The file's library-relative path; null while it is looked for, and when
  /// it is [missing].
  final String? path;

  /// Whether the library has no such file.
  final bool missing;

  /// The note's title and first lines; null for a file that is no note, and
  /// while the note is read.
  final WhiteboardNoteContent? note;

  /// The book, as the Shelf knows it; null for a file that is none.
  final ShelfBook? book;

  @override
  bool operator ==(Object other) =>
      other is WhiteboardCardFile &&
      other.path == path &&
      other.missing == missing &&
      other.note == note &&
      identical(other.book, book);

  @override
  int get hashCode => Object.hash(path, missing, note, book);
}
