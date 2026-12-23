/// The shell's side of the Books place: the Shelf's state, made on the first
/// visit and kept with the shell, and what draws from it — the page in the
/// pane, the column in the left island, the Back the tab takes first.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/shelf/book/shelf_book_host.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';
import 'package:niman/src/ui/shelf/shelf_column.dart';
import 'package:niman/src/ui/shelf/shelf_place.dart';
import 'package:niman/src/ui/shelf/shelf_view.dart';

/// The Shelf of a library as the shell holds it.
final class ShellShelf {
  /// The Shelf of [session]'s library: [openFile] opens a book in its reader
  /// and [host] is what its pages need of the shell; [context] and [mounted]
  /// say where its pages and dialogs open.
  new({
    required this.session,
    required this.openFile,
    required this.host,
    required this.context,
    required this.mounted,
  });

  /// The open library.
  final LibrarySession session;

  /// Opens a file in its reader.
  final ValueChanged<String> openFile;

  /// What a library book's page needs of the shell.
  final ShelfBookHost host;

  /// Where the screens open.
  final BuildContext Function() context;

  /// Whether the shell is still up.
  final bool Function() mounted;

  final ShelfBack _back = ShelfBack();
  ShelfPlace? _place;

  /// Whether the column stands beside the page: what only the wide layout
  /// knows, and sets once it is made.
  bool Function() columnBeside = _never;

  static bool _never() => false;

  /// What the phone's page goes back by, while the Books are a page: the
  /// header carries the way back in its title row. Set by the phone's chrome.
  ValueListenable<VoidCallback?>? wayBack;

  /// Told when [columnBeside] may answer otherwise without the shell
  /// building: the column shown or hidden. Set with it, by the wide layout.
  Listenable Function() columnBesideChanges = _neverChanges;

  static Listenable _neverChanges() => const _Never();

  /// The Shelf's state: made when first asked for, which is the first visit
  /// to the Books, by the page or the column, whichever is built first.
  ShelfPlace get place => _place ??= _make();

  ShelfPlace _make() {
    final place = ShelfPlace(
      session: session,
      openFile: openFile,
      context: context,
      mounted: mounted,
      back: _back,
      host: host,
    );
    return place..addListener(() => _inside.value = place.inside);
  }

  final ValueNotifier<bool> _inside = ValueNotifier(false);

  /// Whether a page inside the Shelf, a book's or a catalog's, stands in the
  /// grid's place.
  ValueListenable<bool> get inside => _inside;

  /// The page of the Books, in the pane or as the phone's tab.
  ///
  /// It follows the column beside it itself: the page the shell kept is the
  /// one that shows or hides what the column offers.
  Widget page() => ListenableBuilder(
    listenable: columnBesideChanges(),
    builder: (context, _) {
      // What [columnBeside] answers from is the window and its theme.
      MediaQuery.sizeOf(context);
      Theme.of(context);
      return ShelfView(
        place: place,
        columnBeside: columnBeside(),
        wayBack: wayBack,
      );
    },
  );

  /// The column of the Books, under a header `headerHeight` tall; `onPicked`
  /// hears a row pressed.
  Widget column({
    required double headerHeight,
    required VoidCallback onPicked,
  }) =>
      ShelfColumn(place: place, headerHeight: headerHeight, onPicked: onPicked);

  /// Offers Back to the Shelf: true when something of its own took it.
  bool takeBack() => _back.take();

  /// Goes up from a page inside the Shelf: false on its grid.
  bool leavePage() => _back.leavePage();

  /// Goes back from the page the Shelf pushed over the shell: false with none
  /// on top.
  bool popPushed() => _place?.routes.popTop() ?? false;

  /// Lets go of the Shelf.
  void dispose() {
    _place?.dispose();
    _inside.dispose();
  }
}

/// A listenable that never tells.
final class _Never implements Listenable {
  const new();

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}
