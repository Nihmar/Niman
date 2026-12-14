/// A comic read page by page from a catalog, on a page of its own (#1526).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/library_books.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/pages/online_comic.dart';
import 'package:niman/src/reading/online_comic_places.dart';
import 'package:niman/src/reading/outside_comic_look.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/comic_look_sheet.dart';
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/full_screen.dart' show BookScreen;
import 'package:niman/src/ui/reader_screen_frame.dart';
import 'package:niman/src/ui/shelf/catalog_probe_text.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs.dart';
import 'package:niman/src/ui/shelf/shelf_page_closing.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';

/// The comic [entry] of [catalog], read from the catalog without downloading
/// it, over the whole app.
///
/// It reads in the pane the archives are read in, in the look kept on this
/// device for comics read outside a library (`OutsideComicLook`), with its
/// place and its choices kept on the device too (`OnlineComicPlaces`), and
/// the screen's bar, full screen and Back are the outside screen's
/// (`ReaderScreenFrame`). What needs a file or a library — the system's
/// application, a link, a note on a page — is greyed, as it is outside a
/// library, since the pane is not given any.
///
/// The engine that fetches the pages is [books]', the library's. When the
/// library closes or another is opened, the catalog is removed, its address or
/// its user changes, or its feature is turned off, the screen goes: it never
/// reads on with an engine that was disposed, nor with a user's pages under
/// another's. A new password or certificate does not close it.
final class OnlineComicScreen extends ConsumerStatefulWidget {
  /// The screen for [entry] of [catalog] in [session]'s library, whose
  /// engine is [books].
  const new({
    required this.session,
    required this.books,
    required this.catalog,
    required this.entry,
    super.key,
  });

  /// The open library.
  final LibrarySession session;

  /// The engine of the library the comic was asked for in.
  final LibraryBooks books;

  /// The catalog the comic is of.
  final Catalog catalog;

  /// The comic.
  final OpdsEntry entry;

  @override
  ConsumerState<OnlineComicScreen> createState() => _OnlineComicScreenState();
}

final class _OnlineComicScreenState extends ConsumerState<OnlineComicScreen> {
  static const AppLogger _log = AppLogger(name: 'online-comic');

  late final WindowController _window;
  late final OutsideComicLook _look;
  late final ShelfCatalogs _catalogs;
  final ValueNotifier<BookScreen?> _fullScreen = ValueNotifier<BookScreen?>(
    null,
  );
  OnlineComic? _comic;
  OutsidePlace? _place;
  OpdsFailure? _failure;
  bool _closing = false;
  bool _disposed = false;

  /// Which opening counts: a retry takes the next, and the answer of an
  /// older one is let go.
  int _opens = 0;

  @override
  void initState() {
    super.initState();
    _window = ref.read(windowControllerProvider);
    _look = OutsideComicLook(widget.books.places, widget.session.appSettings);
    _catalogs = ShelfCatalogs(widget.session)..addListener(_check);
    unawaited(_open());
  }

  @override
  void dispose() {
    _disposed = true;
    _opens++;
    _catalogs
      ..removeListener(_check)
      ..dispose();
    _fullScreen.dispose();
    super.dispose();
  }

  /// Goes when what the screen reads from is gone: the library, the catalog,
  /// the feature, or the catalog's address or user — the sync brought
  /// another —, which is another catalog to read from. A password or a
  /// certificate that changed is the same one: the reading goes on, with the
  /// account of now.
  void _check() {
    if (_closing || !mounted) return;
    final current = _catalogs.byId(widget.catalog.id);
    final gone =
        _catalogs.loaded &&
        (!_catalogs.enabled ||
            current == null ||
            current.url != widget.catalog.url ||
            current.user != widget.catalog.user);
    final replaced = !identical(_catalogs.books, widget.books);
    if (gone || replaced) {
      _closing = true;
      closeShelfPage(context);
    }
  }

  Future<void> _open() async {
    final open = ++_opens;
    setState(() {
      _comic = null;
      _failure = null;
    });
    try {
      final comic = await widget.books.readOnline(widget.catalog, widget.entry);
      if (_disposed || open != _opens) {
        unawaited(comic.close());
        return;
      }
      final positions = ReadingPositions(widget.books.root);
      final key = onlineComicKey(widget.catalog.id, widget.entry.id);
      setState(() {
        _comic = comic;
        _place = OutsidePlace(
          OnlineComicPlaces(
            device: widget.books.places,
            key: key,
            serverPage: comic.resumePage,
            positions: positions,
            inLibrary: () =>
                widget.books.origins.pathOf(widget.catalog.id, widget.entry.id),
          ),
          key,
        );
      });
    } on OpdsFailure catch (failure) {
      if (_disposed || open != _opens) return;
      _log.warning('the pages were not listed: ${failure.runtimeType}');
      setState(() => _failure = failure);
    } on Object catch (error) {
      // The engine went with the library: the screen goes with it.
      _log.warning('the comic was not opened: ${error.runtimeType}');
      if (!mounted || open != _opens || _closing) return;
      _closing = true;
      closeShelfPage(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final comic = _comic;
    final failure = _failure;
    return ReaderScreenFrame(
      title: widget.entry.title,
      window: _window,
      fullScreen: _fullScreen,
      looks: [_look],
      titleKey: const Key('online-comic-title'),
      barKey: const Key('online-comic-bar'),
      loadingKey: const Key('online-comic-loading'),
      body: failure != null
          ? _OpenFailure(failure: failure, onRetry: () => unawaited(_open()))
          : comic == null
          ? null
          : ComicPane(
              // A comic opened again is a pane of its own.
              key: ObjectKey(comic),
              name: widget.entry.title,
              opener: () async => comic,
              outside: _place,
              onEditLook: (anchor, target) => unawaited(
                showComicLookSheet(
                  context,
                  source: _look,
                  target: target,
                  anchor: anchor,
                ),
              ),
              fullScreen: _fullScreen,
            ),
    );
  }
}

/// Why the pages could not be listed, in words, with **Retry**.
final class _OpenFailure extends StatelessWidget {
  const new({required this.failure, required this.onRetry});

  final OpdsFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = catalogFailureText(failure);
    final message = switch (failure) {
      OpdsProtocolFailure() ||
      OpdsParseFailure() => AppStrings.catalogPagesNotListed,
      _ => text.message,
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          key: const Key('online-comic-failure'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(text.icon, size: 36, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
            if (text.detail case final detail?)
              Text(
                detail,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 16),
            OutlinedButton(
              key: const Key('online-comic-retry'),
              onPressed: onRetry,
              child: Text(AppStrings.actionRetry),
            ),
          ],
        ),
      ),
    );
  }
}
