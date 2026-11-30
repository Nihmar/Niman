/// One word of a line of text: what a chip says, and where it sits in the
/// line.
final class LineWord {
  /// The word [text], at [start] to [end] (exclusive) in the line, in UTF-16
  /// units.
  const new(this.text, this.start, this.end);

  /// The word as the chip shows it and the look-up reads it.
  final String text;

  /// Where it starts in the line.
  final int start;

  /// Where it ends in the line.
  final int end;

  @override
  String toString() => 'LineWord($text, $start..$end)';
}

/// A recognized line cut into words, and the word a tap along the line fell
/// on (docs/records/dictionary.md, decision 13).
///
/// The recognition keeps a box per line, not per word, so the word under a
/// tap is an estimate: the tap's place along the box, as a fraction of its
/// width, is turned into a place along the text by the width each character
/// is likely to take, and the word that holds it, or the nearest one, is
/// chosen. A line's words are not looked for in the box itself: a chip is
/// one tap away from any word that was missed.
final class LineWords {
  /// The words of [text].
  new of(this.text) : words = List.unmodifiable(_split(text));

  /// The line.
  final String text;

  /// Its words, in reading order; none where it has no letters.
  final List<LineWord> words;

  /// A letter, a mark or a digit: what a word is made of.
  static const String _core = r'[\p{L}\p{M}\p{N}]';

  /// What joins two parts of a word: an apostrophe (`dell'acqua`, `l’homme`),
  /// a hyphen (`well-known`) or a soft hyphen.
  static const String _join = "['\u2019\u02BC\u00B4\\-\u2010\u2011\u00AD]";

  /// A hyphen that ends the line stays with the word: it is cut in two there.
  static final RegExp _word = RegExp(
    '$_core+(?:$_join$_core+)*(?:[\\-\u2010\u2011\u00AD\u00AC](?=\\s*\$))?',
    unicode: true,
  );

  static final RegExp _letter = RegExp(r'\p{L}', unicode: true);

  /// Han, which does not mark its words: each character is a chip; kana
  /// runs are kept whole.
  static final RegExp _han = RegExp(r'\p{Script=Han}', unicode: true);

  static List<LineWord> _split(String text) {
    final words = <LineWord>[];
    for (final match in _word.allMatches(text)) {
      final token = match[0]!;
      if (!_letter.hasMatch(token)) continue;
      if (!_han.hasMatch(token)) {
        words.add(LineWord(token, match.start, match.end));
        continue;
      }
      var at = match.start;
      var run = StringBuffer();
      var runStart = at;
      for (final rune in token.runes) {
        final char = String.fromCharCode(rune);
        if (_han.hasMatch(char)) {
          if (run.isNotEmpty) {
            words.add(LineWord('$run', runStart, at));
            run = StringBuffer();
          }
          words.add(LineWord(char, at, at + char.length));
        } else {
          if (run.isEmpty) runStart = at;
          run.write(char);
        }
        at += char.length;
      }
      if (run.isNotEmpty) words.add(LineWord('$run', runStart, at));
    }
    return words;
  }

  /// The index of the word at [along], a fraction of the line's width from
  /// its start (0 to 1, clamped), or null when the line has no words.
  ///
  /// A tap between two words goes to the nearer one.
  int? indexAt(double along) {
    if (words.isEmpty) return null;
    final edge = _edges();
    final target = (along.isNaN ? 0.0 : along.clamp(0.0, 1.0)) * edge.last;
    for (final (i, word) in words.indexed) {
      final end = edge[word.end];
      if (target > end) continue;
      final start = edge[word.start];
      if (target >= start || i == 0) return i;
      final before = edge[words[i - 1].end];
      return target - before <= start - target ? i - 1 : i;
    }
    return words.length - 1;
  }

  /// How far along the line each offset is, in the width of a letter:
  /// element `i` is the width of the first `i` units of the text.
  List<double> _edges() {
    final edge = List<double>.filled(text.length + 1, 0);
    var at = 0;
    var sum = 0.0;
    for (final rune in text.runes) {
      final length = rune > 0xFFFF ? 2 : 1;
      sum += _advance(rune);
      for (var i = 1; i <= length; i++) {
        edge[at + i] = sum;
      }
      at += length;
    }
    return edge;
  }

  static const String _narrow = "ijl.,;:!|'\u2019`\u00B4";
  static const String _slim = 'tfr()[]-\u2010';
  static const String _wide = 'mwMW@';

  /// The width a character is likely to take, a typical lowercase letter
  /// being 1: the face of a scan is not known, and a proportional one
  /// varies threefold from *i* to *m*.
  static double _advance(int rune) {
    final char = String.fromCharCode(rune);
    if (char.trim().isEmpty) return 0.55;
    if (_narrow.contains(char)) return 0.5;
    if (_slim.contains(char)) return 0.7;
    if (_wide.contains(char)) return 1.5;
    if (_fullWidth(rune)) return 2;
    if (char.toLowerCase() != char) return 1.2;
    return 1;
  }

  static bool _fullWidth(int rune) =>
      (rune >= 0x2E80 && rune <= 0x9FFF) ||
      (rune >= 0xAC00 && rune <= 0xD7AF) ||
      (rune >= 0xF900 && rune <= 0xFAFF) ||
      (rune >= 0xFF00 && rune <= 0xFFEF) ||
      (rune >= 0x20000 && rune <= 0x2FFFF);
}
