/// How the find bar reads one line of a note for its query (#1394): literal or
/// regular expression, with or without case, whole words, and what a match is
/// replaced with.
library;

import 'package:niman/src/markdown/edit/find_options.dart';
import 'package:niman/src/markdown/edit/find_range.dart';
import 'package:niman/src/markdown/edit/find_replacement.dart';
import 'package:niman/src/markdown/edit/grapheme_steps.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// A query and the [FindOptions] it is read with, ready to be run over the
/// lines of a note one at a time.
///
/// A query that is not a valid regular expression is not an error to throw:
/// the matcher is built all the same, finds nothing, and says why in [error].
final class FindMatcher {
  /// Reads [query] with [options].
  new(this.query, this.options) {
    if (options.regex) {
      try {
        _pattern = RegExp(
          query,
          caseSensitive: options.caseSensitive,
          unicode: true,
        );
      } on FormatException catch (problem) {
        error = problem.message;
      }
    } else if (!options.caseSensitive) {
      // A pattern, not a lowered copy: lowering can change a string's length
      // (`İ`), and the offsets have to be the note's.
      _pattern = RegExp(
        RegExp.escape(query),
        caseSensitive: false,
        unicode: true,
      );
    }
  }

  /// What is looked for.
  final String query;

  /// How it is read.
  final FindOptions options;

  /// Why [query] is not a pattern, when it is not; null when it is one (or is
  /// not read as one).
  String? error;

  RegExp? _pattern;

  /// Whether a search with this matcher runs a regular expression, whose cost
  /// depends on the pattern: a long note's scan is cut by time, not by lines.
  bool get isPattern => options.regex && _pattern != null;

  /// Whether every match is replaced with the same text: no group is put in
  /// and no case is carried over.
  bool get replacesAlike => !options.regex && !options.preserveCase;

  /// Adds the matches in [text], which starts at [base] in the note, to
  /// [starts] and [ends], up to [limit] of them in all.
  ///
  /// Only the matches inside `[from, to)` of the line are taken: the part of
  /// it a search in the selection is held to (a match is read in the whole
  /// line — what a `^` or a look-behind sees — and taken only if it lies in
  /// the part). A match that matches nothing (`^`, `a*`) is a match too, so a
  /// replacement can write at the start of every line.
  void matchLine(
    String text,
    int base,
    List<int> starts,
    List<int> ends, {
    required int limit,
    int from = 0,
    int? to,
  }) {
    if (error != null || query.isEmpty) return;
    final stop = to ?? text.length;
    final words = options.wholeWord;
    final pattern = _pattern;
    if (pattern == null) {
      var at = text.indexOf(query, from);
      while (at >= 0 && at + query.length <= stop && starts.length < limit) {
        final end = at + query.length;
        if (!words || _isWord(text, at, end)) {
          starts.add(base + at);
          ends.add(base + end);
        }
        at = text.indexOf(query, end);
      }
      return;
    }
    for (final match in pattern.allMatches(text, from)) {
      if (match.end > stop) break;
      if (words &&
          (match.end == match.start ||
              !_isWord(text, match.start, match.end))) {
        continue;
      }
      starts.add(base + match.start);
      ends.add(base + match.end);
      if (starts.length >= limit) break;
    }
  }

  /// Adds the matches of line [line] of [buffer], which starts at [offset],
  /// to [starts] and [ends] — those inside [scope], when the search is held to
  /// a range — and says how far the line goes: its text and its terminator.
  int scanLine(
    SourceBuffer buffer,
    int line,
    int offset,
    FindRange? scope,
    List<int> starts,
    List<int> ends,
    int limit,
  ) {
    final text = buffer.lineAt(line);
    final span = text.length + buffer.terminatorAt(line).length;
    if (scope == null) {
      matchLine(text, offset, starts, ends, limit: limit);
    } else if (scope.end > offset && scope.start <= offset + text.length) {
      matchLine(
        text,
        offset,
        starts,
        ends,
        limit: limit,
        from: scope.start > offset ? scope.start - offset : 0,
        to: scope.end - offset < text.length ? scope.end - offset : null,
      );
    }
    return span;
  }

  /// What the match `[start, end)` of [text] is replaced with, [template]
  /// being what the replacement field says: its groups put in when the query
  /// is a regular expression, and the case of the match carried over when that
  /// is asked.
  String replacementFor(String text, int start, int end, String template) {
    var written = template;
    if (options.regex) {
      final match = _pattern?.matchAsPrefix(text, start);
      if (match is RegExpMatch && match.end == end) {
        written = expandReplacement(template, match);
      }
    }
    if (options.preserveCase) {
      written = preserveCaseOf(text.substring(start, end), written);
    }
    return written;
  }

  /// Whether `[start, end)` of [text] is a whole word: the character before it
  /// and the one after it are not word characters ([isWordChar], a cluster at
  /// a time), unless the match itself begins or ends with one that is not —
  /// `(cat)` stands in `see (cat)` as `cat` stands in `see cat`. A match that
  /// cuts a cluster in two is not a word.
  static bool _isWord(String text, int start, int end) {
    if (end <= start) return false;
    // Below U+0300 no code unit joins the one before it into a cluster, so
    // the characters either side of the match are read as they stand.
    final plain =
        (end >= text.length || text.codeUnitAt(end) < _joins) &&
        text.codeUnitAt(start) < _joins &&
        text.codeUnitAt(end - 1) < _joins &&
        (start == 0 || text.codeUnitAt(start - 1) < _joins);
    final steps = plain ? null : GraphemeSteps.ofString(text);
    if (steps != null &&
        (!_boundary(text, steps, start) || !_boundary(text, steps, end))) {
      return false;
    }
    final String? before;
    final String first;
    final String last;
    if (steps == null) {
      before = start == 0 ? null : text[start - 1];
      first = text[start];
      last = text[end - 1];
    } else {
      before = start == 0 ? null : text.substring(steps.previous(start), start);
      first = text.substring(start, steps.next(start));
      last = text.substring(steps.previous(end), end);
    }
    final String? after;
    if (end >= text.length) {
      after = null;
    } else {
      after = steps == null ? text[end] : text.substring(end, steps.next(end));
    }
    // A word boundary inside a run of unspaced script, or between it and a
    // spaced one, is where a whole word may begin or end (#1403).
    final left =
        before == null ||
        !isWordChar(before) ||
        !isWordChar(first) ||
        (steps != null && steps.isWordBoundary(start));
    final right =
        after == null ||
        !isWordChar(after) ||
        !isWordChar(last) ||
        (steps != null && steps.isWordBoundary(end));
    return left && right;
  }

  /// The first code unit that can join the one before it into one cluster.
  static const int _joins = 0x300;

  /// Whether [at] is between two clusters of [text].
  static bool _boundary(String text, GraphemeSteps steps, int at) =>
      at <= 0 || at >= text.length || steps.next(steps.previous(at)) == at;
}
