/// Writes a [FlowchartDraft] as the body of a ```` ```mermaid ```` fence
/// (#1415).
library;

import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/draft_text.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_order.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/diagrams/flow_statements.dart';

/// The body of a flowchart fence for [draft]: `flowchart` and its
/// direction, every step on a line of its own, inside its `subgraph`, then
/// every arrow, indented two spaces, with no line ending after the last.
///
/// A step is `A["label"]` in its shape's brackets: the label is always
/// quoted, so brackets, arrows and pipes in it are text. A step with an
/// empty label is written with its id as the label, which is what Mermaid
/// draws for one. An arrow is `A -->|"label"| B`; an arrow with no label is
/// written without the pipes. A line kept as it was written comes after its
/// statement, and the order is [flowchartOrder]'s.
String writeFlowchart(FlowchartDraft draft) {
  final lines = [...draft.preamble];
  // A `click` on a step not read yet does nothing, so one kept before its
  // step, which was moved since, comes right after it.
  final unread = {for (final step in draft.steps) step.id};
  final early = <String>[];
  Iterable<String> readable(List<String> kept, String indent) sync* {
    for (final line in kept) {
      if (line.startsWith(_click) && flowClickIds(line).any(unread.contains)) {
        early.add(line);
      } else {
        yield '$indent$line';
      }
    }
  }

  Iterable<String> late(String indent) sync* {
    final waiting = [...early];
    early.clear();
    yield* readable(waiting, indent);
  }

  for (final (:kind, :index, :depth) in flowchartOrder(draft)) {
    final indent = '  ' * (depth + 1);
    void write(String text, List<String> kept) => lines
      ..add('$indent$text')
      ..addAll(readable(kept, indent));

    switch (kind) {
      case FlowPlaceKind.header:
        lines
          ..add('flowchart ${draft.direction.keyword}')
          ..addAll(readable(draft.kept, indent));
      case FlowPlaceKind.look:
        write(draft.looks[index].text, draft.looks[index].kept);
      case FlowPlaceKind.step:
        unread.remove(draft.steps[index].id);
        write(_step(draft.steps[index]), draft.steps[index].kept);
        lines.addAll(late(indent));
      case FlowPlaceKind.member:
        write(draft.steps[index].id, const []);
      case FlowPlaceKind.open:
        final group = draft.groups[index];
        lines.add(
          '${indent}subgraph ${group.id}[${_quoted(group.shownTitle)}]',
        );
        if (group.direction case final direction?) {
          // `TD` is a word of the header's alone.
          final word = direction == FlowchartDirection.down
              ? 'TB'
              : direction.keyword;
          lines.add('$indent  direction $word');
        }
        lines.addAll(readable(group.kept, '$indent  '));
      case FlowPlaceKind.close:
        write('end', draft.groups[index].keptAtEnd);
      case FlowPlaceKind.arrow:
        write(_arrow(draft.arrows[index]), draft.arrows[index].kept);
    }
  }
  for (final (i, arrow) in draft.arrows.indexed) {
    for (final look in arrow.looks) {
      lines.add('  linkStyle $i $look');
    }
  }
  return lines.join('\n');
}

final RegExp _click = RegExp(r'click\s');

final RegExp _direction = RegExp(r'(direction)\s(?=\s*(?:TB|TD|BT|RL|LR))');

/// [text] quoted. Mermaid looks for a group's `direction LR` before it looks
/// for quotes, so one in a text is written with an entity for its space.
String _quoted(String text, {bool pipe = false}) => quoteDraftText(
  text,
  pipe: pipe,
).replaceAllMapped(_direction, (match) => '${match[1]}#32;');

String _step(StepDraft step) {
  final label = _quoted(step.shownLabel);
  final name = step.className == null ? '' : ':::${step.className}';
  return '${step.id}${step.shape.open}$label${step.shape.close}$name';
}

String _arrow(ArrowDraft arrow) {
  final label = arrow.effectiveLabel;
  final pipe = label == null ? '' : '|${_quoted(label, pipe: true)}|';
  return '${arrow.from} ${_spelling(arrow)}$pipe ${arrow.to}';
}

/// The link between two steps, in Mermaid's spelling of its line and ends:
/// `-->`, `---`, `<-->`, `--o`, `--x`, and the same in `==` and `-.-`.
String _spelling(ArrowDraft arrow) {
  final (run, open) = switch (arrow.line) {
    ArrowLine.invisible => ('~~~', ''),
    ArrowLine.solid => ('--', '-'),
    ArrowLine.thick => ('==', '='),
    ArrowLine.dotted => ('-.-', ''),
  };
  if (arrow.line == ArrowLine.invisible) return run;
  return switch (arrow.effectiveEnds) {
    ArrowEnds.arrow => '$run>',
    ArrowEnds.none => '$run$open',
    ArrowEnds.both => '<$run>',
    ArrowEnds.circle => '${run}o',
    ArrowEnds.cross => '${run}x',
  };
}
