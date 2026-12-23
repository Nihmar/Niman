/// Following a book's edited chapters in the notes and in where the book was
/// left (#1536).
///
/// Which notes: the companions of the book, and every note the index has an
/// edge from to it (`MentionSource.referrersOf`: decks included) — never a
/// scan of the library. Each is rewritten as a rename's links are
/// (`NoteOperations.rewriteNotes`): read as the disk has it after the open
/// editors were saved, written as a save, so the old text is a version of the
/// note, the line endings kept, a note with nothing to change not written.
///
/// What is not touched: a comment, a heading, a rating, the finish day and
/// the review a companion carries, the text of a gathered section around its
/// links and quotes, every link to another file, a card's `==passage==`
/// (a card is keyed by its question, in which the passage is a gap, and by
/// no link: its history does not move).
///
/// A passage that is gone keeps its link and its quote; the reader finds
/// that its words are not at the place the link names and does not draw it
/// (`epub_mark_places.dart`), so nothing is written into the note to say so.
/// A bookmark is a place, not a passage: with its words gone it goes to what
/// is there now (`epub_bookmark_moves.dart`).
library;

import 'dart:async';
import 'dart:io';

import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/annotations/epub_place_plan.dart';
import 'package:niman/src/annotations/epub_place_rewrite.dart';
import 'package:niman/src/epub/edit/epub_moves.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/library/note_relocation.dart'
    show FlushOpenNotes, LinkRewriteProgress;
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/mention_reader.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/markdown/note_load.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';

/// Plans, and carries out, what an edit of a book's chapters does to the
/// places that name them.
final class EpubPlaceFollow {
  /// Follows places through [ops], which finds the companions through
  /// [fields] and [links], and the notes linking to the book through
  /// [mentions]; the reading position is [positions]' when it has them.
  const new({
    required this.ops,
    required this.fields,
    required this.links,
    required this.mentions,
    this.positions,
  });

  /// Reads and writes the notes.
  final NoteOperations ops;

  /// Which notes declare a file they annotate.
  final FieldSource fields;

  /// Resolves what a link names.
  final LinkSource links;

  /// Which notes link to a file, by the index's edges.
  final MentionSource mentions;

  /// Where the library's files were left; null for none.
  final ReadingPositions? positions;

  /// What the edit of the chapters of the book at library-relative [book],
  /// whose moves are [moves] by the chapter's path, does. Reads, writes
  /// nothing.
  Future<EpubPlacePlan> plan(
    String book,
    Map<String, ChapterMoves> moves,
  ) async {
    final changed = {
      for (final MapEntry(:key, :value) in moves.entries)
        if (!value.unchanged) key: value,
    };
    final companions = (await CompanionNotes(
      fields: fields,
      links: links,
      ops: ops,
    ).of(book)).toSet();
    final notes = <EpubNotePlan>[];
    final unread = <String>{};
    if (changed.isNotEmpty) {
      final paths = {...companions, ...await _referrers(book)}.toList()..sort();
      for (final path in paths) {
        // One note that cannot be read does not stop the others, and is not
        // left out unsaid: the plan lists it, and applying tries it again.
        try {
          final raw = await ops.readNote(path);
          final result = await _rewrite(
            normalizedLineEndings(raw),
            path,
            book,
            changed,
            companion: companions.contains(path),
          );
          if (result.changes.isEmpty) continue;
          notes.add(
            EpubNotePlan(
              path: path,
              companion: companions.contains(path),
              changes: result.changes,
              writes: result.text != null,
            ),
          );
        } on FileSystemException {
          unread.add(path);
        } on FormatException {
          unread.add(path);
        }
      }
    }
    return _Plan(
      follow: this,
      book: book,
      moves: changed,
      companions: companions,
      notes: notes,
      unreadPaths: unread,
      position: await _position(book, changed),
    );
  }

  Future<List<String>> _referrers(String book) async {
    final out = <String>[];
    int? after;
    do {
      final page = await mentions.referrersOf(book, after: after);
      out.addAll([for (final r in page.items) r.path]);
      after = page.next;
    } while (after != null);
    return out;
  }

  Future<EpubPositionMove?> _position(
    String book,
    Map<String, ChapterMoves> moves,
  ) async {
    final from = await positions?.read(book);
    if (from is! EpubLocation) return null;
    final to = _followed(from, moves);
    return to == from ? null : (from: from, to: to);
  }

  /// [place] after the edit: where the same words are.
  static EpubLocation _followed(
    EpubLocation place,
    Map<String, ChapterMoves> moves,
  ) {
    final chapter = movesOfChapter(moves, place.chapter);
    if (chapter == null) return place;
    return EpubLocation(
      chapter: place.chapter,
      line: chapter.nearestLine(place.line),
      fraction: place.fraction,
    );
  }

  /// The links of [text], a note, that name the book, followed.
  Future<({String? text, List<EpubPlaceChange> changes})> _rewrite(
    String text,
    String note,
    String book,
    Map<String, ChapterMoves> moves, {
    required bool companion,
  }) async {
    final isBook = <String, bool>{};
    for (final spot in epubPlaceSpotsIn(text)) {
      if (movesOfChapter(moves, spot.place.chapter) == null) continue;
      final key = '${spot.markdown}:${spot.target}';
      if (isBook.containsKey(key)) continue;
      final resolved = spot.markdown
          ? await links.resolveMarkdown(spot.target, from: note)
          : await links.resolveWiki(spot.target, from: note);
      isBook[key] = resolved is ResolvedNote && resolved.note.path == book;
    }
    return rewriteEpubPlaces(
      text,
      isBook: (spot) => isBook['${spot.markdown}:${spot.target}'] ?? false,
      movesOf: (chapter) => movesOfChapter(moves, chapter),
      quotes: companion,
    );
  }
}

final class _Plan implements EpubPlacePlan {
  new({
    required this.follow,
    required this.book,
    required this.moves,
    required this.companions,
    required this.notes,
    required this.unreadPaths,
    required this.position,
  });

  final EpubPlaceFollow follow;
  final String book;
  final Map<String, ChapterMoves> moves;
  final Set<String> companions;
  final Set<String> _written = {};
  final Set<String> unreadPaths;
  bool _moved = false;

  @override
  final List<EpubNotePlan> notes;

  @override
  final EpubPositionMove? position;

  @override
  List<String> get unread => unreadPaths.toList()..sort();

  @override
  EpubPlaceCounts get changing {
    var highlights = 0;
    var annotations = 0;
    var bookmarks = 0;
    var links = 0;
    for (final note in notes) {
      for (final change in note.own) {
        if (!change.move.changes) continue;
        if (!note.companion) {
          links++;
        } else if (change.spot.bookmark) {
          bookmarks++;
        } else if (change.spot.highlight) {
          highlights++;
        } else if (change.spot.quote != null) {
          annotations++;
        } else {
          links++;
        }
      }
    }
    return (
      highlights: highlights,
      annotations: annotations,
      bookmarks: bookmarks,
      links: links,
    );
  }

  @override
  List<EpubLostPassage> get lost => [
    for (final note in notes)
      if (note.companion)
        for (final change in note.own)
          if (change.move.kind == MoveKind.gone &&
              (change.spot.quote?.text.isNotEmpty ?? false))
            (
              note: note.path,
              place: change.spot.place,
              quote: change.spot.quote!.text,
              highlight: change.spot.highlight,
            ),
  ];

  @override
  int get unplaced => notes.fold(
    0,
    (sum, note) =>
        sum + note.own.where((c) => c.move.kind == MoveKind.unknown).length,
  );

  @override
  int get quotesKept => notes.fold(
    0,
    (sum, note) => sum + note.own.where((c) => c.move.quoteKept).length,
  );

  @override
  List<String> get pending => [
    for (final note in notes)
      if (note.writes && !_written.contains(note.path)) note.path,
    ...unreadPaths,
    if (position != null && !_moved) book,
  ];

  @override
  Future<EpubFollowReport> apply({
    FlushOpenNotes? flushOpen,
    LinkRewriteProgress? onProgress,
  }) async {
    final todo = [
      for (final note in notes)
        if (note.writes && !_written.contains(note.path)) note.path,
      ...unreadPaths,
    ];
    final wrote = <String>{};
    final report = await follow.ops.rewriteNotes(
      todo,
      (path, raw) async {
        final result = await follow._rewrite(
          normalizedLineEndings(raw),
          path,
          book,
          moves,
          companion: companions.contains(path),
        );
        final text = result.text;
        if (text == null) return null;
        wrote.add(path);
        return raw.contains('\r\n') ? text.replaceAll('\n', '\r\n') : text;
      },
      flushOpen: flushOpen,
      onProgress: onProgress,
    );
    final failed = report.failed.toSet();
    // A note that could not be read at the plan and is read now is done.
    unreadPaths.removeWhere((path) => !failed.contains(path));
    _written.addAll(wrote.difference(failed));
    // A note that needed nothing by now is as done as one written.
    _written.addAll(todo.where((p) => !failed.contains(p)));
    var positionFailed = false;
    final moving = position;
    final positions = follow.positions;
    if (moving != null && !_moved && positions != null) {
      await positions.relocate(book, _relocation(moves));
      // The write says only whether it wrote: the place says where it is.
      final now = await positions.read(book);
      _moved = now != moving.from;
      positionFailed = !_moved;
    }
    return EpubFollowReport(
      updated: wrote.difference(failed).toList()..sort(),
      failed: failed.toList()..sort(),
      positionMoved: _moved,
      positionFailed: positionFailed,
    );
  }
}

/// What a place becomes, for `ReadingPositions.relocate`, which runs it on
/// another isolate: made here, apart, so that what it captures is the moves
/// and not the plan.
BookLocation? Function(BookLocation place) _relocation(
  Map<String, ChapterMoves> moves,
) =>
    (place) =>
        place is EpubLocation ? EpubPlaceFollow._followed(place, moves) : null;
