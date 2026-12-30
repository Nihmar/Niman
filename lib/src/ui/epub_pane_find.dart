/// What the book's pane holds of finding words in the book (#1498): the search
/// of the book on screen, its bar, and the hit of the library search it was
/// opened on (#1510). The pane only wires it in.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/range_highlight.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/epub_edit/replace/epub_replace_host.dart';
import 'package:niman/src/ui/epub_find.dart';
import 'package:niman/src/ui/epub_find_results.dart';
import 'package:niman/src/ui/reader_find_bar.dart';
import 'package:niman/src/ui/strings.dart';

/// The find of one book pane, over the books it shows.
final class EpubPaneFind extends ChangeNotifier {
  /// Finds in the book [view] shows, and replaces in it with [replace].
  new({required this.view, required this.replace});

  /// The read view of the book, null while there is none.
  final MarkdownReadViewState? Function() view;

  /// The replace in the whole book (#1537).
  final EpubReplaceHost replace;

  EpubFind? _find;
  bool _finding = false;

  /// Where the bar's field is asked for the keyboard.
  final ReaderFindFocus _focus = ReaderFindFocus();

  /// The words of the last hit of the library search the bar was opened on.
  List<String>? _taken;

  /// Whether there is a book to find in.
  bool get ready => _find != null;

  /// The hits, as the read view paints them.
  List<BlockMark> get marks => _find?.marks ?? const [];

  /// Finds in [document] from now on, the bar shut. It tells nobody: the
  /// pane is being built over the book.
  void attach(EpubDocument document) {
    detach();
    _find = EpubFind(
      document: document,
      topLine: () => view()?.topAnchor?.line,
      show: (line, at) => view()?.reveal(line, at: at),
    )..addListener(notifyListeners);
  }

  /// Lets go of the book's search, and shuts the bar.
  void detach() {
    _find
      ?..removeListener(notifyListeners)
      ..dispose();
    _find = null;
    _finding = false;
  }

  /// Opens the bar, or — when it is open — takes the keyboard back to its
  /// field, with its text selected.
  void open() {
    if (_find == null) return;
    _finding = true;
    _focus.raise();
    notifyListeners();
  }

  /// Shuts the bar, with its hits, and gives the keyboard back to the book.
  void close() {
    _finding = false;
    _find?.clear();
    notifyListeners();
    view()?.focus();
  }

  /// Whether [words] are those of a hit that was not taken yet.
  bool asked(List<String>? words) => words != null && !identical(words, _taken);

  /// Opens the bar on the first of [words], which a hit of the library search
  /// found, once the book is at its place: the first hit at or below it is
  /// the current one (#1510). Once for each hit asked for: a book read again,
  /// as after a rename, does not open a bar that was closed.
  void fromSearch(List<String>? words) {
    final find = _find;
    if (find == null || !asked(words)) return;
    _taken = words;
    final word = words!.firstOrNull ?? '';
    if (word.isEmpty) return;
    _finding = true;
    find.find(word);
  }

  /// The bar, null while it is shut.
  Widget? bar(BuildContext context) => switch (_find) {
    final find? when _finding => ReaderFindBar(
      source: find,
      onClose: close,
      focus: _focus,
      onList: () => unawaited(_showResults(context, find)),
      action: _replaceAction(context),
    ),
    _ => null,
  };

  /// The keys of the find and of the replace, while there is a book.
  Map<ShortcutActivator, VoidCallback> keys(BuildContext context) => {
    if (ready) ...{
      findInNoteKey(): open,
      replaceInNoteKey(): () => _openReplace(context),
      ?ctrlHReplaceKey(): () => _openReplace(context),
    },
  };

  /// The replace in the whole book, or why the book cannot be edited.
  ReaderFindAction _replaceAction(BuildContext context) {
    final (:run, :reason) = replace.edit.command;
    return (
      key: const Key('reader-find-replace'),
      icon: Icons.find_replace,
      tooltip: reason ?? AppStrings.epubReplaceTitle,
      run: run == null ? null : () => _openReplace(context),
    );
  }

  /// Opens the replace on the words of the find, which has the keyboard back
  /// when it is closed.
  void _openReplace(BuildContext context) => replace.open(
    context,
    query: _finding ? _find?.query ?? '' : '',
    onClosed: () => _finding ? _focus.raise() : view()?.focus(),
  );

  Future<void> _showResults(BuildContext context, EpubFind find) async {
    final width = context.size?.width ?? 0;
    final hit = await showEpubFindResults(
      context,
      find,
      action: width >= ReaderFindBar.roomForAction
          ? null
          : _replaceAction(context),
    );
    if (hit != null && identical(find, _find)) find.goTo(hit);
  }

  @override
  void dispose() {
    detach();
    _focus.dispose();
    super.dispose();
  }
}
