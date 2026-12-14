/// A passage's text as a quote compares it (#1536): the way
/// `Annotation.toMarkdown` writes one, not the way a selection reports it.
///
/// A quote is written on one line with its white space collapsed and its ends
/// trimmed, so a selection that took a line break or a trailing space is
/// still the passage it quoted; a picture's placeholder and the characters
/// that draw nothing are not words. Escapes are undone before a quote gets
/// here (`annotationLinksIn`).
library;

/// [text] as a quote compares it, and where each of its characters was.
final class QuoteKey {
  const new _(this.text, this._raw);

  /// The quote of [raw]: white space one space, ends trimmed, what draws
  /// nothing left out.
  factory of(String raw) {
    final out = StringBuffer();
    final at = <int>[];
    var spaceAt = -1;
    for (var i = 0; i < raw.length; i++) {
      final unit = raw.codeUnitAt(i);
      if (_drawsNothing(unit)) continue;
      if (_isSpace(unit)) {
        // A run of white space is one space, written when a word follows.
        if (spaceAt == -1 && out.isNotEmpty) spaceAt = i;
        continue;
      }
      if (spaceAt != -1) {
        out.write(' ');
        at.add(spaceAt);
        spaceAt = -1;
      }
      out.writeCharCode(unit);
      at.add(i);
    }
    return QuoteKey._(out.toString(), at);
  }

  /// What the quote compares as.
  final String text;

  /// For each character of [text], where it is in the raw text.
  final List<int> _raw;

  /// Where the character [index] of [text] starts in the raw text.
  int rawStart(int index) => _raw[index];

  /// Where a range of [text] ending before [index] ends in the raw text.
  int rawEnd(int index) => index == 0 ? 0 : _raw[index - 1] + 1;
}

/// [raw] as a quote reads: see [QuoteKey].
String quoteText(String raw) => QuoteKey.of(raw).text;

bool _drawsNothing(int unit) =>
    unit == 0xFFFC ||
    unit == 0x00AD ||
    (unit >= 0x200B && unit <= 0x200D) ||
    unit == 0x2060 ||
    unit == 0xFEFF;

bool _isSpace(int unit) =>
    unit == 0x20 ||
    (unit >= 0x09 && unit <= 0x0D) ||
    unit == 0xA0 ||
    unit == 0x1680 ||
    (unit >= 0x2000 && unit <= 0x200A) ||
    unit == 0x2028 ||
    unit == 0x2029 ||
    unit == 0x202F ||
    unit == 0x205F ||
    unit == 0x3000;
