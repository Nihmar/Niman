/// The screen of the book or the comic opened from outside any library
/// (#281, #1420).
///
/// The book is read by the pane a library's books are, in the look kept on
/// this device (`OutsideEpubLook`, `OutsideComicLook` for a comic), and it
/// keeps its place there too (`OutsideBooks`), and the choice made for a
/// comic. What goes is everything that needs a library: no links to a place,
/// no annotations, no marks. It can be read in full screen, and Back leaves
/// that first. With a library open the screen's bar offers *Add to library*,
/// which is how a book gets them.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/comic/comic_files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/reading/outside_book_key.dart';
import 'package:niman/src/reading/outside_comic_look.dart';
import 'package:niman/src/reading/outside_epub_look.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/ui/comic_look_sheet.dart';
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/epub_look_sheet.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/full_screen.dart';
import 'package:niman/src/ui/outside_book.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/title_bar.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

/// The book on [outsideBookProvider], read.
final class OutsideBookScreen extends ConsumerStatefulWidget {
  /// The screen over the app's outside book.
  const new({super.key});

  @override
  ConsumerState<OutsideBookScreen> createState() => _OutsideBookScreenState();
}

final class _OutsideBookScreenState extends ConsumerState<OutsideBookScreen> {
  static const AppLogger _log = AppLogger(name: 'outside-book');

  late final OutsideBook _book;
  late final WindowController _window;
  late final OutsideEpubLook _look;
  late final OutsideComicLook _comicLook;

  /// What holds the screen: the book's pane, and whether the system's bars
  /// are gone with it, or null.
  final ValueNotifier<BookScreen?> _fullScreen = ValueNotifier<BookScreen?>(
    null,
  );
  bool _taken = false;

  /// The request the key was asked for, and the key: null while it is
  /// worked out, and when the file gives none.
  OutsideBookRequest? _keyed;
  String? _key;
  bool _keyKnown = false;
  bool _lookShown = false;
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    _book = ref.read(outsideBookProvider);
    _window = ref.read(windowControllerProvider);
    final themes = ref.read(librarySessionProvider).appSettings;
    _look = OutsideEpubLook(_book.places, themes);
    _comicLook = OutsideComicLook(_book.places, themes);
    _fullScreen.addListener(_onFullScreen);
    _book.addListener(_onBook);
    unawaited(_showLook());
    _follow();
  }

  @override
  void dispose() {
    _book.removeListener(_onBook);
    _fullScreen
      ..removeListener(_onFullScreen)
      ..dispose();
    if (_taken) applyFullScreen(_window, on: false);
    // After the frame: the books under this screen listen to the look, and
    // the tree is locked while it is taken down.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _look.hide();
      _comicLook.hide();
    });
    super.dispose();
  }

  void _onFullScreen() {
    final on = _fullScreen.value?.immersive ?? false;
    if (on == _taken) return;
    _taken = on;
    applyFullScreen(_window, on: on);
  }

  void _onBook() {
    if (!mounted) return;
    setState(_follow);
  }

  Future<void> _showLook() async {
    // Both are over their library's while the screen is up: the book on it
    // may be asked for again as the other kind.
    await Future.wait([_look.show(), _comicLook.show()]);
    if (mounted) setState(() => _lookShown = true);
  }

  /// Works out the key of the book now asked for, when it is another.
  void _follow() {
    final request = _book.current;
    if (request == null || request == _keyed) return;
    _keyed = request;
    _key = null;
    _keyKnown = false;
    // A new book leaves full screen as the old one's pane goes.
    unawaited(_keyOf(request));
  }

  Future<void> _keyOf(OutsideBookRequest request) async {
    String? key;
    try {
      key = await outsideBookKey(request.path);
    } on Object catch (error) {
      // A file that cannot be read: the pane says so, and keeps no place.
      _log.warning('no key for ${request.path}: $error');
    }
    if (!mounted || _keyed != request) return;
    setState(() {
      _key = key;
      _keyKnown = true;
    });
  }

  void _convert() {
    _book.convert();
    Navigator.of(context).pop();
  }

  /// Adds the book to the library and leaves the screen, which opens it there
  /// once it is gone. The screen stays as it was when nothing was added.
  Future<void> _addToLibrary() async {
    final request = _book.current;
    final add = request?.onAddToLibrary;
    if (request == null || add == null || _adding) return;
    final key = _key;
    setState(() => _adding = true);
    VoidCallback? after;
    try {
      after = await add(
        context,
        request,
        key == null ? null : OutsidePlace(_book.places, key),
      );
    } finally {
      if (mounted) setState(() => _adding = false);
    }
    if (after == null || !mounted) return;
    if (_book.current != request) {
      // Another book was asked for meanwhile: this one is in the library
      // all the same, and the screen is for the new one.
      after();
      return;
    }
    _book.added(after);
    Navigator.of(context).pop();
  }

  /// The buttons of the screen's bar.
  List<Widget> _actions(OutsideBookRequest? request) => [
    if (request?.onAddToLibrary != null)
      IconButton(
        key: const Key('outside-book-add'),
        icon: const Icon(Icons.library_add_outlined),
        tooltip: AppStrings.addBookToLibrary,
        // Once the place is known: it is what goes with the book.
        onPressed: _keyKnown && !_adding ? _addToLibrary : null,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final request = _book.current;
    final title = request == null
        ? ''
        : p.basenameWithoutExtension(request.name ?? request.path);
    return PopScope(
      // Back leaves full screen first, then closes the screen. Not a
      // `canPop` that follows the full screen: a pane disposed in it clears
      // the notifier while the tree is locked, and nothing may rebuild then.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_fullScreen.value != null) {
          _fullScreen.value = null;
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: _window.customTitleBar
            ? null
            : AppBar(
                title: Text(title, key: const Key('outside-book-title')),
                actions: _actions(request),
              ),
        body: Column(
          children: [
            if (_window.customTitleBar)
              SlimTitleBar(
                key: const Key('outside-book-bar'),
                title: title,
                window: _window,
                actions: _actions(request),
                leading: BackButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            Expanded(
              child: request == null || !_keyKnown || !_lookShown
                  ? const Center(
                      child: CircularProgressIndicator(
                        key: Key('outside-book-loading'),
                      ),
                    )
                  : _pane(request),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pane(OutsideBookRequest request) {
    final key = _key;
    if (isComicFile(request.path)) return _comicPane(request, key);
    return EpubPane(
      // A book asked for after another is a pane of its own: the old one
      // flushes its place as it goes.
      key: ObjectKey(request),
      path: request.path,
      cacheDir: _book.cacheDir,
      readAloud: _book.readAloud,
      outside: key == null ? null : OutsidePlace(_book.places, key),
      onEditLook: (anchor) =>
          unawaited(showEpubLookSheet(context, source: _look, anchor: anchor)),
      onTextScale: _look.keepTextScale,
      onProgressView: _look.keepProgressView,
      fullScreen: _fullScreen,
      onConvert: request.onConvert == null ? null : _convert,
    );
  }

  /// The comic, read with no library: its place and its choices are the
  /// device's, and the look sheet sets the look of the comics opened this
  /// way.
  Widget _comicPane(OutsideBookRequest request, String? key) => ComicPane(
    key: ObjectKey(request),
    path: request.path,
    cacheDir: _book.comicCache,
    outside: key == null ? null : OutsidePlace(_book.places, key),
    onEditLook: (anchor, comic) => unawaited(
      showComicLookSheet(
        context,
        source: _comicLook,
        target: comic,
        anchor: anchor,
      ),
    ),
    fullScreen: _fullScreen,
  );
}
