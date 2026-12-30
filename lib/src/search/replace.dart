/// Replace across notes (T-M3-10, the search screen's optional Replace
/// action): whole words, any occurrence (#1463) or a regular expression
/// (#1463).
///
/// A whiteboard is a file of texts: each is looked at by itself, and the JSON
/// around them never is (#1614).
///
/// The replace targets the note FILES — disk is the source of truth, the
/// index is only ever rebuilt from it. What is looked for is a
/// [ReplacePattern], which knows nothing of how the notes are found: under
/// [ReplaceMode.words] the candidates come from an FTS phrase lookup (the
/// term as a phrase, no prefix), under the other two every note is looked at
/// (the index has no substring or expression to ask). Then every candidate
/// file is read off the UI isolate, the pattern is replaced in its text, and
/// the file is written back atomically. Each
/// batch of rewritten notes is re-indexed right away through
/// [ReplaceRunner.onNotesReindexed] — the file watcher is unreliable on
/// Android's emulated storage, so waiting for it would leave the search
/// index stale until the periodic rescan. The preview scan runs the same
/// pass without writing, for the screen's live before/after list.
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Variable;
import 'package:meta/meta.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/history/history_store.dart';
import 'package:niman/src/history/snapshot_policy.dart';
import 'package:niman/src/markdown/note_bytes.dart';
import 'package:niman/src/markdown/note_framing.dart';
import 'package:niman/src/search/note_scan.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/query/word_expression.dart';
import 'package:niman/src/search/replace_pattern.dart';
import 'package:niman/src/search/replace_scope.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:niman/src/whiteboard/whiteboard_written.dart';
import 'package:path/path.dart' as p;

export 'package:niman/src/search/replace_pattern.dart'
    show ReplaceMode, ReplacePattern, replaceWholeWords, wholeWordPattern;

/// One replace run's outcome.
final class ReplaceReport {
  /// Creates a report.
  const new({
    required this.notesScanned,
    required this.notesChanged,
    required this.occurrences,
    required this.skipped,
    required this.failed,
  });

  /// Candidate notes actually read (skip excluded).
  final int notesScanned;

  /// Notes where at least one replacement happened.
  final int notesChanged;

  /// Total whole-word occurrences replaced.
  final int occurrences;

  /// Library-relative paths deliberately left alone (open notes).
  final List<String> skipped;

  /// Library-relative paths the run could not touch: a note that could not
  /// be read, or one whose rewrite failed (read-only, full disk, locked).
  /// Distinct from [skipped] (left alone on purpose) and from a note that
  /// simply did not match — a partial bulk rewrite shows up here.
  final List<String> failed;
}

/// One example match in a note: the raw [match] text with the trimmed
/// surrounding context. The [before]/[after] windows are cut at ±30 chars
/// and carry a leading/trailing `…` when trimmed.
final class ReplaceSample {
  /// Creates a sample.
  const new({required this.before, required this.match, required this.after});

  /// The text right before the match ('' when the match starts the note).
  final String before;

  /// The matched word(s), exactly as found.
  final String match;

  /// The text right after the match ('' when the match ends the note).
  final String after;
}

/// One note's whole-word matches: the [occurrences] count and up to two
/// [samples] (context around the first matches) for the preview list.
final class ReplaceMatchNote {
  /// Creates a match note.
  const new({
    required this.path,
    required this.occurrences,
    required this.samples,
  });

  /// The library-relative note path.
  final String path;

  /// Total whole-word occurrences of the term in the note.
  final int occurrences;

  /// Context samples around the first occurrences (≤ 2).
  final List<ReplaceSample> samples;
}

/// How many matching notes a replace's preview lists before it stops reading
/// (#1463): past it the panel says so, and the replace still reaches every
/// note.
const int replacePreviewLimit = 200;

/// A replace's preview as it is read, a step at a time (#1463): the matching
/// notes found so far, and how far the read has come.
final class ReplacePreview {
  /// A preview that has read [scanned] of [total] notes and found [notes].
  const new({
    required this.notes,
    required this.scanned,
    required this.total,
    this.done = false,
    this.capped = false,
  });

  /// The matching notes found so far, in path order.
  final List<ReplaceMatchNote> notes;

  /// How many notes have been read.
  final int scanned;

  /// How many notes the read goes through in all.
  final int total;

  /// Whether the read is over.
  final bool done;

  /// Whether the read stopped at [replacePreviewLimit] notes, with notes left
  /// unread that may match as well.
  final bool capped;
}

/// The replace data source the UI talks to; [ReplaceRunner] is the
/// production implementation over the index + disk, widget tests inject a
/// fake.
abstract interface class ReplaceSource {
  /// Scans the candidate notes for occurrences of [term], read as [mode]
  /// says, and returns the matching notes (occurrence counts + sample
  /// contexts), read off the UI isolate. [onlyPath] narrows the scan to one
  /// note; [scope], to the notes the search it follows named (#1502).
  Future<List<ReplaceMatchNote>> previewMatches(
    String term, {
    required bool caseSensitive,
    ReplaceMode mode,
    String? onlyPath,
    SearchQuery? scope,
  });

  /// The preview as it is read (#1463): an event after each step with the
  /// matching notes so far and how far the read has come, the last one with
  /// [ReplacePreview.done] — at [limit] matching notes, or when every note is
  /// read. Cancelling the subscription stops the read within a step.
  Stream<ReplacePreview> previewStream(
    String term, {
    required bool caseSensitive,
    ReplaceMode mode,
    String? onlyPath,
    SearchQuery? scope,
    int limit,
  });

  /// Replaces the occurrences of [term], read as [mode] says, with
  /// [replacement] in the matching notes under the library root.
  ///
  /// [onProgress] hears how many of the notes have been gone through, and how
  /// many there are.
  ///
  /// [only] narrows the run to those library-relative paths (the
  /// single-note replace); [scope] to the notes the search it follows named
  /// (#1502); [skip] paths are never touched (open notes).
  Future<ReplaceReport> replaceAll({
    required String term,
    required String replacement,
    required bool caseSensitive,
    ReplaceMode mode,
    Set<String>? only,
    SearchQuery? scope,
    Set<String> skip,
    void Function(int done, int total)? onProgress,
  });
}

/// The production [ReplaceSource] over the library index and disk (see the
/// class docs at the top of this file).
final class ReplaceRunner implements ReplaceSource {
  /// Creates a runner for the library root and index database given to it;
  /// [onNotesReindexed] is invoked with the absolute paths of every note
  /// this run rewrote, right after the batch that rewrote them.
  new(
    this._db,
    this._root, {
    this.onNotesReindexed,
    this.historyRequest,
    this.inTurns,
  });

  final IndexDatabase _db;
  final String _root;

  /// Called with the rewritten notes' absolute paths, per write batch, so
  /// the caller can re-index them without waiting for the watcher.
  final Future<void> Function(List<String> absolutePaths)? onNotesReindexed;

  /// What history keeps before each rewrite: a [HistoryReason.replace]
  /// request, so a library-wide replace is undoable note by note. Null
  /// keeps no versions.
  final Future<SnapshotRequest> Function()? historyRequest;

  /// Runs the rewrite of some notes (library-relative) in their turn among
  /// their saves (`NoteWriter.inTurns`, #1653), so one that is running is not
  /// written beside. Null, where nothing else writes them, runs it as it is.
  final Future<T> Function<T>(List<String> paths, Future<T> Function() write)?
  inTurns;

  /// How many context characters a preview sample keeps around a match.
  static const int _sampleRadius = 30;

  /// How many samples a preview keeps per note.
  static const int _samplesPerNote = 2;

  @override
  Future<List<ReplaceMatchNote>> previewMatches(
    String term, {
    required bool caseSensitive,
    ReplaceMode mode = ReplaceMode.words,
    String? onlyPath,
    SearchQuery? scope,
  }) async {
    final preview = await previewStream(
      term,
      caseSensitive: caseSensitive,
      mode: mode,
      onlyPath: onlyPath,
      scope: scope,
      limit: 1 << 30,
    ).last;
    return preview.notes;
  }

  @override
  Stream<ReplacePreview> previewStream(
    String term, {
    required bool caseSensitive,
    ReplaceMode mode = ReplaceMode.words,
    String? onlyPath,
    SearchQuery? scope,
    int limit = replacePreviewLimit,
  }) async* {
    // Whole words come from the full-text index; any occurrence and an
    // expression have no index to ask, and read every note — the walk the
    // Contains search takes (`scanNotes`), cancellable and with its progress.
    // A search with filters narrows the notes to the ones it named.
    final only = onlyPath == null ? null : {onlyPath};
    final scoped = only == null && (scope?.hasRestrictions ?? false);
    final source = scoped
        ? await replaceScopeSource(
            _db,
            scope!,
            words: mode == ReplaceMode.words,
          )
        : only == null && mode != ReplaceMode.words
        ? IndexNoteSource(_db, whiteboards: true)
        : ListNoteSource(await _candidates(term, mode, only: only));
    yield* _preview(
      source,
      term,
      mode: mode,
      caseSensitive: caseSensitive,
      limit: limit,
    );
  }

  /// The matches of [term], read as [mode] says, in the notes at
  /// [candidates] (library-relative): the preview of a replace, whatever
  /// found the notes.
  Future<List<ReplaceMatchNote>> previewNotes(
    List<String> candidates,
    String term, {
    required bool caseSensitive,
    ReplaceMode mode = ReplaceMode.words,
  }) async {
    final preview = await _preview(
      ListNoteSource(candidates),
      term,
      mode: mode,
      caseSensitive: caseSensitive,
      limit: 1 << 30,
    ).last;
    return preview.notes;
  }

  Stream<ReplacePreview> _preview(
    NoteSource source,
    String term, {
    required ReplaceMode mode,
    required bool caseSensitive,
    required int limit,
  }) async* {
    const log = AppLogger(name: 'replace');
    final clock = Stopwatch()..start();
    if (ReplacePattern(term, mode: mode).isEmpty) {
      yield const ReplacePreview(notes: [], scanned: 0, total: 0, done: true);
      return;
    }
    final notes = <ReplaceMatchNote>[];
    final root = _root;
    var scanned = 0;
    var total = 0;
    var overflow = false;
    await for (final step in scanNotes<ReplaceMatchNote?>(
      source,
      read: (rows) => _previewBatch(
        root,
        [for (final row in rows) row.path],
        term,
        mode,
        caseSensitive,
      ),
    )) {
      scanned = step.scanned;
      total = step.total;
      for (final (_, note) in step.results) {
        if (note == null) continue;
        // A match past the limit is found and not listed.
        if (notes.length < limit) {
          notes.add(note);
        } else {
          overflow = true;
        }
      }
      final full = notes.length >= limit;
      yield ReplacePreview(
        notes: List.unmodifiable(notes),
        scanned: scanned,
        total: total,
        done: step.done || full,
        capped: overflow || (full && !step.done),
      );
      if (full) break;
    }
    log.debug(
      'preview "$term": ${notes.length} note(s) with '
      '${notes.fold<int>(0, (sum, n) => sum + n.occurrences)} '
      'occurrence(s) from $scanned of $total note(s) '
      'in ${clock.elapsedMilliseconds} ms',
    );
  }

  /// The matches of one batch of notes, on an isolate of its own: only plain
  /// values cross to it.
  static Future<List<ReplaceMatchNote?>> _previewBatch(
    String root,
    List<String> rels,
    String term,
    ReplaceMode mode,
    bool caseSensitive,
  ) => runApart(
    () => previewChunk(
      root,
      rels,
      term,
      _sampleRadius,
      _samplesPerNote,
      mode: mode,
      caseSensitive: caseSensitive,
    ),
  );

  /// [replaceChunk] on an isolate of its own. Static: the closure must not
  /// capture the runner (its drift database is unsendable), only plain values.
  static Future<List<(bool, int, String?, String?)>> _replaceBatch(
    String root,
    List<String> rels,
    String term,
    String replacement,
    SnapshotRequest? history,
    ReplaceMode mode,
    bool caseSensitive,
  ) => runApart(
    () => replaceChunk(
      root,
      rels,
      term,
      replacement,
      history,
      mode: mode,
      caseSensitive: caseSensitive,
    ),
  );

  @override
  Future<ReplaceReport> replaceAll({
    required String term,
    required String replacement,
    required bool caseSensitive,
    ReplaceMode mode = ReplaceMode.words,
    Set<String>? only,
    SearchQuery? scope,
    Set<String> skip = const {},
    void Function(int done, int total)? onProgress,
  }) async {
    final scoped = only == null && (scope?.hasRestrictions ?? false);
    return await replaceNotes(
      scoped
          ? await replaceScopePaths(
              _db,
              scope!,
              words: mode == ReplaceMode.words,
            )
          : await _candidates(term, mode, only: only),
      term: term,
      replacement: replacement,
      mode: mode,
      caseSensitive: caseSensitive,
      skip: skip,
      onProgress: onProgress,
    );
  }

  /// Replaces [term], read as [mode] says, with [replacement] in the notes at
  /// [candidates] (library-relative) but those in [skip]: the replace itself,
  /// whatever found the notes.
  Future<ReplaceReport> replaceNotes(
    List<String> candidates, {
    required String term,
    required String replacement,
    required bool caseSensitive,
    ReplaceMode mode = ReplaceMode.words,
    Set<String> skip = const {},
    void Function(int done, int total)? onProgress,
  }) async {
    final todo = <String>[
      for (final rel in candidates)
        if (!skip.contains(rel)) rel,
    ];
    final skipped = <String>[
      for (final rel in candidates)
        if (skip.contains(rel)) rel,
    ];
    const log = AppLogger(name: 'replace');
    final clock = Stopwatch()..start();
    log.debug(
      'replace "$term" -> "$replacement" '
      '(${caseSensitive ? 'case' : 'any case'}): ${todo.length} note(s)',
    );

    // Chunked off-isolate passes: reads and atomic writes never run on the
    // UI isolate (every listSync/stat/read is a FUSE round trip on
    // Android). One isolate per chunk of files.
    var notesChanged = 0;
    var occurrences = 0;
    final failed = <String>[];
    final root = _root;
    final history = await historyRequest?.call();
    const historyLog = AppLogger(name: 'history');
    const chunk = 24;
    for (var i = 0; i < todo.length; i += chunk) {
      final rels = todo.sublist(i, math.min(i + chunk, todo.length));
      Future<List<(bool, int, String?, String?)>> write() => _replaceBatch(
        root,
        rels,
        term,
        replacement,
        history,
        mode,
        caseSensitive,
      );
      final results = await (inTurns?.call(rels, write) ?? write());
      final changed = <String>[];
      for (var j = 0; j < results.length; j++) {
        final (wasChanged, count, snapshotLog, failure) = results[j];
        if (snapshotLog != null) historyLog.info(snapshotLog);
        if (failure != null) {
          // The note matched but could not be read/written: report it as
          // failed rather than letting it pass as a note with no match.
          failed.add(rels[j]);
          log.warning(failure);
        }
        if (wasChanged) {
          notesChanged++;
          changed.add(p.join(root, rels[j]));
        }
        occurrences += count;
      }
      // Re-index the rewritten notes right away (per batch, so a long run
      // streams the work): the watcher cannot be relied on here.
      if (changed.isNotEmpty) {
        await onNotesReindexed?.call(changed);
      }
      onProgress?.call(rels.length + i, todo.length);
      if (i + chunk < todo.length) await Future<void>.delayed(Duration.zero);
    }
    log.debug(
      'replace "$term": $occurrences occurrence(s) in $notesChanged '
      'note(s), ${failed.length} failed, ${clock.elapsedMilliseconds} ms',
    );
    return ReplaceReport(
      notesScanned: todo.length,
      notesChanged: notesChanged,
      occurrences: occurrences,
      skipped: skipped,
      failed: failed,
    );
  }

  /// The candidate rel paths: [only] when given (notes and whiteboards only);
  /// else, for whole words, every one whose text holds [term] as an FTS
  /// phrase; for the other modes every one of them, the index having no
  /// substring or expression to ask — a scan of the notes, as the Contains
  /// search is.
  Future<List<String>> _candidates(
    String term,
    ReplaceMode mode, {
    Set<String>? only,
  }) async {
    if (only != null) {
      return [
        for (final rel in only)
          if (p.extension(rel).toLowerCase() == '.md' || isWhiteboardPath(rel))
            rel,
      ]..sort();
    }
    if (term.isEmpty) return const [];
    if (mode != ReplaceMode.words) {
      final rows = await _db
          .customSelect(
            'SELECT path FROM notes WHERE is_dir = 0 '
            'AND ${textFilesSql(whiteboards: true)} ORDER BY path',
          )
          .get();
      return [for (final row in rows) row.read<String>('path')];
    }
    final phrase = ftsPhraseOf(term);
    if (phrase == null) return const [];
    final rows = await _db
        .customSelect(
          'SELECT notes.path FROM notes_fts '
          'JOIN notes ON notes.id = notes_fts.rowid '
          'WHERE notes_fts MATCH ?1 AND '
          '${textFilesSql(whiteboards: true)} '
          'ORDER BY notes.path',
          variables: [Variable<String>(phrase)],
        )
        .get();
    return [for (final row in rows) row.read<String>('path')];
  }
}

/// The off-isolate preview entry: whole-word scan of the files at [rels]
/// (absolute under [root]); one match-note per file with occurrences, null
/// for a file without matches.
@visibleForTesting
Future<List<ReplaceMatchNote?>> previewChunk(
  String root,
  List<String> rels,
  String term,
  int radius,
  int samplesPerNote, {
  required bool caseSensitive,
  ReplaceMode mode = ReplaceMode.words,
}) async {
  final out = <ReplaceMatchNote?>[];
  final pattern = ReplacePattern(
    term,
    mode: mode,
    caseSensitive: caseSensitive,
  );
  for (final rel in rels) {
    final file = File(p.join(root, rel));
    try {
      final bytes = file.readAsBytesSync();
      // A file the editor refuses as "not text" is not a match either,
      // whatever the lenient decode would make of its bytes (#496). The
      // same leniency as the editor and the replace pass otherwise: a note
      // with invalid UTF-8 bytes still takes part, decoded once.
      final text = decodeNoteTextIfText(bytes);
      if (text == null) {
        out.add(null);
        continue;
      }
      if (pattern.isEmpty) {
        out.add(null);
        continue;
      }
      final samples = <ReplaceSample>[];
      var count = 0;
      final board = isWhiteboardPath(rel);
      for (final written in board ? whiteboardWritten(text) : [text]) {
        for (final (start, end) in pattern.matches(written)) {
          count++;
          if (samples.length >= samplesPerNote) continue;
          samples.add(_sampleAround(written, start, end, radius));
        }
      }
      if (count == 0) {
        out.add(null);
        continue;
      }
      out.add(
        ReplaceMatchNote(path: rel, occurrences: count, samples: samples),
      );
    } on Object {
      out.add(null); // Unreadable or gone: leave it out of the preview.
    }
  }
  return out;
}

/// The context around [start]..[end] in [text]: ±[radius] characters,
/// with a `…` marker on each trimmed side.
ReplaceSample _sampleAround(String text, int start, int end, int radius) {
  var from = start - radius;
  var to = end + radius;
  final lead = from > 0 ? '…' : '';
  final trail = to < text.length ? '…' : '';
  if (from < 0) from = 0;
  if (to > text.length) to = text.length;
  return ReplaceSample(
    before: '$lead${text.substring(from, start)}',
    match: text.substring(start, end),
    after: '${text.substring(end, to)}$trail',
  );
}

/// The off-isolate entry: replaces the term in every file of [rels]
/// (absolute under [root]); one `(changed, occurrences, history log,
/// failure log)` per file. With [history], each note's text is kept as a
/// version before it is rewritten; the log line describes that snapshot
/// (the isolate's own log buffer is not the app's, so the caller logs it).
///
/// The read and the write fail separately: a note whose read fails and one
/// whose atomic write fails both leave `changed` false and `count` 0, but
/// each carries a non-null failure log so the caller can report it instead
/// of letting it pass as a note with no match.
@visibleForTesting
Future<List<(bool, int, String?, String?)>> replaceChunk(
  String root,
  List<String> rels,
  String term,
  String replacement,
  SnapshotRequest? history, {
  required bool caseSensitive,
  ReplaceMode mode = ReplaceMode.words,
}) async {
  final out = <(bool, int, String?, String?)>[];
  final pattern = ReplacePattern(
    term,
    mode: mode,
    caseSensitive: caseSensitive,
  );
  for (final rel in rels) {
    final file = File(p.join(root, rel));
    final List<int> bytes;
    try {
      bytes = file.readAsBytesSync();
    } on Object catch (e) {
      out.add((false, 0, null, 'read "$rel" failed: $e'));
      continue;
    }
    // A file the editor refuses as "not text" is left as it is and reported:
    // decoding it leniently and writing it back would replace its bytes with
    // Windows-1252 mojibake (#496).
    // The editor reads notes leniently, so a note it opens must be
    // replaceable too; strict UTF-8 here would silently drop it.
    final decoded = decodeNoteBytes(bytes);
    if (decoded == null) {
      out.add((false, 0, null, 'binary "$rel": left alone'));
      continue;
    }
    final original = decoded.text;
    final (count, replaced) = isWhiteboardPath(rel)
        ? _replaceInWhiteboard(pattern, original, replacement)
        : pattern.replaceIn(original, replacement);
    if (count == 0) {
      out.add((false, 0, null, null));
      continue;
    }
    String? snapshotLog;
    if (history != null) {
      try {
        snapshotLog = snapshotBeforeWrite(root, rel, history).describe(rel);
      } on Object catch (e) {
        snapshotLog = 'snapshot "$rel" failed, replacing anyway: $e';
      }
    }
    try {
      // In the encoding the note had, with its byte order mark: a UTF-16 note
      // stays UTF-16 and a UTF-8 one keeps its mark (#1332). The text keeps
      // the line endings it was read with.
      final framing = NoteFraming.of(
        bytes: bytes,
        text: original,
        encoding: decoded.encoding,
      );
      await writeFileAtomically(
        file,
        framing.encode(framing.bom ? '﻿$replaced' : replaced),
      );
    } on Object catch (e) {
      // Read-only, full disk or locked: the file is left as it was. Count
      // nothing and report the failure.
      out.add((false, 0, snapshotLog, 'write "$rel" failed: $e'));
      continue;
    }
    out.add((true, count, snapshotLog, null));
  }
  return out;
}

/// [pattern] replaced in each text of the whiteboard [text], and how many
/// times.
(int, String) _replaceInWhiteboard(
  ReplacePattern pattern,
  String text,
  String replacement,
) {
  var count = 0;
  final replaced = changeWhiteboardWritten(text, (written) {
    final (times, next) = pattern.replaceIn(written, replacement);
    count += times;
    return next;
  });
  return (count, replaced ?? text);
}

/// The FTS phrase form of [term]: the whole term inside one quoted phrase
/// (internal quotes doubled), so its tokens must be adjacent — the index
/// approximation of the disk's whole-word rule. A run of CJK characters in it
/// is asked as the bigrams the index holds it as (`phraseMatch`, #1509): the
/// notes that hold the term anywhere, which the disk's rule then narrows.
/// Null for an empty term or one with no letter or digit: a punctuation-only
/// term (`"`, `--`) names no token, and quoting it would build a phrase SQLite
/// reads as empty — the same rule `query.dart`'s `buildFtsQuery` applies to
/// its tokens.
String? ftsPhraseOf(String term) {
  final t = term.trim();
  if (t.isEmpty) return null;
  if (!RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(t)) return null;
  return phraseMatch(t);
}
