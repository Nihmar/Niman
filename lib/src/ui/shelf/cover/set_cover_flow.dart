/// Setting the cover of a book of the library, from the dialog to what is
/// said at the end.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/epub/cover/epub_cover_save.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/shelf/cover/set_cover_dialog.dart';
import 'package:niman/src/ui/shelf/cover/set_cover_seams.dart';
import 'package:niman/src/ui/strings.dart';

/// Whether [book] can be given a cover: only an EPUB holds one apart from its
/// pages.
bool canSetCover(ShelfBook book) => book.kind == BookKind.epub;

/// Asks for a cover for [book], of the library [session] has open, and writes
/// it into the book. [covers] shows the one it has.
///
/// The library's index hears of the new file as of any other, and the covers
/// on screen with it: the caller has nothing to refresh.
Future<void> showSetCoverFlow(
  BuildContext context, {
  required LibrarySession session,
  required ShelfBook book,
  BookCoverSource? covers,
  EpubDrafts drafts = const EpubDrafts.device(),
  SetCoverSeams seams = const SetCoverSeams(),
}) async {
  final root = session.root;
  final ops = session.ops;
  if (root == null || ops == null || !canSetCover(book)) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final trash = await ops.trashEnabled;
  if (!context.mounted) return;
  final done = await showSetCoverDialog(
    context,
    book: book,
    covers: covers,
    trash: trash,
    sheet: isPhone(context),
    seams: seams,
    apply: (picture) => setEpubCover(
      root: root,
      relativePath: book.path,
      picture: picture,
      ops: ops,
      drafts: drafts,
    ),
  );
  if (done == null) return;
  messenger?.showSnackBar(
    SnackBar(
      content: Text(
        done.trashed ? AppStrings.epubCoverSetTrash : AppStrings.epubCoverSet,
      ),
    ),
  );
}
