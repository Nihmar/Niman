/// Which token of the book's text is which token of the edited text (#1534):
/// the words first, then what changed inside the words that did.
library;

import 'package:niman/src/epub/edit/chapter_diff.dart';
import 'package:niman/src/epub/edit/chapter_tokens.dart';

/// How two runs of tokens match.
final class TokenMatch {
  /// A match of the old tokens with the new.
  new(this.oldToNew, this.newToOld);

  /// For each old token the new one it is, or -1.
  final List<int> oldToNew;

  /// For each new token the old one it is, or -1.
  final List<int> newToOld;
}

/// The match of [old] with [neu]: what reads the same, formatting aside.
TokenMatch matchTokens(List<Tok> old, List<Tok> neu) {
  final oldToNew = List<int>.filled(old.length, -1);
  final newToOld = List<int>.filled(neu.length, -1);
  final ids = <String, int>{};
  final oldWords = _words(old);
  final newWords = _words(neu);
  int id(String word) => ids.putIfAbsent(word, () => ids.length);
  final matches = diffMatches(
    [for (final w in oldWords) id(w.text)],
    [for (final w in newWords) id(w.text)],
  );
  void pair(int i, int j) {
    oldToNew[i] = j;
    newToOld[j] = i;
  }

  var i = 0;
  var j = 0;
  void refine(int oldEnd, int newEnd) {
    // Inside the words that changed, what is the same at the start and at
    // the end, and the characters that remain in order.
    final a = [for (var k = i; k < oldEnd; k++) ...oldWords[k].tokens];
    final b = [for (var k = j; k < newEnd; k++) ...newWords[k].tokens];
    if (a.isEmpty || b.isEmpty) return;
    final inner = diffMatches(
      [for (final t in a) id(old[t].text)],
      [for (final t in b) id(neu[t].text)],
      maxEdit: 400,
    );
    for (final (x, y) in inner) {
      pair(a[x], b[y]);
    }
  }

  for (final (mi, mj) in matches) {
    refine(mi, mj);
    for (var k = 0; k < oldWords[mi].tokens.length; k++) {
      pair(oldWords[mi].tokens[k], newWords[mj].tokens[k]);
    }
    i = mi + 1;
    j = mj + 1;
  }
  refine(oldWords.length, newWords.length);
  return TokenMatch(oldToNew, newToOld);
}

/// A word: its text and the indexes of its tokens.
typedef _Word = ({String text, List<int> tokens});

/// [tokens] cut into words: runs of characters between spaces, each space,
/// each atom.
List<_Word> _words(List<Tok> tokens) {
  final out = <_Word>[];
  var text = StringBuffer();
  var members = <int>[];
  void flush() {
    if (members.isEmpty) return;
    out.add((text: text.toString(), tokens: members));
    text = StringBuffer();
    members = <int>[];
  }

  for (var i = 0; i < tokens.length; i++) {
    final token = tokens[i];
    if (token.isSpace || token.atom != null) {
      flush();
      out.add((text: token.text, tokens: [i]));
    } else {
      text.write(token.text);
      members.add(i);
    }
  }
  flush();
  return out;
}
