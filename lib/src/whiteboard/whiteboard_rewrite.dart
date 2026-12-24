/// Rewriting a whiteboard after a rename or a move (#1612), with the edits of
/// #1608: only the fields that followed change, every other byte of the JSON
/// stays.
///
/// What followed is told by the index, asked before the move
/// ([WhiteboardMoved]): a card whose path only looks like the moved file's is
/// left as it is.
library;

import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/links/heading_naming.dart';
import 'package:niman/src/links/heading_rename.dart';
import 'package:niman/src/links/link_moves.dart';
import 'package:niman/src/links/moved_links.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/links/rewrite.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_targets.dart';

/// What a whiteboard names that is about to move.
final class WhiteboardMoved {
  /// The moved files, by the paths and the links that named them.
  const new({this.files = const {}, this.links = MovedLinks.none});

  /// The path of a card or a background as it is written -> the old path of
  /// the file it named.
  final Map<String, String> files;

  /// The links of the text cards that named one.
  final MovedLinks links;

  /// What the whiteboard [text] at [whiteboardPath] names in [moves], as
  /// [resolver] answers over the index as it was before the move. [root] is
  /// the absolute path of the library. Nothing when it is no JSON Canvas.
  static Future<WhiteboardMoved> of(
    String text, {
    required String whiteboardPath,
    required LinkMoves moves,
    required LinkResolver resolver,
    required String root,
  }) async {
    final doc = _parsed(text);
    if (doc == null) return const WhiteboardMoved();
    final resolved = await resolveCanvasFiles(
      {
        for (final node in doc.nodes)
          if (whiteboardFileOf(node) case final path?
              when moves.mayName(
                canvasFileQuery(path)?.target ?? '',
                markdown: true,
              ))
            path,
      },
      resolver,
      root: root,
      whiteboardPath: whiteboardPath,
    );
    return WhiteboardMoved(
      files: {
        for (final MapEntry(key: written, value: path) in resolved.entries)
          if (moves.moved(path)) written: path,
      },
      links: await MovedLinks.ofCards(
        _textsOf(doc),
        from: whiteboardPath,
        moves: moves,
        resolver: resolver,
      ),
    );
  }
}

/// Rewrites [text] after [moves], with [oldWhiteboardPath] where the
/// whiteboard stood and [whiteboardPath] where it stands now.
///
/// What named a moved file ([moved]) follows it: the path of a card or a
/// background becomes the new path from the root of the library, whatever it
/// was read from before, and the links of a text card follow the rules of a
/// note's. Null when nothing changed, or when [text] is no JSON Canvas.
String? rewriteWhiteboardMovedLinks(
  String text, {
  required String whiteboardPath,
  required String oldWhiteboardPath,
  required LinkMoves moves,
  required WhiteboardMoved moved,
  String? renamedFrom,
  String? renamedTo,
}) {
  if (moves.isEmpty) return null;
  final doc = _parsed(text);
  if (doc == null) return null;
  final changes = <String, Map<String, Object?>>{};
  for (final node in doc.nodes) {
    final old = moved.files[whiteboardFileOf(node)];
    final now = old == null
        ? null
        : moves.find(old, tail: false, only: old)?.path;
    if (now != null && now != whiteboardFileOf(node)) {
      changes[node.id] = {node.isFile ? 'file' : 'background': now};
    }
    if (!node.isText) continue;
    final written = node.text ?? '';
    final next = rewriteMovedLinks(
      written,
      from: oldWhiteboardPath,
      at: whiteboardPath,
      moves: moves,
      renamedFrom: renamedFrom,
      renamedTo: renamedTo,
      resolved: moved.links,
    );
    if (next != written) changes[node.id] = {'text': next};
  }
  return withWhiteboardFields(text, changes);
}

/// Rewrites in [text], a whiteboard at [whiteboardPath], what names a renamed
/// heading of the note at [targetPath]: the `subpath` of its cards and the
/// links of its text cards, by the rules of a note's links
/// ([rewriteHeadingLinks]). [root] is the absolute path of the library. Null
/// when nothing changed, or when [text] is no JSON Canvas.
Future<String?> rewriteWhiteboardHeadingLinks(
  String text, {
  required String whiteboardPath,
  required String targetPath,
  required List<OutlineEntry> outline,
  required List<HeadingRename> renames,
  required LinkResolver resolver,
  required String root,
}) async {
  if (renames.isEmpty) return null;
  final doc = _parsed(text);
  if (doc == null) return null;
  final files = await resolveCanvasFiles(
    {
      for (final node in doc.nodes)
        if (node.isFile && _headingOf(node) != null) node.file!,
    },
    resolver,
    root: root,
    whiteboardPath: whiteboardPath,
  );
  final naming = await headingLinksNaming(
    _textsOf(doc),
    from: whiteboardPath,
    target: targetPath,
    resolver: resolver,
  );
  final changes = <String, Map<String, Object?>>{};
  for (final node in doc.nodes) {
    if (_headingOf(node) case final heading?
        when node.isFile && files[node.file] == targetPath) {
      final next = renamedHeadingFragment(
        heading,
        outline: outline,
        renames: renames,
      );
      if (next != null) changes[node.id] = {'subpath': '#$next'};
    }
    if (!node.isText) continue;
    final next = rewriteHeadingLinks(
      node.text ?? '',
      outline: outline,
      renames: renames,
      resolved: naming,
      self: false,
    );
    if (next != null) changes[node.id] = {'text': next};
  }
  return withWhiteboardFields(text, changes);
}

WhiteboardDocument? _parsed(String text) {
  try {
    return WhiteboardDocument.parse(text);
  } on WhiteboardParseException {
    return null;
  }
}

/// The path [node] names a file by, as it is written: what a card shows, what
/// a group has behind it.
String? whiteboardFileOf(WhiteboardNode node) => node.isFile
    ? node.file
    : node.isGroup
    ? node.background
    : null;

/// The heading or block the card [node] shows, without its `#`.
String? _headingOf(WhiteboardNode node) => switch (node.subpath) {
  final subpath? when subpath.startsWith('#') => subpath.substring(1),
  _ => null,
};

Iterable<String> _textsOf(WhiteboardDocument doc) => [
  for (final node in doc.nodes)
    if (node.isText) node.text ?? '',
];

/// [text] with the fields of [changes], by the id of their card; null when
/// nothing changed. The one place the edits are made.
String? withWhiteboardFields(
  String text,
  Map<String, Map<String, Object?>> changes,
) {
  var result = text;
  for (final MapEntry(key: id, value: fields) in changes.entries) {
    try {
      result = setNodeFields(result, id, fields);
    } on WhiteboardEditException {
      // An id written twice says neither which card it is: both stay.
    }
  }
  return result == text ? null : result;
}
