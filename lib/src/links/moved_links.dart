/// Which links of one note named a file that is about to move (#919).
///
/// A note is rewritten after a move because the index has an edge from it to
/// a moved file; but an edge says that *some* link of the note named it, not
/// which. Two notes may share a name (`a/b.md`, `z/b.md`) and a link by that
/// name, or by a tail of the path, names one of them: following every link
/// that looks like the moved file would retarget the other one's.
///
/// So the question is put to the resolver, before the move, while the index
/// still says what each link named: the links that resolved to a moved file
/// are the ones to follow, and the file each resolved to is the one they
/// follow. Only the links that could name a moved file by their name are
/// asked, so the cost is the links of the notes already visited, never a
/// walk of the library.
library;

import 'package:niman/src/links/html_images.dart';
import 'package:niman/src/links/link_definitions.dart';
import 'package:niman/src/links/link_kind.dart';
import 'package:niman/src/links/link_moves.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_links.dart';
import 'package:niman/src/links/resolver.dart';

/// The links of a note that resolved to a moved file, each with the old path
/// of the file it resolved to.
///
/// A link is told by its target text and its form (a wikilink or a Markdown
/// href), as the index tells them: the same text written twice in a note
/// names the same file twice.
final class MovedLinks {
  const new _(this._old, {this._files});

  /// The links already resolved to a moved file, each told by its target
  /// text and its form, with the old path it resolved to: for a reader that
  /// resolved its links before the move, and asks the resolver nothing more
  /// (the tasks of `todo.txt`, #1152).
  const new resolved(this._old) : _files = null;

  /// No link of the note resolved to a moved file.
  static const MovedLinks none = MovedLinks._(<(String, bool), String>{});

  /// The links of the note [text], which stood at [from] (library-relative,
  /// where its links were written against), that [resolver] — over the
  /// index as it was before the move — resolves to a file [moves] carries.
  static Future<MovedLinks> of(
    String text, {
    required String from,
    required LinkMoves moves,
    required LinkResolver resolver,
  }) => _of(
    [text],
    from: from,
    moves: moves,
    resolver: resolver,
    properties: propertyLinksOf,
  );

  /// The same for the [texts] of the cards of a whiteboard, which stood at
  /// [from] (#1612): one question for all of them, and no properties, which
  /// a card has none of.
  static Future<MovedLinks> ofCards(
    Iterable<String> texts, {
    required String from,
    required LinkMoves moves,
    required LinkResolver resolver,
  }) => _of(texts, from: from, moves: moves, resolver: resolver);

  static Future<MovedLinks> _of(
    Iterable<String> texts, {
    required String from,
    required LinkMoves moves,
    required LinkResolver resolver,
    List<PropertyLink> Function(String text)? properties,
  }) async {
    final asked = <LinkQuery>{};
    // A definition's destination is a link's href: what `[text][label]`
    // names (#972).
    for (final text in texts) {
      for (final link in [
        ...parseLinks(text, includeEmbeds: true),
        ...linkDefinitionsOf(text),
      ]) {
        final query = linkQueryOf(link, from);
        if (query != null &&
            moves.mayName(query.target, markdown: query.markdown)) {
          asked.add(query);
        }
      }
    }
    final named = <PropertyLink>[
      if (properties != null)
        for (final text in texts) ...properties(text),
    ];
    // A property links to a note as the text does (#1588).
    for (final link in named) {
      if (link.kind.filesOnly) continue;
      final query = fileQueryOf(link.target, link.kind, from);
      if (query != null &&
          moves.mayName(query.target, markdown: query.markdown)) {
        asked.add(query);
      }
    }
    // The pictures in HTML and the files of the properties (#1579).
    final uses = <LinkQuery>{};
    if (!moves.files.isEmpty) {
      for (final (target, kind) in [
        for (final text in texts)
          for (final image in htmlImagesOf(text)) (image.src, LinkKind.html),
        for (final link in named)
          if (link.kind.filesOnly) (link.target, link.kind),
      ]) {
        final query = fileQueryOf(target, kind, from);
        if (query != null &&
            moves.files.mayName(query.target, markdown: query.markdown)) {
          uses.add(query);
        }
      }
    }
    if (asked.isEmpty && uses.isEmpty) return none;
    Map<(String, bool), String> movedOf(
      Map<LinkQuery, ResolveResult> resolved,
    ) => {
      for (final MapEntry(key: query, value: outcome) in resolved.entries)
        if (outcome is ResolvedNote && moves.moved(outcome.note.path))
          (query.target, query.markdown): outcome.note.path,
    };
    return MovedLinks._(
      movedOf(await resolver.resolveQueries(asked)),
      files: MovedLinks._(
        movedOf(await resolver.resolveQueries(uses, filesOnly: true)),
      ),
    );
  }

  /// The same for what can only name a file — a picture in HTML, a file in a
  /// property (#1579) — which the same text can name otherwise than a link
  /// does.
  MovedLinks get files => _files ?? none;
  final MovedLinks? _files;

  final Map<(String, bool), String> _old;

  /// The old path of the moved file the link written [target] resolved to,
  /// or null when it resolved to nothing that moved. [markdown] tells a
  /// Markdown href from a wiki target.
  String? oldPathOf(String target, {required bool markdown}) =>
      _old[(target, markdown)];
}
