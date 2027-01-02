/// What every way of writing a file's name keeps of it, looked for in the bytes
/// of a text before the text is read for its names (#1582): reading for the
/// names is a hundred times the work, and a library can have hundreds of
/// megabytes of saved pages none of which has the name.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:niman/src/attachments/unused/text_names.dart';
import 'package:niman/src/attachments/unused/unicode_forms.dart';

/// The runs of ASCII letters and digits of a name, lowercase and in order, and
/// how many characters are between each and the next.
///
/// An escape changes everything around such a run and never the run: no
/// encoder escapes a letter or a digit of ASCII. A letter with a mark is none:
/// it may be one character in the text, or two.
typedef NameNeedle = ({List<String> runs, List<int> between});

/// The needle of the name of the file at [path], its extension left out; null
/// when it has no such run.
///
/// All the runs, where the name is looked for whole: one word of a title is in
/// every book of a library, and its words one after the other in few. The
/// longest alone where the words of the name are, wherever they stand.
NameNeedle? needleOf(String path) {
  final name = path.substring(path.lastIndexOf('/') + 1);
  final dot = name.lastIndexOf('.');
  final stem = composed(dot <= 0 ? name : name.substring(0, dot));
  final found = _run.allMatches(stem).toList();
  if (found.isEmpty) return null;
  final runs = [for (final match in found) match[0]!.toLowerCase()];
  if (!SoughtName(path).isWhole) {
    return (runs: [runs[_longestOf(runs)]], between: const []);
  }
  return (
    runs: runs,
    between: [
      for (var i = 1; i < found.length; i++) found[i].start - found[i - 1].end,
    ],
  );
}

final RegExp _run = RegExp('[A-Za-z0-9]+');

int _longestOf(List<String> runs) {
  var longest = 0;
  for (final (i, run) in runs.indexed) {
    if (run.length > runs[longest].length) longest = i;
  }
  return longest;
}

/// How much of a file is looked at together.
const int _piece = 1 << 20;

/// The most bytes one character between two runs is written in, and more: a
/// character reference by name has thirty, an emoji escaped for an address
/// inside a page forty.
const int _escaped = 64;

/// Whether the bytes of [file] have [needle], whatever its case: in UTF-8, in
/// a code page or in UTF-16, which has a NUL between its letters.
Future<bool> hasNeedle(File file, NameNeedle needle) async {
  final searches = [_Runs(needle, width: 1), _Runs(needle, width: 2)];
  // What may be the start of the name goes before the next piece.
  final overlap = searches.last.span;
  final buffer = Uint8List(_piece + overlap);
  final input = await file.open();
  try {
    var kept = 0;
    while (true) {
      final read = await input.readInto(buffer, kept);
      if (read == 0) return false;
      final end = kept + read;
      for (final search in searches) {
        if (search.next(buffer, 0, end) != -1) return true;
      }
      kept = math.min(end, overlap);
      buffer.setRange(0, kept, buffer, end - kept);
    }
  } finally {
    await input.close();
  }
}

/// The stretches of [text] with [needle] in them, each with as many characters
/// before and after it as `around` says; those that meet are one.
Iterable<String> stretchesWith(
  NameNeedle needle,
  String text, {
  required int around,
}) sync* {
  // One byte a character, so that a place in one is the place in the other.
  final bytes = Uint8List(text.length);
  for (var at = 0; at < text.length; at++) {
    final unit = text.codeUnitAt(at);
    bytes[at] = unit < 0x80 ? unit : 0x80;
  }
  final search = _Runs(needle, width: 1);
  final margin = search.span + around;
  int? from;
  var to = 0;
  for (
    var at = search.next(bytes, 0, bytes.length);
    at != -1;
    at = search.next(bytes, at + 1, bytes.length)
  ) {
    final start = math.max(0, at - margin);
    if (from != null && start > to) {
      yield text.substring(from, to);
      from = null;
    }
    from ??= start;
    to = math.min(text.length, at + margin);
  }
  if (from != null) yield text.substring(from, to);
}

/// The search for the runs of a needle, each character one byte or two: the
/// longest first, then the others around it.
final class _Runs {
  new(NameNeedle needle, {required int width})
    : _patterns = [
        for (final run in needle.runs)
          [
            for (final (at, unit) in run.codeUnits.indexed) ...[
              if (at > 0 && width == 2) 0,
              unit,
            ],
          ],
      ],
      _gaps = [for (final count in needle.between) count * _escaped * width],
      _anchor = _longestOf(needle.runs) {
    _search = _Search(_patterns[_anchor]);
  }

  final List<List<int>> _patterns;
  final List<int> _gaps;
  final int _anchor;
  late final _Search _search;

  /// The most bytes the whole of it takes.
  int get span =>
      _patterns.fold(0, (sum, one) => sum + one.length) +
      _gaps.fold(0, (sum, one) => sum + one);

  /// Where the longest run is, from [from] on in [bytes] up to [end], with the
  /// others around it; -1 when it is nowhere.
  int next(Uint8List bytes, int from, int end) {
    var at = _search.next(bytes, from, end);
    while (at != -1 && !_isAround(bytes, at, end)) {
      at = _search.next(bytes, at + 1, end);
    }
    return at;
  }

  /// Whether the other runs are where they should be around the longest, which
  /// is at [at].
  bool _isAround(Uint8List bytes, int at, int end) {
    var starts = {at};
    for (var i = _anchor - 1; i >= 0 && starts.isNotEmpty; i--) {
      final length = _patterns[i].length;
      starts = {
        for (final start in starts)
          for (
            var from = start - length;
            from >= 0 && from >= start - length - _gaps[i];
            from--
          )
            if (_isAt(bytes, from, _patterns[i])) from,
      };
    }
    if (starts.isEmpty) return false;
    var ends = {at + _patterns[_anchor].length};
    for (var i = _anchor + 1; i < _patterns.length && ends.isNotEmpty; i++) {
      final length = _patterns[i].length;
      ends = {
        for (final before in ends)
          for (
            var from = before;
            from + length <= end && from <= before + _gaps[i - 1];
            from++
          )
            if (_isAt(bytes, from, _patterns[i])) from + length,
      };
    }
    return ends.isNotEmpty;
  }
}

bool _isAt(Uint8List bytes, int at, List<int> pattern) {
  for (var i = 0; i < pattern.length; i++) {
    if (_lower[bytes[at + i]] != pattern[i]) return false;
  }
  return true;
}

final Uint8List _lower = Uint8List.fromList([
  for (var byte = 0; byte < 256; byte++)
    if (byte >= 0x41 && byte <= 0x5A) byte + 0x20 else byte,
]);

/// Horspool's search for a pattern, lowercase, in bytes of any case.
final class _Search {
  new(this._pattern) : _skip = Uint16List(256) {
    final last = _pattern.length - 1;
    _skip.fillRange(0, 256, _pattern.length);
    for (var at = 0; at < last; at++) {
      _skip[_pattern[at]] = last - at;
    }
  }

  final List<int> _pattern;
  final Uint16List _skip;

  /// Where it is first from [from] on, in [bytes] up to [end]; -1 when it is
  /// not.
  int next(Uint8List bytes, int from, int end) {
    final last = _pattern.length - 1;
    for (var at = from + last; at < end; at += _skip[_lower[bytes[at]]]) {
      if (_isAt(bytes, at - last, _pattern)) return at - last;
    }
    return -1;
  }
}
