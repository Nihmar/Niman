/// The question a link asks the resolver: what it targets, as the index
/// asks it when it writes a note's edges and as a move asks it to know which
/// links followed a file that moved (#919).
///
/// One function for both, so the links a move rewrites are the links the
/// index drew an edge for.
library;

import 'package:niman/src/links/link_kind.dart';
import 'package:niman/src/links/link_path.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/resolver.dart';

/// The target text of [link] to resolve by, or null for a link that never
/// resolves to an indexed note (external URL, anchor, no extension).
String? linkTargetOf(ParsedLink link) => switch (link) {
  WikiLink(:final ref) => ref.target.isEmpty ? null : ref.target,
  MarkdownLink(:final href) => namesPath(href) ? href : null,
};

/// Whether [href] is the path of a file, with its extension: no URL, no
/// anchor.
bool namesPath(String href) =>
    !LinkPaths.hasScheme(href) &&
    !href.trim().startsWith('#') &&
    LinkPaths.markdownTarget(href) != null;

/// [link] as the resolver is asked about it, written in the note at
/// library-relative [from] (a `..` walks from its folder, #491), or null
/// for a link that never resolves.
LinkQuery? linkQueryOf(ParsedLink link, String from) {
  final target = linkTargetOf(link);
  return target == null
      ? null
      : (target: target, from: from, markdown: link is MarkdownLink);
}

/// The file a use of [kind] names by [target] — an `<img src>`, a property's
/// value — as the resolver is asked about it, written in the note at [from];
/// null when it is no file of the library (#1579).
LinkQuery? fileQueryOf(String target, LinkKind kind, String from) =>
    kind.markdown && !namesPath(target)
    ? null
    : (target: target, from: from, markdown: kind.markdown);
