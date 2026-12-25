/// The words of a whiteboard (#1614): what the search looks in, and never the
/// JSON around them.
library;

import 'dart:convert';
import 'dart:io';

import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';

/// A piece of text of a whiteboard, and the id of the card or group a search
/// that finds it opens the whiteboard on.
typedef WhiteboardText = ({String card, String text});

/// The texts of [doc] in the order they are read: those of its cards and the
/// names of its groups, then the labels of its arrows, each at the card its
/// arrow leaves. An arrow to nothing is not drawn, and has none.
List<WhiteboardText> whiteboardTextsOf(WhiteboardDocument doc) => [
  for (final node in whiteboardReadingOrder(doc.nodes))
    if (_wordsOf(node) case final text? when text.trim().isNotEmpty)
      (card: node.id, text: text),
  for (final edge in doc.edges)
    if (edge.label case final label?
        when label.trim().isNotEmpty &&
            doc.node(edge.fromNode) != null &&
            doc.node(edge.toNode) != null)
      (card: edge.fromNode, text: label),
];

/// What was written on [node] itself: a file and a page are named, not written.
String? _wordsOf(WhiteboardNode node) => switch (node.type) {
  'text' => node.text,
  'group' => node.label,
  _ => null,
};

/// The texts of the whiteboard at absolute [path] ([whiteboardTextsOf]): none
/// for a file that cannot be read or is no JSON Canvas.
Future<List<WhiteboardText>> readWhiteboardTexts(String path) async {
  try {
    final text = utf8.decode(await File(path).readAsBytes());
    return whiteboardTextsOf(WhiteboardDocument.parse(text));
  } on FileSystemException {
    return const [];
  } on FormatException {
    return const [];
  } on WhiteboardParseException {
    return const [];
  }
}
