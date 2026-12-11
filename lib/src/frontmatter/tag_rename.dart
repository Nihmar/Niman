/// Renaming a tag in a note's frontmatter `tags:`, in place (#1459).
///
/// Like `edit.dart`, the edit is made on the text the person wrote: the
/// YAML parser says where each tag sits, and only those characters change —
/// the list's style (block, flow, comma-separated), its quotes, its comments
/// and every other key stay as they were.
library;

import 'package:niman/src/frontmatter/parser.dart';
import 'package:yaml/yaml.dart';

/// One edit to a note's text: the characters `[start, end)` become `text`.
typedef TextEdit = ({int start, int end, String text});

/// The edits that rename the tag [from] — and the tags nested under it,
/// `from/x` — to [to] in the `tags:` of [text]'s frontmatter, in the text's
/// own offsets; none when the note has no such tag there.
///
/// [from] and [to] are normalized (`normalizeTag`). A tag keeps the case of
/// what follows [from] in its name, and a `#` written in front of it.
List<TextEdit> frontmatterTagEdits(String text, String from, String to) {
  final block = frontmatterBlock(text);
  if (block == null) return const [];
  // The YAML starts on the line after the opening fence.
  final base = text.indexOf('\n') + 1;
  final YamlNode doc;
  try {
    doc = loadYamlNode(block.text);
  } on Object {
    return const [];
  }
  if (doc is! YamlMap) return const [];
  YamlNode? tags;
  for (final MapEntry(:key, :value) in doc.nodes.entries) {
    final name = key is YamlNode ? key.value : key;
    if ('$name'.trim().toLowerCase() == 'tags') tags = value;
  }
  if (tags == null) return const [];
  final scalars = <YamlScalar>[];
  _collect(tags, scalars);
  // `tags: work, personal` is one string: the reader splits it, and so
  // does this — but only when it is the field's one value, as there.
  final comma = scalars.length == 1 && '${scalars.single.value}'.contains(',');
  final edits = <TextEdit>[];
  for (final scalar in scalars) {
    final span = scalar.span;
    final quote = switch (scalar.style) {
      ScalarStyle.DOUBLE_QUOTED || ScalarStyle.SINGLE_QUOTED => 1,
      ScalarStyle.PLAIN => 0,
      _ => -1,
    };
    // A block scalar (`|`, `>`) is no list of tags anyone writes.
    if (quote < 0 || span.text.contains('\n')) continue;
    final inner = span.text.substring(quote, span.text.length - quote);
    if (inner.contains(r'\')) continue;
    final start = base + span.start.offset + quote;
    var at = 0;
    for (final piece in comma ? inner.split(',') : [inner]) {
      final renamed = _renamedPiece(piece, from, to);
      if (renamed != null) {
        edits.add((
          start: start + at,
          end: start + at + piece.length,
          text: renamed,
        ));
      }
      at += piece.length + 1;
    }
  }
  return edits;
}

/// The scalars under [node], in order: a list's items, nested lists too.
void _collect(YamlNode node, List<YamlScalar> out) {
  if (node is YamlScalar) {
    if (node.value != null) out.add(node);
  } else if (node is YamlList) {
    for (final item in node.nodes) {
      _collect(item, out);
    }
  }
}

/// [piece], one tag as written between its delimiters, renamed — its
/// white space and `#` kept — or null when it is not [from] or under it.
String? _renamedPiece(String piece, String from, String to) {
  final lead = piece.length - piece.trimLeft().length;
  final tail = piece.length - piece.trimRight().length;
  if (lead + tail >= piece.length) return null;
  final hash = piece[lead] == '#' ? 1 : 0;
  final name = piece.substring(lead + hash, piece.length - tail);
  final folded = name.toLowerCase();
  final String rest;
  if (folded == from) {
    rest = '';
  } else if (folded.startsWith('$from/')) {
    rest = name.substring(from.length);
  } else {
    return null;
  }
  return '${piece.substring(0, lead + hash)}$to$rest'
      '${piece.substring(piece.length - tail)}';
}
