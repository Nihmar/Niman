/// What a whiteboard says about a note it links to (#1612), for "Links to
/// this note": the group its card is in, or the line of the text card around
/// the link.
library;

import 'package:niman/src/links/link_path.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/mentions.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:path/path.dart' as p;

/// The first mention of the note at [targetPath] in the whiteboard [text] at
/// [whiteboardPath], or null when it names none.
Future<Mention?> whiteboardMentionOf({
  required String text,
  required String whiteboardPath,
  required String targetPath,
  required LinkResolver resolver,
}) async {
  final WhiteboardDocument doc;
  try {
    doc = WhiteboardDocument.parse(text);
  } on WhiteboardParseException {
    return null;
  }
  final asked = <LinkQuery>{};
  final records = <_Occurrence>[];
  for (final node in doc.nodes) {
    if (node.isFile && node.file != null) {
      final query = _pathQuery(node.file!);
      if (query != null) {
        asked.add(query);
        records.add(_Occurrence.file(node, query, _groupLabelOf(doc, node)));
      }
    }
    if (node.isText) {
      final markdown = node.text ?? '';
      for (final link in parseLinks(markdown, includeEmbeds: true)) {
        final query = linkQueryOf(link, whiteboardPath);
        if (query == null) continue;
        asked.add(query);
        final (start, end) = switch (link) {
          WikiLink(:final start, :final end) => (start, end),
          MarkdownLink(:final start, :final end) => (start, end),
        };
        records.add(
          _Occurrence.text(
            node,
            query,
            context: contextAround(markdown, start, end),
            embed: link is WikiLink
                ? link.embed
                : link is MarkdownLink && link.embed,
            group: _groupLabelOf(doc, node),
          ),
        );
      }
    }
  }
  if (asked.isEmpty) return null;
  final resolved = await resolver.resolveQueries(asked);
  for (final record in records) {
    final outcome = resolved[record.query];
    if (outcome is! ResolvedNote || outcome.note.path != targetPath) {
      continue;
    }
    final group = record.group;
    final prefix = group == null || group.isEmpty ? '' : '$group · ';
    final context = record.context == null
        ? '$prefix${_fileLabel(record.node)}'
        : '$prefix${record.context}';
    return Mention(
      context: context,
      embed: record.embed,
      anchor: record.node.id,
    );
  }
  return null;
}

final class _Occurrence {
  const new({
    required this.node,
    required this.query,
    required this.context,
    required this.embed,
    required this.group,
  });

  factory file(WhiteboardNode node, LinkQuery query, String? group) =>
      _Occurrence(
        node: node,
        query: query,
        context: null,
        embed: false,
        group: group,
      );

  factory text(
    WhiteboardNode node,
    LinkQuery query, {
    required String context,
    required bool embed,
    required String? group,
  }) => _Occurrence(
    node: node,
    query: query,
    context: context,
    embed: embed,
    group: group,
  );

  final WhiteboardNode node;
  final LinkQuery query;
  final String? context;
  final bool embed;
  final String? group;
}

String? _groupLabelOf(WhiteboardDocument doc, WhiteboardNode node) {
  final cx = node.x + node.width / 2;
  final cy = node.y + node.height / 2;
  WhiteboardNode? best;
  var area = double.infinity;
  for (final candidate in doc.nodes) {
    if (!candidate.isGroup || candidate.id == node.id) continue;
    if (cx < candidate.x ||
        cy < candidate.y ||
        cx > candidate.x + candidate.width ||
        cy > candidate.y + candidate.height) {
      continue;
    }
    final size = candidate.width * candidate.height;
    if (size < area) {
      area = size;
      best = candidate;
    }
  }
  return best?.label;
}

String _fileLabel(WhiteboardNode node) {
  final file = node.file ?? '';
  return p.posix.basenameWithoutExtension(file);
}

LinkQuery? _pathQuery(String target) {
  final written = target.trim();
  if (written.isEmpty || written.startsWith('#')) return null;
  if (LinkPaths.hasScheme(written)) return null;
  if (LinkPaths.markdownTarget(written) == null) return null;
  return (target: written, from: null, markdown: true);
}
