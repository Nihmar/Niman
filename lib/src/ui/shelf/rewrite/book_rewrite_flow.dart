/// Writing a change into a book of the library, from what asks for it to
/// what is said at the end.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/rewrite/book_rewrite_words.dart';

/// Whether [book] can be written again with a change: only an EPUB, which
/// holds its cover and what it says of itself apart from its pages.
bool canRewriteBook(ShelfBook book) => book.kind == BookKind.epub;

/// Asks for a change with [ask] and has [write] put it into a book of the
/// library [session] has open; nothing while none is.
///
/// [ask] is given the library's folder, whether the book as it was will be in
/// the trash, and what writes the change; it answers what that came to, or
/// null when it was left. The end is said in a message: [written] when the
/// book has the change, and the reason when what asked went away before it
/// could say it, as a sheet dragged down while the book is written does.
///
/// The library's index hears of the new file as of any other: the caller has
/// nothing to refresh.
Future<void> runBookRewrite<T>(
  BuildContext context, {
  required LibrarySession session,
  required Future<EpubRewritten?> Function(
    BuildContext context, {
    required String root,
    required bool trash,
    required Future<EpubRewriteResult> Function(T change) apply,
  })
  ask,
  required Future<EpubRewriteResult> Function(
    String root,
    NoteOperations ops,
    T change,
  )
  write,
  required String Function(EpubRewritten result) written,
}) async {
  final root = session.root;
  final ops = session.ops;
  if (root == null || ops == null) return;
  await runRewrite(
    context,
    root: root,
    ops: ops,
    ask: ask,
    write: write,
    written: written,
  );
}

/// [runBookRewrite] in the library at [root], whose operations are [ops].
Future<void> runRewrite<T>(
  BuildContext context, {
  required String root,
  required NoteOperations ops,
  required Future<EpubRewritten?> Function(
    BuildContext context, {
    required String root,
    required bool trash,
    required Future<EpubRewriteResult> Function(T change) apply,
  })
  ask,
  required Future<EpubRewriteResult> Function(
    String root,
    NoteOperations ops,
    T change,
  )
  write,
  required String Function(EpubRewritten result) written,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final trash = await ops.trashEnabled;
  if (!context.mounted) return;
  Future<EpubRewriteResult>? writing;
  final done = await ask(
    context,
    root: root,
    trash: trash,
    apply: (change) async {
      final result = await (writing = write(root, ops, change));
      writing = null;
      return result;
    },
  );
  final result = done ?? await writing;
  if (result == null) return;
  messenger?.showSnackBar(
    SnackBar(
      content: Text(switch (result) {
        final EpubRewritten done => written(done),
        final EpubNotRewritten failed => bookRewriteFailureWords(failed),
      }),
    ),
  );
}
