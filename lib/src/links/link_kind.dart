/// The ways a note uses a file or links to a note, as the index tells them
/// apart (`note_links.kind`).
library;

/// How a note names what an edge of `note_links` points at.
///
/// The [name] is what the index stores.
enum LinkKind {
  /// A wikilink or an embed, `[[…]]`.
  wiki,

  /// A Markdown link or image, `[t](p)`.
  md,

  /// A picture written in HTML, `<img src>` (#1579).
  html,

  /// A file named in a property, `cover: assets/dune.jpg` (#1579).
  prop;

  /// The kind stored as [name].
  factory stored(String name) => LinkKind.values.byName(name);

  /// Whether its target is read as a Markdown href is — percent-decoded,
  /// beside the note first — rather than as a wiki target.
  bool get markdown => this != wiki;

  /// Whether it is an edge only to a file that is not a note.
  bool get filesOnly => this == html || this == prop;

  /// The kinds a note links with, as an SQL list: what *Links to this note*
  /// and the search read — `has:link`, `linksto:`, the ranking. A picture in
  /// HTML and a file in a property are uses of the file, no link of the
  /// note's.
  static const String linksSql = "('wiki', 'md')";
}
