/// A note read and made ready off the UI isolate, for the unified surface.
///
/// Opening the 246 MB stress note froze the window for seconds after its
/// text arrived (profile, 2026-09-23): the line endings were normalized, the
/// text was split into its 2.76 M lines and the buffer was handed to an
/// isolate for its word count — which *copies* it, on the isolate that sends
/// it — all on the UI isolate. Here one isolate does all of it and answers
/// through `Isolate.exit`, which hands the result over without copying it:
/// the UI isolate receives a note it only has to draw.
///
/// The note's word count is not worked out here: it was ~1 s of the 246 MB
/// note's load, with the note waiting behind it. The note is shown as soon
/// as it is read, and the surface counts it in the background
/// (`MarkdownSurfaceController.buildWords`), the count landing a moment
/// later.
library;

import 'dart:io';

import 'package:meta/meta.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/markdown/line_ending.dart';
import 'package:niman/src/markdown/note_bytes.dart';
import 'package:niman/src/markdown/note_fingerprint.dart';
import 'package:niman/src/markdown/note_framing.dart';
import 'package:niman/src/markdown/note_read_failure.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// A note as the unified surface takes it: its text with the line endings
/// the editor holds, and the buffer over that text.
final class LoadedNote {
  /// Creates a loaded note.
  const new({
    required this.text,
    required this.buffer,
    this.framing = NoteFraming.plain,
    this.stamp,
    this.fingerprint,
  });

  /// The note's text, its line endings `\n`.
  final String text;

  /// The line ending and byte order mark the file had, which a save writes
  /// back (#1056).
  final NoteFraming framing;

  /// The buffer over [text].
  final SourceBuffer buffer;

  /// What the file looked like **before** it was read (#1060): a change that
  /// lands after the stat leaves a stamp older than the file, so the next
  /// look finds the file different and reads it again; a stamp taken after
  /// the read would match the new file while [text] is the old one, and the
  /// note would never be reloaded. Null when the file could not be stat'ed.
  final DiskStamp? stamp;

  /// The fingerprint of the file's bytes, worked out here — the bytes are in
  /// hand — when the caller asked for it (#1406); null otherwise.
  final NoteFingerprint? fingerprint;
}

/// A note's text as it is written, read for a reload: [text] with the
/// [stamp] of the file as it was before the read (see [LoadedNote.stamp]).
final class NoteTextRead {
  /// Creates a read.
  const new({
    required this.text,
    required this.stamp,
    this.framing = NoteFraming.plain,
  });

  /// The text, line endings as on disk.
  final String text;

  /// What the file wraps [text] in (#1056).
  final NoteFraming framing;

  /// The file before the read, or null when it could not be stat'ed.
  final DiskStamp? stamp;
}

/// [text] with its line endings made `\n`, as the editor holds a note —
/// and no pass over it when there is no `\r` to replace.
///
/// What a lone `\r` is depends on the note (#1366). In a note whose lines
/// end with one (the classic Mac OS, [LineEnding.cr]) it is the line break.
/// In any other it is a character of its line, kept as it is: `a\rb\n` is
/// saved as it was read, and `\r\r\n` is one line ending after a `\r`, not
/// two line breaks. A reader that does not know the note's [dominant]
/// ending works it out from the text, so every reader sees the same lines
/// the editor does.
String normalizedLineEndings(String text, {LineEnding? dominant}) {
  if (!text.contains('\r')) return text;
  final lines = text.replaceAll('\r\n', '\n');
  return (dominant ?? LineEnding.dominantOf(text)) == LineEnding.cr
      ? lines.replaceAll('\r', '\n')
      : lines;
}

/// Reads the note at [path] and makes it ready, in an isolate: a
/// [LoadedNote], or a [NoteReadFailure] saying the file is not text.
///
/// The closure crosses to the isolate with nothing but [path] in it, which
/// is why this is a top-level function: one made inside a widget's state
/// carries the state with it, and the isolate refuses it.
///
/// With [fingerprint] the file's fingerprint comes with it (#1406): worked
/// out here, off the UI isolate, for a note whose undo was kept when it was
/// closed and is to be told whether this is the text it ended at.
Future<Object> loadNote(String path, {bool fingerprint = false}) =>
    runApart(() => loadNoteSync(path, fingerprint: fingerprint));

/// Reads the text of the note at [path], in an isolate: a [NoteTextRead] —
/// the text as it is written, with the file's stamp from before the read —
/// or a [NoteReadFailure] saying the file is not text. What a reload compares
/// against the note on screen.
Future<Object> readNoteText(String path) =>
    runApart(() => readNoteTextSync(path));

/// [readNoteText] on the calling isolate: what the isolate runs, kept
/// callable on its own for the test that counts its decodes.
@visibleForTesting
Object readNoteTextSync(
  String path, {
  List<int> Function(String path)? readBytes,
}) {
  // Before the read, not after it (see [LoadedNote.stamp]).
  final stamp = DiskStamp.of(path);
  final DecodedNote? decoded;
  final List<int> bytes;
  try {
    bytes = readBytes?.call(path) ?? File(path).readAsBytesSync();
    decoded = decodeNoteBytes(bytes);
  } on FileSystemException catch (error) {
    return _unreadable(path, error);
  }
  if (decoded == null) return NoteReadFailure('$path: not text', notText: true);
  return NoteTextRead(
    text: decoded.text,
    stamp: _vouched(stamp, bytes),
    framing: _framingOf(bytes, decoded),
  );
}

/// The failure a read that threw amounts to: a value the isolate can send
/// whatever the platform's exception holds, and that the pane can word by
/// its reason (#1059).
NoteReadFailure _unreadable(String path, FileSystemException error) =>
    NoteReadFailure('$path: $error', reason: NoteReadReason.of(error));

/// [loadNote] on the calling isolate: what the isolate runs, kept callable
/// on its own for the test that counts its decodes. [readBytes] is the
/// test's seam for the read itself.
@visibleForTesting
Object loadNoteSync(
  String path, {
  List<int> Function(String path)? readBytes,
  bool fingerprint = false,
}) {
  // Before the read, not after it (see [LoadedNote.stamp]).
  final stamp = DiskStamp.of(path);
  final DecodedNote? read;
  final List<int> bytes;
  try {
    bytes = readBytes?.call(path) ?? File(path).readAsBytesSync();
    read = decodeNoteBytes(bytes);
  } on FileSystemException catch (error) {
    return _unreadable(path, error);
  }
  if (read == null) return NoteReadFailure('$path: not text', notText: true);
  // Counted before the endings are made `\n`, or there is nothing to count.
  final framing = _framingOf(bytes, read);
  final text = normalizedLineEndings(read.text, dominant: framing.lineEnding);
  return LoadedNote(
    text: text,
    buffer: SourceBuffer.fromText(text),
    framing: framing,
    stamp: _vouched(stamp, bytes),
    fingerprint: fingerprint ? NoteFingerprint.ofBytes(bytes) : null,
  );
}

/// What the file of [bytes] wraps its [decoded] text in.
NoteFraming _framingOf(List<int> bytes, DecodedNote decoded) => NoteFraming.of(
  bytes: bytes,
  text: decoded.text,
  encoding: decoded.encoding,
  windows1252: decoded.lenient,
);

/// [stamp] with the digest of the [bytes] read after it, when it is
/// ambiguous (#1365): a file written within a tick of the stat could be
/// written again within the same tick, with the same size, and only its
/// content tells. Any other stamp needs no hash — a note is not hashed on
/// every open.
DiskStamp? _vouched(DiskStamp? stamp, List<int> bytes) =>
    stamp != null && stamp.isAmbiguous
    ? stamp.withDigest(DiskStamp.digestOfBytes(bytes))
    : stamp;
