/// The file of an open whiteboard (#1608, #1613): what it held when it was
/// last read or written, and a write that never goes over somebody else's
/// change without looking at it.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/library/note_save_result.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_notice.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_merge.dart';
import 'package:niman/src/whiteboard/whiteboard_merges.dart';

/// The whiteboard's file as the app last knew it.
///
/// It outlives the session: a write held for a whiteboard that was closed
/// still goes through it.
final class WhiteboardDisk {
  /// The file of the whiteboard whose text is [text] now; [rebase] gives it
  /// the text that was written in the place of the one it had.
  new({
    required this.services,
    required this.text,
    required this.rebase,
    required this.onNotice,
  });

  static const AppLogger _log = AppLogger(name: 'whiteboard');

  /// The library's writers, as they are now.
  final NoteServices Function() services;

  /// The whiteboard's text now.
  final String Function() text;

  /// The file holds `to`, the whiteboard's text `from` merged with what was
  /// on the disk.
  final Future<void> Function(String from, String to) rebase;

  /// Something the user has to know.
  final void Function(WhiteboardNotice notice) onNotice;

  /// Reads the file at a path; a test gives its own.
  Future<WhiteboardRead> Function(String path) read = readWhiteboard;

  /// The text the file held when it was last read or written: what both
  /// sides of a merge started from. Null when it was no whiteboard.
  String? base;

  /// The file as it was then, or null when it is not known.
  DiskStamp? stamp;

  /// Whether the file at [path] is still the one last read or written. False
  /// when that is not known.
  Future<bool> unchanged(String path) async =>
      await stamp?.matchesAsync(path) ?? false;

  /// The file now holds what [found] says.
  void adopt(WhiteboardRead found) {
    base = found is WhiteboardLoaded ? found.text : null;
    stamp = found.stamp;
  }

  /// Writes the whiteboard's text to [path], merged first with what somebody
  /// else wrote there since it was last read. With [create] a file that is
  /// gone is made again; without, the save fails with `NoteGoneException`.
  Future<NoteSaveResult?> save(
    String path, {
    required int editSession,
    required bool create,
  }) async {
    var keptTwice = false;
    var inHistory = false;
    var content = text();
    final known = stamp;
    // What the content is written over, once it is merged with it.
    var over = known;
    var merged = content;
    final from = base;
    var guarded = known != null;
    while (true) {
      final NoteSaveResult? result;
      try {
        result = await _write(
          path,
          merged,
          editSession: editSession,
          create: create,
          expected: over,
          guard: guarded,
        );
      } on _FileChanged {
        // Read, merged and tried again: in its turn among the writes of this
        // file, the next try looks once more.
        final found = await read(path);
        if (found is WhiteboardUnreadable && !found.onDisk) {
          if (await File(path).exists()) {
            throw FileSystemException(found.reason, path);
          }
          // Gone: the writer says so, or makes it again.
          guarded = false;
          continue;
        }
        content = text();
        final theirs = found is WhiteboardLoaded ? found.text : null;
        if (theirs != null && theirs == from) {
          // Touched, and the same.
          over = found.stamp;
          merged = content;
          continue;
        }
        final merge = theirs == null
            ? null
            : await mergeWhiteboardsAside(
                base: from,
                local: content,
                remote: theirs,
              );
        if (merge?.text case final both?) {
          keptTwice = merge!.duplicated.isNotEmpty;
          WhiteboardMerges.keep(
            path,
            merge,
            base: from,
            ours: content,
            theirs: theirs!,
          );
          merged = both;
          over = found.stamp;
          _log.info('save merged with the disk: $path');
          continue;
        }
        // Not to be merged: this one is written as a note's is, and the
        // writer keeps the other, which is not the file it expects.
        _log.info(
          'not merged, the other version goes to the history: $path '
          '(${merge?.reason ?? 'not a whiteboard'})',
        );
        merged = content;
        over = known;
        guarded = false;
        inHistory = services().saveNoteStream != null;
        continue;
      }
      base = merged;
      stamp = result?.stamp;
      if (merged != content) await rebase(content, merged);
      if (keptTwice) onNotice(WhiteboardNotice.textKeptTwice);
      // The try that found the other version has kept it already, and the
      // write after it has nothing more to keep.
      return inHistory
          ? NoteSaveResult(stamp: result?.stamp, keptExternal: true)
          : result;
    }
  }

  /// Writes [content] to [path]; with [guard] only while the file there is
  /// [expected], and throws [_FileChanged] otherwise.
  Future<NoteSaveResult?> _write(
    String path,
    String content, {
    required int editSession,
    required bool create,
    required DiskStamp? expected,
    required bool guard,
  }) async {
    Future<void> look() async {
      if (!guard || expected == null) return;
      if (await expected.matchesAsync(path)) return;
      throw const _FileChanged();
    }

    final lent = services();
    final streamer =
        (create ? lent.createNoteStream : null) ?? lent.saveNoteStream;
    if (streamer != null && guard) {
      // The bytes are asked for in this write's turn, after every write of
      // the file before it: a rename that rewrites the links is one, and a
      // look taken earlier would not have seen it.
      return await streamer(
        path,
        (index) async {
          if (index > 0) return null;
          await look();
          return utf8.encode(content);
        },
        editSession: editSession,
        expected: expected,
      );
    }
    await look();
    final saver = (create ? lent.createNote : null) ?? lent.saveNote;
    if (saver != null) {
      return await saver(
        path,
        content,
        editSession: editSession,
        expected: expected,
      );
    }
    if (lent.writeNote case final write?) {
      await write(path, content);
      return null;
    }
    return NoteSaveResult(stamp: await _writeFile(path, content));
  }
}

/// The file is not the one the write expects.
final class _FileChanged implements Exception {
  const new();

  @override
  String toString() => 'the file changed on disk';
}

/// Writes [content] to the whiteboard at [path] off the UI isolate. A
/// top-level function, so that the closure holds the two strings alone.
Future<DiskStamp?> _writeFile(String path, String content) =>
    runApart(() async {
      final bytes = utf8.encode(content);
      await writeFileAtomically(File(path), bytes);
      return DiskStamp.of(path);
    });
