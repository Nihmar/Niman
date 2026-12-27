/// The ids a builder gives its steps and participants (#1415): short, in the
/// order A, B, … Z, AA, AB, …, and never one the drawing parser would read
/// as a keyword.
library;

import 'package:niman/src/diagrams/state_statements.dart';

/// The words, in lower case, a flowchart reads as a statement when one
/// starts a line; an id that spells one would turn its line into something
/// else (`end --> B`).
const Set<String> reservedFlowchartIds = {
  'end',
  'graph',
  'flowchart',
  'subgraph',
  'direction',
  'style',
  'classdef',
  'class',
  'linkstyle',
  'click',
  'default',
};

/// The same for a sequence diagram.
const Set<String> reservedSequenceIds = {
  'sequencediagram',
  'participant',
  'actor',
  'create',
  'destroy',
  'activate',
  'deactivate',
  'autonumber',
  'note',
  'loop',
  'opt',
  'alt',
  'else',
  'par',
  'and',
  'critical',
  'option',
  'break',
  'end',
  'rect',
  'box',
  'title',
  'acctitle',
  'accdescr',
  'link',
  'links',
  'properties',
  'details',
};

/// Every word either kind reserves: the ids the builder never makes.
final Set<String> reservedDraftIds = {
  ...reservedFlowchartIds,
  ...reservedSequenceIds,
  ...reservedStateIds,
};

/// Whether [id] can be written as it is in a flowchart: letters, digits,
/// `_` and anything past ASCII, and not a keyword.
bool isFlowchartId(String id) => _isId(id, reservedFlowchartIds);

/// Whether [id] can be written as it is in a sequence diagram.
bool isSequenceId(String id) => _isId(id, reservedSequenceIds);

/// Whether [id] is safe in both: what the builder makes.
bool isDraftId(String id) => _isId(id, reservedDraftIds);

bool _isId(String id, Set<String> reserved) {
  if (id.isEmpty || reserved.contains(id.toLowerCase())) return false;
  for (var i = 0; i < id.length; i++) {
    final ch = id.codeUnitAt(i);
    final ok =
        (ch >= 0x41 && ch <= 0x5A) ||
        (ch >= 0x61 && ch <= 0x7A) ||
        (ch >= 0x30 && ch <= 0x39) ||
        ch == 0x5F ||
        ch > 0x7F;
    if (!ok) return false;
  }
  return true;
}

/// The words of a line kept as written that may be ids: none in a comment,
/// a directive or a front matter.
Iterable<String> wordsOf(String line) =>
    line.startsWith('%%') || line.startsWith('---')
    ? const []
    : RegExp(
        r'[\p{L}\p{N}_]+',
        unicode: true,
      ).allMatches(line).map((word) => word.group(0)!);

/// The first of A, B, … Z, AA, AB, … that is not in [used] and not a
/// keyword.
String nextDraftId(Iterable<String> used) {
  final taken = used.toSet();
  for (var n = 0; ; n++) {
    final id = _letters(n);
    if (!taken.contains(id) && !reservedDraftIds.contains(id.toLowerCase())) {
      return id;
    }
  }
}

/// The [n]th id in the order A … Z, AA … AZ, BA …
String _letters(int n) {
  var rest = n;
  var id = '';
  do {
    id = String.fromCharCode(0x41 + rest % 26) + id;
    rest = rest ~/ 26 - 1;
  } while (rest >= 0);
  return id;
}
