/// What the tidy would change in a note, as a list of issues one can fix one
/// at a time (#1464).
///
/// The rules are branches of one pass (`formatMarkdown`), so an issue is not a
/// rule that fired but a place the pass writes differently: the note and its
/// tidied self are compared line by line, and each stretch of lines that
/// differs is one issue, with the lines it has and the lines it would have.
library;

import 'package:niman/src/diff/line_diff.dart';
import 'package:niman/src/editor/markdown_format.dart';
import 'package:niman/src/lint/lint_rule.dart';

/// One stretch of lines the tidy writes differently.
final class LintIssue {
  /// The lines [removed], from the 0-based [line], that the tidy writes as
  /// [added].
  const new({required this.line, required this.removed, required this.added});

  /// The first line of the stretch, counted from 0; for lines the tidy only
  /// adds (a blank line between two blocks), the line they are put before.
  final int line;

  /// The lines the note has there, none when the tidy only adds.
  final List<String> removed;

  /// The lines the tidy writes there, none when it only takes lines away.
  final List<String> added;
}

/// The issues of [text] — its line endings `\n` — under [rules]: none when it
/// is tidy already.
///
/// A difference no line shows — a note that does not end with a line break —
/// is one issue on the last line, which [fixedIssue] answers with the whole
/// tidy.
List<LintIssue> lintIssues(String text, Set<LintRule> rules) {
  final tidied = formatMarkdown(text, rules: rules);
  if (tidied == text) return const <LintIssue>[];
  final issues = <LintIssue>[];
  var removed = <String>[];
  var added = <String>[];
  var old = 0;
  var at = 0;
  void close() {
    if (removed.isEmpty && added.isEmpty) return;
    issues.add(LintIssue(line: at, removed: removed, added: added));
    removed = <String>[];
    added = <String>[];
  }

  for (final diff in diffLines(text, tidied)) {
    switch (diff.kind) {
      case DiffKind.same:
        close();
        old++;
      case DiffKind.removed:
        if (removed.isEmpty && added.isEmpty) at = old;
        removed.add(diff.text);
        old++;
      case DiffKind.added:
        if (removed.isEmpty && added.isEmpty) at = old;
        added.add(diff.text);
    }
  }
  close();
  if (issues.length > 1) return _merged(splitLines(text), issues);
  if (issues.isEmpty) {
    final lines = splitLines(text);
    final last = lines.isEmpty ? 0 : lines.length - 1;
    return <LintIssue>[
      LintIssue(
        line: last,
        removed: lines.isEmpty ? const <String>[] : <String>[lines.last],
        added: lines.isEmpty ? const <String>[] : <String>[lines.last],
      ),
    ];
  }
  return issues;
}

/// How many unchanged lines may stand between two stretches that are still
/// one issue: the diff splits a change that moves a line past a blank one in
/// two, and the first half alone would leave the line twice.
const int _gap = 1;

/// [issues] with the ones a few unchanged lines of [lines] apart made one.
List<LintIssue> _merged(List<String> lines, List<LintIssue> issues) {
  final out = <LintIssue>[];
  for (final issue in issues) {
    if (out.isNotEmpty) {
      final last = out.last;
      final end = last.line + last.removed.length;
      if (issue.line - end <= _gap) {
        final between = lines.sublist(end, issue.line);
        out[out.length - 1] = LintIssue(
          line: last.line,
          removed: <String>[...last.removed, ...between, ...issue.removed],
          added: <String>[...last.added, ...between, ...issue.added],
        );
        continue;
      }
    }
    out.add(issue);
  }
  return out;
}

/// [text] with [issue] fixed: its lines written as the tidy writes them, the
/// rest as it is. [tidied], the whole tidy, answers for an issue that is no
/// line's.
String fixedIssue(String text, LintIssue issue, {required String tidied}) {
  final lines = splitLines(text);
  final end = issue.line + issue.removed.length;
  if (issue.line > lines.length || end > lines.length) return tidied;
  lines.replaceRange(issue.line, end, issue.added);
  final fixed = lines.isEmpty ? '' : '${lines.join('\n')}\n';
  return fixed == text ? tidied : fixed;
}
