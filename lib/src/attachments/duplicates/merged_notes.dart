/// The notes of a merge of identical files (#1582), and the whiteboards
/// (#1612): their links rewritten, and put back.
library;

import 'dart:math' as math;

import 'package:niman/src/attachments/duplicates/file_reads.dart';
import 'package:niman/src/attachments/duplicates/kept_in_whiteboard.dart';
import 'package:niman/src/attachments/duplicates/kept_instead.dart';
import 'package:niman/src/attachments/duplicates/text_before.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/library/note_op_seams.dart';
import 'package:niman/src/library/note_relocation.dart'
    show FlushOpenNotes, LinkRewriteProgress, linkRewriteBatch;
import 'package:niman/src/library/note_writer.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:path/path.dart' as p;

/// One note rewritten: the copies it named, the digest of its file since, and
/// its text before.
typedef _Rewritten = ({
  String path,
  Set<String> named,
  String? digest,
  TextBefore before,
});

/// Rewrites the notes of one merge through the write path a rename's take: a
/// save, with a version in the history, the index and the sync following.
final class MergedNotes {
  /// The notes of the library at [root], written by [writer] in [serialize]'s
  /// turns.
  new({
    required this.root,
    required this.writer,
    required this.readNote,
    required this.resolver,
    required this.serialize,
    required this.hint,
  });

  /// The library's absolute path.
  final String root;

  /// The note-text write path.
  final NoteWriter writer;

  /// The text of the note at a library-relative path.
  final Future<String> Function(String path) readNote;

  /// Resolves links against the index.
  final LinkResolver resolver;

  /// The op chain, a batch of notes to a turn of it.
  final Serializer serialize;

  /// Where the notes written are reported, for the sync.
  final SyncHintSink hint;

  final List<_Rewritten> _done = [];

  /// The notes rewritten.
  List<String> get rewritten => [for (final note in _done) note.path];

  static const AppLogger _log = AppLogger(name: 'duplicates');

  /// Points the links of the notes at [paths] at the file [instead] keeps,
  /// [flushOpen] saving the open ones before each is read. One that cannot be
  /// read or written, or whose link cannot be made to name the file kept, is
  /// left as it is: the index says so of it, and the copy stays.
  Future<void> rewrite(
    List<String> paths,
    KeptInstead instead, {
    FlushOpenNotes? flushOpen,
    LinkRewriteProgress? onProgress,
  }) => _each(paths, onProgress, (path) async {
    try {
      await flushOpen?.call();
      late Set<String> named;
      late TextBefore before;
      final saved = await writer.rewrite(
        path,
        (text) async {
          final next = isWhiteboardPath(path)
              ? await KeptInWhiteboard(
                  instead,
                  resolver: resolver,
                  root: root,
                ).rewrite(text, from: path)
              : await instead.rewrite(text, from: path);
          if (next == null) {
            _log.warning('a link of "$path" cannot name "${instead.kept}"');
            return null;
          }
          named = next.named;
          before = TextBefore.of(text, next.text);
          return next.text;
        },
        read: readNote,
        forced: HistoryReason.replace,
      );
      if (saved == null) return;
      hint(path, SyncOpKind.changed);
      _done.add((
        path: path,
        named: named,
        digest: saved.stamp?.digest,
        before: before,
      ));
    } on Object catch (error) {
      _log.warning('could not rewrite the links of "$path": $error');
    }
  });

  /// Puts the notes back as they were; the paths of those left as they are:
  /// changed since, or naming a copy that is not among [there].
  Future<List<String>> undo(
    Set<String> there, {
    FlushOpenNotes? flushOpen,
  }) async {
    final left = <String>[];
    final notes = {for (final note in _done) note.path: note};
    await _each(notes.keys.toList(), null, (path) async {
      try {
        if (await _putBack(notes[path]!, there, flushOpen)) return;
        _log.info('"$path" keeps its links');
      } on Object catch (error) {
        _log.warning('could not put the links of "$path" back: $error');
      }
      left.add(path);
    });
    return left;
  }

  Future<bool> _putBack(
    _Rewritten note,
    Set<String> there,
    FlushOpenNotes? flushOpen,
  ) async {
    if (!there.containsAll(note.named)) return false;
    await flushOpen?.call();
    final saved = await writer.rewrite(
      note.path,
      (text) async => await fileDigestOf(p.join(root, note.path)) == note.digest
          ? note.before.from(text)
          : null,
      read: readNote,
      forced: HistoryReason.restore,
    );
    if (saved == null) return false;
    hint(note.path, SyncOpKind.changed);
    return true;
  }

  Future<void> _each(
    List<String> paths,
    LinkRewriteProgress? onProgress,
    Future<void> Function(String path) run,
  ) async {
    for (var at = 0; at < paths.length; at += linkRewriteBatch) {
      final end = math.min(at + linkRewriteBatch, paths.length);
      await serialize<void>(() async {
        for (final path in paths.sublist(at, end)) {
          await run(path);
        }
      });
      onProgress?.call(end, paths.length);
    }
  }
}
