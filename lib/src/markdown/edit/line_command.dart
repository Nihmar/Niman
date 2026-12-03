/// The commands that work on the lines of the note (#1391, #1392): each one is
/// a key, a palette entry and a menu item, and runs on the source editor.
enum LineCommand {
  /// Move the lines the selection touches one place up.
  moveUp,

  /// Move them one place down.
  moveDown,

  /// Copy them above, the selection staying on the upper copy.
  duplicateUp,

  /// Copy them below, the selection going to the lower copy.
  duplicateDown,

  /// Delete them.
  delete,

  /// Open a new line below, as Enter at the end of the line does.
  insertBelow,

  /// Open a new line above.
  insertAbove,

  /// Select the lines, line breaks included; again, one line more.
  select,

  /// Put the caret on the other bracket of the pair it stands next to
  /// (#1405).
  goToMatchingBracket,

  /// Pad the table the caret is in so its pipes stand under one another
  /// (#1407).
  formatTable,

  /// Wrap the selection, or the caret's line, in an HTML comment; inside
  /// one, take it off.
  toggleComment,

  /// Join the lines with one space.
  join,

  /// Capitals for the selection, or the word at the caret.
  upperCase,

  /// Small letters for the selection, or the word at the caret.
  lowerCase,

  /// A capital to every word, small letters after it.
  titleCase,

  /// Sort the lines A to Z.
  sortAscending,

  /// Sort the lines Z to A.
  sortDescending,
}
