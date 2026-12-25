/// What a whiteboard puts in the index: what it names (#1612) — each file
/// card, each group's background, and the links, embeds and pictures of each
/// text card — and its words and tags (#1614).
library;

import 'dart:convert';
import 'dart:io';

import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/db/index_columns.dart';
import 'package:niman/src/db/index_note_content.dart' show openTasksOf;
import 'package:niman/src/links/link_kind.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/resolver.dart' show LinkQuery;
import 'package:niman/src/markdown/note_load.dart';
import 'package:niman/src/markdown/note_references.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_targets.dart';
import 'package:niman/src/whiteboard/whiteboard_texts.dart';
import 'package:path/path.dart' as p;

/// One edge a whiteboard makes: the query it asks the resolver and the kind
/// its `note_links` row is kept under. The path of a card is asked as it is
/// written ([LinkKind.canvasPath]).
typedef WhiteboardLink = ({LinkQuery query, LinkKind kind});

/// What the index keeps of a whiteboard: its links and uses, the tags of its
/// text cards, how many boxes of those are still to tick, and its words, null
/// for a file that is no JSON Canvas.
typedef WhiteboardContent = ({
  List<WhiteboardLink> links,
  Set<String> tags,
  int openTasks,
  IndexColumns? columns,
});

const WhiteboardContent _nothing = (
  links: [],
  tags: {},
  openTasks: 0,
  columns: null,
);

/// What the index keeps of [doc], the whiteboard at [whiteboardPath], a file
/// of [bytes] bytes. Its words are stemmed in the languages of the [library]:
/// a whiteboard has no property to name one of its own.
WhiteboardContent whiteboardContentOf(
  WhiteboardDocument doc,
  String whiteboardPath, {
  Set<StemLanguage> library = const {},
  int bytes = 0,
}) {
  final links = <WhiteboardLink>[];
  final tags = <String>{};
  var openTasks = 0;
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
    tags.addAll(references.tags);
    openTasks += openTasksOf(text);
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
  return (
    links: links,
    tags: tags,
    openTasks: openTasks,
    columns: IndexColumns.of(
      title: p.basenameWithoutExtension(whiteboardPath),
      aliases: const [],
      headings: const [],
      tags: tags,
      text: [for (final (card: _, :text) in whiteboardTextsOf(doc)) text]
          .join('\n\n'),
      library: library,
      bytes: bytes,
    ),
  );
}

/// What the index keeps of the whiteboards at [paths], library-relative, in
/// the library at [root], read off the UI isolate, all on one: null for one
/// that could not be read, which another program may hold for a moment, and
/// nothing for one that is no JSON Canvas.
Future<List<WhiteboardContent?>> readWhiteboardContents(
  String root,
  List<String> paths, [
  Set<StemLanguage> library = const {},
]) => IsolateGauge.run(
  () async => [
    for (final path in paths)
      await _contentOf(p.join(root, path), path, library),
  ],
  'content of ${paths.length} whiteboard(s)',
);

Future<WhiteboardContent?> _contentOf(
  String path,
  String rel,
  Set<StemLanguage> library,
) async {
  final List<int> bytes;
  try {
    bytes = await File(path).readAsBytes();
  } on FileSystemException {
    return null;
  }
  try {
    return whiteboardContentOf(
      WhiteboardDocument.parse(utf8.decode(bytes)),
      rel,
      library: library,
      bytes: bytes.length,
    );
  } on FormatException {
    return _nothing;
  } on WhiteboardParseException {
    return _nothing;
  }
}
