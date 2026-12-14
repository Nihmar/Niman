/// Find & replace on the unified source surface (#245, phase 3).
///
/// The legacy editor's find was re_editor's own; the WYSIWYG's walks the Quill
/// document. This one walks the surface's buffer, and is driven by the same
/// bar (`FindBar`) as the WYSIWYG's.
///
/// Three decisions:
///
/// * **A line at a time, on this isolate** — literal text, or a regular
///   expression read one line at a time (#1394). The note is never joined
///   (#1047): each line is searched where the buffer keeps it, matches are
///   offsets, and a note past a megabyte is searched in slices of lines a
///   moment after the query stops changing rather than on every character.
///   Replace shifts the matches after it and reads again only its own line;
///   Replace all makes one edit over the span of the matches, built from the
///   buffer's pieces, as one undo step that keeps one hunk per match (#1359).
///   A query with a line break in it — pasted into the field, or `\n` in a
///   regular expression — is read over windows of lines, not a line at a
///   time (#1468): a few lines joined, a match that reaches the window's end
///   read again in a longer one (`FindMatcher.scanFrom`). The note is still
///   never joined whole (#1370). A regular expression cannot be interrupted
///   once it runs, so a long note's scan with one is cut by time rather than
///   by lines, and an invalid one is an error state of the bar, not an
///   exception.
/// * **The current match is the selection.** Going to a match selects it in
///   the note, so Escape leaves it selected and the next keystroke replaces it
///   — what every editor does — and the view has one thing to bring into view.
/// * **An edit does not move the caret.** A note edited while the bar is open
///   is searched again a moment later without selecting anything: the writer
///   is typing in the note, and the bar follows.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:niman/src/editor/find_bar.dart';
import 'package:niman/src/markdown/edit/find_first_term.dart';
import 'package:niman/src/markdown/edit/find_matcher.dart';
import 'package:niman/src/markdown/edit/find_options.dart';
import 'package:niman/src/markdown/edit/find_range.dart';
import 'package:niman/src/markdown/edit/find_replace_all.dart';
import 'package:niman/src/markdown/edit/find_replacement.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/sorted_search.dart';
import 'package:niman/src/markdown/edit/source_matches.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/source_edit.dart';
import 'package:niman/src/markdown/surface_controller.dart';

/// The find state of one note on the unified surface.
final class SourceFindController extends ChangeNotifier
    implements FindBarModel, SourceMatches {
  /// Finds in the note `surface` answers with; [onClose] takes the focus back
  /// to it. [remembered] reads the toggles kept on the device (what
  /// [FindOptions.encode] wrote) when the bar opens, and [onOptionsChanged]
  /// is told the new ones as the writer flips a toggle.
  new({
    required this._surface,
    this.onClose,
    this.remembered,
    this.onOptionsChanged,
  });

  /// The note being searched, when there is one.
  final MarkdownSurfaceController? Function() _surface;

  /// Called when the bar closes, so the note has the keyboard again.
  final VoidCallback? onClose;

  /// The toggles kept on the device, as [FindOptions.encode] wrote them.
  final String Function()? remembered;

  /// Keeps the toggles on the device.
  final ValueChanged<String>? onOptionsChanged;

  @override
  final TextEditingController findInput = TextEditingController();

  @override
  final TextEditingController replaceInput = TextEditingController();

  /// The query field's focus: the bar takes it when it opens.
  @override
  final FocusNode findFocus = FocusNode(debugLabel: 'source find');

  /// The replacement field's focus: Tab goes there from the query.
  @override
  final FocusNode replaceFocus = FocusNode(debugLabel: 'source replace');

  bool _visible = false;
  bool _replaceMode = false;
  FindOptions _options = const FindOptions();

  /// The range *find in selection* holds the search to, the buffer it is a
  /// range of and the revision it is as of: an edit that reports itself moves
  /// it once, whether the pane or the replacement saw it first.
  FindRange? _scope;
  SourceBuffer? _scopeBuffer;
  int _scopeRevision = -1;

  /// Why the query is not a pattern, when it is not (#1394).
  String? _queryError;

  /// Where each match starts and ends, in note order.
  List<int> _starts = const <int>[];
  List<int> _ends = const <int>[];
  int _index = -1;

  /// The buffer and the revision the matches were found in, and the query
  /// they are the matches of: a match list answers for one query, in one note,
  /// as it stood (#1330).
  SourceBuffer? _buffer;
  int _revision = -1;
  String _matchedQuery = '';
  FindOptions _matchedOptions = const FindOptions();
  FindRange? _matchedScope;
  FindMatcher? _matcher;

  /// Whether the scan stopped at [_maxMatches]: there are more matches than
  /// the bar lists.
  bool _capped = false;

  Timer? _debounce;

  /// A note up to this long is searched as the query is typed; a longer one
  /// once the query rests for [_rest].
  static const int _immediateLimit = 1 << 20;
  static const Duration _rest = Duration(milliseconds: 200);

  /// The most matches the bar lists: past it, it counts no further. Replace
  /// all does not stop there (#1331): it reads the note to its end.
  static const int _maxMatches = 100000;

  @override
  bool get visible => _visible;

  @override
  bool get replaceMode => _replaceMode;

  @override
  bool get caseSensitive => _options.caseSensitive;

  @override
  bool get regex => _options.regex;

  @override
  bool get wholeWord => _options.wholeWord;

  @override
  bool get preserveCase => _options.preserveCase;

  @override
  bool get inSelection => _scope != null;

  @override
  String? get queryError => _queryError;

  @override
  int get matchCount => _starts.length;

  @override
  int get matchIndex => _index;

  /// Opens the bar — with the replace row for [replace] — on the selection
  /// when it is a piece of one line, or on the query it had.
  ///
  /// A selection over several lines is the range the search is held to
  /// (#1394).
  void open({bool replace = false}) {
    if (!_visible) _recall();
    final surface = _surface();
    if (surface != null) {
      final buffer = surface.buffer;
      final selection = surface.selection.clampTo(buffer.length);
      if (!selection.isCollapsed) {
        if (selection.end - selection.start <= 200 &&
            buffer.lineOf(selection.start) == buffer.lineOf(selection.end)) {
          findInput.text = buffer.substring(selection.start, selection.end);
        } else if (buffer.lineOf(selection.start) !=
            buffer.lineOf(selection.end)) {
          _holdTo(buffer, FindRange(selection.start, selection.end));
        }
      }
    }
    findInput.selection = TextSelection(
      baseOffset: 0,
      extentOffset: findInput.text.length,
    );
    _visible = true;
    _replaceMode = replace || _replaceMode;
    _run(reveal: true);
    findFocus.requestFocus();
  }

  /// Opens the bar on the first of [terms] the note holds, as the writer
  /// would have typed it: that match selected and in view, every other
  /// marked (#1045). A note that holds none opens as it was. The bar does
  /// not take the keyboard: the note keeps it.
  void openFinding(List<String> terms) {
    final surface = _surface();
    if (surface == null) return;
    final best = firstTermIn(surface.buffer, terms);
    if (best == null) return;
    findInput.text = best;
    // What a search result opens is its words as written, wherever they are
    // in the note: not a pattern, not a range, and not by case.
    _options = _options.copyWith(
      caseSensitive: false,
      regex: false,
      wholeWord: false,
    );
    _scope = null;
    _visible = true;
    _run(reveal: true, from: 0);
  }

  /// Closes the bar and gives the note the keyboard back — unless
  /// [refocus] is false: the note itself is going (another note opens).
  @override
  void close({bool refocus = true}) {
    if (!_visible) return;
    _debounce?.cancel();
    _visible = false;
    _replaceMode = false;
    _scope = null;
    _clear();
    notifyListeners();
    if (refocus) onClose?.call();
  }

  @override
  void toggleMode() {
    _replaceMode = !_replaceMode;
    notifyListeners();
  }

  @override
  void toggleCaseSensitive() =>
      _flip(_options.copyWith(caseSensitive: !_options.caseSensitive));

  @override
  void toggleRegex() => _flip(_options.copyWith(regex: !_options.regex));

  @override
  void toggleWholeWord() =>
      _flip(_options.copyWith(wholeWord: !_options.wholeWord));

  @override
  void togglePreserveCase() =>
      _flip(_options.copyWith(preserveCase: !_options.preserveCase));

  @override
  void toggleInSelection() {
    final surface = _surface();
    if (_scope != null) {
      _scope = null;
      _run(reveal: false);
      return;
    }
    if (surface == null) return;
    final buffer = surface.buffer;
    final selection = surface.selection.clampTo(buffer.length);
    // The match the bar put the selection on is not a range the writer chose.
    final onMatch =
        _index >= 0 &&
        _index < _starts.length &&
        selection.start == _starts[_index] &&
        selection.end == _ends[_index];
    if (selection.isCollapsed || onMatch) return;
    _holdTo(buffer, FindRange(selection.start, selection.end));
    _run(reveal: false);
  }

  /// Takes [next] as the toggles, keeps them on the device, and searches
  /// again when they change what is found.
  void _flip(FindOptions next) {
    final was = _options;
    _options = next;
    onOptionsChanged?.call(next.encode());
    if (was.preserveCase != next.preserveCase) {
      // Only what a replacement writes: the matches are the same.
      notifyListeners();
    } else {
      _run(reveal: true);
    }
  }

  /// Takes the toggles kept on the device, when the bar opens.
  void _recall() {
    final kept = remembered?.call();
    if (kept != null) _options = FindOptions.parse(kept);
  }

  /// Holds the search to [range] of [buffer].
  void _holdTo(SourceBuffer buffer, FindRange range) {
    _scope = range;
    _scopeBuffer = buffer;
    _scopeRevision = buffer.revision;
  }

  /// Moves the range the search is held to by an edit of the note: once,
  /// whichever of the pane and a replacement hears of it first.
  void _moveScope(
    SourceBuffer buffer,
    int revision,
    int at,
    int removed,
    int inserted,
  ) {
    final scope = _scope;
    if (scope == null || !identical(buffer, _scopeBuffer)) return;
    if (revision <= _scopeRevision) return;
    _scopeRevision = revision;
    if (at < 0) return;
    _scope = scope.through(at, removed, inserted);
  }

  @override
  void search() {
    _debounce?.cancel();
    final length = _surface()?.buffer.length ?? 0;
    if (length <= _immediateLimit) {
      _run(reveal: true);
    } else {
      _debounce = Timer(_rest, () => _run(reveal: true));
    }
  }

  /// The note changed while the bar may be open: its matches are found again
  /// a moment later, without moving the caret.
  void noteEdited([SourceEdit? edit]) {
    if (!_visible) return;
    final buffer = _surface()?.buffer;
    if (edit != null && buffer != null) {
      _moveScope(
        buffer,
        edit.revision,
        edit.start,
        edit.removedLength,
        edit.insertedLength,
      );
    }
    _debounce?.cancel();
    _debounce = Timer(_rest, () => _run(reveal: false));
  }

  @override
  void nextMatch() => _step(1);

  @override
  void previousMatch() => _step(-1);

  void _step(int by) {
    _fresh();
    final count = _starts.length;
    if (count == 0) return;
    _index = _index < 0 ? 0 : (_index + by + count) % count;
    _select();
    notifyListeners();
  }

  @override
  void replaceMatch() {
    _fresh();
    final surface = _surface();
    if (surface == null || _index < 0 || _index >= _starts.length) return;
    final start = _starts[_index];
    final end = _ends[_index];
    final buffer = surface.buffer;
    final matcher = _matcherFor(findInput.text);
    final replacement = withLineEnding(
      matcher.replacesAlike
          ? replaceInput.text
          : matcher.replacementIn(buffer, start, end, replaceInput.text),
      buffer.eol,
    );
    surface.replaceRange(
      start,
      end,
      replacement,
      caret: SelectionModel.at(start + replacement.length),
    );
    _moveScope(buffer, buffer.revision, start, end - start, replacement.length);
    if (buffer.revision != _revision + 1 ||
        !identical(buffer, _buffer) ||
        matcher.multiline ||
        replacement.contains('\n')) {
      // Not the edit alone (another edit got in), or one that is more than
      // the line it was on (a match over a line break, or a replacement that
      // has one): search again.
      _run(reveal: true, from: start + replacement.length);
      return;
    }
    // The matches after the one replaced move by what it changed; only the
    // line it was on is read again (#1047), not the note.
    _followReplacement(
      buffer,
      start,
      end,
      replacement.length,
      from: start + replacement.length,
    );
  }

  /// Keeps the matches after the replacement of `[start, end)` by `length`
  /// characters: the one replaced goes, those after it move, and the line the
  /// replacement is on is searched again — a replacement can make a match
  /// with its neighbours, or leave the query in itself.
  void _followReplacement(
    SourceBuffer buffer,
    int start,
    int end,
    int length, {
    required int from,
  }) {
    final delta = length - (end - start);
    final line = buffer.lineOf(start);
    final lineStart = buffer.offsetOfLine(line);
    // Where the line ended before the replacement: the matches that began on
    // it (one that matches nothing, at its end, included) are read again, the
    // rest moved.
    final oldLineEnd = lineStart + buffer.lineLengthAt(line) - delta;
    final starts = <int>[];
    final ends = <int>[];
    var at = 0;
    while (at < _starts.length && _starts[at] < lineStart) {
      starts.add(_starts[at]);
      ends.add(_ends[at]);
      at++;
    }
    while (at < _starts.length && _starts[at] <= oldLineEnd) {
      at++;
    }
    _matcherFor(findInput.text).scanLine(
      buffer,
      line,
      lineStart,
      _scope?.clampTo(buffer.length),
      starts,
      ends,
      _maxMatches,
    );
    for (; at < _starts.length; at++) {
      starts.add(_starts[at] + delta);
      ends.add(_ends[at] + delta);
    }
    _starts = starts;
    _ends = ends;
    _revision = buffer.revision;
    _matchedScope = _scope?.clampTo(buffer.length);
    if (starts.isEmpty) {
      _index = -1;
    } else {
      final next = starts.indexWhere((s) => s >= from);
      _index = next < 0 ? 0 : next;
      _select();
    }
    notifyListeners();
  }

  @override
  void replaceAllMatches() {
    _fresh();
    final surface = _surface();
    if (surface == null || _starts.isEmpty) return;
    final buffer = surface.buffer;
    final query = findInput.text;
    final matcher = _matcherFor(query);
    // The bar lists at most [_maxMatches]; Replace all is the whole note's,
    // so a list that stopped there is read again to the end (#1331).
    var starts = _starts;
    var ends = _ends;
    if (_capped) {
      starts = <int>[];
      ends = <int>[];
      final scope = _scope?.clampTo(buffer.length);
      if (matcher.multiline) {
        matcher.scanRange(buffer, scope, starts, ends, 1 << 62);
      } else {
        var line = scope == null ? 0 : buffer.lineOf(scope.start);
        var offset = buffer.offsetOfLine(line);
        while (line < buffer.lineCount &&
            (scope == null || offset < scope.end)) {
          offset += matcher.scanLine(
            buffer,
            line++,
            offset,
            scope,
            starts,
            ends,
            1 << 62,
          );
        }
      }
    }
    // A match the note's guard keeps from changing is left as it is (#1535).
    if (buffer.guard != null) {
      final kept = [
        for (var i = 0; i < starts.length; i++)
          if (buffer.allows(starts[i], ends[i])) i,
      ];
      if (kept.length != starts.length) {
        starts = [for (final i in kept) starts[i]];
        ends = [for (final i in kept) ends[i]];
      }
      if (starts.isEmpty) return;
    }
    // The caret stays where the writer had it, moved by the matches before
    // it; the note is not scrolled to the first match.
    final was = surface.selection.clampTo(buffer.length);
    final edit = ReplaceAllEdit.of(
      buffer,
      starts,
      ends,
      matcher,
      replaceInput.text,
      caretWas: was.extent,
    );
    surface.replaceRange(
      edit.start,
      edit.end,
      edit.text,
      caret: SelectionModel.at(edit.caret),
      verbatim: true,
      hunks: edit.hunks,
    );
    _moveScope(
      buffer,
      buffer.revision,
      edit.start,
      edit.end - edit.start,
      edit.text.length,
    );
    _run(reveal: false);
  }

  @override
  Iterable<(int, int, bool)> within(int start, int end) sync* {
    if (!_visible || _starts.isEmpty || end <= start) return;
    // The first match that ends after [start].
    final low = lowerBound(_ends, start + 1);
    for (var match = low; match < _starts.length; match++) {
      final from = _starts[match];
      if (from >= end) break;
      final to = _ends[match];
      yield (
        (from < start ? start : from) - start,
        (to > end ? end : to) - start,
        match == _index,
      );
    }
  }

  @override
  ({bool any, bool current}) startingWithin(int start, int end) {
    if (!_visible || _starts.isEmpty || end <= start) {
      return (any: false, current: false);
    }
    final low = lowerBound(_starts, start);
    return (
      any: low < _starts.length && _starts[low] < end,
      current:
          _index >= 0 &&
          _index < _starts.length &&
          _starts[_index] >= start &&
          _starts[_index] < end,
    );
  }

  @override
  (int, int)? scopeWithin(int start, int end) {
    final scope = _scope;
    if (!_visible ||
        scope == null ||
        scope.end <= start ||
        scope.start >= end) {
      return null;
    }
    return (
      (scope.start < start ? start : scope.start) - start,
      (scope.end > end ? end : scope.end) - start,
    );
  }

  /// Finds the query again when the note has changed since it was last
  /// searched — or the query has, which a long note's matches follow a moment
  /// late (#1330) — so a step or a replacement never acts on stale offsets,
  /// nor on the matches of what was asked before.
  void _fresh() {
    final buffer = _surface()?.buffer;
    if (buffer == null) return;
    if (!identical(buffer, _buffer) ||
        buffer.revision != _revision ||
        findInput.text != _matchedQuery ||
        _options != _matchedOptions ||
        _scope?.clampTo(buffer.length) != _matchedScope) {
      _debounce?.cancel();
      // At once: the caller acts on the matches it asks for.
      _run(reveal: false, sync: true);
    }
  }

  /// Searches the note; the current match is the first at or after [from]
  /// (the selection's start by default), selected when [reveal].
  void _run({required bool reveal, int? from, bool sync = false}) {
    final surface = _surface();
    final query = findInput.text;
    if (surface == null || query.isEmpty) {
      _clear();
      notifyListeners();
      return;
    }
    final buffer = surface.buffer;
    _slice?.cancel();
    final scan = ++_scanId;
    final revision = buffer.revision;
    final matcher = _matcherFor(query);
    if (matcher.error != null) {
      // Not a pattern: nothing is found, and the bar says so.
      _clear();
      _queryError = matcher.error;
      notifyListeners();
      return;
    }
    if (!identical(_scopeBuffer, buffer)) _scope = null;
    final scope = _scope?.clampTo(buffer.length);
    final starts = <int>[];
    final ends = <int>[];
    var line = 0;
    var offset = 0;
    var last = buffer.lineCount;
    final window = ScanWindow();
    if (scope != null) {
      line = buffer.lineOf(scope.start);
      offset = buffer.offsetOfLine(line);
      if (scope.isEmpty) last = line;
    }
    // A slice of lines, then the frame back: a long note's matches arrive
    // over several turns instead of one freeze. What a pattern costs is not
    // in the lines, so its slice is the time it took.
    void slice() {
      if (scan != _scanId || buffer.revision != revision) return;
      slices++;
      if (matcher.multiline) {
        // Windows of lines from where the last one left off, for as long as
        // a frame can wait.
        offset = matcher.scanRange(
          buffer,
          scope,
          starts,
          ends,
          _maxMatches,
          from: offset,
          within: sync ? null : _sliceTime,
          window: window,
        );
        if (offset < FindMatcher.rangeEnd(buffer, scope) &&
            starts.length < _maxMatches) {
          _slice = Timer(Duration.zero, slice);
          return;
        }
        _finish(buffer, query, starts, ends, scope, reveal: reveal, from: from);
        return;
      }
      final timed = matcher.isPattern && !sync;
      final cut = !sync && !timed && buffer.length > _immediateLimit;
      final stop = cut ? min(last, line + _sliceLines) : last;
      final watch = timed ? (Stopwatch()..start()) : null;
      final began = line;
      for (; line < stop && starts.length < _maxMatches; line++) {
        if (scope != null && offset >= scope.end) {
          line = last;
          break;
        }
        if (watch != null &&
            line > began &&
            (line & _timeCheck) == 0 &&
            watch.elapsed >= _sliceTime) {
          break;
        }
        linesRead++;
        offset += matcher.scanLine(
          buffer,
          line,
          offset,
          scope,
          starts,
          ends,
          _maxMatches,
        );
      }
      if (line < last && starts.length < _maxMatches) {
        _slice = Timer(Duration.zero, slice);
        return;
      }
      _finish(buffer, query, starts, ends, scope, reveal: reveal, from: from);
    }

    slice();
  }

  /// Takes the matches a scan found as the bar's own.
  void _finish(
    SourceBuffer buffer,
    String query,
    List<int> starts,
    List<int> ends,
    FindRange? scope, {
    required bool reveal,
    int? from,
  }) {
    _starts = starts;
    _ends = ends;
    _buffer = buffer;
    _revision = buffer.revision;
    _matchedQuery = query;
    _matchedOptions = _options;
    _matchedScope = scope;
    _queryError = null;
    _capped = starts.length >= _maxMatches;
    final surface = _surface();
    final anchor = from ?? surface?.selection.clampTo(buffer.length).start ?? 0;
    if (starts.isEmpty) {
      _index = -1;
    } else {
      final next = starts.indexWhere((start) => start >= anchor);
      _index = next < 0 ? 0 : next;
      if (reveal) _select();
    }
    notifyListeners();
  }

  /// The matcher for [query] with the toggles as they are.
  FindMatcher _matcherFor(String query) {
    final held = _matcher;
    if (held != null && held.query == query && held.options == _options) {
      return held;
    }
    return _matcher = FindMatcher(query, _options);
  }

  /// The scan in progress, and its turn.
  Timer? _slice;
  int _scanId = 0;

  /// How many lines a slice of a long note's scan reads.
  static const int _sliceLines = 20000;

  /// How long a slice of a scan with a pattern runs before the frame comes
  /// back, and how often (every this many lines, less one) it looks at the
  /// clock.
  static const Duration _sliceTime = Duration(milliseconds: 8);
  static const int _timeCheck = 31;

  /// How many lines the scans have read, for a test to see that a
  /// replacement does not read the note again.
  @visibleForTesting
  int linesRead = 0;

  /// How many slices the scans have run: more than one for a long note.
  @visibleForTesting
  int slices = 0;

  void _select() {
    final surface = _surface();
    if (surface == null || _index < 0 || _index >= _starts.length) return;
    surface.select(
      SelectionModel(anchor: _starts[_index], extent: _ends[_index]),
    );
  }

  void _clear() {
    _slice?.cancel();
    _scanId++;
    _starts = const <int>[];
    _ends = const <int>[];
    _index = -1;
    _buffer = null;
    _revision = -1;
    _matchedQuery = '';
    _matchedOptions = _options;
    _matchedScope = null;
    _queryError = null;
    _capped = false;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    findInput.dispose();
    replaceInput.dispose();
    findFocus.dispose();
    replaceFocus.dispose();
    super.dispose();
  }
}
