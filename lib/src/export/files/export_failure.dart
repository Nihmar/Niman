/// A note an export left out, and why (#1547).
library;

import 'dart:io';

import 'package:meta/meta.dart';

/// What kind of failure it was, which the words of the error — the system's,
/// in its own language — do not say.
enum ExportFailureKind {
  /// The file could not be opened, read or written.
  file,

  /// The page could not be printed.
  print,

  /// Anything else.
  other,
}

/// One note, or one file, a run could not make: the run went on without it.
///
/// Plain data, so it crosses the isolate's port and a caller can show it.
@immutable
final class ExportFailure {
  /// [path] could not be made, for [reason]; [kind] is what sort of failure.
  const new(this.path, this.reason, {this.kind = ExportFailureKind.other});

  /// [path] could not be made because of [error].
  factory of(String path, Object error) =>
      ExportFailure(path, failureReason(error), kind: failureKind(error));

  /// What sort of failure it is.
  final ExportFailureKind kind;

  /// Where the failure is. A conversion's is the note's path in the library
  /// (slash-separated, relative to its root); a zip's is the entry's, as the
  /// zip would have named it.
  final String path;

  /// What went wrong, in the words of the error.
  final String reason;

  /// What a log line or a message reads.
  @override
  String toString() => '$path: $reason';
}

/// What an error says, for [ExportFailure.reason]: a file system error with
/// the system's own words, any other by its text.
String failureReason(Object error) {
  if (error is FileSystemException) {
    final os = error.osError?.message.trim() ?? '';
    return os.isEmpty || error.message.contains(os)
        ? error.message
        : '${error.message}: $os';
  }
  if (error is StateError) return error.message;
  final text = '$error';
  return text.startsWith('Exception: ') ? text.substring(11) : text;
}

/// The kind of [error]: a file system error, a print that failed, or other.
ExportFailureKind failureKind(Object error) {
  if (error is FileSystemException) return ExportFailureKind.file;
  if (error is StateError && error.message.startsWith('printing "')) {
    return ExportFailureKind.print;
  }
  return ExportFailureKind.other;
}

/// Whether [error] is the disk being full: every later file would fail the
/// same way, so a run ends instead of recording each one.
///
/// 28 is `ENOSPC` on Linux, Android and macOS; 112 and 39 are Windows'
/// `ERROR_DISK_FULL` and `ERROR_HANDLE_DISK_FULL`.
bool isDiskFull(Object error) {
  if (error is! FileSystemException) return false;
  final code = error.osError?.errorCode;
  return code == 28 || code == 112 || code == 39;
}
