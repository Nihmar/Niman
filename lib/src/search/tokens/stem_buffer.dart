/// The word a Snowball stemmer works on: its code units in a buffer that is
/// cut and rewritten at the end, the only place the algorithms touch, plus
/// the region marks (`p1`, `p2`, `pv`) the steps test suffixes against.
///
/// Stemming runs once per word of every note at indexing time, so a word is
/// not a chain of new strings: one buffer per stemmer is loaded, edited in
/// place and read back once.
library;

import 'dart:typed_data';

/// A word under edit.
final class StemBuffer {
  Uint16List _units = Uint16List(64);

  /// The word's length: what the steps cut and what they rewrite.
  int length = 0;

  /// Where R1 begins (the word's length when it has none).
  int p1 = 0;

  /// Where R2 begins.
  int p2 = 0;

  /// Where RV begins.
  int pv = 0;

  /// Makes [word] the content of the buffer.
  void load(String word) {
    final n = word.length;
    if (n + 8 > _units.length) _units = Uint16List(n * 2 + 8);
    for (var i = 0; i < n; i++) {
      _units[i] = word.codeUnitAt(i);
    }
    length = n;
  }

  /// The code unit at [index].
  int operator [](int index) => _units[index];

  /// Sets the code unit at [index].
  void operator []=(int index, int unit) => _units[index] = unit;

  /// Appends [text] to the word.
  void append(String text) {
    final n = text.length;
    if (length + n + 8 > _units.length) {
      final grown = Uint16List((length + n) * 2 + 8)
        ..setRange(0, length, _units);
      _units = grown;
    }
    for (var i = 0; i < n; i++) {
      _units[length + i] = text.codeUnitAt(i);
    }
    length += n;
  }

  /// Cuts the word at [start] and writes [text] there.
  void replaceFrom(int start, String text) {
    length = start;
    append(text);
  }

  /// Removes the unit at [index], closing the gap.
  void removeAt(int index) {
    for (var i = index; i < length - 1; i++) {
      _units[i] = _units[i + 1];
    }
    length--;
  }

  /// Whether the word, up to [end], finishes with [text].
  bool endsWith(String text, [int? end]) {
    final stop = end ?? length;
    final start = stop - text.length;
    if (start < 0) return false;
    for (var i = 0; i < text.length; i++) {
      if (_units[start + i] != text.codeUnitAt(i)) return false;
    }
    return true;
  }

  /// Whether the word begins with [text].
  bool startsWith(String text) {
    if (text.length > length) return false;
    for (var i = 0; i < text.length; i++) {
      if (_units[i] != text.codeUnitAt(i)) return false;
    }
    return true;
  }

  /// Whether the word is exactly [text].
  bool isWord(String text) => length == text.length && startsWith(text);

  /// The word.
  @override
  String toString() => String.fromCharCodes(_units, 0, length);

  /// Marks R1 and R2 by Snowball's standard rule: R1 is what follows the
  /// first non-vowel after a vowel, R2 the same rule inside R1. [isVowel]
  /// tells the vowels, and [from] is where R1's search starts.
  void markR1R2(Uint8List isVowel, [int from = 0]) {
    p1 = _after(isVowel, from);
    p2 = _after(isVowel, p1);
  }

  /// The position after the first non-vowel that follows a vowel, searching
  /// from [from]; the word's length when there is none.
  int _after(Uint8List isVowel, int from) {
    var i = from;
    while (i < length && !_vowel(isVowel, _units[i])) {
      i++;
    }
    while (i < length && _vowel(isVowel, _units[i])) {
      i++;
    }
    return i < length ? i + 1 : length;
  }

  /// RV the way the Romance stemmers mark it: when the second letter is a
  /// consonant, what follows the next vowel; when the first two are
  /// vowels, what follows the next consonant; else what follows the third
  /// letter.
  int markRv(Uint8List isVowel) {
    final n = length;
    bool v(int i) => _vowel(isVowel, _units[i]);
    int afterVowel(int from) {
      var i = from;
      while (i < n && !v(i)) {
        i++;
      }
      return i < n ? i + 1 : n;
    }

    int afterConsonant(int from) {
      var i = from;
      while (i < n && v(i)) {
        i++;
      }
      return i < n ? i + 1 : n;
    }

    if (n < 2) return n;
    if (!v(1)) {
      // The second letter is a consonant.
      return afterVowel(2);
    }
    if (v(0)) return afterConsonant(2);
    return n > 2 ? 3 : n;
  }

  /// Whether the letter at [index] is a vowel of the table [isVowel].
  bool vowelAt(Uint8List isVowel, int index) => _vowel(isVowel, _units[index]);

  static bool _vowel(Uint8List table, int unit) =>
      unit < table.length && table[unit] != 0;
}

/// A table of vowels: 1 at each code unit of [letters].
Uint8List vowelTable(String letters) {
  final table = Uint8List(256);
  for (final unit in letters.codeUnits) {
    table[unit] = 1;
  }
  return table;
}
