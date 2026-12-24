/// What a whiteboard names in the link index (#1612): each file card, each
/// group's background, and the links and embeds of each text card.
library;

import 'dart:io';

import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/links/link_definitions.dart' show linkDefinitionsOf;
import 'package:niman/src/links/link_kind.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/resolver.dart' show LinkQuery;
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_targets.dart';

/// One edge a whiteboard makes: the query it asks the resolver and the kind
/// its `note_links` row is kept under.
typedef WhiteboardLink = ({LinkQuery query, LinkKind kind});

/// The links and uses of [doc], written in the whiteboard at [whiteboardPath].
List<WhiteboardLink> whiteboardLinksOf(
  WhiteboardDocument doc,
  String whiteboardPath,
) {
  final links = <WhiteboardLink>[];
  for (final node in doc.nodes) {
    if (node.isFile) {
      final query = canvasFileQuery(node.file);
      if (query != null) {
        links.add((query: query, kind: LinkKind.canvasFile));
      }
    }
    if (node.isGroup) {
      final query = canvasFileQuery(node.background);
      if (query != null) {
        links.add((query: query, kind: LinkKind.canvasBackground));
      }
    }
    if (node.isText) {
      final text = node.text ?? '';
      for (final link in [
        ...parseLinks(text, includeEmbeds: true),
        ...linkDefinitionsOf(text),
      ]) {
        switch (link) {
          case WikiLink(:final ref):
            if (ref.target.trim().isEmpty) continue;
            links.add((
              query: (
                target: ref.target,
                from: whiteboardPath,
                markdown: false,
              ),
              kind: LinkKind.canvasWiki,
            ));
          case MarkdownLink():
            final query = linkQueryOf(link, whiteboardPath);
            if (query != null) {
              links.add((query: query, kind: LinkKind.canvasMd));
            }
        }
      }
    }
  }
  return links;
}

/// What reading one whiteboard for its links answered: whether it parsed and
/// its links.
typedef WhiteboardLinksRead = ({bool parsed, List<WhiteboardLink> links});

/// Reads the whiteboard at absolute [path], library-relative [rel], off the
/// UI isolate for its links; a file that cannot be read or parsed answers no
/// links.
Future<WhiteboardLinksRead> readWhiteboardLinks(String path, String rel) =>
    IsolateGauge.run(() async {
      try {
        final text = await File(path).readAsString();
        final doc = WhiteboardDocument.parse(text);
        return (parsed: true, links: whiteboardLinksOf(doc, rel));
      } on Object {
        return (parsed: false, links: const <WhiteboardLink>[]);
      }
    }, 'whiteboard links "$rel"');
