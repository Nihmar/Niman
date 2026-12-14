/// The sizes past which a note's text is not cut into more terms than its
/// words (#1508, #1509).
///
/// Stems and CJK bigrams make the index bigger than the words alone, and
/// their cost grows with the text: on the 247 MB stress note they would
/// quadruple a first index that already takes seconds. A note past a bound is
/// searchable by its words as written, which is the case that matters for a
/// text that size.
library;

/// A note of more bytes than this has no row in the stem table.
const int maxStemmedBytes = 8 * 1024 * 1024;

/// A note of more bytes than this keeps each run of CJK characters as the one
/// token the tokenizer reads it as, instead of its bigrams: the bigrams of a
/// text are about three times its length.
const int maxBigramBytes = 32 * 1024 * 1024;

/// A token longer than this (code units) is not stemmed: it is a hash, a path
/// or a run of base64, and no word.
const int maxStemmedTokenLength = 64;
