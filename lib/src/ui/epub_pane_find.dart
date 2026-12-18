/// What the book's pane holds of finding words in the book (#1498): the search
/// of the book on screen, its bar, and the hit of the library search it was
/// opened on (#1510). The pane only wires it in.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/range_highlight.dart';
import 'package:niman/src/ui/epub_find.dart';
import 'package:niman/src/ui/epub_find_results.dart';
import 'package:niman/src/ui/reader_find_bar.dart';

/// The find of one book pane, over the books it shows.
final class EpubPaneFind extends ChangeNotifier {
  /// Finds in the book [view] shows.
  new({required this.view});

  /// The read view of the book, null while there is none.
  final MarkdownReadViewState? Function() view;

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
      show: (place) => view()?.showAnchor(place),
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
    ),
    _ => null,
  };

  Future<void> _showResults(BuildContext context, EpubFind find) async {
    final hit = await showEpubFindResults(context, find);
    if (hit != null && identical(find, _find)) find.goTo(hit);
  }

  @override
  void dispose() {
    detach();
    _focus.dispose();
    super.dispose();
  }
}
