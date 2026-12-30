/// Changing the details of a library's book: they go into the book.
library;

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/details/epub_details.dart';
import 'package:niman/src/epub/details/epub_details_plan.dart';
import 'package:niman/src/epub/details/epub_details_read.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/library/session.dart' show NoteOperations;

/// Has the book at [relativePath] of the library at [root], which said [was]
/// when [loadEpubDetails] read it, say [now] ([rewriteEpub]); [at] is when.
Future<EpubRewriteResult> saveEpubDetails({
  required String root,
  required String relativePath,
  required EpubDetails was,
  required EpubDetails now,
  required NoteOperations ops,
  EpubDrafts drafts = const EpubDrafts.device(),
  DateTime? at,
}) => rewriteEpub(
  root: root,
  relativePath: relativePath,
  plan: _planner(was, now, at ?? DateTime.now()),
  ops: ops,
  drafts: drafts,
);

/// A function of its own: the closure goes to an isolate, and holds nothing
/// but the details.
EpubPlanner _planner(EpubDetails was, EpubDetails now, DateTime at) =>
    (path) => planEpubDetails(path, was, now, at);

/// What the book at [relativePath] of the library at [root] says of itself,
/// to edit it; or why it cannot be edited, told before anything is typed.
Future<({EpubDetails? details, EpubNotRewritten? failed})> loadEpubDetails({
  required String root,
  required String relativePath,
  EpubDrafts drafts = const EpubDrafts.device(),
}) async {
  try {
    if (await epubHasUnsavedChanges(root, relativePath, drafts)) {
      return (
        details: null,
        failed: const EpubNotRewritten(EpubRewriteProblem.unsavedChanges),
      );
    }
    return (
      details: await _loaded(epubPathIn(root, relativePath)),
      failed: null,
    );
  } on Object catch (error) {
    return (details: null, failed: epubNotRewritten(error));
  }
}

/// A function of its own, so that the closure sent holds nothing else.
Future<EpubDetails> _loaded(String path) => runApart(() {
  mustBeRewritable(path);
  return readEpubDetailsNow(path);
});
