/// The book opened from outside any library (#281), and the way in.
///
/// An EPUB or a comic another app hands over, or one Niman is launched with,
/// is read without joining a library: it has a screen of its own
/// (`OutsideBookScreen`) pushed over whatever was showing, as the files open
/// outside any library have (#77). One book is on it at a time; asking for
/// another replaces the one showing.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/outside_book_screen.dart';

/// Adds a book to the library the app has open: asks where, copies it and
/// carries the place it was left at ([place], its place on this device).
/// Answers what is left to do once the outside screen is closed — open the
/// book where it went — or null when nothing was added: the question
/// dismissed, or the copy failed and was said.
typedef AddOutsideBook = Future<VoidCallback?> Function(
  BuildContext context,
  OutsideBookRequest book,
  OutsidePlace? place,
);

/// A book asked to be read from outside any library.
final class OutsideBookRequest {
  /// Asks for the book at [path] (absolute), called [name] on screen when
  /// its file is not (the name a share came with).
  ///
  /// [consume] says the file is a copy the app made for this (a share's, in
  /// the cache): it is deleted when the screen lets the book go. A user's
  /// own file is never. [onConvert], when given, puts a button on the book to
  /// convert it into notes: it runs once the screen is closed, and then the
  /// file is its to keep or delete. [onAddToLibrary], when given, puts a
  /// button on the screen that adds the book to the library: nothing outside
  /// one has annotations, marks or links to a place.
  new({
    required this.path,
    this.name,
    this.consume = false,
    this.onConvert,
    this.onAddToLibrary,
  });

  /// The book's absolute path.
  final String path;

  /// What the book is called, when its file is not.
  final String? name;

  /// Whether the file is a copy to delete when the book is let go.
  final bool consume;

  /// Converts the book into notes, with the path to read it from.
  final void Function(String path)? onConvert;

  /// Adds the book to the library; null when there is none to add it to.
  final AddOutsideBook? onAddToLibrary;

  bool _handedOver = false;
}

/// The book on the outside screen, and what keeps it there.
final class OutsideBook extends ChangeNotifier {
  /// The screen's state: [places] is where the books keep their place on
  /// this device, [cacheDir] where their pictures go, [comicCache] where a
  /// comic's pages go, [readAloud] the engine they are read aloud with; the
  /// tests hand in their own.
  new({
    this.places = const OutsideBooks.device(),
    this.cacheDir = epubCacheDir,
    this.comicCache = comicCacheDir,
    this.readAloud,
  });

  /// Where the books keep their place.
  final OutsideBooks places;

  /// Where the books' pictures are extracted.
  final Future<String> Function() cacheDir;

  /// Where the comics' manifests and pages are kept.
  final Future<String> Function() comicCache;

  /// The engine the books are read aloud with; null for the platform's.
  final ReadAloudEngine? readAloud;

  static const AppLogger _log = AppLogger(name: 'outside-book');

  OutsideBookRequest? _current;
  VoidCallback? _afterClose;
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
    _afterClose = () => book.onConvert?.call(book.path);
  }

  /// The reader added the book on screen to the library: [after] runs once
  /// the screen is closed, to open it there. The file stays what it was —
  /// the library holds its own copy — so a share's cache copy still goes.
  void added(VoidCallback after) {
    if (_current != null) _afterClose = after;
  }

  /// The screen is gone: lets go of the book showing. Returns what the
  /// reader asked to be done now that it is — the conversion, or opening the
  /// book added to the library —, or null when nothing was.
  VoidCallback? release() {
    final book = _current;
    _current = null;
    _showing = false;
    if (book != null) _letGo(book);
    final after = _afterClose;
    _afterClose = null;
    return after;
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
/// [name], [consume], [onConvert] and [onAddToLibrary] are the request's
/// ([OutsideBookRequest]). Completes when the screen is closed, and after
/// what the reader asked for has been done: the conversion called, or the
/// book added to the library opened.
Future<void> openOutsideBook(
  BuildContext context,
  String path, {
  String? name,
  bool consume = false,
  void Function(String path)? onConvert,
  AddOutsideBook? onAddToLibrary,
}) async {
  final book = ProviderScope.containerOf(context).read(outsideBookProvider);
  final first = book.open(
    OutsideBookRequest(
      path: path,
      name: name,
      consume: consume,
      onConvert: onConvert,
      onAddToLibrary: onAddToLibrary,
    ),
  );
  if (!first) return;
  await Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const OutsideBookScreen()));
  book.release()?.call();
}
