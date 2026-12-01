/// The book opened from outside any library (#281), and the way in.
///
/// An EPUB another app hands over, or one Niman is launched with, is read
/// without joining a library: it has a screen of its own (`OutsideBookScreen`)
/// pushed over whatever was showing, as the files open outside any library
/// have (#77). One book is on it at a time; asking for another replaces the
/// one showing.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/outside_book_screen.dart';

/// A book asked to be read from outside any library.
final class OutsideBookRequest {
  /// Asks for the book at [path] (absolute), called [name] on screen when
  /// its file is not (the name a share came with).
  ///
  /// [consume] says the file is a copy the app made for this (a share's, in
  /// the cache): it is deleted when the screen lets the book go. A user's
  /// own file is never. [onConvert], when given, puts a button on the book to
  /// convert it into notes: it runs once the screen is closed, and then the
  /// file is its to keep or delete.
  new({required this.path, this.name, this.consume = false, this.onConvert});

  /// The book's absolute path.
  final String path;

  /// What the book is called, when its file is not.
  final String? name;

  /// Whether the file is a copy to delete when the book is let go.
  final bool consume;

  /// Converts the book into notes, with the path to read it from.
  final void Function(String path)? onConvert;

  bool _handedOver = false;
}

/// The book on the outside screen, and what keeps it there.
final class OutsideBook extends ChangeNotifier {
  /// The screen's state: [places] is where the books keep their place on
  /// this device, [cacheDir] where their pictures go, [readAloud] the
  /// engine they are read aloud with; the tests hand in their own.
  new({
    this.places = const OutsideBooks.device(),
    this.cacheDir = epubCacheDir,
    this.readAloud,
  });

  /// Where the books keep their place.
  final OutsideBooks places;

  /// Where the books' pictures are extracted.
  final Future<String> Function() cacheDir;

  /// The engine the books are read aloud with; null for the platform's.
  final ReadAloudEngine? readAloud;

  static const AppLogger _log = AppLogger(name: 'outside-book');

  OutsideBookRequest? _current;
  OutsideBookRequest? _converting;
  bool _showing = false;

  /// The book on screen, or null.
  OutsideBookRequest? get current => _current;

  /// Whether the screen is up.
  bool get showing => _showing;

  /// Shows [request]'s book, letting go of the one showing. True when the
  /// screen was not up: whoever asked pushes it.
  bool open(OutsideBookRequest request) {
    final before = _current;
    _current = request;
    // The same file asked again is not a file to let go.
    if (before != null && before.path != request.path) _letGo(before);
    final first = !_showing;
    _showing = true;
    notifyListeners();
    return first;
  }

  /// The reader asked to convert the book on screen: the file is the
  /// conversion's from here on, and the screen goes.
  void convert() {
    final book = _current;
    if (book == null || book.onConvert == null) return;
    book._handedOver = true;
    _converting = book;
  }

  /// The screen is gone: lets go of the book showing. Returns the request
  /// whose conversion was asked, to run now; null when none was.
  OutsideBookRequest? release() {
    final book = _current;
    _current = null;
    _showing = false;
    if (book != null) _letGo(book);
    final converting = _converting;
    _converting = null;
    return converting;
  }

  /// Deletes [book]'s file when it is a copy this screen was given, and its
  /// conversion has not taken it.
  void _letGo(OutsideBookRequest book) {
    if (!book.consume || book._handedOver) return;
    unawaited(_delete(book.path));
  }

  Future<void> _delete(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException catch (error) {
      _log.warning('could not delete $path: $error');
    }
  }
}

/// The app's one outside book.
final outsideBookProvider = Provider<OutsideBook>((ref) {
  final book = OutsideBook();
  ref.onDispose(book.dispose);
  return book;
});

/// Reads the EPUB at [path] without a library: in the outside screen, pushed
/// over whatever [context] shows, or in it already when it is up.
///
/// [name], [consume] and [onConvert] are the request's
/// ([OutsideBookRequest]). Completes when the screen is closed, and after
/// [onConvert] has been called, if the reader asked for it.
Future<void> openOutsideBook(
  BuildContext context,
  String path, {
  String? name,
  bool consume = false,
  void Function(String path)? onConvert,
}) async {
  final book = ProviderScope.containerOf(context).read(outsideBookProvider);
  final first = book.open(
    OutsideBookRequest(
      path: path,
      name: name,
      consume: consume,
      onConvert: onConvert,
    ),
  );
  if (!first) return;
  await Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const OutsideBookScreen()));
  final converting = book.release();
  converting?.onConvert?.call(converting.path);
}
