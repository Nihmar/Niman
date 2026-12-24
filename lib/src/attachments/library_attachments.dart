/// What one open library offers the attachment manager (#1580).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/attachments/duplicates/duplicate_finder.dart';
import 'package:niman/src/attachments/duplicates/duplicate_report.dart';
import 'package:niman/src/attachments/duplicates/duplicate_stop.dart';
import 'package:niman/src/attachments/thumbnails/attachment_thumbnails.dart';
import 'package:niman/src/attachments/unused/unused_files.dart';
import 'package:niman/src/db/attachments_table.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/shelf/library_shelf.dart' show ShelfIndex;
import 'package:niman/src/shelf/shelf_timer.dart';

/// A search for the identical files of a library.
typedef FindDuplicates = Future<DuplicateReport> Function({
  void Function(int done, int total)? onProgress,
  DuplicateStop? stop,
});

/// The attachments of one library.
///
/// Made with the library's session over its index, and gone with it. Nothing
/// is queried and no picture is read until the manager opens.
final class LibraryAttachments extends ChangeNotifier {
  /// The attachments of the library at [root], in its [index].
  new({
    required this.root,
    required ShelfIndex index,
    AttachmentThumbnails? thumbnails,
    this.unused,
    FindDuplicates? findDuplicates,
    this._timer = Timer.new,
  }) : findDuplicates =
           findDuplicates ?? DuplicateFinder(root: root, db: index.index).find,
       _db = index.index,
       _beside = index.beside,
       queries = AttachmentQueries(index.index),
       thumbnails = thumbnails ?? AttachmentThumbnails(root: root) {
    _changed = index.changes.listen((_) => _announce());
  }

  /// The library's absolute path.
  final String root;

  /// What the manager reads from the index, once [ready] has completed.
  final AttachmentQueries queries;

  /// What tells the files nothing uses (#1581); null where they are not
  /// offered.
  final UnusedFiles? unused;

  /// Finds the identical files (#1582), reading only what it did not read
  /// before.
  final FindDuplicates findDuplicates;

  /// The pictures in small, made when a tile asks.
  final AttachmentThumbnails thumbnails;

  final IndexDatabase _db;
  final Future<void> Function(Future<void> Function() write) _beside;
  final ShelfTimer _timer;
  late final StreamSubscription<void> _changed;
  Timer? _announcing;
  bool _disposed = false;

  static const Duration _coalesce = Duration(milliseconds: 250);

  /// Whether the library is closed.
  bool get isDisposed => _disposed;

  /// Completes when the index has its attachments: one from before them is
  /// filled from its rows first.
  Future<void> ready() => _beside(() => ensureAttachments(_db));

  /// The index was written: whoever shows the files is told once for a run of
  /// writes.
  void _announce() {
    if (_disposed || !hasListeners || _announcing != null) return;
    _announcing = _timer(_coalesce, () {
      _announcing = null;
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _announcing?.cancel();
    unawaited(_changed.cancel());
    thumbnails.close();
    unused?.dispose();
    super.dispose();
  }
}
