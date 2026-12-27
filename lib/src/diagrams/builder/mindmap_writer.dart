/// Writes a [MindMapDraft] as the body of a ```` ```mermaid ```` fence
/// (#1585).
library;

import 'package:niman/src/diagrams/builder/draft_text.dart';
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';

/// The body of a mind map's fence for [draft]: the header, then a topic a
/// line, indented two spaces and two more for each it hangs from, with no
/// line ending after the last.
///
/// A topic with no outline is its text alone where that reads back as it
/// is. With a bracket, a quote or a comment's mark in it it is quoted, and
/// so written in the rounded box Niman draws such a topic in.
String writeMindMap(MindMapDraft draft) => [
  ...draft.preamble,
  'mindmap',
  for (final line in draft.kept) '  $line',
  for (final topic in draft.topics) ...[
    '${'  ' * (topic.depth + 1)}${_topic(topic)}',
    for (final line in topic.kept) '${'  ' * (topic.depth + 2)}$line',
  ],
].join('\n');

/// What a text with no brackets round it may not hold: the brackets, what
/// starts an icon or a class, and what would close the fence.
final RegExp _needsQuotes = RegExp(r'[()\[\]{}]|:::|^(?:::|`|~)');

String _topic(MindTopicDraft topic) {
  final label = topic.label.isEmpty ? '#32;' : topic.label;
  if (topic.shape == MindShape.plain &&
      topic.label.isNotEmpty &&
      !_needsQuotes.hasMatch(label) &&
      encodeDraftText(label) == label) {
    return label;
  }
  final shape = topic.shape == MindShape.plain
      ? MindShape.rounded
      : topic.shape;
  final text = topic.label.isEmpty ? '"#32;"' : quoteDraftText(label);
  return '${topic.name}${shape.open}$text${shape.close}';
}
