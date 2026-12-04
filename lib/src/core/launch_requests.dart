/// What reaches the running app from outside it (#41, #75): the file the
/// app started with, the later launches the first instance was handed,
/// and what is dropped on the window.
///
/// Files are opened by whoever is on screen to open them: the library's
/// shell, or, with no library, the screen that opens one. Folders the
/// same. The quick actions a later launch carries go the way the launch
/// flags always went, through the shortcut service. A book (`.epub`) or a
/// comic (`.cbz`, `.cbr`, `.cb7`, `.cbt`, #1420) a launch carries is not a
/// text file to open: it is read (#281), in the library's own pane when it is
/// inside the open library, else on a screen of its own over whatever shows,
/// and there an EPUB can be converted into notes (#1318). A dropped EPUB is
/// offered for conversion while a library is open, and read on its own with
/// none; a comic has no conversion, so a dropped one is read either way.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/comic/comic_files.dart';
import 'package:niman/src/core/launch_args.dart';
import 'package:path/path.dart' as p;

/// Whether [path] names an EPUB, which a launch reads rather than opens as
/// a text file, and which can be converted into notes.
bool isEpubFile(String path) => p.extension(path).toLowerCase() == '.epub';

/// Whether [path] names a book a launch reads rather than opens as a text
/// file: an EPUB or a comic archive (#1420).
bool isReadableBook(String path) => isEpubFile(path) || isComicFile(path);

/// A book to read (#281): the file at `path` (absolute), called `name` when
/// its file is not (the name a share came with), and a copy the app made for
/// it when `consume` is set (a share's, in the cache): whoever lets the book
/// go deletes it.
typedef LaunchedBook = ({String path, String? name, bool consume});

/// The requests that reach the app.
final class LaunchRequests {
  /// Requests for an app that started with `file` (null for none) and is
  /// handed [later] launches afterwards.
  new({String? file, Stream<LaunchArgs> later = const Stream.empty()})
    : _file = file != null && isReadableBook(file) ? null : file,
      _book = file != null && isReadableBook(file)
          ? (path: file, name: null, consume: false)
          : null,
      _later = later.asBroadcastStream() {
    _laterFiles = _later.listen((launch) {
      if (launch.openPath case final path?) openFile(path);
    });
  }

  String? _file;
  LaunchedBook? _book;
  final Stream<LaunchArgs> _later;
  late final StreamSubscription<LaunchArgs> _laterFiles;
  final StreamController<String> _files = StreamController.broadcast();
  final StreamController<LaunchedBook> _books = StreamController.broadcast();
  final StreamController<String> _folders = StreamController.broadcast();
  final StreamController<Uri> _pages = StreamController.broadcast();

  /// The file the app was started with, once; then null.
  String? consumeFile() {
    final file = _file;
    _file = null;
    return file;
  }

  /// The book the app was started with, once; then null. Asked for apart
  /// from [consumeFile]: a book is read, not opened as a text file (#281).
  LaunchedBook? consumeBook() {
    final book = _book;
    _book = null;
    return book;
  }

  /// Keeps [book] to hand [consumeBook] as the one the app started with: for a
  /// book that arrived while a library was on its way in, which the shell
  /// takes once it is up.
  // ignore: use_setters_to_change_properties
  void keepBook(LaunchedBook book) => _book = book;

  /// Files to open: the ones later launches asked for, and the ones
  /// dropped on the window.
  Stream<String> get files => _files.stream;

  /// Books to read: the ones later launches asked for (#281). A dropped
  /// book comes as a [folders] entry.
  Stream<LaunchedBook> get books => _books.stream;

  /// Folders dropped on the window (#75).
  Stream<String> get folders => _folders.stream;

  /// Web pages dropped on the window as links, to capture (#531).
  Stream<Uri> get pages => _pages.stream;

  /// Every later launch: the window should come to the front for each,
  /// whatever it asked. A drop needs no such thing — the window is
  /// where it landed.
  Stream<void> get arrivals => _later.map((_) {});

  /// Asks for the file at [path] (absolute) to be opened: a book or a comic,
  /// to be read instead (#281).
  void openFile(String path) {
    if (isReadableBook(path)) {
      openBook((path: path, name: null, consume: false));
    } else {
      _files.add(path);
    }
  }

  /// Asks for [book] to be read: one another app opened on Android, whose
  /// copy in the cache is the app's to delete.
  void openBook(LaunchedBook book) => _books.add(book);

  /// Asks for the folder at [path] (absolute) to be opened.
  void openFolder(String path) => _folders.add(path);

  /// Asks for the page at [url] to be captured.
  void capturePage(Uri url) => _pages.add(url);

  /// Who takes the dropped files nothing opens or imports — a PDF, a
  /// picture, an archive — to attach them to the note on screen (#1250):
  /// the library's shell, while it is up. It answers whether a note took
  /// them.
  Future<bool> Function(List<String> paths)? attachHandler;

  /// Asks for the files at [paths] to be attached to the note on screen:
  /// false when there is none to take them.
  Future<bool> attachFiles(List<String> paths) async =>
      await attachHandler?.call(paths) ?? false;

  /// Who takes the web pages (`.html`) dropped on the window, to ask what to
  /// do with them (#1293): the library's shell, while it is up. It answers
  /// whether it took them.
  Future<bool> Function(List<String> paths)? pageHandler;

  /// Offers the web pages at [paths] to be converted, attached or both:
  /// false when nobody is there to ask (no library open), and they are
  /// left to what a drop of any other file does.
  Future<bool> offerPages(List<String> paths) async =>
      await pageHandler?.call(paths) ?? false;

  /// Stops taking requests.
  Future<void> dispose() async {
    await _laterFiles.cancel();
    await _files.close();
    await _books.close();
    await _folders.close();
    await _pages.close();
  }
}

/// The app's launch requests; none unless `main` hands some in.
final launchRequestsProvider = Provider<LaunchRequests>((ref) {
  final requests = LaunchRequests();
  ref.onDispose(() => unawaited(requests.dispose()));
  return requests;
});
