/// The parser behind a `stateDiagram` (and `stateDiagram-v2`) Mermaid fence
/// (#530).
///
/// A state diagram is a graph of boxes, so it is parsed into the flowchart
/// model the engine lays out and draws. A state is a rounded box, `[*]` a
/// start (before an arrow) or an end (after one) — one of each per state
/// that holds others —, `<<fork>>` and `<<join>>` a bar, `<<choice>>` a
/// small diamond, a composite state a subgraph, a note a box tied to its
/// state. A transition into a composite state enters by its start, one out
/// of it leaves by its end, as Mermaid means them.
library;

import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';
import 'package:niman/src/diagrams/state_statements.dart';

/// The id of the start in composite [scope], empty for the diagram's own.
String stateStartId(String scope) => '[*] start $scope';

/// The id of the end in composite [scope], empty for the diagram's own.
String stateEndId(String scope) => '[*] end $scope';

/// Parses a state diagram (the fence's content, header included).
Flowchart parseStateDiagram(String source) => _StateParser(source).parse();

/// A state while it is being read.
typedef _State = ({
  String id,
  String? label,
  FlowNodeShape shape,
  List<String> lines,
});

/// An open composite state.
typedef _Composite = ({
  String id,
  String title,
  int line,
  String? parent,
  List<String> ids,
});

/// A transition, its ends as written: a composite is resolved once read.
typedef _Transition = ({String from, String to, String? label});

final class _StateParser {
  new(this.source);

  final String source;
  final Map<String, _State> _states = {};
  final List<FlowNode> _notes = [];
  final List<_Transition> _transitions = [];

  /// Each note and the state it was written for, tied once every
  /// composite is known.
  final List<(String, String)> _noteTargets = [];

  /// The composites closed so far, inner before outer.
  final List<_Composite> _closed = [];
  final List<_Composite> _open = [];

  /// Every composite's members once closed, by its id.
  final Map<String, List<String>> _members = {};
  FlowDirection _direction = FlowDirection.topDown;

  /// An open multi-line note: its state and the lines so far.
  ({String target, List<String> lines})? _noteBody;
  bool _accessible = false;

  /// What is read past, and what is read and not drawn: the side a note is
  /// on, the composite a transition names where it is drawn to one of its
  /// states.
  final List<String> _skipped = [];

  Flowchart parse() {
    final lines = source.split('\n');
    var index = mermaidBodyStart(lines);
    final header = index < lines.length
        ? stripMermaidComment(lines[index]).trim().toLowerCase()
        : '';
    if (header != 'statediagram' && header != 'statediagram-v2') {
      throw MermaidParseException(index + 1, 'expected "stateDiagram"');
    }
    var noteLine = 0;
    for (index++; index < lines.length; index++) {
      final raw = stripMermaidComment(lines[index]).trim();
      final note = _noteBody;
      if (note != null) {
        if (raw.toLowerCase() == 'end note') {
          _noteFor(note.target, note.lines.join('\n'));
          _noteBody = null;
        } else {
          note.lines.add(raw);
        }
        continue;
      }
      if (raw.isEmpty) continue;
      if (raw.toLowerCase().startsWith('note')) noteLine = index + 1;
      _line(raw, index + 1);
    }
    if (_noteBody != null) {
      throw MermaidParseException(noteLine, 'missing "end note"');
    }
    if (_open.isNotEmpty) {
      throw MermaidParseException(_open.last.line, 'missing "}"');
    }
    final edges = [
      for (final transition in _transitions)
        FlowEdge(
          from: _exit(transition.from),
          to: _entry(transition.to),
          label: transition.label == null
              ? null
              : decodeMermaidEntities(transition.label!),
        ),
      ..._ties(),
    ];
    for (final (i, move) in _transitions.indexed) {
      if (edges[i].from == move.from && edges[i].to == move.to) continue;
      _skipped.add('move $i ${move.from} --> ${move.to}');
    }
    for (final state in _states.values) {
      if (state.lines.isEmpty || !_members.containsKey(state.id)) continue;
      _skipped.add('text ${state.id} ${state.lines.join(' ')}');
    }
    return Flowchart(
      skipped: List.unmodifiable(_skipped),
      direction: _direction,
      nodes: [
        // A composite state is its subgraph; one that holds nothing stays
        // a state, so a transition to it still has somewhere to land.
        for (final state in _states.values)
          if (_members[state.id]?.isNotEmpty != true)
            FlowNode(
              id: state.id,
              label: decodeMermaidEntities(
                state.lines.isNotEmpty
                    ? state.lines.join('\n')
                    : state.label ?? state.id,
              ),
              shape: state.shape,
            ),
        ..._notes,
      ],
      edges: edges,
      subgraphs: List.unmodifiable([
        for (final composite in _closed)
          FlowSubgraph(
            id: composite.id,
            title: decodeMermaidEntities(composite.title),
            nodeIds: List.unmodifiable(composite.ids),
            parent: composite.parent,
          ),
      ]),
    );
  }

  void _line(String written, int number) {
    if (_accessible) {
      _accessible = !written.contains('}');
      return;
    }
    switch (readStateStatement(written, number)) {
      case StateSkipped(:final opens):
        _accessible = opens;
        _skipped.add(written);
      case StateBorder():
        _skipped.add('-- $_scope');
      case StateClose():
        _close(number);
      case StateRun(:final direction):
        if (_open.isEmpty) {
          _direction = direction;
        } else {
          _skipped.add('direction $_scope ${direction.name}');
        }
      case StateMove(:final from, :final to, :final label):
        _transitions.add((
          from: _end(from, start: true),
          to: _end(to, start: false),
          label: label,
        ));
      case final StateNamed state:
        _declare(state, number);
      case StateNote(:final target, :final text, :final isLeft):
        if (isLeft) _skipped.add('left ${_notes.length}');
        if (text == null) {
          _noteBody = (target: target, lines: <String>[]);
        } else {
          _noteFor(target, text);
        }
      case StateText(:final id, :final text):
        _stateOf(id).lines.add(text);
    }
  }

  /// The composite open now, or nothing.
  String get _scope => _open.isEmpty ? '' : _open.last.id;

  void _declare(StateNamed named, int number) {
    final id = named.id;
    if (named.kind == 'join') _skipped.add('join $id');
    final shape = switch (named.kind) {
      'fork' || 'join' => FlowNodeShape.bar,
      'choice' => FlowNodeShape.diamond,
      _ => FlowNodeShape.round,
    };
    final label = named.label ?? (shape == FlowNodeShape.round ? null : '');
    final state = _stateOf(id, shape: shape, label: label);
    if (!named.opens) return;
    _open.add((
      id: id,
      title: state.label ?? id,
      line: number,
      parent: _open.isEmpty ? null : _open.last.id,
      ids: <String>[],
    ));
  }

  void _close(int number) {
    if (_open.isEmpty) throw MermaidParseException(number, 'unexpected "}"');
    final composite = _open.removeLast();
    _members[composite.id] = composite.ids;
    _closed.add(composite);
  }

  /// The state `[*]` is in the scope open now: its start before an arrow,
  /// its end after one. Any other name is itself.
  String _end(String name, {required bool start}) {
    if (name != '[*]') {
      _stateOf(name);
      return name;
    }
    final id = start ? stateStartId(_scope) : stateEndId(_scope);
    _stateOf(
      id,
      shape: start ? FlowNodeShape.start : FlowNodeShape.end,
      label: '',
    );
    return id;
  }

  /// Where a transition into [id] arrives: a composite's start, else its
  /// first state; any other state itself.
  String _entry(String id) {
    final members = _statesOf(id);
    if (members.isEmpty) return id;
    final start = stateStartId(id);
    return members.contains(start) ? start : _entry(members.first);
  }

  /// Where a transition out of [id] leaves: a composite's end, else its
  /// last state; any other state itself.
  String _exit(String id) {
    final members = _statesOf(id);
    if (members.isEmpty) return id;
    final end = stateEndId(id);
    return members.contains(end) ? end : _exit(members.last);
  }

  /// The states of composite [id], its notes left out: empty for a state
  /// that is not a composite.
  List<String> _statesOf(String id) => [
    for (final member in _members[id] ?? const <String>[])
      if (!_noteIds.contains(member)) member,
  ];

  Set<String> get _noteIds => {for (final note in _notes) note.id};

  void _noteFor(String target, String text) {
    final id = 'note-${_notes.length}';
    _notes.add(
      FlowNode(
        id: id,
        label: decodeMermaidEntities(text),
        shape: FlowNodeShape.note,
      ),
    );
    _join(id);
    _stateOf(target);
    _noteTargets.add((id, target));
  }

  /// The dotted ties from each note to its state. A composite state is a
  /// box rather than a node, so its note goes in the box — and in the
  /// boxes round it — tied to where the composite is entered.
  List<FlowEdge> _ties() {
    final byId = {for (final composite in _closed) composite.id: composite};
    return [
      for (final (note, target) in _noteTargets)
        FlowEdge(
          from: () {
            if (_statesOf(target).isEmpty) return target;
            for (var box = byId[target]; box != null;) {
              if (!box.ids.contains(note)) box.ids.add(note);
              box = box.parent == null ? null : byId[box.parent];
            }
            return _entry(target);
          }(),
          to: note,
          style: FlowEdgeStyle.dotted,
          end: FlowEdgeEnd.none,
        ),
    ];
  }

  /// State [id], made on first mention — inside every composite open now —
  /// and given a [shape] or [label] a declaration writes for it.
  _State _stateOf(String id, {FlowNodeShape? shape, String? label}) {
    final existing = _states[id];
    if (existing != null) {
      if (shape == null && label == null) return existing;
      return _states[id] = (
        id: id,
        label: label ?? existing.label,
        shape: shape ?? existing.shape,
        lines: existing.lines,
      );
    }
    _join(id);
    return _states[id] = (
      id: id,
      label: label,
      shape: shape ?? FlowNodeShape.round,
      lines: <String>[],
    );
  }

  void _join(String id) {
    for (final composite in _open) {
      composite.ids.add(id);
    }
  }
}
