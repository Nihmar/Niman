/// Which links of a text could name a heading of a note (#1460), by the index.
library;

import 'package:niman/src/core/text_work.dart';
import 'package:niman/src/links/link_definitions.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_links.dart';
import 'package:niman/src/links/resolver.dart';

/// The links with a heading in [texts], all written in the file at [from],
/// that resolve to the note at [target]: told by their target text and form,
/// as `rewriteHeadingLinks` asks for them.
///
/// One question for a note, and one for all the cards of a whiteboard, so
/// both follow a renamed heading by the same rule.
Future<Set<(String, bool)>> headingLinksNaming(
  Iterable<String> texts, {
  required String from,
  required String target,
  required LinkResolver resolver,
}) async {
  final written = texts.toList(growable: false);
  final asked = await overText(
    written.fold(0, (length, text) => length + text.length),
    () => _headingQueries(written, from),
  );
  if (asked.isEmpty) return const {};
  final resolved = await resolver.resolveQueries(asked);
  return {
    for (final MapEntry(key: query, value: outcome) in resolved.entries)
      if (outcome is ResolvedNote && outcome.note.path == target)
        (query.target, query.markdown),
  };
}

/// What the links of [texts] ask of the index, the ones that may name a
/// heading.
Set<LinkQuery> _headingQueries(List<String> texts, String from) {
  final asked = <LinkQuery>{};
  for (final text in texts) {
    for (final link in [
      ...parseLinks(text, includeEmbeds: true),
      ...linkDefinitionsOf(text),
    ]) {
      final named = switch (link) {
        final WikiLink w => w.ref.heading != null,
        final MarkdownLink m => m.href.contains('#'),
      };
      if (!named) continue;
      final query = linkQueryOf(link, from);
      if (query != null) asked.add(query);
    }
    for (final link in propertyLinksOf(text)) {
      if (link.kind.filesOnly) continue;
      final query = fileQueryOf(link.target, link.kind, from);
      if (query != null) asked.add(query);
    }
  }
  return asked;
}
