import 'dart:io';

/// `dropPartialFileBlocking`, for the UI isolate: the delete runs on the
/// I/O threads.
Future<void> dropPartialFile(String path) async {
  try {
    final file = File(path);
    if (await file.exists()) await file.delete();
  } on FileSystemException {
    // Left for the sweep.
  }
}
