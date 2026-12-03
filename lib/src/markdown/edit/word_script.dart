// The scripts written without spaces between words (#1403).
//
// A word is a run of letters, digits and underscores, which is the right rule
// for text that spaces its words. Chinese, Japanese, Thai, Lao, Khmer and
// Myanmar do not, so a sentence of them is one "word" unless something knows
// where the words end. Hangul is not in the list: it is spaced.

/// The script of a letter, as far as word boundaries care.
enum WordScript {
  /// Any script that spaces its words: Latin, Cyrillic, Greek, Hangul, ...
  spaced,

  /// Han ideographs: Chinese characters in Chinese and in Japanese.
  han,

  /// Japanese hiragana.
  hiragana,

  /// Japanese katakana.
  katakana,

  /// Thai.
  thai,

  /// Lao.
  lao,

  /// Khmer.
  khmer,

  /// Myanmar (Burmese).
  myanmar;

  /// Whether text in this script is written without spaces between words.
  bool get isUnspaced => this != spaced;

  /// What a word segmenter treats as one family: Chinese and Japanese text
  /// mixes its three scripts in a sentence and is segmented as one; each of
  /// the others stands alone.
  WordScript get family => switch (this) {
    han || hiragana || katakana => han,
    _ => this,
  };
}

/// The script of [cluster], from its first code point: what follows it (a
/// mark, a joiner, a variation selector) belongs to it.
WordScript wordScriptOf(String cluster) {
  if (cluster.isEmpty) return WordScript.spaced;
  final unit = cluster.codeUnitAt(0);
  // Nothing below Thai is unspaced: the common case is one comparison.
  if (unit < 0x0E00) return WordScript.spaced;
  var point = unit;
  if (unit >= 0xD800 && unit <= 0xDBFF && cluster.length > 1) {
    final low = cluster.codeUnitAt(1);
    if (low >= 0xDC00 && low <= 0xDFFF) {
      point = 0x10000 + ((unit - 0xD800) << 10) + (low - 0xDC00);
    }
  }
  return wordScriptOfPoint(point);
}

/// The script of the code point [point].
WordScript wordScriptOfPoint(int point) {
  if (point < 0x0E00) return WordScript.spaced;
  if (point <= 0x0E7F) return WordScript.thai;
  if (point <= 0x0EFF) return WordScript.lao;
  if (point >= 0x1000 && point <= 0x109F) return WordScript.myanmar;
  if (point >= 0x1780 && point <= 0x17FF) return WordScript.khmer;
  if (point >= 0x19E0 && point <= 0x19FF) return WordScript.khmer;
  if (point >= 0x3041 && point <= 0x309F) return WordScript.hiragana;
  if (point >= 0x30A0 && point <= 0x30FF) return WordScript.katakana;
  if (point >= 0x31F0 && point <= 0x31FF) return WordScript.katakana;
  if (point >= 0xFF66 && point <= 0xFF9F) return WordScript.katakana;
  if (point >= 0x3400 && point <= 0x4DBF) return WordScript.han;
  if (point >= 0x4E00 && point <= 0x9FFF) return WordScript.han;
  if (point >= 0xF900 && point <= 0xFAFF) return WordScript.han;
  if (point >= 0x20000 && point <= 0x323AF) return WordScript.han;
  if (point == 0x3005 || point == 0x3007) return WordScript.han;
  if (point >= 0x3021 && point <= 0x3029) return WordScript.han;
  if (point >= 0x3038 && point <= 0x303B) return WordScript.han;
  if (point >= 0xA9E0 && point <= 0xA9FF) return WordScript.myanmar;
  if (point >= 0xAA60 && point <= 0xAA7F) return WordScript.myanmar;
  if (point == 0x1B000) return WordScript.katakana;
  if (point >= 0x1B001 && point <= 0x1B11F) return WordScript.hiragana;
  return WordScript.spaced;
}

/// Whether [point] repeats the ideograph before it (`人々`) and so is one
/// word with it.
bool repeatsIdeograph(int point) => point == 0x3005 || point == 0x303B;

/// Whether [point] is the prolonged sound mark (`ー`), which belongs to the
/// kana it follows, hiragana or katakana alike.
bool isProlongedSound(int point) => point == 0x30FC || point == 0xFF70;
