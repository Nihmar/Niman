/// Writing a change into the book that is open in the reader (#1538): the
/// Shelf's own forms, for a book the reader knows by its path.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/cover/set_cover_flow.dart';
import 'package:niman/src/ui/shelf/details/edit_details_flow.dart';
import 'package:path/path.dart' as p;

const AppLogger _log = AppLogger(name: 'epub-rewrite');

/// What a book can be asked to change of itself, apart from its text.
enum BookRewrite {
  /// What it says of itself: the title, the authors.
  details,

  /// Its cover.
  cover,
}

/// The command that makes a [BookRewrite] of a book: what does it, null with
/// the reason why it cannot be done.
typedef BookRewriteCommand = ({ValueChanged<BookRewrite>? run, String? reason});

/// Asks for [what] to change of the book at [path], an absolute path in the
/// library [session] has open, and writes it into the book. The reader hears
/// of the new file as of any other.
Future<void> rewriteOpenBook(
  BuildContext context, {
  required LibrarySession session,
  required String path,
  required BookRewrite what,
  EpubDrafts drafts = const EpubDrafts.device(),
}) async {
  final root = session.root;
  if (root == null) return;
  final shelf = session.librarySettings.shelf;
  final key = p.url.joinAll(p.split(p.relative(path, from: root)));
  ShelfBook? known;
  try {
    known = await shelf?.bookAt(key);
  } on Object catch (error) {
    // Only its title and its cover are then not shown.
    _log.warning('the Shelf did not say what the book is: $error');
  }
  if (!context.mounted) return;
  final book = known ?? ShelfBook(id: 0, path: key, kind: BookKind.epub);
  await switch (what) {
    BookRewrite.details => showEditDetailsFlow(
      context,
      session: session,
      book: book,
      drafts: drafts,
    ),
    BookRewrite.cover => showSetCoverFlow(
      context,
      session: session,
      book: book,
      covers: shelf?.covers.request,
      drafts: drafts,
    ),
  };
}
