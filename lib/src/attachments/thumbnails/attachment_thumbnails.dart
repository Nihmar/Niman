/// The thumbnails of the library's attachments (#1580).
library;

import 'dart:io';

import 'package:meta/meta.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/thumbnails/thumbnail_directory.dart';
import 'package:niman/src/attachments/thumbnails/thumbnail_maker.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/shelf/covers/cover_queue.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/covers/cover_subject.dart';
import 'package:path/path.dart' as p;

/// Gives a picture of the library its thumbnail, made when it is first asked
/// for and not before, by the rules of the book covers ([CoverQueue]).
///
/// A thumbnail is kept by the file's path, size and modification time as the
/// disk has them, so a picture that changed gets a new one even before the
/// index has seen the change. What the index says ([Attachment]) tells two
/// requests apart: one made for the file as it is now does not take the work
/// begun for the file as it was, nor its failure.
///
/// Every failure is a null: the tile keeps its icon.
final class AttachmentThumbnails {
  /// The thumbnails of the attachments of the library at [root] (absolute).
  ///
  /// The other parameters are for tests.
  new({
    required this.root,
    Future<Directory> Function() cacheDirectory = thumbnailCacheDirectory,
    int maxBytes = thumbnailCacheMaxBytes,
    int concurrency = 2,
    Duration retryAfter = const Duration(seconds: 30),
    ThumbnailMaker? maker,
    FileHolds? holds,
  }) : _maker = maker ?? makeThumbnail,
       _queue = CoverQueue(
         name: 'attachment-thumbnails',
         cacheDirectory: cacheDirectory,
         maxBytes: maxBytes,
         concurrency: concurrency,
         retryAfter: retryAfter,
         holds: holds,
       );

  /// The pictures Flutter decodes on every platform: the ones the attachment
  /// pane shows (`pictureExtensions`), and a test holds the two together.
  static const Set<String> extensions = {
    '.png', '.jpg', '.jpeg', '.gif', '.webp', '.bmp', //
  };

  /// The library's absolute path.
  final String root;

  final ThumbnailMaker _maker;
  final CoverQueue _queue;

  /// Whether [file] is a picture the app can decode.
  static bool canShow(Attachment file) =>
      extensions.contains(p.url.extension(file.path).toLowerCase());

  /// How many pictures have no thumbnail kept and wait for their turn to have
  /// one made.
  @visibleForTesting
  int get waiting => _queue.waiting;

  /// The thumbnail of [file]; none, and nothing read, for one that is no
  /// picture ([canShow]).
  CoverRequest request(Attachment file) {
    if (!canShow(file)) return CoverRequest.answered(null);
    final path = p.joinAll([root, ...p.url.split(file.path)]);
    return _queue.request(
      CoverSubject(
        path: path,
        version: '${file.size}\n${file.modified.microsecondsSinceEpoch}',
        make: (abort) => _maker(path, abort),
      ),
    );
  }

  /// Stops everything: the thumbnails under way are given up and their files
  /// closed, and nothing is written after.
  void close() => _queue.close();
}
