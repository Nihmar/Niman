/// Where a sentence of a line begins and ends: the rule Expand selection
/// climbs through (#1398).
///
/// A sentence ends at `.`, `!`, `?` or `…` — a run of them, `?!` and `...`
/// as one — followed by any closing quotes and brackets, when whitespace
/// or the line's end comes next; the Chinese and Japanese full stops end
/// one without a space after them, which those scripts do not write. A
/// stop inside a number (`3.14`) or a word (`file.md`) is no end, since no
/// space follows it. An abbreviation (`e.g. this`, `Dr. Who`) is not told
/// from a sentence's end: it ends one here, and a second press of Expand
/// selection goes on to the line.
library;

/// The sentence of [text] holding `[from, to)`, as `(start, end)` without
/// the spaces round it, or null when no sentence does. The line's own text
/// begins at [bodyStart], past a list marker or a quote's mark, so the
/// first sentence does not take them in.
(int, int)? sentenceAround(String text, int from, int to, {int bodyStart = 0}) {
  var start = _skipSpaces(text, bodyStart);
  var at = start;
  while (at < text.length) {
    final end = _sentenceEnd(text, at);
    if (end == null) break;
    if (from >= start && to <= end) return (start, end);
    if (end > to) return null;
    start = _skipSpaces(text, end);
    at = start;
  }
  // The last sentence has no stop: it runs to the end of the text.
  final end = _trimEnd(text, start);
  return from >= start && to <= end && start < end ? (start, end) : null;
}

/// Where the sentence that stands at [at] ends, past its stop and the
/// closers after it, or null when the text goes on without one.
int? _sentenceEnd(String text, int at) {
  var index = at;
  while (index < text.length) {
    final unit = text.codeUnitAt(index);
    if (!_isStop(unit)) {
      index++;
      continue;
    }
    var end = index + 1;
    while (end < text.length && _isStop(text.codeUnitAt(end))) {
      end++;
    }
    while (end < text.length && _isCloser(text.codeUnitAt(end))) {
      end++;
    }
    if (end >= text.length || _isSpace(text.codeUnitAt(end)) || _isWide(unit)) {
      return end;
    }
    index = end;
  }
  return null;
}

int _skipSpaces(String text, int at) {
  var index = at;
  while (index < text.length && _isSpace(text.codeUnitAt(index))) {
    index++;
  }
  return index;
}

int _trimEnd(String text, int start) {
  var end = text.length;
  while (end > start && _isSpace(text.codeUnitAt(end - 1))) {
    end--;
  }
  return end;
}

bool _isSpace(int unit) => unit == 0x20 || unit == 0x09 || unit == 0xA0;

/// A character that ends a sentence.
bool _isStop(int unit) =>
    unit == 0x2E || // .
    unit == 0x21 || // !
    unit == 0x3F || // ?
    unit == 0x2026 || // …
    _isWide(unit);

/// The full stops of the Chinese and Japanese scripts: `。 ！ ？ ．`.
bool _isWide(int unit) =>
    unit == 0x3002 || unit == 0xFF01 || unit == 0xFF1F || unit == 0xFF0E;

/// A quote or a bracket that closes after a stop and belongs to its sentence.
bool _isCloser(int unit) =>
    unit == 0x22 || // "
    unit == 0x27 || // '
    unit == 0x29 || // )
    unit == 0x5D || // ]
    unit == 0x2A || // *
    unit == 0x5F || // _
    unit == 0x7E || // ~
    unit == 0x60 || // `
    unit == 0x201D || // ”
    unit == 0x2019 || // ’
    unit == 0xBB || // »
    unit == 0x300D || // 」
    unit == 0xFF09; // ）
