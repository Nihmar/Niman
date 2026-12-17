/// The text of a PDF page as the index and the excerpt both read it (#1510).
///
/// A page's lines are broken where the page is wide, and a word that does not
/// fit is cut by a hyphen (`exam-` and `ple` on the next line). Indexed as it
/// stands that is two words that nobody typed. One function joins them, and
/// it is the one the index is fed with and the excerpt is cut from, so a word
/// found is a word shown.
library;

/// [text] with the words cut at a line's end joined, and the lines of what is
/// left kept as they are.
///
/// A hyphen, or a soft hyphen (U+00AD), that ends a line after a letter and
/// is followed by a lower-case letter on the next line is a cut word: both
/// the mark and the line break go. A hyphen before a capital or a digit
/// (`Nord-\nEst`, `1990-\n2000`) is the writer's own and stays. A hyphen in
/// the middle of a line is never touched. A genuine compound that happens to
/// end a line (`well-\nknown`) is joined too: the PDF does not say which a
/// hyphen is, and a missed word is worse than a missed compound.
String joinHyphenated(String text) {
  var joined = text;
  // pdfium writes the hyphen it takes for a cut word, with its line break, as
  // this control character: the word is already whole around it.
  if (joined.contains(_pdfiumHyphen)) {
    joined = joined.replaceAll(_pdfiumHyphen, '');
  }
  if (!joined.contains('-') && !joined.contains('\u00AD')) return joined;
  return joined.replaceAllMapped(_cut, (match) => match[1]! + match[2]!);
}

const String _pdfiumHyphen = '\u0002';

/// A letter, a hyphen or soft hyphen, the line break (with the spaces around
/// it), and a lower-case letter.
final RegExp _cut = RegExp(
  r'(\p{L})[-\u00AD][ \t]*\r?\n[ \t]*(\p{Ll})',
  unicode: true,
);
