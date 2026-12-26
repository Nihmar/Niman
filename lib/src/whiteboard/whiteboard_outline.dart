/// A whiteboard read as an outline (#1611): the group each card is in, what a
/// group holds, the order the cards are read in, and what a card is called.
///
/// JSON Canvas keeps no list of a group's members: a group holds what lies
/// inside it. This is the one place that decides what *inside* means, for the
/// List, the surface, the links and a comparison alike.
library;

import 'dart:math' as math;

import 'package:niman/src/markdown/inline/inline_parser.dart';
import 'package:niman/src/markdown/read_block.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:path/path.dart' as p;

/// The groups of a whiteboard and what each holds.
///
/// A card is in the smallest group that holds its centre. A group is in
/// another by the same rule, and only in a larger one (of two of the same
/// size, in the one drawn first), so no group is ever inside itself.
final class WhiteboardOutline {
  new _(this._groupOf, this._childrenOf, this._outside);

  /// The outline of [nodes], in the order of the file.
  factory of(Iterable<WhiteboardNode> nodes) {
    final all = [...nodes];
    // Smallest first: the first group that holds a centre is the innermost.
    // Of two of the same size the one later in the file is drawn over the
    // other, and is the inner one.
    final groups =
        [
          for (final (at, node) in all.indexed)
            if (node.isGroup) (at: at, node: node),
        ]..sort((a, b) {
          final bySize = _areaOf(a.node).compareTo(_areaOf(b.node));
          return bySize != 0 ? bySize : b.at - a.at;
        });
    final rank = {for (final (at, group) in groups.indexed) group.node.id: at};
    final groupOf = <String, WhiteboardNode>{};
    final childrenOf = <String, List<WhiteboardNode>>{};
    final outside = <WhiteboardNode>[];
    for (final node in all) {
      final from = node.isGroup ? rank[node.id]! + 1 : 0;
      WhiteboardNode? holder;
      for (var at = from; at < groups.length; at++) {
        if (_holds(groups[at].node, node)) {
          holder = groups[at].node;
          break;
        }
      }
      if (holder == null) {
        outside.add(node);
      } else {
        // A file may give a card the id of a group: the group keeps it, or it
        // could be found inside itself.
        if (node.isGroup || !rank.containsKey(node.id)) {
          groupOf[node.id] = holder;
        }
        (childrenOf[holder.id] ??= []).add(node);
      }
    }
    return WhiteboardOutline._(groupOf, childrenOf, outside);
  }

  final Map<String, WhiteboardNode> _groupOf;
  final Map<String, List<WhiteboardNode>> _childrenOf;
  final List<WhiteboardNode> _outside;

  /// The innermost group the card or group [id] is in, or null outside them
  /// all.
  WhiteboardNode? groupOf(String id) => _groupOf[id];

  /// The groups [id] is in, the outermost first.
  List<WhiteboardNode> groupsAround(String id) {
    final around = <WhiteboardNode>[];
    for (var at = _groupOf[id]; at != null; at = _groupOf[at.id]) {
      around.add(at);
    }
    return around.reversed.toList();
  }

  /// What is directly in the group [id], in the order of the file: its cards
  /// and the groups in it, not what those hold.
  List<WhiteboardNode> childrenOf(String id) =>
      List.unmodifiable(_childrenOf[id] ?? const []);

  /// Everything inside the group [id], the groups in it and what they hold
  /// included: what moves with it.
  List<WhiteboardNode> membersOf(String id) {
    final members = <WhiteboardNode>[];
    final waiting = <String>[id];
    while (waiting.isNotEmpty) {
      for (final child
          in _childrenOf[waiting.removeLast()] ?? const <WhiteboardNode>[]) {
        members.add(child);
        if (child.isGroup) waiting.add(child.id);
      }
    }
    return members;
  }

  /// The cards and groups in no group, in the order of the file.
  List<WhiteboardNode> get outside => List.unmodifiable(_outside);

  static double _areaOf(WhiteboardNode node) => node.width * node.height;

  static bool _holds(WhiteboardNode group, WhiteboardNode node) {
    final x = node.x + node.width / 2;
    final y = node.y + node.height / 2;
    return x >= group.x &&
        y >= group.y &&
        x <= group.x + group.width &&
        y <= group.y + group.height;
  }
}

/// [nodes] in the order they are read: by rows from the top, each row from
/// the left.
///
/// A row is what starts above the middle of its highest card, so cards laid
/// out by hand beside each other, a few units up or down, are one row.
List<WhiteboardNode> whiteboardReadingOrder(Iterable<WhiteboardNode> nodes) {
  final waiting = [...nodes.indexed]
    ..sort((a, b) {
      final byTop = a.$2.y.compareTo(b.$2.y);
      if (byTop != 0) return byTop;
      final byLeft = a.$2.x.compareTo(b.$2.x);
      return byLeft != 0 ? byLeft : a.$1 - b.$1;
    });
  final ordered = <WhiteboardNode>[];
  for (var at = 0; at < waiting.length;) {
    final first = waiting[at].$2;
    final middle = first.y + first.height / 2;
    var end = at + 1;
    while (end < waiting.length && waiting[end].$2.y < middle) {
      end++;
    }
    final row = waiting.sublist(at, end)
      ..sort((a, b) {
        final byLeft = a.$2.x.compareTo(b.$2.x);
        if (byLeft != 0) return byLeft;
        final byTop = a.$2.y.compareTo(b.$2.y);
        return byTop != 0 ? byTop : a.$1 - b.$1;
      });
    ordered.addAll([for (final (_, node) in row) node]);
    at = end;
  }
  return ordered;
}

/// What the card or group [node] is called: a text's first line without its
/// marks, a note's name, any other file's name with its extension, a page's
/// title if the file has one for it, else its host, a group's label.
///
/// Empty for one that has none — a text card with nothing in it, a group
/// without a label, a kind this version does not know — which the reader of
/// the name says in words of its own.
String whiteboardNodeName(WhiteboardNode node) => switch (node.type) {
  'text' => whiteboardTextLines(node.text ?? '').firstOrNull ?? '',
  'file' => whiteboardFileName(node.file ?? ''),
  'link' => switch (node.extra['title']) {
    final String title when title.trim().isNotEmpty => title.trim(),
    _ => whiteboardHostOf(node.url ?? ''),
  },
  'group' => (node.label ?? '').trim(),
  _ => '',
};

/// The name the file at [path] is shown by: a note's without its extension,
/// any other file's with it.
String whiteboardFileName(String path) {
  final name = p.posix.basename(path.replaceAll(r'\', '/').trim());
  final lower = name.toLowerCase();
  for (final extension in const ['.md', '.markdown']) {
    if (lower.endsWith(extension) && lower.length > extension.length) {
      return name.substring(0, name.length - extension.length);
    }
  }
  return name;
}

/// The host of [url] without its `www.`, or the address as written when it
/// names none (`mailto:`, a text that is no address).
String whiteboardHostOf(String url) {
  final written = url.trim();
  final host = Uri.tryParse(written)?.host ?? '';
  if (host.isEmpty) return written;
  return host.startsWith('www.') ? host.substring(4) : host;
}

/// The lines of the Markdown [text] that say something, as a reader sees
/// them: without the marks of a heading, a list, a quote or a box to tick,
/// nor those of emphasis and links. Lazy: asking for the first line reads no
/// other.
Iterable<String> whiteboardTextLines(String text) sync* {
  var start = 0;
  while (start < text.length) {
    var end = text.indexOf('\n', start);
    if (end < 0) end = text.length;
    final line = text
        .substring(start, math.min(end, start + _longestLine))
        .trim();
    start = end + 1;
    if (line.isEmpty || _onlyMarks.hasMatch(line)) continue;
    final written = line.replaceFirst(_lineMarks, '').trim();
    if (written.isEmpty) continue;
    final read = ReadInline.plainOf(InlineParser(written).parse()).trim();
    if (read.isNotEmpty) yield read;
  }
}

/// As much of a line as a name is read from: a chapter may be one line.
const int _longestLine = 500;

/// A rule, a fence, or a table's second line: marks with no words.
final RegExp _onlyMarks = RegExp(
  r'^(?:[-*_=\s]{3,}|(?:`{3,}|~{3,}).*|[|:\-\s]+)$',
);

/// What opens a line and is not part of what it says: quotes and callouts, a
/// heading's hashes, a list's mark and a box to tick.
final RegExp _lineMarks = RegExp(
  r'^(?:>\s*)*(?:\[![^\]]*\][+-]?\s*)?(?:#{1,6}\s+|(?:[-*+]|\d+[.)])\s+(?:\[.\]\s+)?)?',
);
