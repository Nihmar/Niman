/// The lines of a fence's body, its statements apart from what is kept as
/// it is written: comments, directives, a front matter (#1415, #1584).
library;

import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';
import 'package:niman/src/diagrams/sequence_comment.dart';

/// A line of a body that is not blank: its 1-based number and its text
/// without the indentation. A `kept` one is what the drawing parser drops: a
/// `%%` comment, a `%%{ }%%` directive, a front matter whole.
typedef BodyLine = ({int number, String text, bool kept});

/// The non-blank lines of [body]. A comment after a statement is a line of
/// its own, after it; in a sequence, one after a text is part of the text.
List<BodyLine> readBodyLines(String body) {
  final raw = body.split('\n');
  final lines = <BodyLine>[];
  var at = 0;
  if (raw.first.trim() == '---') {
    final close = raw.indexWhere((line) => line.trim() == '---', 1);
    if (close > 0) {
      lines.add((
        number: 1,
        text: [
          '---',
          for (final line in raw.sublist(1, close)) line.trimRight(),
          '---',
        ].join('\n'),
        kept: true,
      ));
      at = close + 1;
    }
  }
  var sawHeader = false;
  var isSequence = false;
  for (; at < raw.length; at++) {
    final statement = isSequence
        ? stripSequenceComment(raw[at])
        : stripMermaidComment(raw[at]);
    final comment = raw[at].substring(statement.length).trim();
    if (statement.trim().isNotEmpty) {
      if (!sawHeader) {
        sawHeader = true;
        isSequence = statement.trim().toLowerCase() == 'sequencediagram';
      }
      lines.add((number: at + 1, text: statement.trim(), kept: false));
    }
    if (comment.isNotEmpty) {
      lines.add((number: at + 1, text: comment, kept: true));
    }
  }
  return lines;
}

/// [lines] for a kind that keeps no line as it is written.
///
/// Throws a [DraftUnsupported] for the first that would have to be.
List<BodyLine> withoutKeptLines(List<BodyLine> lines) {
  for (final line in lines) {
    if (!line.kept) continue;
    throw DraftUnsupported(
      line.number,
      line.text.startsWith('---')
          ? DraftIssue.frontMatter
          : line.text.startsWith('%%{')
          ? DraftIssue.directive
          : DraftIssue.comment,
      line.text,
    );
  }
  return lines;
}
