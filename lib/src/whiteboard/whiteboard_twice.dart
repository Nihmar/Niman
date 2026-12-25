/// The texts a merge kept twice, and settling them (#1616).
///
/// The file says it by itself: the copy a merge puts beside a card has an id
/// made of the card's, so any device, at any time, sees the two together with
/// nothing else kept anywhere.
library;

import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_ids.dart';
import 'package:niman/src/whiteboard/whiteboard_rewriting.dart';

/// What becomes of a text kept twice.
enum WhiteboardTextChoice {
  /// The card keeps what it holds, and the copy goes.
  first,

  /// The card takes the copy's text, and the copy goes.
  second,

  /// Both stay, as two cards that have nothing more to do with each other.
  both,
}

/// A card and the copy of it with the other text.
typedef WhiteboardTextTwice = ({WhiteboardNode card, WhiteboardNode copy});

const int _tail = 8;
final RegExp _hex = RegExp(r'^[0-9a-f]+$');

/// The id of the copy of the card [id] that holds [text], not in [taken]: the
/// same for the same two, so that merging the same files again, or on another
/// device, gives the same whiteboard.
String whiteboardCopyId(String id, String text, Set<String> taken) {
  for (var round = 0; ; round++) {
    final made = derivedWhiteboardId('$round\n$id\n$text', const {});
    final copy = '$id~${made.substring(0, _tail)}';
    if (!taken.contains(copy)) return copy;
  }
}

/// The texts [document] has twice, in the order of the file.
List<WhiteboardTextTwice> whiteboardTextsTwice(WhiteboardDocument document) => [
  for (final copy in document.nodes)
    if (_cardOf(document, copy) case final card?) (card: card, copy: copy),
];

WhiteboardNode? _cardOf(WhiteboardDocument document, WhiteboardNode copy) {
  final id = copy.id;
  final at = id.length - _tail - 1;
  // Turned into a note, the copy is settled.
  if (at < 1 || id[at] != '~' || !copy.isText) return null;
  if (!_hex.hasMatch(id.substring(at + 1))) return null;
  final card = document.node(id.substring(0, at));
  final repeated = document.duplicateIds;
  return card == null || repeated.contains(id) || repeated.contains(card.id)
      ? null
      : card;
}

/// [text] with the copies settled as [choices] says, by the copy's id. The
/// arrows of a card that goes are those of the one that stays; one between
/// the two goes. A copy that is not there any more is passed over.
String settleWhiteboardTexts(
  String text,
  Map<String, WhiteboardTextChoice> choices,
) {
  // The copy of a copy before the copy it is of, whose id it needs.
  final ids = choices.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  var document = WhiteboardDocument.parse(text);
  for (final id in ids) {
    final twice = whiteboardTextsTwice(document)
        .where((twice) => twice.copy.id == id)
        .firstOrNull;
    if (twice != null) document = _settled(document, twice, choices[id]!);
  }
  return document.text;
}

WhiteboardDocument _settled(
  WhiteboardDocument document,
  WhiteboardTextTwice twice,
  WhiteboardTextChoice choice,
) {
  final (:card, :copy) = twice;
  // An id of its own: it is a card like any other from here on.
  final into = choice == WhiteboardTextChoice.both
      ? newWhiteboardId({
          for (final node in document.nodes) node.id,
          for (final edge in document.edges) edge.id,
        })
      : card.id;
  String moved(String id) => id == copy.id ? into : id;
  return rewriteWhiteboard(
    document,
    nodes: [
      for (final (at, node) in document.nodes.indexed)
        if (node.id == copy.id) ...[
          if (choice == WhiteboardTextChoice.both)
            WhiteboardItem.kept(at, {'id': into}),
        ] else if (node.id == card.id && choice == WhiteboardTextChoice.second)
          WhiteboardItem.kept(at, {
            'type': 'text',
            'text': copy.text ?? '',
            'file': null,
            'subpath': null,
            'url': null,
          })
        else
          WhiteboardItem.kept(at),
    ],
    edges: [
      for (final (at, edge) in document.edges.indexed)
        if (edge.fromNode == edge.toNode ||
            moved(edge.fromNode) != moved(edge.toNode))
          WhiteboardItem.kept(at, {
            if (edge.fromNode == copy.id) 'fromNode': into,
            if (edge.toNode == copy.id) 'toNode': into,
          }),
    ],
  );
}
