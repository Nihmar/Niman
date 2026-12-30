import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/library/heading_link_rewrites.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Offers to follow a renamed heading in the links to it (#1460).
///
/// A heading edited while typing changes on every keystroke, and no other
/// note is touched for it. The moment it is settled is the one the note is
/// left at: a note that was edited while open and has been closed
/// (`NoteView.onEditedNoteClosed`) is compared with the headings it had when
/// it was opened, and when a heading's text changed in place, a snackbar asks
/// whether to update the links to it. Nothing is written unasked.
///
/// The links come from the index's edges to the note — no scan of the
/// library — and are rewritten through the write path a rename's rewrite of
/// links takes: history kept, index updated, the open notes' unsaved edits
/// saved first.
final class HeadingRenameOffers {
  /// Creates the offers for [controller]'s library.
  ///
  /// [saveOpen] writes the open notes' unsaved edits to disk; [onRewritten]
  /// tells the open notes the files changed under them.
  new({
    required this.controller,
    required this.saveOpen,
    required this.onRewritten,
    required this.context,
    required this.mounted,
  });

  /// The open library.
  final LibrarySession controller;

  /// Writes every open note's unsaved edits to disk.
  final Future<void> Function() saveOpen;

  /// The notes were rewritten on disk.
  final VoidCallback onRewritten;

  /// Where the question is put.
  final BuildContext Function() context;

  /// Whether the shell is still up.
  final bool Function() mounted;

  /// The most characters of a note whose headings are followed: past it the
  /// note is read once for its links and not twice for its headings.
  static const int lengthLimit = 4 << 20;

  static const AppLogger _log = AppLogger(name: 'headings');

  /// The headings each open note had when it was loaded, by library-relative
  /// path: read off the text the editor loaded, which is asked for no more.
  final Map<String, Future<List<OutlineEntry>>> _loaded = {};

  String? _relative(String path) {
    final root = controller.root;
    if (root == null || !isMarkdownNote(path)) return null;
    return p.isAbsolute(path)
        ? p.relative(path, from: root).replaceAll(r'\', '/')
        : path;
  }

  /// The note at [path] was loaded in an editor, [length] characters long,
  /// holding the text [text] gives: its headings are what a rename is
  /// measured against.
  ///
  /// They are read off that text — the editor's own, as it was on load — and
  /// not off the file, which an autosave of the very edit to be measured may
  /// have written by the time a read of it came back.
  void loaded(String path, int length, String Function() text) {
    final rel = _relative(path);
    if (rel == null) return;
    _loaded.remove(rel)?.ignore();
    if (length > lengthLimit) return;
    _loaded[rel] = _outlineOff(text());
  }

  /// The note at library-relative [from] is now at [to], or the folder is,
  /// and what is under it: the headings it was loaded with follow it.
  void moved(String from, String to) {
    for (final path in [..._loaded.keys]) {
      if (path != from && !path.startsWith('$from/')) continue;
      _loaded[to + path.substring(from.length)] = _loaded.remove(path)!;
    }
  }

  /// The note at [path], edited while it was open, has been closed and its
  /// last edit is on disk: asks about the links to a heading it renamed.
  void closed(String path) {
    final rel = _relative(path);
    final before = rel == null ? null : _loaded.remove(rel);
    if (rel == null || before == null) return;
    unawaited(
      before.then((outline) => _offer(rel, outline)).catchError(_failed),
    );
  }

  void _failed(Object error) => _log.warning('renamed headings: $error');

  /// The headings of [text], on a background isolate: the closure carries
  /// the text alone.
  static Future<List<OutlineEntry>> _outlineOff(String text) =>
      runApart(() => outlineOfText(text));

  Future<List<OutlineEntry>> _read(String rel) async =>
      await _outlineOff(await controller.ops!.readNote(rel));

  Future<void> _offer(String rel, List<OutlineEntry> before) async {
    final ops = controller.ops;
    if (ops == null) return;
    final plan = await ops.planHeadingLinks(rel, before, await _read(rel));
    if (plan == null || !mounted()) return;
    final messenger = ScaffoldMessenger.of(context());
    final renames = plan.renames;
    final notes = plan.paths.length;
    messenger.showSnackBar(
      SnackBar(
        persist: false,
        duration: const Duration(seconds: 15),
        content: Text(
          renames.length == 1
              ? AppStrings.headingLinksOffer(
                  renames.single.from,
                  renames.single.to,
                  notes,
                )
              : AppStrings.headingLinksOfferMany(renames.length, notes),
        ),
        action: SnackBarAction(
          label: AppStrings.headingLinksUpdate,
          onPressed: () => unawaited(_apply(plan, messenger)),
        ),
      ),
    );
  }

  Future<void> _apply(
    HeadingLinkPlan plan,
    ScaffoldMessengerState messenger,
  ) async {
    try {
      final report = await plan.apply(flushOpen: saveOpen);
      onRewritten();
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.headingLinksDone(report.changed))),
      );
    } on Object catch (error) {
      _failed(error);
    }
  }
}
