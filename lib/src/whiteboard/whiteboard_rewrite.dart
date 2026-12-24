/// Rewriting a whiteboard's cards after a rename or a move (#1612), with the
/// edits of #1608: only the fields that followed change, every other byte of
/// the JSON stays.
library;

import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/links/heading_rename.dart';
import 'package:niman/src/links/link_definitions.dart';
import 'package:niman/src/links/link_moves.dart';
import 'package:niman/src/links/link_path.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/moved_links.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/links/rewrite.dart';
import 'package:niman/src/links/slug.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';

/// The links of a whiteboard that resolved to moved files before a move:
/// each card by its id, and the text links by target and form.
final class WhiteboardMoved {
  /// The moved targets, resolved against the moves.
  const new({this.cards = const {}, this.backgrounds = const {}, this.links});

  /// Card id -> old path it pointed at.
  final Map<String, String> cards;

  /// Group id -> old path its background pointed at.
  final Map<String, String> backgrounds;

  /// The text cards' links, as [MovedLinks].
  final MovedLinks? links;

  /// Resolves what [doc] names in [moves] through [resolver].
  static Future<WhiteboardMoved> of(
    WhiteboardDocument doc,
    String whiteboardPath,
    LinkMoves moves,
    LinkResolver resolver,
  ) async {
    final cards = <String, String>{};
    final backgrounds = <String, String>{};
    final textQueries = <(String, bool), LinkQuery>{};
    for (final node in doc.nodes) {
      if (node.isFile && node.file != null) {
        final query = _pathQuery(node.file!);
        if (query != null) textQueries[('file:${node.id}', false)] = query;
      }
      if (node.isGroup && node.background != null) {
        final query = _pathQuery(node.background!);
        if (query != null) {
          textQueries[('bg:${node.id}', false)] = query;
        }
      }
      if (node.isText) {
        for (final link in [
          ...parseLinks(node.text ?? '', includeEmbeds: true),
          ...linkDefinitionsOf(node.text ?? ''),
        ]) {
          final query = link is WikiLink
              ? linkQueryOf(link, whiteboardPath)
              : linkQueryOf(link, whiteboardPath);
          if (query == null) continue;
          textQueries[(query.target, query.markdown)] = query;
        }
      }
    }
    if (textQueries.isEmpty) return const WhiteboardMoved();
    final resolved = await resolver.resolveQueries(textQueries.values.toSet());
    final movedLinks = <(String, bool), String>{};
    for (final MapEntry(:key, value: query) in textQueries.entries) {
      final outcome = resolved[query];
      if (outcome is! ResolvedNote) continue;
      if (!moves.moved(outcome.note.path)) continue;
      if (key.$1.startsWith('file:')) {
        cards[key.$1.substring(5)] = outcome.note.path;
      } else if (key.$1.startsWith('bg:')) {
        backgrounds[key.$1.substring(3)] = outcome.note.path;
      } else {
        movedLinks[key] = outcome.note.path;
      }
    }
    return WhiteboardMoved(
      cards: cards,
      backgrounds: backgrounds,
      links: MovedLinks.resolved(movedLinks),
    );
  }
}

/// Rewrites [text] after [moves], with [oldWhiteboardPath] where the
/// whiteboard stood and [whiteboardPath] where it stands now.
///
/// A file card's or group's path becomes the new path from the library root,
/// as a move writes it; the links in a text card follow the note rules. Null
/// when nothing changed, or when [text] is not a whiteboard.
String? rewriteWhiteboardMovedLinks(
  String text, {
  required String whiteboardPath,
  required String? oldWhiteboardPath,
  required LinkMoves moves,
  String? renamedFrom,
  String? renamedTo,
  WhiteboardMoved? moved,
}) {
  if (moves.isEmpty) return null;
  final WhiteboardDocument doc;
  try {
    doc = WhiteboardDocument.parse(text);
  } on WhiteboardParseException {
    return null;
  }
  var result = text;
  var changed = false;
  for (final node in doc.nodes) {
    if (node.isFile || node.isGroup) {
      final target = node.isFile ? node.file : node.background;
      if (target == null) continue;
      final oldPath = node.isFile
          ? moved?.cards[node.id]
          : moved?.backgrounds[node.id];
      final found = oldPath != null
          ? moves.find(oldPath, tail: false, only: oldPath)
          : moves.find(target);
      if (found == null) continue;
      if (found.path == target) continue;
      final fields = node.isFile
          ? {'file': found.path}
          : {'background': found.path};
      try {
        result = setNodeFields(result, node.id, fields);
        changed = true;
      } on WhiteboardEditException {
        // The card is repeated or gone: leave it.
      }
    }
    if (node.isText) {
      final next = rewriteMovedLinks(
        node.text ?? '',
        from: oldWhiteboardPath ?? whiteboardPath,
        at: whiteboardPath,
        moves: moves,
        renamedFrom: renamedFrom,
        renamedTo: renamedTo,
        resolved: moved?.links,
      );
      if (next != node.text) {
        try {
          result = setNodeFields(result, node.id, {'text': next});
          changed = true;
        } on WhiteboardEditException {
          // Leave a repeated card as it is.
        }
      }
    }
  }
  return changed ? result : null;
}

/// Rewrites the headings of [text], a whiteboard at [whiteboardPath], that
/// name a renamed heading of the note at [targetPath]: the `subpath` of its
/// file cards and the links of its text cards. Null when none changed.
Future<String?> rewriteWhiteboardHeadingLinksAsync(
  String text, {
  required String whiteboardPath,
  required String targetPath,
  required List<OutlineEntry> outline,
  required List<HeadingRename> renames,
  required LinkResolver resolver,
}) async {
  if (renames.isEmpty) return null;
  final WhiteboardDocument doc;
  try {
    doc = WhiteboardDocument.parse(text);
  } on WhiteboardParseException {
    return null;
  }
  final oldMap = _linkSlugMap(renames);
  var result = text;
  var changed = false;
  final queries = <LinkQuery>[];
  for (final node in doc.nodes) {
    if (node.isFile && node.file != null) {
      final q = _pathQuery(node.file!);
      if (q != null) queries.add(q);
    }
  }
  final resolved = queries.isEmpty
      ? const <LinkQuery, ResolveResult>{}
      : await resolver.resolveQueries(queries.toSet());
  for (final node in doc.nodes) {
    if (node.isFile && node.file != null) {
      final query = _pathQuery(node.file!);
      if (query == null) continue;
      final outcome = resolved[query];
      if (outcome is! ResolvedNote || outcome.note.path != targetPath) {
        continue;
      }
      final subpath = node.subpath;
      if (subpath == null || !subpath.startsWith('#')) continue;
      final next = _renamedSubpath(subpath, oldMap);
      if (next == null || next == subpath) continue;
      try {
        result = setNodeFields(result, node.id, {'subpath': next});
        changed = true;
      } on WhiteboardEditException {
        // Leave a repeated card.
      }
    }
    if (node.isText) {
      final textNode = node.text ?? '';
      final naming = await _namingLinks(
        textNode,
        whiteboardPath,
        targetPath,
        resolver,
      );
      final next = rewriteHeadingLinks(
        textNode,
        outline: outline,
        renames: renames,
        resolved: naming,
        self: whiteboardPath == targetPath,
      );
      if (next != null && next != textNode) {
        try {
          result = setNodeFields(result, node.id, {'text': next});
          changed = true;
        } on WhiteboardEditException {
          // Leave a repeated card.
        }
      }
    }
  }
  return changed ? result : null;
}

Map<String, String> _linkSlugMap(List<HeadingRename> renames) => {
  for (final r in renames) headingSlug(r.from): r.to,
};

String? _renamedSubpath(String subpath, Map<String, String> oldMap) {
  final without = subpath.substring(1);
  if (without.startsWith('^')) return null;
  final levels = without.split('#');
  var changed = false;
  for (var i = 0; i < levels.length; i++) {
    final to = oldMap[headingSlug(levels[i])];
    if (to != null) {
      levels[i] = to;
      changed = true;
    }
  }
  return changed ? '#${levels.join('#')}' : null;
}

Future<Set<(String, bool)>> _namingLinks(
  String text,
  String from,
  String targetPath,
  LinkResolver resolver,
) async {
  final asked = <LinkQuery>{};
  for (final link in parseLinks(text, includeEmbeds: true)) {
    if (link is! WikiLink || link.ref.target.isEmpty) continue;
    asked.add((
      target: link.ref.target,
      from: from,
      markdown: link is MarkdownLink,
    ));
  }
  if (asked.isEmpty) return const {};
  final resolved = await resolver.resolveQueries(asked);
  return {
    for (final entry in resolved.entries)
      if (entry.value case ResolvedNote(:final note)
          when note.path == targetPath)
        (entry.key.target, entry.key.markdown),
  };
}

LinkQuery? _pathQuery(String target) {
  final written = target.trim();
  if (written.isEmpty || written.startsWith('#')) return null;
  if (LinkPaths.hasScheme(written)) return null;
  if (LinkPaths.markdownTarget(written) == null) return null;
  return (target: written, from: null, markdown: true);
}
