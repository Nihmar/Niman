/// Smart typography as it is typed (#1469): straight quotes become the
/// typographic ones of the note's language, `--` an en dash, `---` an em
/// dash and `...` an ellipsis.
///
/// Off by default, and never in code, maths, the properties, a link or an
/// HTML comment: the caller asks only where the text is prose. The replacing
/// is the writer's own edit, one undo step that gives the straight characters
/// back (`SourceTyping`).
library;

import 'package:niman/src/markdown/edit/grapheme_steps.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The quotation marks a language writes with: its outer pair and the inner
/// one, for a quote inside a quote or a single quote.
final class QuoteMarks {
  /// The marks of a language.
  const new(this.open, this.close, this.innerOpen, this.innerClose);

  /// The marks of the language [code] (`it`, `de`, `en-GB`, `pt_BR`), those of
  /// English when it is none this knows.
  factory of(String? code) {
    final language = (code ?? '').split(RegExp('[-_]')).first.toLowerCase();
    return _byLanguage[language] ?? english;
  }

  /// The mark that opens a quotation.
  final String open;

  /// The mark that closes a quotation.
  final String close;

  /// The mark that opens a quotation inside one, or a single quote.
  final String innerOpen;

  /// The mark that closes a quotation inside one.
  final String innerClose;

  /// `“…”` and `‘…’`.
  static const QuoteMarks english = QuoteMarks('“', '”', '‘', '’');

  static const QuoteMarks _low = QuoteMarks('„', '“', '‚', '‘');
  static const QuoteMarks _lowRight = QuoteMarks('„', '”', '«', '»');
  static const QuoteMarks _guillemets = QuoteMarks('«', '»', '‹', '›');
  static const QuoteMarks _swedish = QuoteMarks('”', '”', '’', '’');
  static const QuoteMarks _danish = QuoteMarks('»', '«', '›', '‹');
  static const QuoteMarks _japanese = QuoteMarks('「', '」', '『', '』');

  static final Map<String, QuoteMarks> _byLanguage = <String, QuoteMarks>{
    // Low-9 openers, the Germanic and Slavic usage.
    for (final code in <String>[
      'de', 'cs', 'sk', 'sl', 'et', 'lt', 'lv', 'is', 'bg', 'mk', 'sr', 'hr',
      'bs', //
    ])
      code: _low,
    'pl': _lowRight,
    'hu': _lowRight,
    'ro': _lowRight,
    for (final code in <String>[
      'fr', 'it', 'es', 'ca', 'gl', 'eu', 'el', 'uk', 'be', 'nb', 'nn', 'no',
      'sq', //
    ])
      code: _guillemets,
    'sv': _swedish,
    'fi': _swedish,
    'da': _danish,
    'ja': _japanese,
  };
}

/// A straight quote's typographic mark, and whether it opens a quotation.
typedef SmartQuote = ({String mark, bool opens});

/// A replacement typing a character asks for: the note's `from` up to `to`,
/// the text before the caret, with the character typed there, becomes `text`.
typedef SmartSequence = ({int from, int to, String text});

/// What typing means for the typography of a note in one language.
final class SmartTypography {
  /// The typography of the language [language] (a code, null for English).
  new(String? language) : marks = QuoteMarks.of(language);

  /// The marks quotes are set with.
  final QuoteMarks marks;

  /// The typographic mark for the straight [typed] (`"` or `'`) typed at
  /// [start] of [buffer]: an opening one after a space, a line's start or an
  /// opening bracket, the closing one anywhere else. A single quote after a
  /// letter or a digit is an apostrophe, [apostrophe] in every language.
  SmartQuote quote(SourceBuffer buffer, int start, String typed) {
    final before = start <= 0 ? null : _charBefore(buffer, start);
    final word = typed == "'" && before != null && isWordChar(before);
    final opens = !word && _opensAfter(before);
    if (typed == '"') {
      return (mark: opens ? marks.open : marks.close, opens: opens);
    }
    if (word) return (mark: SmartTypography.apostrophe, opens: false);
    return (mark: opens ? marks.innerOpen : marks.innerClose, opens: opens);
  }

  /// The apostrophe, whatever the language's single quotation marks are.
  static const String apostrophe = '’';

  /// The replacement typing [typed] at the caret [start] asks for, when the
  /// text before it makes a dash or an ellipsis of it; null otherwise.
  ///
  /// `--` is an en dash and `-` after that an em dash; `...` is an ellipsis,
  /// but not when it is the end of more dots. A line of nothing but dashes
  /// is a thematic break, a setext heading's underline or a table's
  /// delimiter row: no dash is made there, and nor after the `<!` of an HTML
  /// comment.
  SmartSequence? sequence(SourceBuffer buffer, int start, String typed) {
    if (typed != '-' && typed != '.') return null;
    final line = buffer.lineOf(start);
    final text = buffer.lineAt(line);
    final column = start - buffer.offsetOfLine(line);
    if (column < 1 || column > text.length) return null;
    final before = text[column - 1];
    if (typed == '.') {
      if (before != '.' || column < 2 || text[column - 2] != '.') return null;
      if (column >= 3 && text[column - 3] == '.') return null;
      return (from: start - 2, to: start, text: '…');
    }
    if (before == '–') return (from: start - 1, to: start, text: '—');
    if (before != '-') return null;
    if (column >= 2 && text[column - 2] == '-') return null;
    if (_isRule(text) || text.substring(0, column - 1).endsWith('<!')) {
      return null;
    }
    return (from: start - 1, to: start, text: '–');
  }

  /// Whether the line is only the characters of a thematic break or of a
  /// table's delimiter row.
  static bool _isRule(String text) {
    for (var at = 0; at < text.length; at++) {
      if (!'-| \t:'.contains(text[at])) return false;
    }
    return true;
  }

  /// Whether a quote typed after [before] opens a quotation.
  static bool _opensAfter(String? before) {
    if (before == null) return true;
    return before.trim().isEmpty ||
        '([{<«„“‘‚‹»—–-/'.contains(before) ||
        before == ' ';
  }

  static String? _charBefore(SourceBuffer buffer, int offset) {
    final steps = GraphemeSteps.ofBuffer(buffer);
    return buffer.substring(steps.previous(offset), offset);
  }
}
