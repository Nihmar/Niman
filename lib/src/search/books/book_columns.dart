/// A part's text as the columns of the books' index are fed (#1510): the same
/// token code the notes' columns are made with, so a word is a term of the
/// parts exactly as it is of a note, and a query is cut for both by the same
/// functions.
library;

import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/search/tokens/index_bounds.dart';
import 'package:niman/src/search/tokens/stem_columns.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/search/tokens/stem_languages.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// The stemmers a book written in [language] — a BCP 47 tag, or null when it
/// names none — is read with: its own, else the [library]'s.
List<WordStemmer> bookStemmers(String? language, Set<StemLanguage> library) => [
  for (final stemmer in stemLanguagesOfNote(language, library))
    stemmer.createStemmer(),
];

/// The row of a part at [place], called [label], whose text is [text].
///
/// [text] is cut as a note's body is: each run of CJK characters as its
/// bigrams, the stems that differ from their words in [stemmers]. A text past
/// the sizes the notes keep to (`index_bounds.dart`) has no stems, or keeps
/// its runs whole, as a note does; a part is never near them but a page of
/// the wrong kind may be.
BookPartRow bookPartRow({
  required String place,
  required String label,
  required String text,
  required List<WordStemmer> stemmers,
}) {
  final bytes = text.length * 2;
  return BookPartRow(
    place: place,
    label: label,
    body: bytes > maxBigramBytes ? text : cjkIndexText(text),
    stems: bytes > maxStemmedBytes ? '' : differingStemText(text, stemmers),
  );
}
