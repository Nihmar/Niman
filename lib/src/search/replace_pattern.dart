/// What a library-wide replace looks for in a note's text (#1463).
///
/// A [ReplacePattern] is a term read in one of three ways — whole words,
/// any occurrence, or a regular expression — and the two things done with it:
/// where it matches in a text, and the text with every match replaced. It
/// knows nothing of how the notes to look in are found (the full-text index,
/// a search's hits, every note): the replace runner hands it each note's text.
///
/// The regular expression is the find bar's engine (`FindMatcher`): Dart's
/// `RegExp`, case-insensitive unless asked, read one line at a time (so `^`
/// and `$` are the line's), and a replacement that may put the match's groups
/// in (`$1`, `$<name>`, `$&`, `$$`: `expandReplacement`).
library;

import 'package:niman/src/markdown/edit/find_replacement.dart';

/// How a replace reads its term.
enum ReplaceMode {
  /// Exact whole words: `art` is not touched inside `part`.
  words,

  /// Any occurrence of the text, inside words too.
  contains,

  /// A regular expression, one line at a time.
  regex,
}

/// A term, how it is read and whether case matters, ready to be run over the
/// text of a note.
final class ReplacePattern {
  /// Reads [term] as [mode] says; an empty term, and a term with no word
  /// under [ReplaceMode.words], match nothing.
  factory(
    String term, {
    ReplaceMode mode = ReplaceMode.words,
    bool caseSensitive = false,
  }) {
    if (term.isEmpty) return ReplacePattern._(mode, null, null);
    switch (mode) {
      case ReplaceMode.words:
        return ReplacePattern._(
          mode,
          wholeWordPattern(term, caseSensitive: caseSensitive),
          null,
        );
      case ReplaceMode.contains:
        return ReplacePattern._(
          mode,
          RegExp(
            RegExp.escape(term),
            caseSensitive: caseSensitive,
            unicode: true,
          ),
          null,
        );
      case ReplaceMode.regex:
        try {
          final pattern = RegExp(
            term,
            caseSensitive: caseSensitive,
            unicode: true,
          );
          // An expression that can match nothing would put the replacement
          // between every two characters: it replaces nothing at all.
          if (_canMatchNothing(pattern)) {
            return ReplacePattern._(mode, null, null, matchesNothing: true);
          }
          return ReplacePattern._(mode, pattern, null);
        } on FormatException catch (problem) {
          return ReplacePattern._(mode, null, problem.message);
        }
    }
  }

  const new _(
    this.mode,
    this._pattern,
    this.error, {
    this.matchesNothing = false,
  });

  /// How the term is read.
  final ReplaceMode mode;

  final RegExp? _pattern;

  /// Why the term is no pattern, when it is a regular expression that does
  /// not parse; null otherwise.
  final String? error;

  /// Whether the term is a regular expression that can match no text at all
  /// (`x*`, `^`, `\b`, `\s*`): it replaces nothing, for it would write the
  /// replacement everywhere.
  final bool matchesNothing;

  /// Whether there is anything to look for.
  bool get isEmpty => _pattern == null;

  /// The matches of the pattern in [text]: `[start, end)` of each, in order.
  ///
  /// A regular expression is run one line at a time, as the find bar runs it,
  /// the offsets those of [text]. A match that matches nothing (`^`) is one.
  List<(int, int)> matches(String text) {
    final pattern = _pattern;
    if (pattern == null) return const [];
    if (mode != ReplaceMode.regex) {
      return [for (final m in pattern.allMatches(text)) (m.start, m.end)];
    }
    final out = <(int, int)>[];
    _eachLine(text, (line, base) {
      for (final m in pattern.allMatches(line)) {
        if (m.end == m.start) continue;
        out.add((base + m.start, base + m.end));
      }
      return null;
    });
    return out;
  }

  /// `(occurrences, new text)`: [text] with every match replaced by
  /// [replacement] — as it is written, except for a regular expression,
  /// whose groups the replacement may put in.
  (int, String) replaceIn(String text, String replacement) {
    final pattern = _pattern;
    if (pattern == null) return (0, text);
    var count = 0;
    if (mode != ReplaceMode.regex) {
      final buffer = StringBuffer();
      var cursor = 0;
      for (final match in pattern.allMatches(text)) {
        buffer
          ..write(text.substring(cursor, match.start))
          ..write(replacement);
        count++;
        cursor = match.end;
      }
      buffer.write(text.substring(cursor));
      return (count, buffer.toString());
    }
    final replaced = _eachLine(text, (line, _) {
      final out = StringBuffer();
      var cursor = 0;
      for (final match in pattern.allMatches(line)) {
        // A lookahead can match nothing where the probes did not find it.
        if (match.end == match.start) continue;
        count++;
        out
          ..write(line.substring(cursor, match.start))
          ..write(expandReplacement(replacement, match));
        cursor = match.end;
      }
      out.write(line.substring(cursor));
      return out.toString();
    });
    return (count, replaced);
  }
}

/// Texts a regular expression is tried on to see whether it can match
/// nothing: no text, a letter, a space, two words, punctuation and numbers.
const List<String> _probes = ['', 'a', ' ', 'a b', 'ab1 _-/.\t'];

/// Whether [pattern] has an empty match in any of the [_probes].
bool _canMatchNothing(RegExp pattern) => _probes.any(
  (probe) => pattern.allMatches(probe).any((m) => m.start == m.end),
);

/// Calls [visit] with each line of [text] — its terminator (`\n` or `\r\n`)
/// left out — and where it starts; the text rebuilt from what [visit] answers
/// (null leaves the line), the terminators as they were.
String _eachLine(String text, String? Function(String line, int base) visit) {
  final buffer = StringBuffer();
  var start = 0;
  while (start <= text.length) {
    var end = text.indexOf('\n', start);
    final last = end < 0;
    if (last) end = text.length;
    final cr = !last && end > start && text.codeUnitAt(end - 1) == 0x0D;
    final line = text.substring(start, cr ? end - 1 : end);
    buffer
      ..write(visit(line, start) ?? line)
      ..write(cr ? '\r' : '');
    if (last) break;
    buffer.write('\n');
    start = end + 1;
  }
  return buffer.toString();
}

/// The whole-word pattern for [term] (multi-word terms match with any
/// whitespace between the words), or null when [term] has no word.
///
/// A word is a run of unicode letters, digits or `_` — the same character
/// class the slug and stem rules use — so `cat` never matches inside
/// `concatenate`, `cats` or `cat!` but always matches `cat`, `cat,` and
/// `(cat)`.
RegExp? wholeWordPattern(String term, {required bool caseSensitive}) {
  final tokens = term
      .trim()
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();
  if (tokens.isEmpty) return null;
  final body = tokens.map(RegExp.escape).join(r'\s+');
  return RegExp(
    '(?<![\\p{L}\\p{N}_])$body(?![\\p{L}\\p{N}_])',
    unicode: true,
    caseSensitive: caseSensitive,
  );
}

/// Replaces whole-word occurrences of [term] in [text]; returns
/// `(occurrences, new text)`.
(int, String) replaceWholeWords(
  String text,
  String term,
  String replacement, {
  required bool caseSensitive,
}) => ReplacePattern(
  term,
  caseSensitive: caseSensitive,
).replaceIn(text, replacement);
