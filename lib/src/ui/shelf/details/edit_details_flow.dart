/// Changing the details of a book of the library, from the form to what is
/// said at the end.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/epub/details/epub_details_save.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/shelf/details/details_suggestions.dart';
import 'package:niman/src/ui/shelf/details/edit_details_controller.dart';
import 'package:niman/src/ui/shelf/details/edit_details_view.dart';
import 'package:niman/src/ui/shelf/rewrite/book_rewrite_flow.dart';
import 'package:niman/src/ui/strings.dart';

/// Shows what [book], of the library [session] has open, says of itself, and
/// writes what is changed into it ([runBookRewrite]).
Future<void> showEditDetailsFlow(
  BuildContext context, {
  required LibrarySession session,
  required ShelfBook book,
  EpubDrafts drafts = const EpubDrafts.device(),
}) async {
  if (!canRewriteBook(book)) return;
  await runBookRewrite<EpubDetailsChange>(
    context,
    session: session,
    ask: (context, {required root, required trash, required apply}) =>
        showEditDetails(
          context,
          load: () => loadEpubDetails(
            root: root,
            relativePath: book.path,
            drafts: drafts,
          ),
          apply: apply,
          suggestions: DetailsSuggestions(
            session.librarySettings.shelf?.queries,
          ),
          trash: trash,
          page: !isWideShell(context),
        ),
    write: (root, ops, change) => saveEpubDetails(
      root: root,
      relativePath: book.path,
      was: change.was,
      now: change.now,
      ops: ops,
      drafts: drafts,
    ),
    written: (done) =>
        done.trashed ? AppStrings.epubDetailsSavedTrash : AppStrings.epubSaved,
  );
}
