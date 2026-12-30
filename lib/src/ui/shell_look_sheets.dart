/// The sheets that set how the books and the comics look, as the shell opens
/// them from a pane: on the open library's look.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/comic_look_sheet.dart';
import 'package:niman/src/ui/comic_look_target.dart';
import 'package:niman/src/ui/epub_look_sheet.dart';
import 'package:niman/src/ui/epub_look_target.dart';

/// Opens the sheet that sets how the books look (#280), from [book]; a
/// pointer's menu grows from [anchor], the book's Aa button.
void editEpubLook(
  BuildContext context,
  LibrarySession session,
  Rect? anchor,
  EpubLookTarget book,
) => unawaited(
  showEpubLookSheet(context, session: session, target: book, anchor: anchor),
);

/// Opens the sheet that sets how the comics look (#1420), on [comic]'s own
/// choices; a pointer's menu grows from [anchor], the look button.
void editComicLook(
  BuildContext context,
  LibrarySession session,
  Rect? anchor,
  ComicLookTarget comic,
) => unawaited(
  showComicLookSheet(context, session: session, target: comic, anchor: anchor),
);
