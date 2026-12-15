/// What a PDF's document information is worth as a title and authors (#1522).
///
/// Producers fill `Title` and `Author` with what they have to hand: the name
/// of the file the PDF was made from, the program's own placeholder, the
/// account that ran it. Such a title is worse than the file's own name.
library;

import 'package:niman/src/shelf/book_author.dart';

/// The document types whose name ends a title a producer took from a file.
const String _extensions =
    'docx?|dotx?|docm|xlsx?|pptx?|odt|ods|odp|rtf|txt|md|tex|dvi|indd|indt|'
    'qxd|qxp|pub|psd|ai|eps|ps|pdf|html?|wpd|pages|key|numbers|cdr|vsdx?|lyx|'
    'fodt|sxw|mif|fm';

final RegExp _fileName = RegExp('\\.($_extensions)\$', caseSensitive: false);

/// `Microsoft Word - Report`: an Office program's name before what it made.
final RegExp _program = RegExp(
  r'^microsoft\s+(word|excel|powerpoint|publisher|visio|access)\s+-\s',
  caseSensitive: false,
);

/// A placeholder of a program or of a language's own: `Untitled`,
/// `Untitled-1`, `Document1`, `Senza titolo`.
final RegExp _placeholder = RegExp(
  r'^(\(?(untitled|unnamed|no title|none|null|new document|document|'
  'presentation|slide|unbenannt|titel|sans titre|senza titolo|'
  r'sin t\u00edtulo|sem t\u00edtulo|naamloos)\)?'
  r'([\s_-]*(document|presentation))?[\s_-]*\d*)$',
  caseSensitive: false,
);

/// A path: a title that is where the file lay.
final RegExp _path = RegExp(r'^([a-z]:[\\/]|[\\/])', caseSensitive: false);

final RegExp _space = RegExp(r'\s+');

/// The title [raw] says, or null when it says none: empty, a file name, an
/// Office program's `Microsoft Word - …`, a placeholder such as `Untitled`.
String? cleanPdfTitle(String? raw) {
  final title = _tidy(raw);
  if (title.isEmpty) return null;
  if (_program.hasMatch(title) ||
      _fileName.hasMatch(title) ||
      _placeholder.hasMatch(title) ||
      _path.hasMatch(title)) {
    return null;
  }
  return title;
}

/// The names ordinary accounts have, which no author is.
const Set<String> _accounts = {
  'admin',
  'administrator',
  'user',
  'users',
  'owner',
  'unknown',
  'author',
  'anonymous',
  'guest',
  'pc',
  'windows user',
  'microsoft',
  'root',
};

/// The authors [raw] names, in order: it may list several, divided by
/// semicolons. Nothing for an account's name or a placeholder.
List<BookAuthor> cleanPdfAuthors(String? raw) {
  final seen = <String>{};
  return [
    for (final part in _tidy(raw).split(';'))
      if (_tidy(part) case final name when _isAuthor(name) && seen.add(name))
        BookAuthor(name),
  ];
}

bool _isAuthor(String name) =>
    name.isNotEmpty &&
    !_accounts.contains(name.toLowerCase()) &&
    !_placeholder.hasMatch(name);

/// [text] with its control characters and runs of spaces gone.
String _tidy(String? text) => (text ?? '')
    .replaceAll(RegExp(r'[\u0000-\u001f\u007f]'), ' ')
    .replaceAll(_space, ' ')
    .trim();
