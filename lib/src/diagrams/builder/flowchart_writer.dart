/// Writes a [FlowchartDraft] as the body of a ```` ```mermaid ```` fence
/// (#1415).
library;

import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/draft_text.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';

/// The body of a flowchart fence for [draft]: `flowchart` and its
/// direction, every step on a line of its own, then every arrow, indented
/// two spaces, with no line ending after the last.
///
/// A step is `A["label"]` in its shape's brackets: the label is always
/// quoted, so brackets, arrows and pipes in it are text. A step with an
/// empty label is written with its id as the label, which is what Mermaid
/// draws for one. An arrow is `A -->|"label"| B`; an arrow with no label is
/// written without the pipes.
String writeFlowchart(FlowchartDraft draft) {
  final lines = ['flowchart ${draft.direction.keyword}'];
  for (final step in draft.steps) {
    lines.add('  ${step.id}${_shaped(step)}');
  }
  for (final arrow in draft.arrows) {
    final label = arrow.effectiveLabel;
    final pipe = label == null ? '' : '|${quoteDraftText(label, pipe: true)}|';
    lines.add('  ${arrow.from} ${_spelling(arrow)}$pipe ${arrow.to}');
  }
  return lines.join('\n');
}

String _shaped(StepDraft step) =>
    '${step.shape.open}${quoteDraftText(step.shownLabel)}${step.shape.close}';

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
