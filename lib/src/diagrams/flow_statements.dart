/// How a flowchart's lines are told apart (#1584): its statements, its
/// directives and a subgraph's header, read the same way by the parser that
/// draws them and by the builder that edits them.
library;

import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';

/// The keywords that open a directive: the looks are drawn, the rest a
/// note draws nothing for and skips. Mermaid's own spelling, case and all:
/// `Class` or `link` is a node.
const Set<String> _directives = {
  'classDef',
  'class',
  'style',
  'linkStyle',
  'click',
};

/// The statements on [line], trimmed and not empty: Mermaid ends one at
/// a `;` as well as at the end of the line (`graph TD;`, `A-->B;C`). A
/// `;` inside quotes, a node's brackets or an edge's `|label|` is text.
Iterable<String> flowStatements(String line) sync* {
  var start = 0;
  var depth = 0;
  var quoted = false;
  var piped = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (quoted) {
      if (ch == '"') quoted = false;
      continue;
    }
    switch (ch) {
      case '"':
        quoted = true;
      case '[' || '(' || '{':
        depth++;
      case ']' || ')' || '}':
        if (depth > 0) depth--;
      case '|' when depth == 0:
        piped = !piped;
      case ';' when depth == 0 && !piped:
        final statement = line.substring(start, i).trim();
        if (statement.isNotEmpty) yield statement;
        start = i + 1;
    }
  }
  final last = line.substring(start).trim();
  if (last.isNotEmpty) yield last;
}

/// The keyword of [statement] and what follows it when it is a directive:
/// a keyword, then a space and an argument — not an edge or a shape, which
/// make the word a node's id (`click --> B`). Null otherwise.
({String keyword, String rest})? flowDirective(String statement) {
  final word = mermaidFirstWord(statement);
  if (!_directives.contains(word)) return null;
  final rest = statement.substring(word.length);
  if (rest.isEmpty || (rest[0] != ' ' && rest[0] != '\t')) return null;
  final argument = rest.trimLeft();
  if (argument.isEmpty || '-=.&[({>:'.contains(argument[0])) return null;
  return (keyword: word, rest: argument);
}

/// The id and the title [statement], a `subgraph` line at diagram line
/// [number], gives; the id is empty when none is written, and the title is
/// the id where it is not written apart.
({String id, String title}) readFlowSubgraph(String statement, int number) {
  final rest = statement.substring('subgraph'.length).trim();
  final bracket = rest.startsWith('"') ? -1 : rest.indexOf('[');
  if (bracket < 0) {
    return (id: rest, title: decodeMermaidEntities(unquoteMermaid(rest)));
  }
  final id = rest.substring(0, bracket).trim();
  // A `]` inside quotes is the title's own.
  final quote = rest.substring(bracket + 1).trimLeft().startsWith('"')
      ? rest.indexOf('"', rest.indexOf('"', bracket) + 1)
      : bracket;
  final close = rest.indexOf(']', quote < 0 ? bracket : quote);
  if (close < 0) {
    throw MermaidParseException(number, 'expected "]" to close the title');
  }
  final title = decodeMermaidEntities(
    unquoteMermaid(rest.substring(bracket + 1, close).trim()),
  );
  return (id: id, title: title.isEmpty ? id : title);
}

/// What [statement], a `linkStyle` line, gives the edges it names by their
/// place; the places are empty for every edge (`linkStyle default`). Null
/// when it is no such line.
({List<int> edges, String look})? readFlowLinkStyle(String statement) {
  final match = RegExp(
    r'^linkStyle\s+(default|\d{1,6}(?:\s*,\s*\d{1,6})*)\s+(\S.*)$',
  ).firstMatch(statement);
  if (match == null) return null;
  final places = match.group(1)!;
  return (
    edges: places == 'default'
        ? const []
        : [for (final place in places.split(',')) int.parse(place.trim())],
    look: match.group(2)!.trim(),
  );
}

/// The ids [statement], a `click` line, is about.
List<String> flowClickIds(String statement) =>
    (statement.split(RegExp(r'\s+')).elementAtOrNull(1) ?? '').split(',');
