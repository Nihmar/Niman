/// Why a block, or a whole chapter, is shown read-only (#1534): a code the
/// interface says in its own words, and the engine's sentence for the log.
library;

/// What makes a block or a chapter read-only.
enum ChapterLockReason {
  /// The file's bytes cannot be written back as they are.
  bytes,

  /// The chapter is not well-formed XML.
  notXml,

  /// The chapter has no body.
  noBody,

  /// The block could not be traced to its place in the XHTML.
  notTraced,

  /// The block is more than one element of the book, or not the one its
  /// place says.
  severalElements,

  /// A table with merged cells.
  mergedCells,

  /// A table inside a table.
  nestedTable,

  /// A table whose rows have not all the same cells.
  unevenRows,

  /// An SVG that is neither a picture nor a formula.
  svg,

  /// MathML.
  mathml,

  /// An element the chapter's words cannot hold: `ruby`, `script`…
  foreignElement,

  /// A picture the book does not have.
  missingPicture,

  /// Code.
  code,

  /// The term of a definition list.
  term,

  /// A callout or a diagram of the book.
  diagram,

  /// An item with words after its nested list.
  textAfterList,

  /// A callout.
  callout,

  /// A formula block.
  formulaBlock,

  /// Front matter.
  frontMatter,

  /// An HTML block.
  htmlBlock,

  /// A link definition.
  linkDefinition,

  /// Columns.
  columns,

  /// Another block of the app.
  appBlock,

  /// The contents list of the book, a `<nav>`: its structure is strict and
  /// it has a piece of its own.
  contents,
}

/// A lock: its code, and its sentence for the log.
final class ChapterLock {
  /// A lock of [reason], [detail] in words.
  const new(this.reason, [this.detail = '']);

  /// What it is, for the interface to say in its own words.
  final ChapterLockReason reason;

  /// The engine's sentence, English, for the log.
  final String detail;

  @override
  String toString() => detail.isEmpty ? reason.name : '${reason.name}: $detail';
}
