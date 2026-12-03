/// Reads an edge's spelling into the builder's line and ends (#1415).
library;

import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/flow_edge_scanner.dart';
import 'package:niman/src/diagrams/flow_model.dart';

/// What an edge's spelling means to the builder.
typedef EdgeMeaning = ({ArrowLine line, ArrowEnds ends});

/// The meaning of the [scan] of [text] (the edge as written, from its
/// first character to its last), or null when the builder does not offer
/// that edge: a longer link (`--->`), two different caps (`o--x`), a tail
/// with no head (`<--`).
///
/// A longer link draws like a short one here but is longer in Mermaid, so
/// it is refused rather than shortened.
EdgeMeaning? edgeMeaning(FlowEdgeScan scan, String text) {
  final line = switch (scan.style) {
    FlowEdgeStyle.solid => ArrowLine.solid,
    FlowEdgeStyle.dotted => ArrowLine.dotted,
    FlowEdgeStyle.thick => ArrowLine.thick,
    FlowEdgeStyle.invisible => ArrowLine.invisible,
  };
  if (line == ArrowLine.invisible) {
    return text == '~~~' ? (line: line, ends: ArrowEnds.none) : null;
  }
  final ends = switch ((scan.start, scan.endCap)) {
    (FlowEdgeEnd.none, FlowEdgeEnd.arrow) => ArrowEnds.arrow,
    (FlowEdgeEnd.none, FlowEdgeEnd.none) => ArrowEnds.none,
    (FlowEdgeEnd.arrow, FlowEdgeEnd.arrow) => ArrowEnds.both,
    (FlowEdgeEnd.none, FlowEdgeEnd.circle) => ArrowEnds.circle,
    (FlowEdgeEnd.none, FlowEdgeEnd.cross) => ArrowEnds.cross,
    _ => null,
  };
  if (ends == null) return null;
  final cap = switch (ends) {
    ArrowEnds.arrow => '>',
    ArrowEnds.none => '',
    ArrowEnds.both => '>',
    ArrowEnds.circle => 'o',
    ArrowEnds.cross => 'x',
  };
  final (run, open, close) = switch (line) {
    ArrowLine.solid => ('--', '--', ends == ArrowEnds.none ? '---' : '--$cap'),
    ArrowLine.thick => ('==', '==', ends == ArrowEnds.none ? '===' : '==$cap'),
    _ => ('-.-', '-.', ends == ArrowEnds.none ? '.-' : '.-$cap'),
  };
  if (scan.label == null) {
    final plain = ends == ArrowEnds.none
        ? (line == ArrowLine.dotted ? run : '$run${run[0]}')
        : ends == ArrowEnds.both
        ? '<$run>'
        : '$run$cap';
    return text == plain ? (line: line, ends: ends) : null;
  }
  // `-- text -->`: the opening run, the text, the closing run.
  if (ends == ArrowEnds.both) return null;
  final shape = RegExp(
    '^${RegExp.escape(open)}${r'\s*(.+?)\s*'}${RegExp.escape(close)}\$',
  );
  final match = shape.firstMatch(text);
  return match != null && match.group(1) == scan.label
      ? (line: line, ends: ends)
      : null;
}
