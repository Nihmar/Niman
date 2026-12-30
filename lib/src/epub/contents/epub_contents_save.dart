/// Editing the contents list of a library's book: it goes into the book.
library;

import 'package:archive/archive_io.dart' show InputFileStream;
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/contents/contents_documents.dart';
import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/epub_contents_list.dart';
import 'package:niman/src/epub/contents/epub_contents_plan.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/library/session.dart' show NoteOperations;

/// Has the contents list of the book at [relativePath] of the library at
/// [root], which was [was] when [loadEpubContents] read it, be [now]
/// ([rewriteEpub]); [at] is when.
Future<EpubRewriteResult> saveEpubContents({
  required String root,
  required String relativePath,
  required EpubContentsList was,
  required List<ContentsEntry> now,
  required NoteOperations ops,
  EpubDrafts drafts = const EpubDrafts.device(),
  DateTime? at,
}) => rewriteEpub(
  root: root,
  relativePath: relativePath,
  plan: _planner(was.digest, now, at ?? DateTime.now()),
  ops: ops,
  drafts: drafts,
);

/// A function of its own: the closure goes to an isolate, and holds nothing
/// but the list.
EpubPlanner _planner(String digest, List<ContentsEntry> now, DateTime at) =>
    (path) => planEpubContents(path, digest, now, at);

/// What loading a book's contents list came to.
typedef EpubContentsLoad = ({
  EpubContentsList? contents,
  EpubNotRewritten? failed,
});

/// The contents list of the book at [relativePath] of the library at [root],
/// to edit it; or why it cannot be edited, told before anything is changed.
Future<EpubContentsLoad> loadEpubContents({
  required String root,
  required String relativePath,
  EpubDrafts drafts = const EpubDrafts.device(),
}) async {
  try {
    if (await epubHasUnsavedChanges(root, relativePath, drafts)) {
      return (
        contents: null,
        failed: const EpubNotRewritten(EpubRewriteProblem.unsavedChanges),
      );
    }
    return (
      contents: await _loaded(epubPathIn(root, relativePath)),
      failed: null,
    );
  } on Object catch (error) {
    return (contents: null, failed: epubNotRewritten(error));
  }
}

/// A function of its own, so that the closure sent holds nothing else.
Future<EpubContentsList> _loaded(String path) => runApart(() {
  mustBeRewritable(path);
  return readEpubContentsNow(path);
});

/// The contents list of the book at [path]. Synchronous, for an isolate.
EpubContentsList readEpubContentsNow(String path) {
  final input = InputFileStream(path);
  try {
    return ContentsDocuments.of(EpubArchive.open(input)).list;
  } finally {
    input.closeSync();
  }
}
