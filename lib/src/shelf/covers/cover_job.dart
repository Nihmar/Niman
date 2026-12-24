/// One cover being made, and everyone waiting for it (#1522).
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:niman/src/shelf/covers/cover_abort.dart';
import 'package:niman/src/shelf/covers/cover_outcome.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/covers/cover_subject.dart';

/// The work of one file's cover, shared by every request for it.
final class CoverJob {
  /// The job of [subject].
  new(this.subject)
    : shareKey = subject.shareKey,
      fingerprint = subject.fingerprint;

  /// What two requests for one cover have in common.
  final String shareKey;

  /// What the cover is made for.
  final CoverSubject subject;

  /// Its file's absolute path.
  String get path => subject.path;

  /// Whether the job runs alone among those as slow.
  bool get heavy => subject.heavy;

  /// What tells the file's content apart, once it is known: the subject's own,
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
