/// What a whiteboard says about a note it links to (#1612), for *Links to
/// this note*: the group its card is in, or the line of the text card around
/// the link.
library;

import 'dart:convert';
import 'dart:io';

import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/links/mentions.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';
import 'package:niman/src/whiteboard/whiteboard_targets.dart';
import 'package:path/path.dart' as p;

/// One place of a whiteboard that names a file: the id of its card, what it
/// names, and what a row says of it. The path of a card has no [LinkSpot]
/// rules: `file` is it as written, null for a link of a text.
typedef WhiteboardSpot = ({
  String card,
  String? file,
  LinkSpot? link,
  String context,
});

/// The places of the whiteboard [text] that name a file: its file cards, then
/// the links of its text cards, then their embeds, each in the order of the
/// file. None when it is no JSON Canvas.
///
/// A note with a card of its own is told by that card before a text that
/// mentions it.
List<WhiteboardSpot> whiteboardSpotsOf(String text) {
  final WhiteboardDocument doc;
  try {
    doc = WhiteboardDocument.parse(text);
  } on WhiteboardParseException {
    return const [];
  }
  final cards = <WhiteboardSpot>[];
  final links = <WhiteboardSpot>[];
  final embeds = <WhiteboardSpot>[];
  final outline = WhiteboardOutline.of(doc.nodes);
  for (final node in doc.nodes) {
    if (node.isFile && canvasFileQuery(node.file) != null) {
      cards.add((
        card: node.id,
        file: node.file,
        link: null,
        context: _groupNameOf(node, outline) ?? whiteboardNodeName(node),
      ));
    }
    if (!node.isText) continue;
    for (final spot in linkSpotsOf(node.text ?? '')) {
      (spot.embed ? embeds : links).add((
        card: node.id,
        file: null,
        link: spot,
        context: spot.context,
      ));
    }
  }
  return [...cards, ...links, ...embeds];
}

/// The places of the whiteboard at absolute [path], read off the UI isolate
/// ([whiteboardSpotsOf]).
Future<List<WhiteboardSpot>> readWhiteboardSpots(String path) =>
    IsolateGauge.run(
      () async => whiteboardSpotsOf(
        utf8.decode(await File(path).readAsBytes(), allowMalformed: true),
      ),
      'whiteboard spots "${p.basename(path)}"',
    );

/// The first of [spots], places of the whiteboard at [whiteboardPath], that
/// names the row [targetId], or null when none does. [root] is the absolute
/// path of the library.
Future<Mention?> whiteboardMentionOf(
  List<WhiteboardSpot> spots, {
  required String whiteboardPath,
  required int targetId,
  required LinkResolver resolver,
  String? root,
}) async {
  CanvasFileUse useOf(String file) => (file: file, whiteboard: whiteboardPath);
  LinkQuery queryOf(LinkSpot link) =>
      (target: link.target, from: whiteboardPath, markdown: link.markdown);
  final files = await resolveCanvasUses(
    [
      for (final spot in spots)
        if (spot.file case final file?) useOf(file),
    ],
    resolver,
    root: root,
  );
  final links = await resolver.resolveQueries({
    for (final spot in spots)
      if (spot.link case final link?) queryOf(link),
  });
  for (final spot in spots) {
    final note = switch (spot) {
      (file: final file?, card: _, link: _, context: _) => files[useOf(file)],
      (link: final link?, card: _, file: _, context: _) =>
        switch (links[queryOf(link)]) {
          ResolvedNote(:final note) => note,
          _ => null,
        },
      _ => null,
    };
    if (note?.id != targetId) continue;
    return Mention(
      context: spot.context,
      embed: spot.link?.embed ?? false,
      anchor: spot.card,
    );
  }
  return null;
}

/// The name of the innermost group around [node] that has one.
String? _groupNameOf(WhiteboardNode node, WhiteboardOutline outline) => outline
    .groupsAround(node.id)
    .map(whiteboardNodeName)
    .where((name) => name.isNotEmpty)
    .lastOrNull;
