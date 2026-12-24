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

  /// A file a property names by its path, `cover: assets/dune.jpg` or
  /// `cover: "[t](dune.jpg)"` (#1579).
  prop,

  /// A file a property names by a wikilink, `ocr: "[[Lease.pdf]]"` (#1579):
  /// a name, looked for as any wikilink is. A path on its own in `annotates:`
  /// is one too, as its reader has it.
  propWiki,

  /// A note a property links to, `place: "[[Port Cinder]]"` (#1588): a
  /// wikilink of the note's, as one in its text is.
  propNote,

  /// The same as a Markdown link, `place: "[t](Port%20Cinder.md)"` (#1588).
  propNoteMd,

  /// The `file` of a whiteboard's card: a path, looked for as
  /// `whiteboard_targets.dart` says (#1612).
  canvasFile,

  /// The `background` picture of a whiteboard's group: a path as
  /// [canvasFile] is, of a file only (#1612).
  canvasBackground,

  /// A wikilink written in a whiteboard text card (#1612).
  canvasWiki,

  /// A Markdown link or image written in a whiteboard text card (#1612).
  canvasMd;

  /// The kind stored as [name].
  factory stored(String name) => LinkKind.values.byName(name);

  /// Whether its target is read as a Markdown href is — percent-decoded,
  /// beside the note first — rather than as a wiki target.
  bool get markdown =>
      this != wiki &&
      this != propWiki &&
      this != propNote &&
      this != canvasWiki;

  /// Whether it can only name a file that is not a note.
  bool get filesOnly =>
      this == html ||
      this == prop ||
      this == propWiki ||
      this == canvasBackground;

  /// Whether its target is a path of a whiteboard, which neither rule of the
  /// links reads: `resolveCanvasUses` does (#1612).
  bool get canvasPath => this == canvasFile || this == canvasBackground;

  /// The kinds that are a path of a whiteboard ([canvasPath]), as an SQL list.
  static const String canvasPathsSql = "('canvasFile', 'canvasBackground')";

  /// The kinds a whiteboard's edges have, as an SQL list.
  static const String canvasSql =
      "('canvasFile', 'canvasBackground', 'canvasWiki', 'canvasMd')";

  /// The kinds a note links with, as an SQL list: what *Links to this note*
  /// and the search read — `has:link`, `linksto:`, the ranking. A picture in
  /// HTML and a file in a property are uses of the file, no link of the
  /// note's; a note in a property is linked to (#1588).
  static const String linksSql =
      "('wiki', 'md', 'propNote', 'propNoteMd', "
      "'canvasFile', 'canvasWiki', 'canvasMd')";
}
