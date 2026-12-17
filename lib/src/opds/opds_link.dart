/// A link of a feed or an entry.
library;

import 'package:meta/meta.dart';

/// One `<link>`: where it goes, what it is for and what it leads to.
@immutable
final class OpdsLink {
  /// A link to [href] (as written), resolved to [url].
  const new({
    required this.href,
    required this.url,
    this.rel,
    this.type,
    this.title,
    this.length,
  });

  /// The `href` as the feed wrote it: a search template keeps its
  /// `{searchTerms}`, which a resolved [url] would percent-encode.
  final String href;

  /// [href] resolved against the address the feed came from.
  final Uri url;

  /// The relation, or null when the link has none.
  final String? rel;

  /// The media type the link says it leads to.
  final String? type;

  /// The human-readable title.
  final String? title;

  /// The size in bytes the link announces, when it does.
  final int? length;

  /// The relations the link has: [rel] is one, or several separated by
  /// spaces (Atom's way, and what a list of them is read as).
  List<String> get rels =>
      (rel ?? '').split(RegExp(r'\s+')).where((r) => r.isNotEmpty).toList();

  /// Whether one of the link's relations is [name], compared without regard
  /// to case.
  bool hasRel(String name) =>
      rels.any((r) => r.toLowerCase() == name.toLowerCase());

  /// Whether [type] is an Atom feed (an OPDS catalog among them).
  bool get isAtom =>
      (type ?? '').toLowerCase().startsWith('application/atom+xml');

  /// Whether [href] carries a `{searchTerms}` placeholder.
  bool get isTemplate => href.contains('{');

  /// Whether the link points at inline data (a `data:` URI), as Project
  /// Gutenberg's thumbnails do.
  bool get isData => url.scheme == 'data';
}
