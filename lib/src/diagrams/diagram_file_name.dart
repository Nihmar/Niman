/// The name a diagram saved as an image is given: the note's, then the
/// diagram's own title, or its number among the note's diagrams.
library;

import 'package:niman/src/core/files.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_parser.dart';

/// The title [source] gives its diagram — a pie's, a Gantt chart's, an xy
/// chart's `title` — or null for a kind that has none, or a diagram that
/// gives none.
String? mermaidTitle(String source) {
  final MermaidDiagram diagram;
  try {
    diagram = parseMermaid(source);
  } on MermaidParseException {
    return null;
  }
  final title = switch (diagram) {
    MermaidPie(:final pie) => pie.title,
    MermaidGantt(:final gantt) => gantt.title,
    MermaidTimeline(:final timeline) => timeline.title,
    MermaidJourney(:final journey) => journey.title,
    MermaidQuadrant(:final chart) => chart.title,
    MermaidXyChart(:final chart) => chart.title,
    MermaidPacket(:final chart) => chart.title,
    MermaidRadar(:final chart) => chart.title,
    MermaidTreemap(:final chart) => chart.title,
    _ => null,
  };
  final trimmed = title?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

/// A fence marker, wherever a container puts it: after a quote's `>`s and
/// a list item's marker, as the read view draws a diagram there too.
final RegExp _fence = RegExp(
  r'^[ \t>]*(?:(?:[-+*]|\d{1,9}[.)])[ \t]+)?[ \t>]*(`{3,}|~{3,})(.*)$',
);

/// Which of the note's `mermaid` fences — 1 for the first — opens on line
/// [open] (0-based) of a note of [lineCount] lines read by [lineAt]; null
/// when none opens there.
///
/// Every fence's body is stepped over, whatever its language: a `mermaid`
/// fence written inside a longer Markdown fence is text, not a diagram.
int? mermaidNumberAt(
  String Function(int line) lineAt,
  int lineCount,
  int open,
) {
  var number = 0;
  ({String char, int length})? inside;
  final last = open < lineCount ? open : lineCount - 1;
  for (var line = 0; line <= last; line++) {
    final match = _fence.firstMatch(lineAt(line));
    if (match == null) continue;
    final run = match.group(1)!;
    final info = match.group(2)!.trim();
    final opened = inside;
    if (opened != null) {
      final closes =
          run[0] == opened.char && run.length >= opened.length && info.isEmpty;
      if (closes) inside = null;
      continue;
    }
    // A backtick fence's info string cannot hold a backtick.
    if (run[0] == '`' && info.contains('`')) continue;
    inside = (char: run[0], length: run.length);
    final language = info.split(RegExp(r'\s')).first.toLowerCase();
    if (language != 'mermaid') continue;
    number++;
    if (line == open) return number;
  }
  return null;
}

/// The file name, without its extension, of a diagram of the note named
/// [note]: `Note - Title` when the diagram has a [title], `Note - Diagram 2`
/// when it is the note's [number]th, `Note - Diagram` when neither is
/// known. [word] is the interface's word for a diagram.
String diagramFileStem({
  required String note,
  required String word,
  String? title,
  int? number,
}) {
  final what = title ?? (number == null ? word : '$word $number');
  return sanitizeName('$note - $what', fallback: word);
}
