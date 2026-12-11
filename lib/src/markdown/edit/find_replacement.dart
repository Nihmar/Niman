/// What a find bar writes in place of a match (#1394): the replacement with
/// the match's groups put in, and with the case the match had.
library;

/// [template] with the groups of [match] put in, for a regular-expression
/// search: `$1`…`$99` (the longest number the pattern has a group for),
/// `$<name>`, `$0` and `$&` for the whole match, and `$$` for a dollar sign.
///
/// A `$` that names nothing — `$x`, a group the pattern does not have, a name
/// it does not use — stays as written, and a group that took no part in the
/// match is empty.
String expandReplacement(String template, RegExpMatch match) {
  if (!template.contains(r'$')) return template;
  final out = StringBuffer();
  var at = 0;
  while (at < template.length) {
    final unit = template.codeUnitAt(at);
    if (unit != _dollar || at + 1 >= template.length) {
      out.writeCharCode(unit);
      at++;
      continue;
    }
    final next = template.codeUnitAt(at + 1);
    if (next == _dollar) {
      out.write(r'$');
      at += 2;
    } else if (next == _ampersand) {
      out.write(match.group(0));
      at += 2;
    } else if (next == _less) {
      final close = template.indexOf('>', at + 2);
      final name = close < 0 ? null : template.substring(at + 2, close);
      if (name != null && match.groupNames.contains(name)) {
        out.write(match.namedGroup(name) ?? '');
        at = close + 1;
      } else {
        out.write(r'$');
        at++;
      }
    } else if (_isDigit(next)) {
      at = _numbered(template, at, match, out);
    } else {
      out.write(r'$');
      at++;
    }
  }
  return out.toString();
}

/// Writes the group the digits at [at] (after the `$`) name, and returns
/// where the template goes on: two digits when the pattern has a group so
/// numbered, one otherwise, and the `$` as written when it has no such group.
int _numbered(String template, int at, RegExpMatch match, StringBuffer out) {
  final first = template.codeUnitAt(at + 1) - _zero;
  if (at + 2 < template.length && _isDigit(template.codeUnitAt(at + 2))) {
    final two = first * 10 + template.codeUnitAt(at + 2) - _zero;
    if (two >= 1 && two <= match.groupCount) {
      out.write(match.group(two) ?? '');
      return at + 3;
    }
  }
  if (first <= match.groupCount) {
    out.write(match.group(first) ?? '');
    return at + 2;
  }
  out.write(r'$');
  return at + 1;
}

bool _isDigit(int unit) => unit >= _zero && unit <= _zero + 9;

const int _dollar = 0x24;
const int _ampersand = 0x26;
const int _less = 0x3C;
const int _zero = 0x30;

/// [replacement] in the case [matched] was written in: all capitals gives all
/// capitals, all lower case gives all lower case, and a capital first letter
/// with the rest in lower case gives a capital first letter — what follows it
/// is left as written. A match that is mixed or has no letter with a case
/// leaves the replacement as it is; a lone capital reads as a capital first
/// letter, not as all capitals.
String preserveCaseOf(String matched, String replacement) {
  if (replacement.isEmpty) return replacement;
  var upper = 0;
  var lower = 0;
  bool? firstIsUpper;
  var restIsLower = true;
  for (final letter in matched.runes) {
    final character = String.fromCharCode(letter);
    final isUpper =
        character.toUpperCase() == character &&
        character.toLowerCase() != character;
    final isLower =
        character.toLowerCase() == character &&
        character.toUpperCase() != character;
    if (!isUpper && !isLower) continue;
    if (firstIsUpper == null) {
      firstIsUpper = isUpper;
    } else if (isUpper) {
      restIsLower = false;
    }
    if (isUpper) {
      upper++;
    } else {
      lower++;
    }
  }
  if (upper + lower == 0) return replacement;
  if (lower == 0 && upper > 1) return replacement.toUpperCase();
  if (upper == 0) return replacement.toLowerCase();
  if (firstIsUpper! && restIsLower) {
    final first = String.fromCharCode(replacement.runes.first);
    return first.toUpperCase() + replacement.substring(first.length);
  }
  return replacement;
}

final RegExp _lineBreak = RegExp(r'\r?\n');

/// [text] with its line breaks as [eol], the line ending of the note it goes
/// into: a replacement the writer pasted a line break into is the note's own.
String withLineEnding(String text, String eol) =>
    eol == '\n' || !text.contains('\n')
    ? text
    : text.replaceAll(_lineBreak, eol);
