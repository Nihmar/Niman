/// The pictures of the web an exported EPUB carries (#1309): downloaded when
/// the container is written, as the PDF's browser engine fetches them while
/// printing, and stored inside the book.
///
/// EPUB 3 holds its pictures in the container, so a picture on the web is
/// either in the book or not drawn as a picture at all. This downloads each
/// address once, with the capture's own download and limits
/// (`capture_pictures.dart`): at most [maxCapturedPictures] pictures a book,
/// each under [maxCapturedPictureBytes], [parallelPictureDownloads] at a
/// time, each given `timeout`. What came goes into the book as bytes, named
/// by their SHA-256, so the same picture from two addresses is there once; the
/// type is read from the bytes, so a server's wrong `Content-Type` makes no
/// wrong entry. No file is written but the book.
///
/// A picture that does not come — offline, an error status, too large, not a
/// type an EPUB carries — is simply absent from the answer: the page draws
/// it as its alt text, linked (`ExportHooks.image`).
///
/// It runs where the container is written, on the export's isolate; a stop
/// is looked for before each picture and, so that it does not wait for the
/// slowest download, every [_poll] while they run.
library;

import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:niman/src/capture/capture_pictures.dart';
import 'package:niman/src/epub/epub_picture_type.dart';
import 'package:niman/src/export/epub_book.dart';
import 'package:niman/src/export/picture_mime.dart';

const Duration _poll = Duration(milliseconds: 25);

/// An address a browser fetches over HTTP: what a book downloads.
final RegExp _web = RegExp('^https?://', caseSensitive: false);

/// The export was stopped while its pictures were being downloaded.
final class EpubPicturesStopped implements Exception {
  /// Creates the stop.
  const new();

  /// What a log line reads.
  @override
  String toString() => 'EPUB picture download stopped';
}

/// One book's downloads: each address once, within the capture's bounds.
final class EpubWebPictures {
  /// Downloads for one book. [isCancelled] is the export's stop flag; [_fetch]
  /// is how a picture comes (the capture's own download, but in a test);
  /// [maxDownloads] is the most addresses the book tries.
  new({
    required this.isCancelled,
    this._fetch,
    this.maxDownloads = maxCapturedPictures,
    this.timeout = const Duration(seconds: 30),
  });

  /// Whether the export was stopped.
  final bool Function() isCancelled;

  /// The most addresses one book tries; the rest stay links.
  final int maxDownloads;

  /// How long one picture may take.
  final Duration timeout;

  final PictureFetcher? _fetch;
  HttpClient? _client;

  /// The name each address that came is in the book by; null for one that
  /// did not come. An address is tried once a book.
  final Map<String, String?> _names = <String, String?>{};

  /// The addresses among [targets] a book downloads: web pictures, as the
  /// note wrote them. A local file, a `data:` address or an `ftp:` one is
  /// not one.
  static List<String> webTargets(Iterable<String> targets) => [
    for (final target in targets)
      if (_web.hasMatch(target.trim())) target,
  ];

  /// Downloads the web pictures among [targets] and puts the ones that came
  /// into [book], as seen from a chapter in [fromDir]: the container
  /// address of each, by the target as written.
  ///
  /// Throws [EpubPicturesStopped] when the export is stopped.
  Future<Map<String, String>> carry(
    EpubBook book,
    String fromDir,
    Iterable<String> targets,
  ) async {
    final urls = webTargets(targets).toSet().toList();
    // The book numbers its pictures as they are added, which is the note's
    // order: one that comes before those above it waits for them, and is let
    // go once it is in the book.
    final waiting = <int, FetchedPicture?>{};
    final images = <String, String>{};
    var next = 0;
    var placed = 0;
    void place() {
      _check();
      while (waiting.containsKey(placed)) {
        final picture = waiting.remove(placed);
        final url = urls[placed++];
        final href = picture == null
            ? _known(book, fromDir, url)
            : _put(book, fromDir, url, picture);
        if (href != null) images[url] = href;
      }
    }

    Future<void> worker() async {
      while (next < urls.length) {
        final at = next++;
        waiting[at] = await _fetchOnce(urls[at]);
        place();
      }
    }

    await Future.wait([
      for (var i = 0; i < parallelPictureDownloads; i++) worker(),
    ]);
    return images;
  }

  /// Ends the downloads: a connection still open is dropped.
  void close() => _client?.close(force: true);

  void _check() {
    if (isCancelled()) throw const EpubPicturesStopped();
  }

  /// The picture of [url] as it is in [book] from an earlier chapter.
  String? _known(EpubBook book, String fromDir, String url) {
    final name = _names[url];
    return name == null ? null : book.hrefOf(fromDir, name);
  }

  String? _put(
    EpubBook book,
    String fromDir,
    String url,
    FetchedPicture picture,
  ) {
    final name = '${sha256.convert(picture.bytes)}${picture.extension}';
    _names[url] = name;
    return book.imageBytesHref(fromDir, name, picture.bytes);
  }

  /// The picture at [url], the first time it is asked for; null when it was
  /// asked for before, when the book has tried all it may, and when it does
  /// not come or is of a type an EPUB does not carry.
  Future<FetchedPicture?> _fetchOnce(String url) async {
    _check();
    if (_names.containsKey(url)) return null;
    final full = _names.length >= maxDownloads;
    _names[url] = null;
    if (full) return null;
    final FetchedPicture? picture;
    try {
      picture = await _stoppable(
        (_fetch ?? httpPictureFetcher(_client ??= pictureHttpClient()))(url),
      );
    } on EpubPicturesStopped {
      rethrow;
    } on Object {
      // Left out: the page links to where the picture is.
      return null;
    }
    if (picture == null) return null;
    final extension = epubPictureExtension('', picture.bytes);
    if (epubPictureMime(extension) == null) return null;
    return (bytes: picture.bytes, extension: extension);
  }

  /// [download]'s answer, or [EpubPicturesStopped] as soon as the export is
  /// stopped: a stop does not wait for the slowest picture.
  Future<FetchedPicture?> _stoppable(Future<FetchedPicture?> download) async {
    final stopped = Completer<FetchedPicture?>();
    final timer = Timer.periodic(_poll, (_) {
      if (isCancelled() && !stopped.isCompleted) {
        stopped.completeError(const EpubPicturesStopped());
      }
    });
    try {
      return await Future.any([download, stopped.future]);
    } finally {
      timer.cancel();
    }
  }
}
