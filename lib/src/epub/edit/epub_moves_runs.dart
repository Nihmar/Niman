/// Which characters of one text are in another (#1536), in the words that
/// stayed and, in the words that changed, in the letters.
///
/// `keptRuns` (`chapter_align.dart`) does the same with the white space
/// between two words a piece of its own, and a text of short words of one
/// shape is aligned by its spaces: a run of seven words against a run of six
/// is then matched space for space, one word along. White space is not a
/// piece here: two words that stayed are what match, and the space or line
/// break between them is matched in the characters that lie between.
library;

import 'package:niman/src/epub/edit/chapter_align.dart' show TextRun;
import 'package:niman/src/epub/edit/chapter_diff.dart';

/// The stretches of [oldText] that are in [newText], in order.
List<TextRun> wordRuns(String oldText, String newText) {
  final a = oldText.codeUnits;
  final b = newText.codeUnits;
  final ids = <String, int>{};
  int id(String word) => ids.putIfAbsent(word, () => ids.length);
  final oldWords = _words(oldText);
  final newWords = _words(newText);
  final matches = diffMatches(
    [for (final w in oldWords) id(oldText.substring(w.$1, w.$2))],
    [for (final w in newWords) id(newText.substring(w.$1, w.$2))],
  );
  final pairs = <(int, int)>[];
  var oldAt = 0;
  var newAt = 0;
  void between(int oldTo, int newTo) {
    for (final (x, y) in diffMatches(
      a.sublist(oldAt, oldTo),
      b.sublist(newAt, newTo),
      maxEdit: 400,
    )) {
      pairs.add((oldAt + x, newAt + y));
    }
  }

  for (final (mi, mj) in matches) {
    final w = oldWords[mi];
    final v = newWords[mj];
    between(w.$1, v.$1);
    for (var k = 0; k < w.$2 - w.$1; k++) {
      pairs.add((w.$1 + k, v.$1 + k));
    }
    oldAt = w.$2;
    newAt = v.$2;
  }
  between(a.length, b.length);
  final runs = <TextRun>[];
  for (final (x, y) in pairs) {
    if (runs.isNotEmpty) {
      final last = runs.last;
      if (last.oldStart + last.length == x &&
          last.newStart + last.length == y) {
        runs[runs.length - 1] = (
          oldStart: last.oldStart,
          newStart: last.newStart,
          length: last.length + 1,
        );
        continue;
      }
    }
    runs.add((oldStart: x, newStart: y, length: 1));
  }
  return runs;
}

/// The words of [text], runs of what is not white space, as `[start, end)`.
List<(int, int)> _words(String text) => [
  for (final m in RegExp(r'\S+').allMatches(text)) (m.start, m.end),
];
