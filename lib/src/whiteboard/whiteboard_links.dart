/// What a whiteboard names in the link index (#1612): each file card, each
/// group's background, and the links, embeds and pictures of each text card.
library;

import 'dart:convert';
import 'dart:io';

import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/links/link_kind.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/resolver.dart' show LinkQuery;
import 'package:niman/src/markdown/note_load.dart';
import 'package:niman/src/markdown/note_references.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_targets.dart';
import 'package:path/path.dart' as p;

/// One edge a whiteboard makes: the query it asks the resolver and the kind
/// its `note_links` row is kept under. The path of a card is asked as it is
/// written ([LinkKind.canvasPath]).
typedef WhiteboardLink = ({LinkQuery query, LinkKind kind});

/// The links and uses of [doc], written in the whiteboard at [whiteboardPath].
List<WhiteboardLink> whiteboardLinksOf(
  WhiteboardDocument doc,
  String whiteboardPath,
) {
  final links = <WhiteboardLink>[];
  void path(String? written, LinkKind kind) {
    if (written == null || canvasFileQuery(written) == null) return;
    links.add((
      query: (target: written, from: whiteboardPath, markdown: true),
      kind: kind,
    ));
  }

  for (final node in doc.nodes) {
    if (node.isFile) path(node.file, LinkKind.canvasFile);
    if (node.isGroup) path(node.background, LinkKind.canvasBackground);
    if (!node.isText) continue;
    final text = node.text ?? '';
    // Read as the index reads a note's, so a card says what a note would.
    final references = noteReferencesOf(normalizedLineEndings(text));
    for (final link in [...references.links, ...references.embeds]) {
      final query = linkQueryOf(link, whiteboardPath);
      if (query == null) continue;
      links.add((
        query: query,
        kind: link is WikiLink ? LinkKind.canvasWiki : LinkKind.canvasMd,
      ));
    }
    for (final src in references.images) {
      final query = fileQueryOf(src, LinkKind.html, whiteboardPath);
      if (query != null) links.add((query: query, kind: LinkKind.html));
    }
  }
  return links;
}

/// The links of the whiteboards at [paths], library-relative, in the library
/// at [root], read off the UI isolate, all on one: null for one that could not
/// be read, which another program may hold for a moment, and none for one that
/// is no JSON Canvas.
Future<List<List<WhiteboardLink>?>> readWhiteboardLinks(
  String root,
  List<String> paths,
) => IsolateGauge.run(
  () async => [
    for (final path in paths) await _linksOf(p.join(root, path), path),
  ],
  'links of ${paths.length} whiteboard(s)',
);

Future<List<WhiteboardLink>?> _linksOf(String path, String rel) async {
  final List<int> bytes;
  try {
    bytes = await File(path).readAsBytes();
  } on FileSystemException {
    return null;
  }
  try {
    return whiteboardLinksOf(WhiteboardDocument.parse(utf8.decode(bytes)), rel);
  } on FormatException {
    return const [];
  } on WhiteboardParseException {
    return const [];
  }
}
