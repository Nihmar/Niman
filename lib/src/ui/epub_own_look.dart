/// The look one open book is drawn in: the books' own, with what was chosen
/// for this one over it.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/epub/epub_book_choice.dart';
import 'package:niman/src/epub/epub_book_looks.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_looks.dart';

/// The look of the book a pane shows; tells of its changes, the books' too.
final class EpubOwnLook extends ChangeNotifier {
  /// A look whose choices are kept in [store].
  new({this.store = const EpubBookLooks.device()}) {
    EpubLooks.revision.addListener(notifyListeners);
  }

  /// Where the choices are kept.
  final EpubBookLooks store;

  /// By book: one can be open in two panes, and looks the same in both.
  static final Map<String, List<EpubOwnLook>> _open = {};

  /// The look of the book [key], while a pane has it open.
  static EpubOwnLook? of(String key) => _open[key]?.last;

  String? _key;
  EpubBookChoice _choice = const EpubBookChoice();
  ({EpubLook shared, EpubBookChoice choice, EpubLook look})? _made;

  /// Whether the book can have choices of its own: it has somewhere to keep
  /// them under.
  bool get possible => _key != null;

  /// What was chosen for the book.
  EpubBookChoice get choice => _choice;

  /// The look the book is drawn in.
  EpubLook get look {
    final shared = EpubLooks.look;
    final made = _made;
    if (made != null && made.shared == shared && made.choice == _choice) {
      return made.look;
    }
    final look = _choice.over(shared);
    _made = (shared: shared, choice: _choice, look: look);
    return look;
  }

  /// The book is [key] now, null for one with nowhere to keep a choice: its
  /// choices are read.
  Future<void> open(String? key) async {
    _close();
    _key = key;
    if (key == null) return _show(const EpubBookChoice());
    (_open[key] ??= []).add(this);
    final choice = await store.read(key);
    if (_key == key) _show(choice);
  }

  /// Sets the book as [look], [from] the look it has: what differs is its own
  /// from now on. Not [kept] while a slider still moves.
  void change(EpubLook from, EpubLook look, {bool kept = true}) =>
      _set(_choice.changed(from, look), kept: kept);

  /// Drops the book's choices: it looks as the others do.
  void clear() => _set(const EpubBookChoice(), kept: true);

  void _set(EpubBookChoice choice, {required bool kept}) {
    final key = _key;
    if (key == null) return;
    for (final look in _open[key]!) {
      look._show(choice);
    }
    if (kept) unawaited(store.write(key, choice));
  }

  void _show(EpubBookChoice choice) {
    if (choice == _choice) return;
    _choice = choice;
    notifyListeners();
  }

  void _close() {
    final open = _open[_key];
    if (open != null && open.remove(this) && open.isEmpty) _open.remove(_key);
    _key = null;
  }

  @override
  void dispose() {
    _close();
    EpubLooks.revision.removeListener(notifyListeners);
    super.dispose();
  }
}
