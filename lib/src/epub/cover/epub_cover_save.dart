/// Setting the cover of a library's book: the picture goes into the book.
library;

import 'package:niman/src/epub/cover/epub_cover_picture.dart';
import 'package:niman/src/epub/cover/epub_cover_plan.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/library/session.dart' show NoteOperations;

/// Writes [picture] into the book at [relativePath] of the library at [root],
/// as its cover ([rewriteEpub]).
Future<EpubRewriteResult> setEpubCover({
  required String root,
  required String relativePath,
  required EpubCoverPicture picture,
  required NoteOperations ops,
  EpubDrafts drafts = const EpubDrafts.device(),
}) => rewriteEpub(
  root: root,
  relativePath: relativePath,
  plan: _planner(picture),
  ops: ops,
  drafts: drafts,
);

/// A function of its own: the closure goes to an isolate, and holds nothing
/// but the picture.
EpubPlanner _planner(EpubCoverPicture picture) =>
    (path) => planEpubCover(path, picture, DateTime.now());
