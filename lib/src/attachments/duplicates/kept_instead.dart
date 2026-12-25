/// Which file stands in for which when one of some identical files is kept
/// (#1582).
library;

import 'package:niman/src/links/html_images.dart';
import 'package:niman/src/links/link_definitions.dart';
import 'package:niman/src/links/link_kind.dart';
import 'package:niman/src/links/link_moves.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/moved_links.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_links.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/links/rewrite.dart';

/// A link of a text as the resolver is asked about it, and whether it can only
/// name a file.
typedef _Use = ({LinkQuery query, bool filesOnly});

/// The file at [kept] in the place of its [copies], all library-relative, for
/// the links of a text.
final class KeptInstead {
  /// Asks `resolver`, over an index that still has the copies. [byName] says
  /// that nothing else of the library has the name of the file kept, so that a
  /// bare name can stay one.
  new({
    required this.kept,
    required Iterable<String> copies,
    required this._resolver,
    required bool byName,
  }) : copies = Set.unmodifiable(copies),
       _moves = LinkMoves({for (final copy in copies) copy: kept}),
       _standIn = byName ? StandIn.byName : StandIn.byPath;

  /// The path of the file kept.
  final String kept;

  /// The paths of the copies.
  final Set<String> copies;

  final LinkResolver _resolver;
  final LinkMoves _moves;
  final StandIn _standIn;

  /// The copies the links of [text], written in the file at [from], name.
  Future<Set<String>> namedIn(String text, {required String from}) async {
    final uses = [
      for (final use in _usesOf(text, from))
        if (_moves.mayName(use.query.target, markdown: use.query.markdown)) use,
    ];
    if (uses.isEmpty) return const {};
    return {
      for (final path in await _resolved(uses))
        if (path != null && _moves.moved(path)) path,
    };
  }

  /// [text], written in the file at [from], with every link to a copy naming
  /// the file kept instead, and the copies they named; null when a link
  /// cannot be made to: a `[[…]]` cannot say every name.
  ///
  /// The text comes back as it is when it names none.
  Future<({String text, Set<String> named})?> rewrite(
    String text, {
    required String from,
  }) async {
    final next = rewriteMovedLinks(
      text,
      from: from,
      moves: _moves,
      resolved: await MovedLinks.of(
        text,
        from: from,
        moves: _moves,
        resolver: _resolver,
      ),
      standIn: _standIn,
    );
    if (next == text) {
      return (await namedIn(text, from: from)).isEmpty
          ? (text: text, named: const <String>{})
          : null;
    }
    // Not taken on trust: each link is resolved again as it is now written.
    final before = _usesOf(text, from);
    final after = _usesOf(next, from);
    if (before.length != after.length) return null;
    final was = await _resolved(before);
    final now = await _resolved(after);
    final named = <String>{};
    for (var i = 0; i < before.length; i++) {
      final path = was[i];
      if (path != null && _moves.moved(path)) {
        if (now[i] != kept) return null;
        named.add(path);
      } else if (before[i] != after[i]) {
        return null;
      }
    }
    return (text: next, named: named);
  }

  /// The path each of [uses] resolves to, null for one that names no one file.
  Future<List<String?>> _resolved(List<_Use> uses) async {
    final links = await _resolver.resolveQueries([
      for (final use in uses)
        if (!use.filesOnly) use.query,
    ]);
    final files = await _resolver.resolveQueries([
      for (final use in uses)
        if (use.filesOnly) use.query,
    ], filesOnly: true);
    return [
      for (final use in uses)
        switch ((use.filesOnly ? files : links)[use.query]) {
          ResolvedNote(:final note) => note.path,
          _ => null,
        },
    ];
  }

  /// Everything in [text] that names a file, in an order a rewrite keeps.
  static List<_Use> _usesOf(String text, String from) => [
    for (final link in [
      ...parseLinks(text, includeEmbeds: true),
      ...linkDefinitionsOf(text),
    ])
      if (linkQueryOf(link, from) case final query?)
        (query: query, filesOnly: false),
    for (final image in htmlImagesOf(text))
      if (fileQueryOf(image.src, LinkKind.html, from) case final query?)
        (query: query, filesOnly: true),
    for (final file in propertyLinksOf(text))
      if (fileQueryOf(file.target, file.kind, from) case final query?)
        (query: query, filesOnly: file.kind.filesOnly),
  ];
}
