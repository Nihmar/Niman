/// Why the builder will not open a block (#1415).
library;

/// What a block holds that the builder cannot represent, or cannot read.
///
/// The builder opens a block only when it can write it back as it was
/// drawn, so each of these names a line to edit as text instead. The UI
/// maps one to a message.
enum DraftIssue {
  /// A pie's `%%` comment, on a line of its own or after a statement.
  comment,

  /// A pie's `%%{ … }%%` directive.
  directive,

  /// A pie's `---` front matter.
  frontMatter,

  /// A look statement it cannot tie to what it names: a `linkStyle` of an
  /// arrow the chart does not have, a `class` list it cannot part.
  styling,

  /// A subgraph with the name of a step or of another one, an empty one an
  /// arrow names, or a `direction` outside any.
  subgraph,

  /// A section or an `end` that belongs to no block, or to one of another
  /// kind: an `else` in a `loop`.
  block,

  /// A `box` that is empty, inside a block, or holds something other than
  /// participants that stand side by side.
  group,

  /// A participant created or destroyed on the way.
  lifeline,

  /// A pie's accessibility text.
  metadata,

  /// An arrow in a spelling the builder does not offer: a longer link,
  /// `x--x`, `o--o`, `<--`.
  edge,

  /// A step or a participant defined twice and not the same, a title or
  /// `showData` twice.
  repeatedDefinition,

  /// A message arrow the builder does not offer: `<<->>`.
  messageArrow,

  /// A note on more participants, or on other ones, than the builder
  /// offers.
  notePlacement,

  /// An id the builder cannot write back: a keyword, or one it would have
  /// to change where a `click` names it.
  identifier,

  /// A pie slice whose value is not above zero.
  value,

  /// A statement the builder does not model.
  unknownStatement,

  /// A line the drawing parser itself refuses.
  syntaxError,

  /// A diagram that is not a pie, a flowchart or a sequence.
  wrongKind,

  /// A block the reader took for supported but whose written form does not
  /// draw the same; refused rather than rewritten.
  notEquivalent,
}
