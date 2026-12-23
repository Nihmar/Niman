/// What the links and the uses of notes become in the index.
library;

import 'package:niman/src/core/files.dart' show isMarkdownNote;
import 'package:niman/src/db/dangling_link_store.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/links/link_kind.dart';
import 'package:niman/src/links/resolver.dart';

/// Links and uses of files, resolved: which row the edge of each points at,
/// and which of them are kept to be asked about again.
///
/// One answer for the three writers of edges — a note indexed on its own, the
/// end of a scan, a target that appears — so they cannot differ.
final class LinkEdges {
  const new _(this._links, this._files);

  final Map<LinkQuery, ResolveResult> _links;

  /// What can only name a file, resolved without the notes: the same text can
  /// name another row than a link would.
  final Map<LinkQuery, ResolveResult> _files;

  /// Resolves [asked], each with the kind of its edge.
  static Future<LinkEdges> of(
    LinkResolver resolver,
    Iterable<(LinkQuery, LinkKind)> asked,
  ) async {
    final links = <LinkQuery>{};
    final files = <LinkQuery>{};
    for (final (query, kind) in asked) {
      (kind.filesOnly ? files : links).add(query);
    }
    return LinkEdges._(
      await resolver.resolveQueries(links),
      await resolver.resolveQueries(files, filesOnly: true),
    );
  }

  ResolveResult? _outcome(LinkQuery query, LinkKind kind) =>
      (kind.filesOnly ? _files : _links)[query];

  /// The note or file that [query], written in the note [fromNote], makes an
  /// edge to; null when it makes none: it named nothing, or the note itself.
  Note? target(LinkQuery query, LinkKind kind, {required int fromNote}) =>
      switch (_outcome(query, kind)) {
        ResolvedNote(:final note) when note.id != fromNote => note,
        _ => null,
      };

  /// [query] as it is kept to be asked about again, null when it is not: a
  /// dead link, for the target made later (#974), and whatever names a file,
  /// whose row — a file has no digest to be paired by — is a new one after a
  /// move, a restore or a sync (#1579).
  WaitingLink? waiting(
    LinkQuery query,
    LinkKind kind, {
    required int fromNote,
  }) {
    WaitingLink kept({required bool found}) =>
        (noteId: fromNote, query: query, kind: kind, found: found);
    return switch (_outcome(query, kind)) {
      UnresolvedNote() => kept(found: false),
      ResolvedNote(:final note) when !isMarkdownNote(note.name) => kept(
        found: true,
      ),
      AmbiguousNote(:final candidates)
          when !candidates.any((note) => isMarkdownNote(note.name)) =>
        kept(found: false),
      _ => null,
    };
  }
}
