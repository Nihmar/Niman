/// Reads the body of a `stateDiagram` fence into a [FlowchartDraft] that is a
/// state diagram (#1585).
library;

import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/draft_ids.dart';
import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_lines.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/group_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';
import 'package:niman/src/diagrams/state_parser.dart';
import 'package:niman/src/diagrams/state_statements.dart';

/// Reads [body], whose [lines] start, past those kept, with the
/// `stateDiagram` header.
///
/// What a state is called and drawn as, the drawing parser says; what it is
/// in, what an arrow joins as it is written and where a line stands are read
/// here, from the same statements.
///
/// Throws a [DraftUnsupported] for what the draft does not hold.
FlowchartDraft readStateDiagram(String body, List<BodyLine> lines) {
  final chart = parseStateDiagram(body);
  final reader = _StateReader();
  lines.forEach(reader.read);
  return reader.finish(chart);
}

final class _Named {
  new(this.id, this.scope);

  final String id;

  /// The group it is first named in.
  final String? scope;
  final List<String> kept = [];
}

final class _Group {
  new(this.id, this.parent);

  final String id;
  final String? parent;
  FlowchartDirection? direction;
  final List<String> kept = [];
  final List<String> keptAtEnd = [];
}

final class _StateReader {
  final Map<String, _Named> _named = {};
  final Map<String, _Group> _groups = {};
  final List<_Group> _open = [];
  final List<({_Named note, String on, bool isLeft})> _notes = [];
  final List<ArrowDraft> _arrows = [];
  final List<String> _preamble = [];
  final List<String> _kept = [];
  late List<String> _last = _preamble;
  FlowchartDirection _direction = FlowchartDirection.down;
  bool _sawHeader = false;
  bool _inNote = false;

  static final RegExp _id = RegExp(r'^[^\s{}<>:";,\[\]%]+$');

  String? get _scope => _open.lastOrNull?.id;

  void read(BodyLine line) {
    Never refuse(DraftIssue issue) =>
        throw DraftUnsupported(line.number, issue, line.text);
    if (line.kept) return _last.add(line.text);
    if (!_sawHeader) {
      _sawHeader = true;
      _last = _kept;
      return;
    }
    if (_inNote) {
      _inNote = line.text.toLowerCase() != 'end note';
      return;
    }
    if (line.text.contains(':::')) refuse(DraftIssue.styling);
    _Named named(String id) {
      if (!_id.hasMatch(id) || reservedStateIds.contains(id.toLowerCase())) {
        refuse(DraftIssue.identifier);
      }
      return _named.putIfAbsent(id, () => _Named(id, _scope));
    }

    String end(String id, {required bool isStart}) {
      if (id != '[*]') return named(id).id;
      final scope = _scope ?? '';
      final own = isStart ? stateStartId(scope) : stateEndId(scope);
      return _named.putIfAbsent(own, () => _Named(own, _scope)).id;
    }

    switch (readStateStatement(line.text, line.number)) {
      case StateSkipped(:final opens):
        if (opens) refuse(DraftIssue.metadata);
        _last.add(line.text);
      case StateBorder():
        refuse(DraftIssue.block);
      case StateRun(direction: final run):
        final direction = switch (run) {
          FlowDirection.topDown => FlowchartDirection.down,
          FlowDirection.bottomUp => FlowchartDirection.up,
          FlowDirection.leftRight => FlowchartDirection.right,
          FlowDirection.rightLeft => FlowchartDirection.left,
        };
        if (_open.isEmpty) {
          _direction = direction;
        } else {
          _open.last.direction = direction;
        }
      case StateClose():
        _last = _open.removeLast().keptAtEnd;
      case StateMove(:final from, :final to, :final label):
        final arrow = ArrowDraft(
          from: end(from, isStart: true),
          to: end(to, isStart: false),
          label: label == null ? null : decodeMermaidEntities(label),
          writtenIn: _scope,
          kept: _last = [],
        );
        _arrows.add(arrow);
      case StateNamed(:final id, :final opens):
        final state = named(id);
        _last = state.kept;
        if (!opens) return;
        // Open twice, or first named somewhere else: it is in two places.
        if (_groups.containsKey(id) || state.scope != _scope) {
          refuse(DraftIssue.subgraph);
        }
        final group = _groups[id] = _Group(id, _scope);
        _open.add(group);
        _last = group.kept;
      case StateText(:final id):
        _last = named(id).kept;
      case StateNote(:final target, :final text, :final isLeft):
        named(target);
        final note = _Named('note-${_notes.length}', _scope);
        _notes.add((note: note, on: target, isLeft: isLeft));
        _last = note.kept;
        _inNote = text == null;
    }
  }

  FlowchartDraft finish(Flowchart chart) {
    final taken = {
      ..._named.keys,
      for (final line in [
        ..._preamble,
        ..._kept,
        for (final state in _named.values) ...state.kept,
        for (final (:note, on: _, isLeft: _) in _notes) ...note.kept,
        for (final arrow in _arrows) ...arrow.kept,
        for (final group in _groups.values) ...[
          ...group.kept,
          ...group.keptAtEnd,
        ],
      ])
        ...wordsOf(line),
    };
    final ids = <String, String>{};
    String idOf(String own) => ids.putIfAbsent(own, () {
      if (!own.startsWith('[*]') && !own.startsWith('note-')) return own;
      final id = nextDraftId(taken);
      taken.add(id);
      return id;
    });

    final notes = {for (final note in _notes) note.note.id: note};
    final titles = {for (final group in chart.subgraphs) group.id: group.title};
    // The lines after a group's name, where it was named before it opened.
    List<String> early(String id) => _named[id]!.kept;
    return const FlowchartDraft(isState: true).copyWith(
      direction: _direction,
      preamble: _preamble,
      kept: _kept,
      steps: [
        for (final node in chart.nodes)
          if (notes[node.id] case (:final note, :final on, :final isLeft)?
              when node.shape == FlowNodeShape.note)
            StepDraft(
              id: idOf(note.id),
              // How a note with no text yet is written.
              label: node.label == ' ' ? '' : _text(node.label),
              shape: StepShape.note,
              group: note.scope,
              noteOn: on,
              isLeft: isLeft,
              kept: List<String>.unmodifiable(note.kept),
            )
          else if (!_groups.containsKey(node.id))
            StepDraft(
              id: idOf(node.id),
              label: _text(node.label),
              shape: switch (node.shape) {
                FlowNodeShape.start => StepShape.start,
                FlowNodeShape.end => StepShape.end,
                FlowNodeShape.diamond => StepShape.choice,
                FlowNodeShape.bar =>
                  chart.skipped.contains('join ${node.id}')
                      ? StepShape.join
                      : StepShape.fork,
                _ => StepShape.rounded,
              },
              group: _named[node.id]!.scope,
              kept: List<String>.unmodifiable(_named[node.id]!.kept),
            ),
      ],
      groups: [
        for (final group in _groups.values)
          GroupDraft(
            id: group.id,
            title: _text(titles[group.id]!),
            direction: group.direction,
            parent: group.parent,
            kept: List<String>.unmodifiable([
              ...early(group.id),
              ...group.kept,
            ]),
            keptAtEnd: List<String>.unmodifiable(group.keptAtEnd),
          ),
      ],
      arrows: [
        for (final arrow in _arrows)
          arrow.copyWith(
            from: idOf(arrow.from),
            to: idOf(arrow.to),
            kept: List<String>.unmodifiable(arrow.kept),
          ),
      ],
    );
  }

  static String _text(String label) => label.replaceAll('\n', '<br/>');
}
