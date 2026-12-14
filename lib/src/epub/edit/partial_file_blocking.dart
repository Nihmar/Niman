import 'dart:io';

/// Removes what a failed write left at [path], if anything is there.
///
/// Best effort: the failure being reported is the one that matters, and a
/// file that cannot be deleted just now (a scanner holds a file that was
/// closed a moment ago, on Windows) is not to replace it. What stays is a
/// dotfile temp, which the library's sweep of stale temp files takes.
void dropPartialFileBlocking(String path) {
  try {
    final file = File(path);
    if (file.existsSync()) file.deleteSync();
  } on FileSystemException {
    // Left for the sweep.
  }
}
