/// One cover being made, and everyone waiting for it (#1522).
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:niman/src/shelf/covers/cover_abort.dart';
import 'package:niman/src/shelf/covers/cover_outcome.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:path/path.dart' as p;

/// The work of one book's cover, shared by every request for it.
final class CoverJob {
  /// The job of [book], whose file is at [path] (absolute).
  new(this.shareKey, this.book, this.path) : fingerprint = book.fingerprint;

  /// What two requests for one cover have in common.
  final String shareKey;

  /// The book.
  final ShelfBook book;

  /// Its file's absolute path.
  final String path;

  /// What tells the file's content apart, once it is known: the book's own,
  /// or the one it got while the cover waited to be made.
  String? fingerprint;

  /// What the cover is kept under, once it is known.
  String? key;

  /// Whether the work began.
  bool started = false;

  /// How recently the cover was asked for: the larger, the later.
  int asked = 0;

  /// The word to stop the attempt under way.
  CoverAbort abort = CoverAbort();

  /// The attempt under way.
  Future<CoverOutcome>? attempt;

  /// Completes when the file is given back after being let go of.
  Completer<void> resumed = Completer<void>();

  int _askers = 0;
  final Completer<Uint8List?> _done = Completer<Uint8List?>();

  /// Whether the cover's bytes were given, or the job was given up.
  bool get isDone => _done.isCompleted;

  /// Completes when [isDone] is true, the cover kept by then if it was made.
  Future<void> get ended => _done.future;

  /// Whether the work is slow to reach the picture: a comic in a RAR or a
  /// 7z, which is read from its start. Such a job runs alone.
  bool get heavy {
    final extension = p.extension(path).toLowerCase();
    return extension == '.cbr' || extension == '.cb7';
  }

  /// A request for this job; [cancelled] is told when the last of them has
  /// given it up.
  CoverRequest join(void Function(CoverJob job) cancelled) {
    _askers++;
    var given = false;
    return CoverRequest(_done.future, () {
      if (given || isDone) return;
      given = true;
      if (--_askers == 0) cancelled(this);
    });
  }

  /// Gives every request [bytes] (null for none).
  void finish(Uint8List? bytes) {
    if (!_done.isCompleted) _done.complete(bytes);
  }
}
