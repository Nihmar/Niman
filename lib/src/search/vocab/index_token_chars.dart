/// Which characters the word index keeps inside a term.
///
/// `notes_fts` is built with the `unicode61` tokenizer: a term is a run of
/// letters, digits and private-use characters, and every other character —
/// a space, a punctuation mark, a symbol, a newline — ends it and is not
/// kept. A piece of text made only of such characters can be looked up
/// among the index's terms; one with anything else in it (`C++`, `a.b`) has
/// no term to be found by.
///
/// The answer is conservative where SQLite and Dart's Unicode tables part
/// ways: a character is a token character here only when SQLite agrees, and
/// a piece with a doubtful one is searched by reading the notes instead.
/// `test/unit/index_token_chars_test.dart` holds this to the tokenizer,
/// character by character, over the first two Unicode planes.
library;

/// Whether the tokenizer keeps [rune] inside a term. A combining accent is
/// not counted: fold the text first (`foldForIndex`), which drops them.
bool isIndexTokenChar(int rune) {
  if (rune < 0x80) {
    return (rune >= 0x30 && rune <= 0x39) ||
        (rune >= 0x41 && rune <= 0x5A) ||
        (rune >= 0x61 && rune <= 0x7A);
  }
  if (rune >= 0x20000 || _newerThanSqlite(rune)) return false;
  return _tokenChar.hasMatch(String.fromCharCode(rune));
}

/// Whether [folded] — text already folded as the index folds it — is made
/// of token characters only, and so is one term or a run of them.
bool isIndexWord(String folded) {
  if (folded.isEmpty) return false;
  for (final rune in folded.runes) {
    if (!isIndexTokenChar(rune)) return false;
  }
  return true;
}

/// Letters of a Unicode newer than the one SQLite's tokenizer carries,
/// which still reads them as separators (New Tai Lue vowels, a Vedic sign).
bool _newerThanSqlite(int rune) =>
    (rune >= 0x19B0 && rune <= 0x19C0) ||
    rune == 0x19C8 ||
    rune == 0x19C9 ||
    rune == 0x1CF2 ||
    rune == 0x1CF3;

final RegExp _tokenChar = RegExp(r'[\p{L}\p{N}\p{Co}]', unicode: true);
