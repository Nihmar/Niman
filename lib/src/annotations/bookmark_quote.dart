/// What a bookmark quotes of the paragraph it marks (#1573): its first words,
/// enough to find it again when the file's text is edited (#1536), and to
/// know it by in a list.
library;

import 'package:niman/src/epub/edit/epub_quote_key.dart';

/// The most characters of a paragraph a bookmark quotes.
const int bookmarkQuoteLength = 48;

/// The first words of [text], a paragraph as the reader draws it: where they
/// are in it, and how a quote writes them. Null for one with no words, as a
/// picture alone.
({int start, int end, String quote})? firstWordsOf(String text) {
  final key = QuoteKey.of(text);
  final words = key.text;
  if (words.isEmpty) return null;
  var end = words.length;
  if (end > bookmarkQuoteLength) {
    // Cut between two words, or where a script writes none between them, not
    // through a character.
    final space = words.lastIndexOf(' ', bookmarkQuoteLength);
    end = space > 0 ? space : bookmarkQuoteLength;
    if (words.codeUnitAt(end - 1) & 0xFC00 == 0xD800) end--;
  }
  return (
    start: key.rawStart(0),
    end: key.rawEnd(end),
    quote: words.substring(0, end),
  );
}
