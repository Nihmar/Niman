/// Where a `%%` in a sequence diagram is a comment, and where it is text.
library;

import 'package:niman/src/diagrams/mermaid_lines.dart';

/// The statements that are a word and a text.
const Set<String> _labelled = {
  'loop',
  'opt',
  'alt',
  'else',
  'par',
  'and',
  'critical',
  'option',
  'break',
  'box',
  'title',
  'acctitle',
  'accdescr',
};

/// The statements with no text: what a `rect` has is a colour.
const Set<String> _bare = {
  'end',
  'rect',
  'autonumber',
  'activate',
  'deactivate',
  'destroy',
};

/// A participant up to its alias, or whole where it has none.
final RegExp _participant = RegExp(
  r'^\s*(?:create\s+)?(?:participant|actor)\s(?:.*?\sas\s|.*$)',
  caseSensitive: false,
);

/// [line], a statement of a sequence diagram, without its comment.
///
/// Mermaid reads a text to the end of its line, a `%%` included: the text
/// of a message or a note, an alias, the label of a block. Only a directive
/// (`%%{…}%%`) is taken out of one. Anywhere else a `%%` starts a comment.
String stripSequenceComment(String line) {
  final start = _textStart(line);
  final statement = stripMermaidComment(line.substring(0, start));
  if (statement.length < start) return statement;
  final directive = line.indexOf('%%{', start);
  return directive < 0 ? line : line.substring(0, directive);
}

/// Where the text of [line] starts; its end where it has none.
int _textStart(String line) {
  final word = mermaidFirstWord(line.trimLeft());
  final name = word.toLowerCase();
  if (_bare.contains(name)) return line.length;
  if (_labelled.contains(name)) return line.indexOf(word) + word.length;
  if (_participant.firstMatch(line) case final match?) return match.end;
  final colon = line.indexOf(':');
  return colon < 0 ? line.length : colon + 1;
}
