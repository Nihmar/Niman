/// What a library keeps of its catalogs' books (#1521).
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/core/bounded_folder_cache.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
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
import 'package:niman/src/opds/thumbnails/catalog_thumbnails.dart';
import 'package:niman/src/opds/thumbnails/thumbnail_directory.dart';
import 'package:niman/src/opds/thumbnails/thumbnail_request.dart';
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
  /// the device keeps thumbnails. The sync, made after the settings, is
  /// handed over with [followSync].
  new({
    required this.root,
    required this._config,
    required this.catalogs,
    required this._wrote,
    this._cacheDirectory = thumbnailCacheDirectory,
  }) {
    _accounts = catalogs.accountChanges.listen(_forget);
  }

  /// The library's absolute path.
  final String root;

  /// The library's catalogs.
  final CatalogService catalogs;

  final LibraryConfigRepo _config;
  final Future<void> Function(String root, List<String> files) _wrote;
  final Future<Directory> Function() _cacheDirectory;
  final StreamController<BookDownloadFailure> _failures =
      StreamController<BookDownloadFailure>.broadcast();
  final StreamController<Set<String>> _synced =
      StreamController<Set<String>>.broadcast();
  late final StreamSubscription<String> _accounts;
  StreamSubscription<Set<String>>? _sync;
  BookDownloads? _downloads;
  BookOriginIndex? _origins;
  Future<CatalogThumbnails>? _thumbnails;
  CatalogThumbnails? _thumbnailsMade;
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
      unawaited(
        _seeThrough(started, () {
          // The offer may outlive the library it was made for.
          if (_disposed) return;
          download(
            catalog: catalog,
            entry: entry,
            acquisition: acquisition,
            defaultFolder: defaultFolder,
            unknownAuthor: unknownAuthor,
          );
        }),
      );
    }
    return started;
  }

  Future<void> _seeThrough(BookDownload download, void Function() again) async {
    try {
      await _told(await download.result);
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

  Future<void> _told(DownloadedBook book) async {
    try {
      await _wrote(root, [
        p.joinAll([root, ...book.path.split('/')]),
      ]);
    } on Object catch (error) {
      // The book is in the library: the watcher, or the next walk, finds it.
      _log.warning('the index was not told of a book: $error');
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

  Future<CatalogThumbnails> _thumbnailsReady() => _thumbnails ??= () async {
    final made = CatalogThumbnails(
      cache: BoundedFolderCache(
        await _cacheDirectory(),
        name: 'opds-thumbnails',
      ),
      accessOf: catalogs.access,
    );
    _thumbnailsMade = made;
    if (_disposed) made.close();
    return made;
  }();

  void _forget(String catalogId) {
    // Not made yet: what it makes starts from the account of now.
    _thumbnailsMade?.forget(catalogId);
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
    unawaited(_failures.close());
  }
}
