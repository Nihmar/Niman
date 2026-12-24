/// What a picture is made for (#1522, #1580).
library;

import 'package:niman/src/shelf/covers/cover_abort.dart';
import 'package:niman/src/shelf/covers/cover_outcome.dart';

/// Makes one picture, letting go of the file when [abort] is raised.
typedef CoverMaking = Future<CoverOutcome> Function(CoverAbort abort);

/// One file whose picture a `CoverQueue` gives: which it is, and how the
/// picture is made when it is not kept.
final class CoverSubject {
  /// The picture of the file at [path], made by [make].
  const new({
    required this.path,
    required this.make,
    this.version = '',
    this.fingerprint,
    this.heavy = false,
  });

  /// The file's absolute path.
  final String path;

  /// What the asker knows of the file's state (its size, its date): two
  /// requests that disagree on it do not share the work, nor a failure.
  final String version;

  /// What tells the file's content apart, once it is known: the picture is
  /// then kept under it, and by the file's path, size and date otherwise.
  final String? fingerprint;

  /// Whether the picture is slow to reach: such a one is made alone.
  final bool heavy;

  /// Makes the picture.
  final CoverMaking make;

  /// The file, as it was told to be.
  String get fileKey => 'p:$path\n$version';

  /// What two requests for one picture have in common.
  String get shareKey => fingerprint == null ? fileKey : 'f:$fingerprint';
}
