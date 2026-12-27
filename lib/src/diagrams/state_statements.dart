/// The lines of a state diagram, one statement each (#530, #1585): what the
/// drawing parser and the builder's reader both read them as.
library;

import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';

/// One line of a state diagram.
sealed class StateStatement {
  const new();
}

/// `A --> B : label`, its ends and its label as written.
final class StateMove extends StateStatement {
  /// The transition.
  const new(this.from, this.to, this.label);

  /// Where it leaves, `[*]` for the start.
  final String from;

  /// Where it arrives, `[*]` for the end.
  final String to;

  /// What is written on it, or null.
  final String? label;
}

/// `state "Description" as Id`, `state Id <<fork>>`, `state Id {`.
final class StateNamed extends StateStatement {
  /// The declaration.
  const new(this.id, {this.label, this.kind, this.opens = false});

  /// Its id.
  final String id;

  /// Its description, or null.
  final String? label;

  /// `fork`, `join`, `choice` or another word in `<<…>>`, or null.
  final String? kind;

  /// Whether what follows, up to a `}`, is in it.
  final bool opens;
}

/// `Id : description`.
final class StateText extends StateStatement {
  /// The line.
  const new(this.id, this.text);

  /// The state.
  final String id;

  /// What is added to its description.
  final String text;
}

/// `note left of Id : text`, or the first line of one that runs to
/// `end note`.
final class StateNote extends StateStatement {
  /// The note.
  const new(this.target, this.text, {required this.isLeft});

  /// The state it is on.
  final String target;

  /// Its text, or null when it is on the lines that follow.
  final String? text;

  /// Whether it is on the left of it.
  final bool isLeft;
}

/// `direction LR`.
final class StateRun extends StateStatement {
  /// The statement.
  const new(this.direction);

  /// Which way.
  final FlowDirection direction;
}

/// `}`.
final class StateClose extends StateStatement {
  /// The end of a composite state.
  const new();
}

/// `--`, the border of a concurrent region.
final class StateBorder extends StateStatement {
  /// The border.
  const new();
}

/// A line that carries nothing to draw: `classDef`, `scale`, `accTitle`.
final class StateSkipped extends StateStatement {
  /// The line; [opens] when it is a description that runs to a `}`.
  const new({this.opens = false});

  /// Whether the lines up to a `}` are skipped with it.
  final bool opens;
}

/// A state's name: anything but spaces, a colon or a brace, and `[*]`.
const String _name = r'(?:\[\*\]|[^\s:{}]+?)';

final RegExp _transition = RegExp(
  '^($_name)\\s*-->\\s*($_name)\\s*(?::\\s*(.*))?\$',
);

final RegExp _state = RegExp(
  r'^state\s+(?:"([^"]*)"\s+as\s+)?([^\s{<:]+)'
  r'\s*(?:<<(\w+)>>)?\s*(\{)?\s*$',
);

final RegExp _description = RegExp(r'^([^\s:]+)\s*:\s*(.*)$');

final RegExp _note = RegExp(
  r'^note\s+(left|right)\s+of\s+([^\s:]+)\s*(?::\s*(.*))?$',
  caseSensitive: false,
);

/// The words whose line carries nothing to draw.
const Set<String> _ignored = {
  'classdef',
  'class',
  'style',
  'scale',
  'hide',
  'acctitle',
  'accdescr',
};

/// The ids a state cannot have: the words that start a line.
const Set<String> reservedStateIds = {
  ..._ignored,
  'state',
  'note',
  'direction',
  'statediagram',
  'end',
  'as',
  'click',
};

/// The statement [written] is, trimmed and with no comment, on diagram line
/// [number]. A `:::class` after a name is a colour, read past.
///
/// Throws a [MermaidParseException] when it is none.
StateStatement readStateStatement(String written, int number) {
  final line = written.replaceAll(RegExp(r':::[\w-]+'), '');
  final word = line.split(RegExp(r'[\s:{]')).first.toLowerCase();
  if (_ignored.contains(word)) {
    return StateSkipped(
      opens: word == 'accdescr' && line.contains('{') && !line.contains('}'),
    );
  }
  if (line == '--') return const StateBorder();
  if (line == '}') return const StateClose();
  if (word == 'direction') {
    final direction = FlowDirection.parse(line.substring(9).trim());
    if (direction == null) {
      throw MermaidParseException(number, 'unknown direction');
    }
    return StateRun(direction);
  }
  if (_transition.firstMatch(line) case final move?) {
    final label = move.group(3)?.trim();
    return StateMove(
      move.group(1)!,
      move.group(2)!,
      label == null || label.isEmpty ? null : label,
    );
  }
  if (_state.firstMatch(line) case final state?) {
    return StateNamed(
      state.group(2)!,
      label: state.group(1),
      kind: state.group(3)?.toLowerCase(),
      opens: state.group(4) != null,
    );
  }
  if (_note.firstMatch(line) case final note?) {
    return StateNote(
      note.group(2)!,
      note.group(3)?.trim(),
      isLeft: note.group(1)!.toLowerCase() == 'left',
    );
  }
  if (_description.firstMatch(line) case final text?) {
    return StateText(text.group(1)!, text.group(2)!.trim());
  }
  throw MermaidParseException(
    number,
    'expected a transition ("A --> B") or a state, found "$line"',
  );
}
