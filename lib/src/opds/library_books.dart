/// What a library keeps of its catalogs' books (#1521).
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/bounded_folder_cache.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_cache_names.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/download/book_download.dart';
import 'package:niman/src/opds/download/book_download_failure.dart';
import 'package:niman/src/opds/download/book_downloads.dart';
import 'package:niman/src/opds/download/book_origin_index.dart';
import 'package:niman/src/opds/download/download_cancelled.dart';
import 'package:niman/src/opds/download/downloaded_book.dart';
import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/pages/online_comic.dart';
import 'package:niman/src/opds/pages/online_comics.dart';
import 'package:niman/src/opds/pages/online_page_cache.dart';
import 'package:niman/src/opds/pages/page_directory.dart';
import 'package:niman/src/opds/thumbnails/catalog_thumbnails.dart';
import 'package:niman/src/opds/thumbnails/thumbnail_directory.dart';
import 'package:niman/src/opds/thumbnails/thumbnail_request.dart';
import 'package:niman/src/reading/online_comic_places.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/reading/outside_place_carry.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:path/path.dart' as p;

/// The downloads, the origins of the books and the thumbnails of one open
/// library, beside its [CatalogService]: made when the library's settings
/// are attached and disposed with them, so that a download goes on when the
/// user leaves the tab or the window changes shape, and stops — cleaning up
/// after itself — when the library closes.
///
/// Nothing is read or made on disk until it is first used: the registry of
/// downloads, the index of origins and the thumbnails are each made on their
/// first ask, and the thumbnail folder is only looked up then.
final class LibraryBooks {
  /// The books of the library at [root].
  ///
  /// `_wrote` tells the library's index of the files written, which the
  /// watcher alone does not see on every platform; `_cacheDirectory` is where
  /// the device keeps thumbnails and `_pagesDirectory` the pages of the comics
  /// read online; [places] is where it keeps their place. The sync, made after
  /// the settings, is handed over with [followSync].
  new({
    required this.root,
    required this._config,
    required this.catalogs,
    required this._wrote,
    this._cacheDirectory = thumbnailCacheDirectory,
    this._pagesDirectory = pageCacheDirectory,
    this.places = const OutsideBooks.device(),
  }) {
    _accounts = catalogs.accountChanges.listen(_forget);
  }

  /// The library's absolute path.
  final String root;

  /// The library's catalogs.
  final CatalogService catalogs;

  /// Where this device keeps the place of a comic read online, which goes to
  /// the library with the comic when it is downloaded.
  final OutsideBooks places;

  final LibraryConfigRepo _config;
  final Future<void> Function(String root, List<String> files) _wrote;
  final Future<Directory> Function() _cacheDirectory;
  final Future<Directory> Function() _pagesDirectory;
  final StreamController<BookDownloadFailure> _failures =
      StreamController<BookDownloadFailure>.broadcast();
  final StreamController<Set<String>> _synced =
      StreamController<Set<String>>.broadcast();
  late final StreamSubscription<String> _accounts;
  StreamSubscription<Set<String>>? _sync;
  BookDownloads? _downloads;
  BookOriginIndex? _origins;
  Future<CatalogThumbnails>? _thumbnails;
  Future<BoundedFolderCache>? _files;
  CatalogThumbnails? _thumbnailsMade;
  Future<OnlinePageCache>? _pages;
  Future<OnlineComics>? _comics;
  OnlineComics? _comicsMade;
  final Set<Future<void>> _seeing = {};
  bool _disposed = false;

  static const AppLogger _log = AppLogger(name: 'opds-books');

  /// The downloads running; made on the first ask.
  BookDownloads get downloads => _downloads ??= BookDownloads(
    libraryRoot: root,
    config: _config,
    catalogs: catalogs,
  );

  /// Which entry of which catalog is a file of the library, and where; made
  /// on the first ask and not read until `refresh()`.
  BookOriginIndex get origins =>
      _origins ??= BookOriginIndex(root: root, syncChanges: _synced.stream);

  /// Follows [changes], the library-relative paths the sync wrote here: a
  /// book, or the record of one, that comes with it is in the [origins] from
  /// then on. The index of origins may have been made already — the Shelf can
  /// be on screen while the library opens — and hears it all the same.
  void followSync(Stream<Set<String>> changes) {
    if (_disposed) return;
    unawaited(_sync?.cancel());
    _sync = changes.listen(_synced.add);
  }

  /// The books that did not come, wherever the user is by then.
  Stream<BookDownloadFailure> get failures => _failures.stream;

  /// Starts taking [acquisition] of [entry] from [catalog] into the library
  /// (see `BookDownloads.start`), and sees it through: a book that is in is
  /// told to the library's index, one that fails is said on [failures], with
  /// a retry where trying again may help. A download already running is the
  /// answer.
  BookDownload download({
    required Catalog catalog,
    required OpdsEntry entry,
    required OpdsAcquisition acquisition,
    required String defaultFolder,
    required String unknownAuthor,
  }) {
    final running = downloads.activeFor(catalog.id, entry.id);
    final started = downloads.start(
      catalog: catalog,
      entry: entry,
      acquisition: acquisition,
      defaultFolder: defaultFolder,
      unknownAuthor: unknownAuthor,
    );
    if (running == null) {
      final seen = _seeThrough(started, catalog, entry, () {
        // The offer may outlive the library it was made for.
        if (_disposed) return;
        download(
          catalog: catalog,
          entry: entry,
          acquisition: acquisition,
          defaultFolder: defaultFolder,
          unknownAuthor: unknownAuthor,
        );
      });
      _seeing.add(seen);
      unawaited(seen.whenComplete(() => _seeing.remove(seen)));
    }
    return started;
  }

  /// Completes once every download started so far has been seen through: told
  /// to the index, its place carried, or its failure said.
  @visibleForTesting
  Future<void> get seen => Future.wait([..._seeing]);

  Future<void> _seeThrough(
    BookDownload download,
    Catalog catalog,
    OpdsEntry entry,
    void Function() again,
  ) async {
    try {
      await _told(await download.result, catalog, entry);
    } on DownloadCancelled {
      // The user's own word, or the library closing: nothing to say.
    } on OpdsFailure catch (failure) {
      if (_disposed || _failures.isClosed) return;
      _failures.add(
        BookDownloadFailure(
          title: download.title,
          failure: failure,
          retry: _canRetry(failure) ? again : null,
        ),
      );
    }
  }

  /// A network that was down or a server that failed may come back; a
  /// refused password, a certificate, a full disk or a book that is not
  /// there do not, by trying again.
  static bool _canRetry(OpdsFailure failure) => failure is OpdsNetworkFailure;

  Future<void> _told(
    DownloadedBook book,
    Catalog catalog,
    OpdsEntry entry,
  ) async {
    try {
      await _wrote(root, [
        p.joinAll([root, ...book.path.split('/')]),
      ]);
    } on Object catch (error) {
      // The book is in the library: the watcher, or the next walk, finds it.
      _log.warning('the index was not told of a book: $error');
    }
    // A comic that was being read online goes on from where it was left.
    if (entry.pageStream != null) {
      await carryPlaceToLibrary(
        place: OutsidePlace(places, onlineComicKey(catalog.id, entry.id)),
        positions: ReadingPositions(root),
        path: book.path,
        keepTheLibrarys: true,
      );
    }
  }

  /// A request for [link]'s image, for a row or a page; made when the
  /// thumbnails are first asked for. Cancelling it before the cache is found
  /// stops it from going out.
  ThumbnailRequest thumbnail(Catalog catalog, OpdsLink link) {
    ThumbnailRequest? inner;
    var cancelled = false;
    Future<Uint8List?> ask() async {
      try {
        final thumbnails = await _thumbnailsReady();
        if (cancelled || _disposed) return null;
        return await (inner = thumbnails.request(catalog, link)).bytes;
      } on Object catch (error) {
        _log.warning('a thumbnail was not asked for: ${error.runtimeType}');
        return null;
      }
    }

    return ThumbnailRequest(ask(), () {
      cancelled = true;
      inner?.cancel();
    });
  }

  /// The folder of the thumbnails, one cache for the thumbnails and for the
  /// dropping of a catalog's, so that what one counts the other knows.
  Future<BoundedFolderCache> _thumbnailFiles() => _files ??= () async {
    return BoundedFolderCache(await _cacheDirectory(), name: 'opds-thumbnails');
  }();

  Future<CatalogThumbnails> _thumbnailsReady() => _thumbnails ??= () async {
    final made = CatalogThumbnails(
      cache: await _thumbnailFiles(),
      accessOf: catalogs.access,
    );
    _thumbnailsMade = made;
    if (_disposed) made.close();
    return made;
  }();

  /// Opens the comic [entry] of [catalog] serves page by page, to be read
  /// without downloading it (#1526); made when the comics are first asked for.
  /// Throws an `OpdsFailure` when its pages cannot be listed.
  Future<OnlineComic> readOnline(Catalog catalog, OpdsEntry entry) async {
    final comics = await _comicsReady();
    if (_disposed) throw StateError('the library is closed');
    return await comics.open(catalog, entry);
  }

  Future<OnlinePageCache> _pagesReady() => _pages ??= () async {
    return OnlinePageCache(
      BoundedFolderCache(
        await _pagesDirectory(),
        maxBytes: OnlinePageCache.defaultMaxBytes,
        name: 'opds-pages',
      ),
    );
  }();

  Future<OnlineComics> _comicsReady() => _comics ??= () async {
    final made = OnlineComics(
      cache: await _pagesReady(),
      accessOf: catalogs.access,
      catalogOf: catalogs.byId,
    );
    _comicsMade = made;
    if (_disposed) made.close();
    return made;
  }();

  void _forget(String catalogId) {
    final thumbnails = _thumbnailsMade;
    if (thumbnails != null) {
      thumbnails.forget(catalogId);
    } else {
      // Not made yet: what it makes starts from the account of now, and what
      // an earlier run kept goes all the same.
      unawaited(
        _thumbnailFiles()
            .then(
              (files) => files.removeWithPrefix(
                CatalogCacheNames.catalogPrefix(catalogId),
              ),
            )
            .catchError((Object error) {
              _log.warning(
                'the pictures of a catalog were not dropped: $error',
              );
            }),
      );
    }
    final comics = _comicsMade;
    if (comics != null) {
      comics.forget(catalogId);
    } else {
      // Pages kept by an earlier run go with the account all the same.
      unawaited(
        _pagesReady()
            .then((pages) => pages.removeCatalog(catalogId))
            .catchError((Object error) {
              _log.warning('the pages of a catalog were not dropped: $error');
            }),
      );
    }
  }

  /// Cancels the downloads and lets everything go.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(_accounts.cancel());
    unawaited(_sync?.cancel());
    unawaited(_synced.close());
    _downloads?.dispose();
    _origins?.dispose();
    _thumbnailsMade?.close();
    _comicsMade?.close();
    unawaited(_failures.close());
  }
}
