/// Renaming a tag in a note's text (#1459).
///
/// One note's text in, the same text with the tag renamed — in the
/// frontmatter's `tags:` and in every inline `#tag` — and with every other
/// character untouched; no index, no I/O. The caller finds the notes to feed
/// it through the index (`TagSource.pathsUnderTag`, never a scan) and writes
/// the changed ones back through the library's write path.
///
/// A rename is a merge when the new name is a tag already: the notes of the
/// two simply carry the same tag after it, and a note that had both carries
/// it twice, which the index counts once.
library;

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/frontmatter/parser.dart' show normalizeTag;
import 'package:niman/src/frontmatter/tag_rename.dart';
import 'package:niman/src/markdown/tag_spans.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';

/// The characters a tag name is made of, as the editor's `#tag` reads one.
final RegExp _tagName = RegExp(
  r'^[\p{L}\p{N}_-]+(/[\p{L}\p{N}_-]+)*$',
  unicode: true,
);

/// The tag [raw] names, normalized ([normalizeTag]), or null when no tag is
/// written that way: empty, or with a character a `#tag` is not made of, or
/// an empty part (`a//b`, `/a`).
String? validTagName(String raw) {
  final name = normalizeTag(raw);
  return _tagName.hasMatch(name) ? name : null;
}

/// [text] with the tag [from], and the tags nested under it, renamed to
/// [to]; null when the note has none of them (so a caller can skip the
/// write).
///
/// [from] and [to] are normalized names ([validTagName]). A nested tag keeps
/// what follows [from] as it was written: renaming `work` to `job` takes
/// `#Work/Plans` to `#job/Plans`.
String? renameTagInText(String text, String from, String to) => _renamed(text, [
  ...frontmatterTagEdits(text, from, to),
  ..._inlineEdits(text, from, to),
]);

List<TextEdit> _inlineEdits(String text, String from, String to) => [
  for (final span in inlineTagSpansOf(text))
    if (_under(span.name, from))
      (
        start: span.start,
        end: span.end,
        text: '#$to${span.name.substring(from.length)}',
      ),
];

String? _renamed(String text, List<TextEdit> edits) {
  if (edits.isEmpty) return null;
  edits.sort((a, b) => a.start.compareTo(b.start));
  final buffer = StringBuffer();
  var cursor = 0;
  for (final edit in edits) {
    buffer
      ..write(text.substring(cursor, edit.start))
      ..write(edit.text);
    cursor = edit.end;
  }
  buffer.write(text.substring(cursor));
  final renamed = buffer.toString();
  return renamed == text ? null : renamed;
}

/// Whether [name], as written, is [tag] or a tag nested under it.
bool _under(String name, String tag) {
  final folded = name.toLowerCase();
  return folded == tag || folded.startsWith('$tag/');
}

/// [renameTagInText] in each text card of the whiteboard [text] (#1614): a
/// colour is `#` and six characters too, and nothing but a card's text is
/// looked at. Null when none has the tag, or the file is no JSON Canvas.
String? renameTagInWhiteboard(String text, String from, String to) {
  final WhiteboardDocument document;
  try {
    document = WhiteboardDocument.parse(text);
  } on WhiteboardParseException {
    return null;
  }
  final changes = <String, Map<String, Object?>>{
    for (final node in document.nodes)
      if (node.isText)
        if (_renamedInCard(node.text ?? '', from, to) case final renamed?)
          node.id: {'text': renamed},
  };
  if (changes.isEmpty) return null;
  final renamed = setNodesFields(text, changes);
  return renamed == text ? null : renamed;
}

/// The inline tags of a card alone: its text has no properties, whatever it
/// starts with.
String? _renamedInCard(String text, String from, String to) =>
    _renamed(text, _inlineEdits(text, from, to));

/// The tag renamed in the [text] of the note or whiteboard at [path], on a
/// background isolate: parsing a note is work the UI isolate does not do
/// (#1459).
Future<String?> renameTagInFileOffIsolate(
  String path,
  String text,
  String from,
  String to,
) => runApart(
  () => isWhiteboardPath(path)
      ? renameTagInWhiteboard(text, from, to)
      : renameTagInText(text, from, to),
);
