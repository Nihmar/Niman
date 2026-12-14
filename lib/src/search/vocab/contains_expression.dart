/// The FTS5 sub-expressions a Contains piece is expanded into (#1504).
///
/// Every term is quoted, with its own quotes doubled, so a term is a
/// literal and never syntax.
library;

/// Which columns of `notes_fts` the expression looks in.
enum ContainsColumns {
  /// The note's text: what the disk scan reads. A note's title is its
  /// frontmatter title or its file name, and the file name is not text.
  body('body : '),

  /// The title and the text.
  all('');

  new(this._filter);

  final String _filter;

  /// [expression] limited to these columns.
  String filter(String expression) => '$_filter$expression';
}

String _quote(String term) => '"${term.replaceAll('"', '""')}"';

/// The notes with any of [terms] ([terms] not empty).
String anyTermExpression(List<String> terms, ContainsColumns columns) {
  final body = terms.length == 1
      ? _quote(terms.single)
      : '(${terms.map(_quote).join(' OR ')})';
  return columns.filter(body);
}

/// The notes where a term of [firstTerms] is followed — next word, nothing
/// between — by the whole words [middle], then by a word that starts with
/// [lastPrefix] ([firstTerms] not empty).
String phraseExpression(
  List<String> firstTerms,
  List<String> middle,
  String lastPrefix,
  ContainsColumns columns,
) {
  String phrase(String first) =>
      '${_quote([first, ...middle, lastPrefix].join(' '))} *';
  final body = firstTerms.length == 1
      ? phrase(firstTerms.single)
      : '(${firstTerms.map(phrase).join(' OR ')})';
  return columns.filter(body);
}
