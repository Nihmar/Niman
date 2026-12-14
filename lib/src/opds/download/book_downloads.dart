/// A library's downloads from its catalogs (#1521).
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/download/book_destination.dart';
import 'package:niman/src/opds/download/book_download.dart';
import 'package:niman/src/opds/download/book_download_folder.dart';
import 'package:niman/src/opds/download/book_download_job.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:path/path.dart' as p;

/// The largest book a download takes by default: 512 MiB.
const int defaultMaxDownloadBytes = 512 * 1024 * 1024;

/// The downloads running in one library, and the way to start one.
///
/// A [ChangeNotifier]: it tells when a download starts, advances or ends, so
/// a catalog's list can show **Downloading n%** on the rows that have one. A
/// download advances a few times a second at most. Each one's progress is
/// also its own ([BookDownload.progress]).
final class BookDownloads extends ChangeNotifier {
  /// The downloads of the library at [libraryRoot], whose settings are in
  /// [config] and whose catalogs are [catalogs].
  new({
    required this.libraryRoot,
    required LibraryConfigRepo config,
    required this.catalogs,
    this.maxBytes = defaultMaxDownloadBytes,
    this.timeout = const Duration(seconds: 30),
  }) : _folder = BookDownloadFolder(config),
       origins = BookOrigins(libraryRoot);

  /// The library's absolute path.
  final String libraryRoot;

  /// The library's catalogs: where the account and the trusted certificate
  /// come from.
  final CatalogService catalogs;

  /// Where the origin of each book is recorded.
  final BookOrigins origins;

  /// The largest book accepted; a bigger one fails, announced or not.
  final int maxBytes;

  /// How long the network is waited for: a connection, an answer, the next
  /// chunk of a body.
  final Duration timeout;

  final BookDownloadFolder _folder;
  final Map<String, BookDownload> _active = {};
  bool _disposed = false;

  /// The download folder setting.
  BookDownloadFolder get folder => _folder;

  /// The downloads running, in the order they were started.
  List<BookDownload> get active => List.unmodifiable(_active.values);

  /// The download running for [entryId] of [catalogId], or null. A row asks
  /// this when it is drawn.
  BookDownload? activeFor(String catalogId, String entryId) =>
      _active[_key(catalogId, entryId)];

  /// Starts taking [acquisition] of [entry], from [catalog], into the library.
  ///
  /// The book goes in the author's folder of the download folder: the one the
  /// library named, or, the first time, [defaultFolder] — `Books` in the
  /// app's language — which is then kept. [unknownAuthor] names the folder of
  /// an entry with no author. When the entry is already being downloaded that
  /// download is the answer.
  ///
  /// Throws an [ArgumentError] for an acquisition that cannot be taken
  /// ([OpdsAcquisition.isOpenable] is false: DRM, a format Niman does not
  /// open): the screen has it disabled.
  BookDownload start({
    required Catalog catalog,
    required OpdsEntry entry,
    required OpdsAcquisition acquisition,
    required String defaultFolder,
    required String unknownAuthor,
  }) {
    if (!acquisition.isOpenable) {
      throw ArgumentError.value(
        acquisition.format,
        'acquisition',
        'is not a file Niman can take',
      );
    }
    final key = _key(catalog.id, entry.id);
    final running = _active[key];
    if (running != null) return running;
    final download = BookDownload(
      catalogId: catalog.id,
      entryId: entry.id,
      title: entry.title,
      origins: origins,
      prepare: () =>
          _prepare(catalog, entry, acquisition, defaultFolder, unknownAuthor),
    );
    _active[key] = download;
    void advanced() {
      if (!_disposed) notifyListeners();
    }

    download.progress.addListener(advanced);
    unawaited(
      download.result
          .then<void>((_) {}, onError: (Object _) {})
          .whenComplete(() => download.progress.removeListener(advanced)),
    );
    notifyListeners();
    unawaited(
      download.result.then<void>(
        (_) => _ended(key, download),
        onError: (Object _) => _ended(key, download),
      ),
    );
    return download;
  }

  /// Cancels every download.
  void cancelAll() {
    for (final download in _active.values.toList()) {
      download.cancel();
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    // The cancelled downloads end after this: [_ended] says nothing then.
    _disposed = true;
    cancelAll();
    super.dispose();
  }

  void _ended(String key, BookDownload download) {
    if (!identical(_active[key], download)) return;
    _active.remove(key);
    if (!_disposed) notifyListeners();
  }

  Future<BookDownloadJob> _prepare(
    Catalog catalog,
    OpdsEntry entry,
    OpdsAcquisition acquisition,
    String defaultFolder,
    String unknownAuthor,
  ) async {
    final access = await catalogs.access(catalog);
    if (access.needsPassword) {
      throw const OpdsAuthFailure(
        'the catalog needs a password on this device',
      );
    }
    final destination = BookDestination.of(
      downloadFolder: await _folder.resolve(defaultFolder),
      entry: entry,
      acquisition: acquisition,
      unknownAuthor: unknownAuthor,
    );
    final target = p.joinAll([
      libraryRoot,
      ...destination.folder.split('/'),
      destination.fileName,
    ]);
    final type = acquisition.link.type;
    final credentials = access.credentials;
    return BookDownloadJob(
      catalogUrl: catalog.url,
      url: acquisition.url.toString(),
      accept: type == null || type.isEmpty ? '*/*' : '$type, */*;q=0.5',
      username: credentials?.username,
      password: credentials?.password,
      trustedFingerprint: access.trustedFingerprint,
      libraryRoot: libraryRoot,
      folder: destination.folder,
      fileName: destination.fileName,
      tempPath: atomicTempPath(
        File(target),
        DateTime.now().microsecondsSinceEpoch,
      ).path,
      maxBytes: maxBytes,
      timeoutMs: timeout.inMilliseconds,
    );
  }

  static String _key(String catalogId, String entryId) =>
      '$catalogId\u0000$entryId';
}
