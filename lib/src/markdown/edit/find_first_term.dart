/// Which term of a search result the note shows first (#1045, #1357).
library;

import 'package:niman/src/markdown/source_buffer.dart';

/// The first of [terms] that [buffer] holds, in the order the note reads: the
/// one that starts earliest on the first line that holds any, ignoring case;
/// null when it holds none.
///
/// The note is read a line at a time, as every search of it is, up to the
/// first line that holds any term (#1357): joining it for one regex was a
/// copy of the whole note on this isolate.
String? firstTermIn(SourceBuffer buffer, List<String> terms) {
  final patterns = <(String, RegExp)>[
    for (final term in terms)
      if (term.isNotEmpty)
        (
          term,
          RegExp(RegExp.escape(term), caseSensitive: false, unicode: true),
        ),
  ];
  if (patterns.isEmpty) return null;
  String? best;
  for (var line = 0; line < buffer.lineCount && best == null; line++) {
    final text = buffer.lineAt(line);
    var bestAt = -1;
    for (final (term, pattern) in patterns) {
      final found = pattern.firstMatch(text);
      if (found != null && (bestAt < 0 || found.start < bestAt)) {
        best = term;
        bestAt = found.start;
      }
    }
  }
  return best;
}
