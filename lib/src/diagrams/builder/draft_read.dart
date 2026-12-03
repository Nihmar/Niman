/// The result of reading a block into the builder (#1415).
library;

import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_issue.dart';

/// What reading a fence's body gave: a [DraftOk] or a [DraftUnsupported].
sealed class DraftRead {
  const new();
}

/// The body is a diagram the builder holds exactly; writing [draft] draws
/// what the body drew.
final class DraftOk extends DraftRead {
  /// Wraps the [draft] that was read.
  const new(this.draft);

  /// What was read.
  final DiagramDraft draft;
}

/// The body holds something the builder cannot represent, so it is not
/// opened.
final class DraftUnsupported extends DraftRead implements Exception {
  /// Names the 1-based [line] of the body, counted from its first line (the
  /// one after the opening fence), and the [issue] on it.
  const new(this.line, this.issue, [this.detail]);

  /// The 1-based line of the body the issue is on.
  final int line;

  /// What the builder cannot hold.
  final DraftIssue issue;

  /// The line's text, or the drawing parser's message for a
  /// [DraftIssue.syntaxError]; null when there is nothing more to say.
  final String? detail;

  @override
  String toString() =>
      'Line $line: $issue${detail == null ? '' : ' ($detail)'}';
}
