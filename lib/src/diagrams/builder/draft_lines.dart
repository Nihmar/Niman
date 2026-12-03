/// The lines of a fence's body, with what no builder keeps refused at the
/// door (#1415).
library;

import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';

/// A line of a body that is not blank: its 1-based number and its text
/// without the indentation.
typedef BodyLine = ({int number, String text});

/// The non-blank lines of [body].
///
/// Throws a [DraftUnsupported] for a front matter, a `%%` comment or a
/// `%%{ }%%` directive: the drawing parser drops all three, so a builder
/// that wrote the diagram back would drop them silently.
List<BodyLine> readBodyLines(String body) {
  final raw = body.split('\n');
  final lines = <BodyLine>[];
  for (var i = 0; i < raw.length; i++) {
    final text = raw[i].trim();
    if (i == 0 && text == '---') {
      throw const DraftUnsupported(1, DraftIssue.frontMatter);
    }
    if (stripMermaidComment(raw[i]) != raw[i]) {
      throw DraftUnsupported(
        i + 1,
        text.startsWith('%%{') ? DraftIssue.directive : DraftIssue.comment,
        text,
      );
    }
    if (text.isNotEmpty) lines.add((number: i + 1, text: text));
  }
  return lines;
}

/// The first word of [text]: what the drawing parser reads as a keyword.
String firstWord(String text) =>
    RegExp('^[A-Za-z_][A-Za-z0-9_-]*').firstMatch(text)?.group(0) ?? '';
