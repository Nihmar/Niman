/// A note an export left out, and why (#1547).
library;

import 'dart:io';

import 'package:meta/meta.dart';

/// One note, or one file, a run could not make: the run went on without it.
///
/// Plain strings, so it crosses the isolate's port and a caller can show it.
@immutable
final class ExportFailure {
  /// [path] could not be made, for [reason].
  const new(this.path, this.reason);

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
