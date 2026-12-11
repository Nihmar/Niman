/// How the find bar reads a note for its query (#1394): literal or regular
/// expression, with or without case, whole words, and what a match is
/// replaced with. A line at a time, or — for a query with a line break in it
/// (#1468) — a window of lines.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/markdown/edit/find_options.dart';
import 'package:niman/src/markdown/edit/find_range.dart';
import 'package:niman/src/markdown/edit/find_replacement.dart';
import 'package:niman/src/markdown/edit/find_window.dart';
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
    // A line break is one `\n` in what is read, as in the window it is read
    // over, whatever the field or the note ends its lines with.
    _read = query.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    multiline = _read.contains('\n') || (options.regex && _breaksLines(_read));
    if (options.regex) {
      try {
        _pattern = RegExp(
          _read,
          caseSensitive: options.caseSensitive,
          multiLine: multiline,
          unicode: true,
        );
      } on FormatException catch (problem) {
        error = problem.message;
      }
    } else if (!options.caseSensitive) {
      // A pattern, not a lowered copy: lowering can change a string's length
      // (`İ`), and the offsets have to be the note's.
      _pattern = RegExp(
        RegExp.escape(_read),
        caseSensitive: false,
        unicode: true,
      );
    }
  }

  /// What is looked for.
  final String query;

  /// Whether a match can run over a line break (#1468): the query has one
  /// written in it or, as a regular expression, asks for one (`\n`). Such a
  /// query is read over windows of lines ([scanFrom]), not a line at a time.
  late final bool multiline;

  /// [query] with its line breaks as `\n`.
  late final String _read;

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
      var at = text.indexOf(_read, from);
      while (at >= 0 && at + _read.length <= stop && starts.length < limit) {
        final end = at + _read.length;
        if (!words || _isWord(text, at, end)) {
          starts.add(base + at);
          ends.add(base + end);
        }
        at = text.indexOf(_read, end);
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

  /// The characters a window of a [multiline] query's scan starts with: it
  /// grows by doubling when a match is longer than what a window leaves it.
  @visibleForTesting
  static int windowChars = 1 << 20;

  /// The most characters a window grows to: a match that needs a longer one is
  /// not reported, so no search joins more of the note than this, whatever the
  /// pattern (`x\n[\s\S]*` wants the whole note).
  @visibleForTesting
  static int maxWindowChars = 8 << 20;

  /// The longest window a scan has read, for a test to see the cap held.
  @visibleForTesting
  static int largestWindow = 0;

  /// Adds the matches of a [multiline] query that start at or after the note's
  /// offset [from] to [starts] and [ends] — those inside [scope], when the
  /// search is held to a range — reading windows of lines, down to line
  /// [stop] (exclusive); and says where to go on from: the note's end for the
  /// last window, else a place before which every match was found.
  ///
  /// A window is a few lines (`FindWindow`), so a note is never joined; one
  /// of up to [windowChars] characters holds a short note whole. A window that
  /// is not the last one answers for the matches that start in its first
  /// half, and the next starts where those end, so a match is read with at
  /// least half a window after its start. One that reaches the window's end
  /// is read again in a window twice as long — a step of its own: [window]
  /// keeps the size, and the call answers [from] again, so a scan that is out
  /// of time gives the frame back between two sizes — up to [maxWindowChars],
  /// where a match that still reaches the end is not reported.
  int scanFrom(
    SourceBuffer buffer,
    int from,
    int stop,
    FindRange? scope,
    List<int> starts,
    List<int> ends,
    int limit, [
    ScanWindow? window,
  ]) {
    final reach = stop >= buffer.lineCount
        ? buffer.length
        : buffer.offsetOfLine(stop);
    final size = window ?? ScanWindow();
    final first = buffer.lineOf(from);
    var last = first + 1;
    var chars = buffer.lineLengthAt(first) + buffer.terminatorAt(first).length;
    while (last < stop && chars < size.chars) {
      chars += buffer.lineLengthAt(last) + buffer.terminatorAt(last).length;
      last++;
    }
    final atEnd = last >= stop;
    final win = FindWindow.of(buffer, first, last);
    if (win.text.length > largestWindow) largestWindow = win.text.length;
    final found = <int>[];
    final foundEnds = <int>[];
    matchLine(
      win.text,
      0,
      found,
      foundEnds,
      limit: limit - starts.length,
      from: win.placeOf(from),
    );
    var taken = found.length;
    var next = reach;
    if (!atEnd) {
      final half = win.text.length >> 1;
      taken = 0;
      while (taken < found.length && found[taken] < half) {
        taken++;
      }
      // The window is not long enough when no way forward is left in it, or
      // a match goes on past its end.
      bool cut() => taken > 0 && foundEnds[taken - 1] >= win.text.length;
      // On from where the matches taken end -- past an empty one, which a
      // search steps over -- and no earlier than the line the half is on.
      int onFrom() {
        var behind = from;
        if (taken > 0) {
          behind = win.noteOffset(foundEnds[taken - 1]);
          if (found[taken - 1] == foundEnds[taken - 1]) behind++;
        }
        final lineStart = win.noteStartOf(win.lineAt(half));
        return behind > lineStart ? behind : lineStart;
      }

      next = onFrom();
      if (next <= from || cut()) {
        if (size.chars < maxWindowChars) {
          // A longer window, as a step of its own.
          size.chars = size.chars * 2 > maxWindowChars
              ? maxWindowChars
              : size.chars * 2;
          return from;
        }
        // At the cap: a match that reaches the window's end is not reported,
        // and the scan goes on past what it covers.
        while (cut()) {
          taken--;
        }
        next = onFrom();
        if (next <= from) next = win.noteStartOf(1);
      }
    }
    size.chars = windowChars;
    for (var at = 0; at < taken; at++) {
      final start = win.noteOffset(found[at]);
      final end = win.noteOffset(foundEnds[at]);
      if (scope != null && (start < scope.start || end > scope.end)) {
        continue;
      }
      starts.add(start);
      ends.add(end);
    }
    return next;
  }

  /// Where a [multiline] scan of the note starts: the start of the line the
  /// range [scope] starts on, or the note's.
  static int rangeStart(SourceBuffer buffer, FindRange? scope) =>
      scope == null ? 0 : buffer.offsetOfLine(buffer.lineOf(scope.start));

  /// Where a [multiline] scan of the note ends: the end of the range [scope],
  /// or the note's.
  static int rangeEnd(SourceBuffer buffer, FindRange? scope) =>
      scope == null || scope.isEmpty ? buffer.length : scope.end;

  /// Adds the matches of a [multiline] query to [starts] and [ends], up to
  /// [limit] of them, from [from] (the range's start by default) on — those
  /// inside [scope], when the search is held to a range — for as long as
  /// [within] lasts, if given -- a [window] kept between calls goes on at the
  /// size it grew to -- and says where it got to: [rangeEnd] or past it when
  /// it is done.
  int scanRange(
    SourceBuffer buffer,
    FindRange? scope,
    List<int> starts,
    List<int> ends,
    int limit, {
    int? from,
    Duration? within,
    ScanWindow? window,
  }) {
    var at = from ?? rangeStart(buffer, scope);
    final size = window ?? ScanWindow();
    final stop = scope == null
        ? buffer.lineCount
        : scope.isEmpty
        ? buffer.lineOf(scope.start)
        : buffer.lineOf(scope.end) + 1;
    final reach = stop >= buffer.lineCount
        ? buffer.length
        : buffer.offsetOfLine(stop);
    final watch = within == null ? null : (Stopwatch()..start());
    while (at < reach && starts.length < limit) {
      at = scanFrom(buffer, at, stop, scope, starts, ends, limit, size);
      if (watch != null && watch.elapsed >= within!) break;
    }
    return at < reach ? at : rangeEnd(buffer, scope);
  }

  /// What the match `[start, end)` of [buffer] is replaced with, [template]
  /// being what the replacement field says ([replacementFor]), read in the
  /// lines it is on — one line, or the few a match over a line break covers.
  String replacementIn(
    SourceBuffer buffer,
    int start,
    int end,
    String template,
  ) {
    final line = buffer.lineOf(start);
    if (!multiline) {
      final lineStart = buffer.offsetOfLine(line);
      return replacementFor(
        buffer.lineAt(line),
        start - lineStart,
        end - lineStart,
        template,
      );
    }
    final last = buffer.lineOf(end) + 2;
    final window = FindWindow.of(
      buffer,
      line,
      last > buffer.lineCount ? buffer.lineCount : last,
    );
    return replacementFor(
      window.text,
      window.placeOf(start),
      window.placeOf(end),
      template,
    );
  }

  /// Whether [pattern] asks for a line break: a `\n` or a `\r`.
  static bool _breaksLines(String pattern) {
    for (var at = 0; at < pattern.length - 1; at++) {
      if (pattern[at] != r'\') continue;
      final next = pattern[at + 1];
      if (next == 'n' || next == 'r') return true;
      at++;
    }
    return false;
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

/// How long a window the scan of a [FindMatcher.multiline] query reads: it
/// grows a step at a time while a match needs more, and starts over with the
/// next stretch it reads.
final class ScanWindow {
  /// A window of the usual size.
  new() : chars = FindMatcher.windowChars;

  /// The characters the window takes in before it stops at a line's end.
  int chars;
}
