/// Reading a book's cover picture out of its file, on an isolate (#1522).
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/shelf/covers/cover_abort.dart';

/// What reading a book's cover picture found: the picture's bytes, none
/// when the book has no cover that can be read, or a failure that may pass.
typedef CoverRead = ({Uint8List? bytes, bool failed});

/// Reads the cover picture of the file at [path] (absolute): the bytes of a
/// picture, or null when the file holds none. Runs on an isolate.
typedef CoverExtractor = Future<Uint8List?> Function(String path);

/// Runs [extract] on [path] on an isolate of its own, and answers once the
/// isolate has ended and its file handles with it. Null when [abort] was
/// raised before it began, or the isolate died before it answered.
///
/// A file that cannot be opened or read is a failure; a file that opens and
/// is no book, or has no cover, or is hostile, is none.
///
/// The isolate is never killed: a file handle it holds is not closed when it
/// dies (on Windows the file stays held, and refuses a rename or a delete),
/// so a stop waits for the read, which is a book's first picture, to end.
Future<CoverRead?> readCoverPicture(
  String path,
  CoverExtractor extract,
  CoverAbort abort,
) async {
  if (abort.isRaised) return null;
  final results = ReceivePort();
  final exited = ReceivePort();
  CoverRead? read;
  final gone = Completer<void>();
  results.listen((message) => read = message as CoverRead);
  exited.listen((_) {
    if (!gone.isCompleted) gone.complete();
  });
  try {
    await Isolate.spawn(inApart(_read), (
      results.sendPort,
      extract,
      path,
    ), onExit: exited.sendPort);
    await gone.future;
    return read;
  } on Object {
    return null;
  } finally {
    results.close();
    exited.close();
  }
}

Future<void> _read((SendPort, CoverExtractor, String) job) async {
  final (port, extract, path) = job;
  CoverRead answer;
  try {
    answer = (bytes: await extract(path), failed: false);
  } on FileSystemException {
    answer = (bytes: null, failed: true);
  } on Object {
    answer = (bytes: null, failed: false);
  }
  Isolate.exit(port, answer);
}
