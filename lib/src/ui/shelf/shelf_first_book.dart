import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/ui/shelf/shelf_offer.dart';

/// Offers the Shelf once the library has a book (#1523).
///
/// It asks the index after each change until there is one, then no more for
/// that library. `offerShelf` sees to the offer being made once.
final class ShelfFirstBook {
  /// Watches [session]'s library; the offer opens in `context`, while
  /// `mounted`.
  new({required this.session, required this._context, required this._mounted}) {
    _events = session.events.listen((_) => unawaited(_look()));
    unawaited(_look());
  }

  /// The open library.
  final LibrarySession session;

  static const AppLogger _log = AppLogger(name: 'shelf');

  final BuildContext Function() _context;
  final bool Function() _mounted;
  late final StreamSubscription<int> _events;

  /// The library whose first book was found.
  LibraryShelf? _found;
  bool _looking = false;

  Future<void> _look() async {
    final settings = session.librarySettings;
    final shelf = settings.shelf;
    if (_looking || shelf == null || shelf == _found) return;
    if (!settings.features.value.isOn(LibraryFeature.readers)) return;
    // A library being read for the first time has the index to itself; the
    // end of the reading is an event too.
    if (session.indexProgress != null) return;
    _looking = true;
    try {
      if (!await shelf.hasBooks()) return;
      if (shelf.isDisposed || !_mounted()) return;
      _found = shelf;
      final context = _context();
      if (context.mounted) await offerShelf(context, session);
    } on Object catch (error) {
      if (!shelf.isDisposed) _log.warning('no look for a book: $error');
    } finally {
      _looking = false;
    }
  }

  /// Stops watching.
  void dispose() => unawaited(_events.cancel());
}
