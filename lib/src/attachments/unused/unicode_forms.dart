/// The two ways Unicode writes a letter with a mark: one character, or the
/// letter and then the mark.
///
/// macOS and iOS write file names either way, and a text can name a file the
/// other way than the disk has it. The word index drops the accents of the
/// Latin letters and nothing else: `й` is two different words in its two
/// forms, and so are a Korean syllable and a voiced kana.
library;

import 'package:niman/src/attachments/unused/unicode_decompositions.dart';

/// [text] with every letter its marks can be part of written as one
/// character.
String composed(String text) {
  if (!_mayDiffer(text)) return text;
  final out = <int>[];
  final runes = text.runes.toList();
  var at = 0;
  while (at < runes.length) {
    final hangul = _hangulAt(runes, at);
    if (hangul != null) {
      out.add(hangul.$1);
      at += hangul.$2;
      continue;
    }
    var taken = 1;
    var rune = runes[at];
    for (var length = _longest; length > 1; length--) {
      if (at + length > runes.length) continue;
      final whole =
          _composed[String.fromCharCodes(runes.getRange(at, at + length))];
      if (whole == null) continue;
      rune = whole;
      taken = length;
      break;
    }
    out.add(rune);
    at += taken;
  }
  return String.fromCharCodes(out);
}

/// [text] with every letter and its marks apart.
String decomposed(String text) {
  if (!_mayDiffer(text)) return text;
  final out = StringBuffer();
  for (final rune in text.runes) {
    if (rune >= _syllables && rune < _syllables + _syllableCount) {
      final index = rune - _syllables;
      out
        ..writeCharCode(_leads + index ~/ (_vowelCount * _tailCount))
        ..writeCharCode(
          _vowels + index % (_vowelCount * _tailCount) ~/ _tailCount,
        );
      final tail = index % _tailCount;
      if (tail != 0) out.writeCharCode(_tails + tail);
    } else if (_decomposed[rune] case final apart?) {
      out.write(apart);
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}

/// No character before U+00C0 has a second form.
bool _mayDiffer(String text) {
  for (var i = 0; i < text.length; i++) {
    if (text.codeUnitAt(i) >= 0xC0) return true;
  }
  return false;
}

/// The syllable the Korean letters at [at] spell, and how many they are.
(int, int)? _hangulAt(List<int> runes, int at) {
  if (at + 1 >= runes.length) return null;
  final lead = runes[at] - _leads;
  final vowel = runes[at + 1] - _vowels;
  if (lead < 0 || lead >= _leadCount) return null;
  if (vowel < 0 || vowel >= _vowelCount) return null;
  final open = _syllables + (lead * _vowelCount + vowel) * _tailCount;
  final tail = at + 2 < runes.length ? runes[at + 2] - _tails : 0;
  return tail > 0 && tail < _tailCount ? (open + tail, 3) : (open, 2);
}

const int _syllables = 0xAC00;
const int _syllableCount = 11172;
const int _leads = 0x1100;
const int _leadCount = 19;
const int _vowels = 0x1161;
const int _vowelCount = 21;
const int _tails = 0x11A7;
const int _tailCount = 28;

final Map<int, String> _decomposed = {
  for (final entry in unicodeDecompositions.split(', '))
    if (entry.split(' ') case [final whole, ...final apart])
      int.parse(whole, radix: 16): String.fromCharCodes([
        for (final rune in apart) int.parse(rune, radix: 16),
      ]),
};

/// Without the characters that are another one written twice: nothing is
/// written as those.
final Map<String, int> _composed = {
  for (final MapEntry(:key, :value) in _decomposed.entries)
    if (value.runes.length > 1) value: key,
};

final int _longest = _composed.keys
    .map((apart) => apart.runes.length)
    .reduce((a, b) => a > b ? a : b);
