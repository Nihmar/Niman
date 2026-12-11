/// Renaming a tag in a note's frontmatter `tags:`, in place (#1459).
///
/// Like `edit.dart`, the edit is made on the text the person wrote: the
/// YAML parser says where each tag sits, and only those characters change —
/// the list's style (block, flow, comma-separated), its quotes, its comments
/// and every other key stay as they were.
///
/// A rename onto a tag the list already holds (a merge) takes the renamed
/// entry out instead of writing the tag twice.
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
/// what follows [from] in its name, and a `#` written in front of it. An
/// entry that would become a tag the list holds already is removed.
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
  final items = <_Item>[];
  _collect(tags, null, base, items);
  // `tags: work, personal` is one string: the reader splits it, and so
  // does this — but only when it is the field's one value, as there.
  final comma =
      items.length == 1 && '${items.single.scalar.value}'.contains(',');
  final entries = _entriesOf(items, comma: comma);
  _decideDrops(entries, from, to);
  final edits = _editsOf(text, entries, items, base, comma: comma);
  // Two entries that cannot both be taken out of the same place (their
  // ranges meet): the renames are written and the repeats left.
  if (_overlap(edits)) {
    for (final entry in entries) {
      entry.drop = false;
    }
    return _editsOf(text, entries, items, base, comma: comma);
  }
  return edits;
}

/// A scalar of the `tags` value, with the list it is an item of and where it
/// stands in the text.
typedef _Item = ({YamlScalar scalar, YamlList? list, int start, int end});

/// One tag as written: where it stands in the text and what it becomes.
final class _Entry {
  _Entry(this.item, this.start, this.piece);

  /// The scalar it is in, by position among the items.
  final int item;

  /// Where the piece starts in the text.
  final int start;

  /// The piece as written between its delimiters.
  final String piece;

  /// The piece renamed, or null when it is not renamed.
  String? renamed;

  /// Whether the entry is taken out: it would repeat a tag of the list.
  bool drop = false;

  /// The tag the entry names now, normalized.
  String get name => normalizeTag(piece);

  /// The tag the entry names once renamed.
  String get finalName => normalizeTag(renamed ?? piece);
}

/// The scalars under [node], in order: a list's items, nested lists too.
void _collect(YamlNode node, YamlList? list, int base, List<_Item> out) {
  if (node is YamlScalar) {
    if (node.value != null) {
      out.add((
        scalar: node,
        list: list,
        start: base + node.span.start.offset,
        end: base + node.span.end.offset,
      ));
    }
  } else if (node is YamlList) {
    for (final item in node.nodes) {
      _collect(item, node, base, out);
    }
  }
}

/// The tags written in [items], in document order; none for a scalar that is
/// no list of tags anyone writes (a block scalar, an escape).
List<_Entry> _entriesOf(List<_Item> items, {required bool comma}) {
  final entries = <_Entry>[];
  for (var i = 0; i < items.length; i++) {
    final item = items[i];
    final quote = _quoteOf(item.scalar);
    final written = item.scalar.span.text;
    if (quote < 0 || written.contains('\n')) continue;
    final inner = written.substring(quote, written.length - quote);
    if (inner.contains(r'\')) continue;
    var at = item.start + quote;
    for (final piece in comma ? inner.split(',') : [inner]) {
      entries.add(_Entry(i, at, piece));
      at += piece.length + 1;
    }
  }
  return entries;
}

/// 1 for a quoted scalar, 0 for a plain one, -1 for a block scalar.
int _quoteOf(YamlScalar scalar) => switch (scalar.style) {
  ScalarStyle.DOUBLE_QUOTED || ScalarStyle.SINGLE_QUOTED => 1,
  ScalarStyle.PLAIN => 0,
  _ => -1,
};

/// Sets what each entry becomes, and which are taken out: a renamed entry
/// whose new name is one the list holds already — written as it is, or by an
/// entry renamed before it.
void _decideDrops(List<_Entry> entries, String from, String to) {
  final held = <String>{};
  for (final entry in entries) {
    entry.renamed = _renamedPiece(entry.piece, from, to);
    if (entry.renamed == null && entry.name.isNotEmpty) held.add(entry.name);
  }
  final kept = <String>{};
  for (final entry in entries) {
    if (entry.renamed == null) continue;
    final name = entry.finalName;
    if (held.contains(name) || !kept.add(name)) entry.drop = true;
  }
}

/// The text edits the [entries] make: a renamed entry's words replaced, a
/// dropped one's place taken out.
List<TextEdit> _editsOf(
  String text,
  List<_Entry> entries,
  List<_Item> items,
  int base, {
  required bool comma,
}) {
  TextEdit rename(_Entry e, String renamed) =>
      (start: e.start, end: e.start + e.piece.length, text: renamed);
  if (comma) {
    final item = items.single;
    // One string: rewritten whole when something goes, piece by piece else.
    if (entries.any((e) => e.drop)) {
      final quote = _quoteOf(item.scalar);
      return [
        (
          start: item.start + quote,
          end: item.end - quote,
          text: [
            for (final e in entries)
              if (!e.drop) (e.renamed ?? e.piece).trim(),
          ].join(', '),
        ),
      ];
    }
    return [
      for (final e in entries)
        if (e.renamed case final renamed?) rename(e, renamed),
    ];
  }
  final edits = <TextEdit>[];
  for (final entry in entries) {
    final renamed = entry.renamed;
    if (renamed == null) continue;
    // A repeat that cannot be taken out cleanly is renamed and left.
    final gone = entry.drop ? _takeOut(text, items[entry.item], base) : null;
    edits.add(gone ?? rename(entry, renamed));
  }
  return edits;
}

/// The edit that takes [item] out of its list, or null when it is not an
/// item of a list this knows how to leave well-formed.
TextEdit? _takeOut(String text, _Item item, int base) {
  final list = item.list;
  if (list == null) return null;
  if (list.style == CollectionStyle.BLOCK) {
    // The whole line, when it holds nothing but the item's dash and the item
    // (and maybe a comment after it).
    final lineStart = item.start <= 0
        ? 0
        : text.lastIndexOf('\n', item.start - 1) + 1;
    if (text.substring(lineStart, item.start).trim() != '-') return null;
    var lineEnd = text.indexOf('\n', item.end);
    lineEnd = lineEnd < 0 ? text.length : lineEnd + 1;
    final rest = text.substring(item.end, lineEnd).trim();
    if (rest.isNotEmpty && !rest.startsWith('#')) return null;
    return (start: lineStart, end: lineEnd, text: '');
  }
  final at = list.nodes.indexOf(item.scalar);
  if (list.nodes.length < 2) return null;
  if (at < list.nodes.length - 1) {
    // Up to where the next item starts: the item and its comma.
    final next = base + list.nodes[at + 1].span.start.offset;
    return (start: item.start, end: next, text: '');
  }
  // The last: from where the one before it ends, its comma included.
  final before = base + list.nodes[at - 1].span.end.offset;
  return (start: before, end: item.end, text: '');
}

/// Whether any two of [edits] touch.
bool _overlap(List<TextEdit> edits) {
  final sorted = [...edits]..sort((a, b) => a.start.compareTo(b.start));
  for (var i = 1; i < sorted.length; i++) {
    if (sorted[i].start < sorted[i - 1].end) return true;
  }
  return false;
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
