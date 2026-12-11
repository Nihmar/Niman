/// Chinese, Japanese and Korean words in the word index (#1509).
///
/// `unicode61` reads a run of ideograms, kana or hangul as one token: a
/// Chinese or Japanese sentence written without spaces is a single term, and
/// a word inside it is found only as the start of the sentence. These
/// functions cut such runs into overlapping bigrams, the dictionary-free
/// technique, so a word inside a sentence is a term of its own:
/// `今日は天気` is indexed as `今日 日は は天 天気 気`: its bigrams and, last, the
/// run's final character on its own.
///
/// The index side ([cjkIndexText]) makes the text an FTS column is fed; the
/// query side ([cjkQueryRuns], [cjkMatch]) cuts what someone typed the same
/// way, so a word of two characters is one term, a longer one a phrase of
/// bigrams, and a single character a prefix over the bigrams that start with
/// it, the trailing character included: every character of a run either
/// starts a bigram or is that last token. Both sides read the same runs
/// ([isCjkRune]) and neither knows a dictionary: a "word" here is any stretch
/// of characters.
library;

/// Whether [rune] is an ideogram, a kana or a hangul syllable or letter: a
/// character a run of is cut into bigrams.
bool isCjkRune(int rune) {
  if (rune < 0x1100) return false;
  return (rune >= 0x1100 && rune <= 0x11FF) || // Hangul Jamo
      (rune >= 0x2E80 && rune <= 0x2FDF) || // radicals
      rune == 0x3005 || // 々
      rune == 0x3007 || // 〇
      (rune >= 0x3021 && rune <= 0x3029) || // Hangzhou numerals
      (rune >= 0x3038 && rune <= 0x303C) ||
      (rune >= 0x3041 && rune <= 0x3096) || // Hiragana
      (rune >= 0x309D && rune <= 0x309F) ||
      (rune >= 0x30A1 && rune <= 0x30FA) || // Katakana
      (rune >= 0x30FC && rune <= 0x30FF) || // ー and the iteration marks
      (rune >= 0x3105 && rune <= 0x312F) || // Bopomofo
      (rune >= 0x3131 && rune <= 0x318E) || // Hangul compatibility Jamo
      (rune >= 0x31A0 && rune <= 0x31BF) ||
      (rune >= 0x31F0 && rune <= 0x31FF) || // Katakana extensions
      (rune >= 0x3400 && rune <= 0x4DBF) || // Han, extension A
      (rune >= 0x4E00 && rune <= 0x9FFF) || // Han
      (rune >= 0xA960 && rune <= 0xA97C) || // Hangul Jamo extended A
      (rune >= 0xAC00 && rune <= 0xD7A3) || // Hangul syllables
      (rune >= 0xD7B0 && rune <= 0xD7FB) || // Hangul Jamo extended B
      (rune >= 0xF900 && rune <= 0xFAFF) || // compatibility ideographs
      (rune >= 0xFF66 && rune <= 0xFF9D) || // halfwidth Katakana
      (rune >= 0xFFA0 && rune <= 0xFFDC) || // halfwidth Hangul
      (rune >= 0x20000 && rune <= 0x323AF); // Han, extensions B to H
}

/// Whether [text] has any character [isCjkRune] says is one.
bool hasCjk(String text) {
  var wide = false;
  for (var i = 0; i < text.length; i++) {
    if (text.codeUnitAt(i) >= 0x1100) {
      wide = true;
      break;
    }
  }
  if (!wide) return false;
  for (final rune in text.runes) {
    if (isCjkRune(rune)) return true;
  }
  return false;
}

/// The overlapping bigrams of the characters [run], whole characters (a
/// character outside the first plane is one, not two): `天気予報` gives
/// `天気`, `気予`, `予報`. A single character is its own unigram, and no
/// characters give none.
List<String> cjkBigrams(List<String> run) {
  if (run.isEmpty) return const <String>[];
  if (run.length == 1) return [run.single];
  return [for (var i = 0; i + 1 < run.length; i++) run[i] + run[i + 1]];
}

/// [text] as a word-index column is fed it: each run of CJK characters
/// replaced by its [cjkBigrams] and, for a run of two or more, its last
/// character as a token of its own, a space between them and around the run,
/// and everything else as it is. A text without CJK is returned as it came.
///
/// The spaces keep a run apart from the Latin letters and digits next to it
/// (`iPhone15手机` is `iPhone15`, `手机`), which `unicode61` would otherwise
/// read as one token.
String cjkIndexText(String text) {
  if (!hasCjk(text)) return text;
  final out = StringBuffer();
  final run = <String>[];
  void flush() {
    if (run.isEmpty) return;
    out
      ..write(' ')
      ..writeAll(cjkBigrams(run), ' ');
    // The run's last character is a token of its own, the one character no
    // bigram starts with, so a character typed alone finds it wherever it
    // stands. The extra token also parts one run from the next: a phrase of
    // bigrams cannot join the end of one to the start of another.
    if (run.length > 1) out.write(' ${run.last}');
    out.write(' ');
    run.clear();
  }

  for (final rune in text.runes) {
    if (isCjkRune(rune)) {
      run.add(String.fromCharCode(rune));
    } else {
      flush();
      out.writeCharCode(rune);
    }
  }
  flush();
  return out.toString();
}

/// A part of what someone typed that the index holds as CJK bigrams, or the
/// rest of the word.
sealed class CjkPiece {
  const new();
}

/// A stretch of the word with no CJK character: a Latin or other word, to be
/// searched as it always is.
final class PlainPiece extends CjkPiece {
  /// The piece of the word [text].
  const new(this.text);

  /// The characters.
  final String text;
}

/// A run of CJK characters in the word.
final class CjkRun extends CjkPiece {
  /// The run made of the characters [characters].
  const new(this.characters);

  /// The characters of the run, one entry each.
  final List<String> characters;

  /// How many characters the run has.
  int get length => characters.length;

  /// The run as typed.
  String get text => characters.join();

  /// The FTS5 expression that finds the run, `column` aside: one character is
  /// a prefix over the bigrams that start with it (and a lone one), two are
  /// one bigram, more are a phrase of overlapping bigrams.
  String get match {
    if (length == 1) return '"${characters.single}"*';
    final bigrams = cjkBigrams(characters);
    if (bigrams.length == 1) return '"${bigrams.single}"';
    return '"${bigrams.join(' ')}"';
  }
}

/// [word] cut into its CJK runs and what lies between them, in order; one
/// [PlainPiece] when it has no CJK character.
List<CjkPiece> cjkQueryRuns(String word) {
  final pieces = <CjkPiece>[];
  final plain = StringBuffer();
  final run = <String>[];
  void flushPlain() {
    if (plain.isEmpty) return;
    pieces.add(PlainPiece(plain.toString()));
    plain.clear();
  }

  void flushRun() {
    if (run.isEmpty) return;
    pieces.add(CjkRun(List<String>.of(run)));
    run.clear();
  }

  for (final rune in word.runes) {
    if (isCjkRune(rune)) {
      flushPlain();
      run.add(String.fromCharCode(rune));
    } else {
      flushRun();
      plain.writeCharCode(rune);
    }
  }
  flushPlain();
  flushRun();
  return pieces;
}

/// The FTS5 expression for the CJK runs of [word] — its runs joined by a
/// space, which FTS5 reads as AND — or null when [word] has none.
///
/// A word that mixes scripts (`iPhone手机`) searches its Latin part as a
/// word; this gives only the CJK part, for the caller to combine.
String? cjkMatch(String word) {
  final runs = cjkQueryRuns(word).whereType<CjkRun>().toList();
  if (runs.isEmpty) return null;
  return runs.map((r) => r.match).join(' ');
}
