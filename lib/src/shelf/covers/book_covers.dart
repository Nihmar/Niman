/// The covers of the library's books (#1522).
library;

import 'dart:io';

import 'package:meta/meta.dart';
import 'package:niman/src/core/bounded_folder_cache.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/shelf/covers/cover_directory.dart';
import 'package:niman/src/shelf/covers/cover_maker.dart';
import 'package:niman/src/shelf/covers/cover_queue.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/covers/cover_subject.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:path/path.dart' as p;

/// Gives a book its cover, made when it is first asked for and not before.
///
/// The work is a [CoverQueue]'s: a cover kept in the device's
/// [BoundedFolderCache] is read, one that is not is made, [concurrency] at a
/// time and the one asked for last first. What is the books' own:
///
/// - a cover is kept by the book's fingerprint, so a renamed book keeps it,
///   and by its file's path, size and modification time until it has one;
/// - a comic in a RAR or a 7z, which is read from its start, is made alone.
///
/// Every failure is a null: a cover is never worth an error.
final class BookCovers {
  /// The covers of the books of the library at [root] (absolute).
  ///
  /// [cacheDirectory] is looked up, and the folder made, when the first cover
  /// is kept; [maker] and [holds] are for tests.
  new({
    required this.root,
    this.cacheDirectory = coverCacheDirectory,
    this.maxBytes = coverCacheMaxBytes,
    this.concurrency = 2,
    this.retryAfter = const Duration(seconds: 30),
    CoverMaker? maker,
    FileHolds? holds,
  }) : _maker = maker ?? makeCover,
       _queue = CoverQueue(
         name: 'shelf-covers',
         cacheDirectory: cacheDirectory,
         maxBytes: maxBytes,
         concurrency: concurrency,
         retryAfter: retryAfter,
         holds: holds,
       );

  /// The library's absolute path.
  final String root;

  /// Where the covers are kept.
  final Future<Directory> Function() cacheDirectory;

  /// What the folder may hold.
  final int maxBytes;

  /// How many covers are made at once.
  final int concurrency;

  /// How long a book whose cover failed is left alone.
  final Duration retryAfter;

  final CoverMaker _maker;
  final CoverQueue _queue;

  /// How many books were looked for among the covers kept, have none there and
  /// wait for their turn to have one made.
  @visibleForTesting
  int get waiting => _queue.waiting;

  /// The cover of [book].
  CoverRequest request(ShelfBook book) {
    final path = p.joinAll([root, ...p.url.split(book.path)]);
    final extension = p.extension(path).toLowerCase();
    return _queue.request(
      CoverSubject(
        path: path,
        fingerprint: book.fingerprint,
        heavy: extension == '.cbr' || extension == '.cb7',
        make: (abort) =>
            _maker(CoverTask(path: path, kind: book.kind, abort: abort)),
      ),
    );
  }

  /// Stops everything: the covers under way are given up and their files
  /// closed, and nothing is written after.
  void close() => _queue.close();
}
