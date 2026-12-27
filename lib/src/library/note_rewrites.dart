import 'dart:async';
import 'dart:math' as math;

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/library/note_op_seams.dart';
import 'package:niman/src/library/note_relocation.dart'
    show FlushOpenNotes, LinkRewriteProgress, linkRewriteBatch;
import 'package:niman/src/library/note_writer.dart';
import 'package:niman/src/sync/sync_store.dart';

/// What a rewrite does to the text of one note: the new text, or null to
/// leave the note as it is. Given the note's library-relative path and the
/// text as the disk has it now. Asked again, with the new text, when the note
/// is saved before the rewrite is written (#1647).
typedef NoteTextRewrite = FutureOr<String?> Function(String path, String text);

/// What a library-wide rewrite did.
final class RewriteReport {
  /// Creates a report.
  const new({required this.changed, required this.failed});

  /// How many notes were written.
  final int changed;

  /// The notes that could not be read or written; the rest went through.
  final List<String> failed;
}

/// A rewrite of many notes at once — a tag renamed, a heading's links
/// followed (#1459, #1460) — through the write path the rewrite of links
/// after a rename or a move takes (#507): each note is read as the disk has
/// it, written by the [NoteWriter] — a save, with the text it replaced kept
/// as a history version, the index following and the sync hinted — a few
/// notes to a turn of the op chain, with the open notes' unsaved edits
/// saved first.
final class NoteRewrites {
  /// Creates the rewrites, run in [serialize]'s turns.
  new({
    required this.writer,
    required this.readNote,
    required this.serialize,
    required this.hint,
  });

  /// The note-text write path.
  final NoteWriter writer;

  /// The text of the note at a library-relative path.
  final Future<String> Function(String path) readNote;

  /// The op chain, a batch of notes to a turn of it ([linkRewriteBatch]).
  final Serializer serialize;

  /// Where the notes written are reported, for the sync.
  final SyncHintSink hint;

  /// Rewrites the notes at [paths] with [rewrite].
  ///
  /// [flushOpen] saves the open notes' unsaved edits right before each note
  /// is read, so an autosave cannot write the old text back over the rewrite
  /// (#913); [progress] hears how many of the notes have been gone through.
  /// One note that cannot be read or written does not stop the others: it is
  /// listed in the report. The notes of a turn are gone through together, so
  /// [rewrite] is asked about one while it still answers about another.
  Future<RewriteReport> apply(
    List<String> paths,
    NoteTextRewrite rewrite, {
    FlushOpenNotes? flushOpen,
    LinkRewriteProgress? progress,
  }) async {
    const log = AppLogger(name: 'rewrite');
    var changed = 0;
    final failed = <String>[];
    Future<void> one(String path) async {
      try {
        if (flushOpen != null) await flushOpen();
        final saved = await writer.rewrite(
          path,
          (text) => rewrite(path, text),
          read: readNote,
          forced: HistoryReason.replace,
        );
        if (saved == null) return;
        hint(path, SyncOpKind.changed);
        changed++;
      } on Object catch (error) {
        log.warning('could not rewrite "$path": $error');
        failed.add(path);
      }
    }

    for (var at = 0; at < paths.length; at += linkRewriteBatch) {
      final end = math.min(at + linkRewriteBatch, paths.length);
      await serialize<void>(() async {
        await Future.wait(paths.sublist(at, end).map(one));
      });
      progress?.call(end, paths.length);
    }
    log.info('$changed of ${paths.length} note(s) rewritten');
    return RewriteReport(changed: changed, failed: failed);
  }
}
