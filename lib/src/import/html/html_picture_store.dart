/// The pictures of an imported page (#1293), named by their SHA-256 as the
/// library's attachments are: the same picture is kept once, whichever of the
/// page's `src`s brought it. Where they are kept is the [HtmlPictureSink]'s:
/// the hidden folder the conversion is staged in, or memory.
///
/// Local pictures are read, `data:` ones decoded, web ones fetched through
/// [PictureFetcher] — the capture's own download, with its limits: at most
/// [maxCapturedPictures] web pictures, each under
/// [maxCapturedPictureBytes], as every other picture is.
library;

import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:niman/src/capture/capture_pictures.dart';
import 'package:niman/src/import/html/html_picture_sink.dart';
import 'package:niman/src/import/html/html_picture_source.dart';
import 'package:path/path.dart' as p;

// The download is the capture's own (`capture_pictures.dart`); the import's
// jobs reach it from here, with the store that keeps what it fetches.
export 'package:niman/src/capture/capture_pictures.dart'
    show PictureFetcher, httpPictureFetcher, pictureHttpClient;

/// Runs [work] with a store of a page's pictures over [sink]. [fetch] brings
/// the web ones; null downloads them as a capture does, over a connection
/// closed when [work] ends, however it ends.
Future<T> withHtmlPictures<T>(
  Future<T> Function(HtmlPictureStore store) work, {
  required HtmlPictureSink sink,
  required String attachments,
  PictureFetcher? fetch,
}) async {
  final client = fetch == null ? pictureHttpClient() : null;
  try {
    return await work(
      HtmlPictureStore(
        sink: sink,
        attachments: attachments,
        fetch: fetch ?? httpPictureFetcher(client!),
      ),
    );
  } finally {
    client?.close(force: true);
  }
}

/// The pictures a page keeps.
final class HtmlPictureStore {
  /// A store keeping pictures in [sink].
  new({
    required this.sink,
    required this.attachments,
    required this.fetch,
    this.maxDownloads = maxCapturedPictures,
  });

  /// Where the pictures are kept.
  final HtmlPictureSink sink;

  /// The attachments folder's name, which a kept picture's path starts with.
  final String attachments;

  /// How a web picture comes.
  final PictureFetcher fetch;

  /// The most web pictures the store downloads: a page's is the capture's
  /// own limit, a folder of pages' (#1295) is its own.
  final int maxDownloads;

  int _downloads = 0;
  bool _closed = false;

  /// The pictures that landed in the store, by their paths.
  final Set<String> _kept = {};

  /// Ends the store's keeping: a picture still on its way is dropped when
  /// it arrives, so nothing lands in a folder that is being deleted.
  void close() => _closed = true;

  /// How many pictures the store holds.
  int get length => _kept.length;

  /// Keeps the picture at [source]; answers where, relative to the library
  /// (`assets/<sha256>.png`), or null when it could not be had: a file that is not there or not a picture, a `data:`
  /// address that is not valid, a web picture that does not come.
  Future<String?> keep(PictureSource source) async {
    final FetchedPicture? picture;
    try {
      picture = switch (source.kind) {
        PictureKind.local => await _local(source.address),
        PictureKind.data => decodeDataPicture(source.address),
        PictureKind.web => await _web(source.address),
      };
    } on Object {
      // Left out: the note keeps a web picture's address, and drops the rest.
      return null;
    }
    if (picture == null || _closed) return null;
    final name = '${sha256.convert(picture.bytes)}${picture.extension}';
    if (_kept.add(name)) sink.put(name, picture.bytes);
    return '$attachments/$name';
  }

  Future<FetchedPicture?> _local(String path) async {
    final extension = pictureExtension(null, p.basename(path));
    final file = File(path);
    if (extension == null ||
        !file.existsSync() ||
        file.lengthSync() > maxCapturedPictureBytes) {
      return null;
    }
    return (bytes: await file.readAsBytes(), extension: extension);
  }

  Future<FetchedPicture?> _web(String url) {
    if (_downloads >= maxDownloads) return Future.value();
    _downloads++;
    return fetch(url);
  }
}
