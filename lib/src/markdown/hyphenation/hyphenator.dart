/// Where a word may be divided at the end of a line, by F. M. Liang's method
/// and the patterns of TeX.
library;

import 'dart:math' as math;

/// The soft hyphen: a place a line may end, drawn as nothing.
const String softHyphen = '\u00AD';

/// Divides the words of a language.
final class Hyphenator {
  /// The language whose patterns [tex] lists, a file of the tex-hyphen
  /// project as it is distributed.
  factory parse(String tex) {
    final body = tex.replaceAll(_comment, '');
    final patterns = <String, List<int>>{};
    var longest = 0;
    for (final pattern in _listOf('patterns', body)) {
      final letters = StringBuffer();
      final values = <int>[0];
      for (final unit in pattern.codeUnits) {
        if (unit >= 0x30 && unit <= 0x39) {
          values.last = unit - 0x30;
        } else {
          letters.writeCharCode(unit);
          values.add(0);
        }
      }
      longest = math.max(longest, letters.length);
      patterns[letters.toString()] = values;
    }
    final mins = _mins.firstMatch(tex);
    return Hyphenator._(
      patterns,
      longest,
      {
        for (final word in _listOf('hyphenation', body))
          word.replaceAll('-', ''): _dashesOf(word),
      },
      // One letter alone is left on no line, whatever the list allows.
      math.max(2, int.parse(mins?.group(1) ?? '2')),
      math.max(2, int.parse(mins?.group(2) ?? '2')),
    );
  }

  new _(
    this._patterns,
    this._longest,
    this._exceptions,
    this._left,
    this._right,
  );

  static final RegExp _comment = RegExp('%.*');

  /// How many letters a list leaves before a division and after it, where
  /// it is set for print.
  static final RegExp _mins = RegExp(
    r'typesetting:\s*%\s*left:\s*(\d+)\s*%\s*right:\s*(\d+)',
  );

  /// How many letters come before each dash of [word].
  static List<int> _dashesOf(String word) {
    final pieces = word.split('-');
    var letters = 0;
    return [
      for (final piece in pieces.take(pieces.length - 1))
        letters += piece.length,
    ];
  }

  static Iterable<String> _listOf(String command, String body) =>
      RegExp('\\\\$command\\s*\\{([^}]*)\\}')
          .firstMatch(body)
          ?.group(1)!
          .split(RegExp(r'\s+'))
          .where((word) => word.isNotEmpty) ??
      const [];

  /// The letters of each pattern, and the values between them.
  final Map<String, List<int>> _patterns;
  final int _longest;

  /// Where the words the patterns get wrong are divided.
  final Map<String, List<int>> _exceptions;
  final int _left;
  final int _right;

  static final RegExp _word = RegExp(
    r"[\p{L}\p{M}]+(?:['’][\p{L}\p{M}]+)*",
    unicode: true,
  );

  /// [text] with a [softHyphen] wherever one of its words may be divided.
  String soften(String text) => text.replaceAllMapped(_word, (match) {
    final word = match.group(0)!;
    final places = divisionsOf(word);
    if (places.isEmpty) return word;
    final out = StringBuffer();
    var from = 0;
    for (final place in places) {
      out
        ..write(word.substring(from, place))
        ..write(softHyphen);
      from = place;
    }
    return (out..write(word.substring(from))).toString();
  });

  /// How many characters of [word] come before each of its divisions.
  List<int> divisionsOf(String word) {
    if (word.length < _left + _right) return const [];
    final lower = word.toLowerCase().replaceAll('’', "'");
    // A letter whose small form is two would count the places wrong.
    if (lower.length != word.length) return const [];
    if (_exceptions[lower] case final places?) return places;
    final dotted = '.$lower.';
    final values = List<int>.filled(dotted.length + 1, 0);
    for (var start = 0; start < dotted.length; start++) {
      final last = math.min(dotted.length, start + _longest);
      for (var end = start + 1; end <= last; end++) {
        final found = _patterns[dotted.substring(start, end)];
        if (found == null) continue;
        for (var at = 0; at < found.length; at++) {
          values[start + at] = math.max(values[start + at], found[at]);
        }
      }
    }
    return [
      for (var at = _left; at <= word.length - _right; at++)
        if (values[at + 1].isOdd &&
            // Nothing is left alone by an apostrophe either.
            lower[at - 1] != "'" &&
            lower[at] != "'")
          at,
    ];
  }
}
