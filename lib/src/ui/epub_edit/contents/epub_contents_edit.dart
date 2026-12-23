import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/epub/contents/contents_find.dart';
import 'package:niman/src/epub/contents/epub_contents_save.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_desk.dart';
import 'package:niman/src/ui/epub_edit/contents/edit_contents_view.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_host.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/shelf/rewrite/book_rewrite_flow.dart';
import 'package:niman/src/ui/strings.dart';

/// The editing of the contents list of the book a pane reads (#1539): its
/// command, in the head of the reader's own contents, and the way from there
/// to the book read again with the new list.
final class EpubContentsEdit {
  /// Edits the contents of the book of [_host].
  new(this._host);

  final EpubEditHost _host;
  bool _open = false;

  /// Has [contents] offer the command, and gives what the button of the
  /// contents does from [context]; null while there is nothing it could show.
  ///
  /// A book with no contents has a panel all the same where it can be given
  /// some.
  VoidCallback? offerIn(ReaderContents contents, BuildContext context) {
    final reason = _reason;
    contents.edit = (
      run: reason == null ? () => unawaited(begin(context)) : null,
      reason: reason,
    );
    return contents.canShow(ReaderPanelPart.contents)
        ? () => unawaited(contents.press(context))
        : null;
  }

  String? get _reason => _host.pane().saveSeams == null
      ? AppStrings.epubEditNeedsLibrary
      : _host.rewriteBar;

  /// Shows the editor, and writes what is changed into the book.
  Future<void> begin(BuildContext context) async {
    if (_open || _reason != null) return;
    _open = true;
    try {
      // The place read is a line of the book as it is now.
      await _host.changedOnDisk();
      final seams = await _host.pane().saveSeams?.call();
      final root = _host.positions?.root;
      final key = _host.positions?.keyOf(_host.path);
      if (seams == null || root == null || key == null) return;
      if (!context.mounted) return;
      final path = _host.path;
      final drafts = _host.drafts;
      await runRewrite<EpubContentsChange>(
        context,
        root: root,
        ops: seams.ops,
        ask: (context, {required root, required trash, required apply}) =>
            showEditContents(
              context,
              desk: ContentsDesk(
                load: () => loadEpubContents(
                  root: root,
                  relativePath: key,
                  drafts: drafts,
                ),
                apply: apply,
                here: (navigation) async {
                  final place = _host.placeRead;
                  return place == null
                      ? null
                      : await contentsHere(
                          path: path,
                          file: place.chapter,
                          line: place.line,
                          navigation: navigation,
                        );
                },
                headings: () => contentsHeadings(path),
                relocated: (entries) => contentsRelocated(path, entries),
                titleOf: _host.titleOf,
              ),
              trash: trash,
              page: !isWideShell(context),
            ),
        write: (root, ops, change) => saveEpubContents(
          root: root,
          relativePath: key,
          was: change.was,
          now: change.now,
          ops: ops,
          drafts: drafts,
        ),
        written: (done) => done.trashed
            ? AppStrings.epubDetailsSavedTrash
            : AppStrings.epubSaved,
      );
    } finally {
      _open = false;
      unawaited(_host.changedOnDisk());
    }
  }
}
