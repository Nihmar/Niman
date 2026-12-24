/// Finding attachments by a part of their name (#1580).
library;

import 'package:drift/drift.dart';
import 'package:niman/src/core/name_sort_key.dart';

/// The conditions on a row of the attachments, `a`, and on its file's, `n`,
/// that hold when every word of [text] is somewhere in the file's name:
/// whatever the case, and the marks on its letters. None for a blank text.
///
/// `name_key` has each run of digits led by its length and without its zeros
/// (`nameSortKey`), so the key is asked for the word written that way, and the
/// name itself for the digits as they were typed.
(List<String>, List<Variable>) attachmentNameMatch(String text) {
  final conditions = <String>[];
  final values = <Variable>[];
  for (final word in text.split(RegExp(r'\s+'))) {
    if (word.isEmpty) continue;
    conditions.add(r"a.name_key LIKE ? ESCAPE '\'");
    values.add(Variable.withString(_keyPattern(word)));
    for (final digits in _digits.allMatches(word)) {
      conditions.add('n.name LIKE ?');
      values.add(Variable.withString('%${digits[0]}%'));
    }
  }
  return (conditions, values);
}

final RegExp _digits = RegExp('[0-9]+');

final RegExp _special = RegExp(r'[\\%_]');

String _keyPattern(String word) {
  final folded = foldName(word);
  final out = StringBuffer('%');
  var from = 0;
  for (final digits in _digits.allMatches(folded)) {
    out.write(_escaped(folded.substring(from, digits.start)));
    // What is before it in the word is before the run's length in the key.
    if (digits.start > 0) out.write('__');
    out.write(digits[0]!.replaceFirst(RegExp('^0+'), ''));
    from = digits.end;
  }
  out
    ..write(_escaped(folded.substring(from)))
    ..write('%');
  return out.toString();
}

String _escaped(String text) =>
    text.replaceAllMapped(_special, (match) => '\\${match[0]}');
