/// Why the builder will not open a block (#1415).
library;

/// What a block holds that the builder cannot represent, or cannot read.
///
/// The builder opens a block only when it can write it back as it was
/// drawn, so each of these names a line to edit as text instead. The UI
/// maps one to a message.
enum DraftIssue {
  /// A `%%` comment, on a line of its own or after a statement.
  comment,

  /// A `%%{ … }%%` directive.
  directive,

  /// A `---` front matter.
  frontMatter,

  /// A look: `style`, `classDef`, `class`, `linkStyle` or `:::`.
  styling,

  /// A `click` or `link` that makes a box interactive.
  interaction,

  /// A `subgraph`, its `end` or a `direction` line.
  subgraph,

  /// A sequence block: `alt`, `loop`, `opt`, `par`, `critical`, `break`,
  /// their `else`, `and` and `option`, and the `end` that closes them.
  block,

  /// A `rect` or `box` that groups participants or messages.
  group,

  /// An activation: `activate`, `deactivate`, `destroy`, or a `+` or `-`
  /// on a message.
  activation,

  /// An `autonumber`.
  autonumber,

  /// A title, a link list or accessibility text the builder does not keep.
  metadata,

  /// A step in a shape the builder does not offer.
  shape,

  /// An arrow in a spelling the builder does not offer: a longer link,
  /// `x--x`, `o--o`, `<--`.
  edge,

  /// Several steps on one side of an edge: `A & B --> C`.
  multiTarget,

  /// Several statements on one line, separated by `;`.
  statements,

  /// A step or a participant defined twice, a title or `showData` twice.
  repeatedDefinition,

  /// A message arrow the builder does not offer: `<<->>`.
  messageArrow,

  /// A note on more participants, or on other ones, than the builder
  /// offers.
  notePlacement,

  /// An id the builder cannot write back: a keyword, or one with a `-`.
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
