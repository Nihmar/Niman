/// The tokens SQLite's `unicode61 remove_diacritics 2` tokenizer reads out
/// of a text, so Dart can produce what an FTS5 column holds without asking
/// SQLite (#1507).
///
/// A token is a run of token characters — letters, digits and private use
/// (`L* N* Co`); everything else separates tokens, an apostrophe and an
/// emoji included. A combining accent continues a token and is dropped from
/// it, and every other character is folded as [foldForIndex] folds it. The
/// stemmers and the CJK splitter read their words from here, so the words
/// they work on are the words the index holds.
///
/// `test/unit/unicode61_tokens_test.dart` holds both the token characters
/// and the tokens to the tokenizer itself.
library;

import 'dart:typed_data';

import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/tokens/unicode61_ranges.dart';

/// Calls [onToken] with each token of [text], folded, in order.
void forEachToken(String text, void Function(String token) onToken) {
  forEachRawToken(text, (raw) {
    onToken(_isAscii(raw) ? _foldAscii(raw) : foldForIndex(raw));
  });
}

/// Calls [onToken] with each token of [text] as written — case and accents
/// kept — in order. The stemmers read words
/// this way: Snowball's rules are written for the word with its accents.
void forEachRawToken(String text, void Function(String raw) onToken) =>
    forEachRawTokenSpan(
      text,
      (start, end) => onToken(text.substring(start, end)),
    );

/// Calls [onToken] with where each token of [text] starts and ends, in code
/// units, in order: the tokens of [forEachRawToken], by position.
void forEachRawTokenSpan(
  String text,
  void Function(int start, int end) onToken,
) {
  final units = text.length;
  var i = 0;
  while (i < units) {
    // Skip separators: a token starts at a token character, never at a
    // combining accent.
    var rune = text.codeUnitAt(i);
    var width = 1;
    if (rune >= 0xD800 && rune < 0xDC00 && i + 1 < units) {
      final low = text.codeUnitAt(i + 1);
      if (low >= 0xDC00 && low < 0xE000) {
        rune = 0x10000 + ((rune - 0xD800) << 10) + (low - 0xDC00);
        width = 2;
      }
    }
    if (!isTokenRune(rune)) {
      i += width;
      continue;
    }
    final start = i;
    var end = i + width;
    while (end < units) {
      var next = text.codeUnitAt(end);
      var nextWidth = 1;
      if (next >= 0xD800 && next < 0xDC00 && end + 1 < units) {
        final low = text.codeUnitAt(end + 1);
        if (low >= 0xDC00 && low < 0xE000) {
          next = 0x10000 + ((next - 0xD800) << 10) + (low - 0xDC00);
          nextWidth = 2;
        }
      }
      if (!isTokenRune(next) && !isAccentMark(next)) break;
      end += nextWidth;
    }
    onToken(start, end);
    i = end;
  }
}

/// The tokens of [text], folded, in order.
List<String> tokensOf(String text) {
  final out = <String>[];
  forEachToken(text, out.add);
  return out;
}

bool _isAscii(String raw) {
  for (var i = 0; i < raw.length; i++) {
    if (raw.codeUnitAt(i) >= 0x80) return false;
  }
  return true;
}

String _foldAscii(String raw) {
  for (var i = 0; i < raw.length; i++) {
    final c = raw.codeUnitAt(i);
    if (c >= 0x41 && c <= 0x5A) return raw.toLowerCase();
  }
  return raw;
}

/// Whether [rune] is a token character of the tokenizer.
bool isTokenRune(int rune) {
  if (rune < 0x10000) return _bmp[rune] != 0;
  if (rune > 0x10FFFF) return false;
  var low = 0;
  var high = unicode61TokenRanges.length ~/ 2 - 1;
  while (low <= high) {
    final mid = (low + high) >> 1;
    if (rune < unicode61TokenRanges[mid * 2]) {
      high = mid - 1;
    } else if (rune > unicode61TokenRanges[mid * 2 + 1]) {
      low = mid + 1;
    } else {
      return true;
    }
  }
  return false;
}

/// A combining accent: part of a token once one has begun, and dropped by
/// the fold. A combining mark that is not one of these (U+0342, U+0345) is
/// a separator, and ends the token.
bool isAccentMark(int rune) =>
    rune >= 0x300 && rune <= 0x331 && _accentMarks.contains(rune);

const Set<int> _accentMarks = {
  0x300, 0x301, 0x302, 0x303, 0x304, 0x306, 0x307, 0x308, 0x309, 0x30A, //
  0x30B, 0x30C, 0x30F, 0x311, 0x31B, 0x323, 0x324, 0x325, 0x326, 0x327, //
  0x328, 0x32D, 0x32E, 0x330, 0x331,
};

final Uint8List _bmp = () {
  final table = Uint8List(0x10000);
  for (var i = 0; i < unicode61TokenRanges.length; i += 2) {
    final start = unicode61TokenRanges[i];
    if (start >= 0x10000) break;
    final end = unicode61TokenRanges[i + 1];
    for (var c = start; c <= end && c < 0x10000; c++) {
      table[c] = 1;
    }
  }
  return table;
}();
