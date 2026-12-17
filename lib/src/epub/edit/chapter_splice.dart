/// The edits a write-back makes to a chapter's text, applied together
/// (#1534): each replaces `[start, end)` and every byte outside them is the
/// chapter's own.
library;

import 'package:niman/src/epub/edit/chapter_failure.dart';

/// One edit.
final class Splice {
  /// Replaces `[start, end)` with [text].
  const new(this.start, this.end, this.text);

  /// Where it starts.
  final int start;

  /// Where it ends.
  final int end;

  /// What takes its place.
  final String text;
}

/// A list of [Splice]s.
final class Splices {
  final List<(Splice, int)> _all = <(Splice, int)>[];
  final Set<int> _blocks = <int>{};

  /// Whether there is none.
  bool get isEmpty => _all.isEmpty;

  /// Adds the edit that replaces `[start, end)` with [text].
  void replace(int start, int end, String text) =>
      _all.add((Splice(start, end, text), _all.length));

  /// Adds the edit that writes [text] at [at].
  void insert(int at, String text) => replace(at, at, text);

  /// Adds the edit that takes `[start, end)` out.
  void remove(int start, int end) => replace(start, end, '');

  /// Adds the edit that takes a block out: `[start, end)`, and its whole
  /// lines when nothing else is on them and no other edit touches them.
  void removeBlock(int start, int end) {
    _blocks.add(_all.length);
    remove(start, end);
  }

  /// Adds every edit of [others].
  void addAll(Iterable<Splice> others) {
    for (final other in others) {
      replace(other.start, other.end, other.text);
    }
  }

  /// [source] with every edit made.
  ///
  /// Throws a [ChapterWriteFailure] when two edits overlap, which no plan of
  /// the write-back should make: the chapter is written the other way round,
  /// or refused, and never by an error nobody expects.
  String applyTo(String source) {
    final ordered = _order(_all);
    final starts = [for (final (s, _) in ordered) s.start];
    final widened = <(Splice, int)>[];
    for (final (splice, index) in _all) {
      if (!_blocks.contains(index)) {
        widened.add((splice, index));
        continue;
      }
      widened.add((_widen(source, splice, ordered, starts), index));
    }
    final out = StringBuffer();
    var at = 0;
    for (final (splice, _) in _order(widened)) {
      if (splice.start < at) {
        throw _failure('edits overlap at ${splice.start}');
      }
      out
        ..write(source.substring(at, splice.start))
        ..write(splice.text);
      at = splice.end;
    }
    return (out..write(source.substring(at))).toString();
  }

  /// The text of `[start, end)` of [source] with every edit made, which
  /// must all be inside it.
  String applyWithin(String source, int start, int end) {
    final inside = Splices();
    for (final (splice, _) in _all) {
      if (splice.start < start || splice.end > end) {
        throw _failure('an edit is outside ${splice.start}');
      }
      inside.replace(splice.start - start, splice.end - start, splice.text);
    }
    return inside.applyTo(source.substring(start, end));
  }

  static ChapterWriteFailure _failure(String detail) =>
      ChapterWriteFailure(ChapterFailureReason.malformed, -1, '', detail);

  static List<(Splice, int)> _order(List<(Splice, int)> all) =>
      [...all]..sort((a, b) {
        final by = a.$1.start.compareTo(b.$1.start);
        if (by != 0) return by;
        // An insertion goes before a replacement that starts where it is.
        final width = (a.$1.end - a.$1.start).compareTo(b.$1.end - b.$1.start);
        return width != 0 ? width : a.$2.compareTo(b.$2);
      });

  /// [splice] taking the lines it is on, when it is alone on them.
  static Splice _widen(
    String source,
    Splice splice,
    List<(Splice, int)> ordered,
    List<int> starts,
  ) {
    final lineStart = source.lastIndexOf('\n', splice.start - 1) + 1;
    var lineEnd = source.indexOf('\n', splice.end);
    if (lineEnd < 0) lineEnd = source.length;
    if (source.substring(lineStart, splice.start).trim().isNotEmpty ||
        source.substring(splice.end, lineEnd).trim().isNotEmpty) {
      return splice;
    }
    final end = lineEnd < source.length ? lineEnd + 1 : lineEnd;
    var lo = 0;
    var hi = starts.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (starts[mid] < lineStart) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    for (var i = lo; i < ordered.length && ordered[i].$1.start < end; i++) {
      final other = ordered[i].$1;
      if (identical(other, splice)) continue;
      return splice;
    }
    return Splice(lineStart, end, splice.text);
  }
}
