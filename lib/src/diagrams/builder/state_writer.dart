/// Writes a state diagram as the body of a ```` ```mermaid ```` fence
/// (#1585).
library;

import 'package:niman/src/diagrams/builder/draft_text.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_order.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';

/// The body of a state diagram's fence for [draft], in the order of
/// `stateOrder`, with no line ending after the last.
String writeStateDiagram(FlowchartDraft draft) {
  final lines = [...draft.preamble];
  for (final (:kind, :index, :depth) in flowchartOrder(draft)) {
    final indent = '  ' * (depth + 1);
    void write(Iterable<String> text) =>
        lines.addAll([for (final line in text) '$indent$line']);

    switch (kind) {
      case FlowPlaceKind.header:
        lines.add('stateDiagram-v2');
        write([
          if (draft.direction != FlowchartDirection.down)
            _direction(draft.direction),
          ...draft.kept,
        ]);
      case FlowPlaceKind.step:
        final step = draft.steps[index];
        write([_state(step), ...step.kept]);
      case FlowPlaceKind.open:
        final group = draft.groups[index];
        write([
          '${_named(group.id, group.shownTitle)} {',
          for (final line in [
            if (group.direction case final direction?) _direction(direction),
            ...group.kept,
          ])
            '  $line',
        ]);
      case FlowPlaceKind.close:
        write(['}', ...draft.groups[index].keptAtEnd]);
      case FlowPlaceKind.arrow:
        final arrow = draft.arrows[index];
        final label = arrow.effectiveLabel;
        final said = label == null ? '' : ' : ${_line(label)}';
        write([
          '${_end(draft, arrow.from)} --> ${_end(draft, arrow.to)}$said',
          ...arrow.kept,
        ]);
      case FlowPlaceKind.look || FlowPlaceKind.member:
        throw StateError('no place of a state diagram');
    }
  }
  return lines.join('\n');
}

String _direction(FlowchartDirection direction) =>
    // `TD` is a word of a flowchart's header alone.
    direction == FlowchartDirection.down
    ? 'direction TB'
    : 'direction ${direction.keyword}';

String _end(FlowchartDraft draft, String id) => switch (draft.step(id)?.shape) {
  StepShape.start || StepShape.end => '[*]',
  _ => id,
};

String _state(StepDraft step) => switch (step.shape) {
  StepShape.note =>
    'note ${step.isLeft ? 'left' : 'right'} of ${step.noteOn} : '
        '${_line(step.label)}',
  StepShape.choice => '${_named(step.id, step.label)} <<choice>>',
  StepShape.fork => '${_named(step.id, step.label)} <<fork>>',
  StepShape.join => '${_named(step.id, step.label)} <<join>>',
  _ => _named(step.id, step.shownLabel),
};

/// The declaration of [id], with [label] where that is not what an id alone
/// says. Three colons in it would be read as a class.
String _named(String id, String label) => label.isEmpty || label == id
    ? 'state $id'
    : 'state "${encodeDraftText(label, trimmed: false, colon: true)}" as $id';

/// [text], after a colon to the end of its line.
String _line(String text) =>
    text.isEmpty ? '#32;' : encodeDraftText(text, sequence: true, colon: true);
