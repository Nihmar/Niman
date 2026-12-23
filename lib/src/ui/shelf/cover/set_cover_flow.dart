/// Setting the cover of a book of the library, from the dialog to what is
/// said at the end.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/epub/cover/epub_cover_picture.dart';
import 'package:niman/src/epub/cover/epub_cover_save.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/shelf/cover/set_cover_dialog.dart';
import 'package:niman/src/ui/shelf/cover/set_cover_seams.dart';
import 'package:niman/src/ui/shelf/rewrite/book_rewrite_flow.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks for a cover for [book], of the library [session] has open, and writes
/// it into the book ([runBookRewrite]). [covers] shows the one it has.
Future<void> showSetCoverFlow(
  BuildContext context, {
  required LibrarySession session,
  required ShelfBook book,
  BookCoverSource? covers,
  EpubDrafts drafts = const EpubDrafts.device(),
  SetCoverSeams? seams,
}) async {
  if (!canRewriteBook(book)) return;
  await runBookRewrite<EpubCoverPicture>(
    context,
    session: session,
    ask: (context, {required root, required trash, required apply}) =>
        showSetCoverDialog(
          context,
          book: book,
          covers: covers,
          trash: trash,
          sheet: isPhone(context),
          seams: seams ?? SetCoverSeams.of(session),
          apply: apply,
        ),
    write: (root, ops, picture) => setEpubCover(
      root: root,
      relativePath: book.path,
      picture: picture,
      ops: ops,
      drafts: drafts,
    ),
    written: (done) =>
        done.trashed ? AppStrings.epubCoverSetTrash : AppStrings.epubCoverSet,
  );
}
