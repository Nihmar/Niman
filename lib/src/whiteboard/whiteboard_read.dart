/// Reading a whiteboard's file (#1608), off the UI isolate, and what it
/// answers.
library;

import 'dart:convert';
import 'dart:io';

import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:path/path.dart' as p;

/// Reads a `.canvas` file at [path], off the UI isolate.
///
/// A file that cannot be decoded or parsed answers its reason; nothing is
/// written.
Future<WhiteboardRead> readWhiteboard(String path) =>
    IsolateGauge.run(() => _read(path), 'whiteboard "${p.basename(path)}"');

Future<WhiteboardRead> _read(String path) async {
  // Before the read, not after it: a change that lands between the two leaves
  // a stamp older than the file, so the next look reads it again (#1060).
  var stamp = DiskStamp.of(path);
  final List<int> bytes;
  try {
    bytes = await File(path).readAsBytes();
  } on FileSystemException catch (error) {
    return WhiteboardRead.failed(
      'the file could not be read: $error',
      onDisk: false,
    );
  }
  // Written within a tick of the stat, the file could be written again in the
  // same tick: its content vouches for it then (#1365).
  if (stamp != null && stamp.isAmbiguous) {
    stamp = stamp.withDigest(DiskStamp.digestOfBytes(bytes));
  }
  final text = whiteboardTextOf(bytes);
  if (text == null) {
    return WhiteboardRead.failed('the file is not UTF-8', stamp: stamp);
  }
  try {
    return WhiteboardRead.read(WhiteboardDocument.parse(text), stamp: stamp);
  } on WhiteboardParseException catch (error) {
    return WhiteboardRead.failed(error.toString(), text: text, stamp: stamp);
  }
}

/// The text of a whiteboard's [bytes], or null when they are not UTF-8.
///
/// A byte order mark stays, as the first character: the decoder drops it, and
/// the file would lose it at the first save.
String? whiteboardTextOf(List<int> bytes) {
  try {
    final text = utf8.decode(bytes);
    final marked =
        bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF;
    return marked ? '\u{FEFF}$text' : text;
  } on FormatException {
    return null;
  }
}

/// What reading a whiteboard file answered.
sealed class WhiteboardRead {
  const new({this.stamp});

  /// The document read.
  const factory read(WhiteboardDocument document, {DiskStamp? stamp}) =
      WhiteboardLoaded;

  /// Why it is not a whiteboard, with its text when it was read.
  const factory failed(
    String reason, {
    String? text,
    DiskStamp? stamp,
    bool onDisk,
  }) = WhiteboardUnreadable;

  /// The file as it was before it was read, or null when it is not known.
  final DiskStamp? stamp;

  /// The file's text, or null when it could not be read as text.
  String? get text;
}

/// A whiteboard that was read.
final class WhiteboardLoaded extends WhiteboardRead {
  /// The loaded [document].
  const new(this.document, {super.stamp});

  /// The document.
  final WhiteboardDocument document;

  @override
  String get text => document.text;
}

/// A file that is not JSON Canvas, shown as text.
final class WhiteboardUnreadable extends WhiteboardRead {
  /// The failure [reason], with the file's [text] when it was read.
  const new(this.reason, {this.text, this.onDisk = true, super.stamp});

  /// What is wrong, for the text view and its history.
  final String reason;

  @override
  final String? text;

  /// Whether the file was read and is not a whiteboard; false when it could
  /// not be read at all: it is gone, or held by another program.
  final bool onDisk;
}
