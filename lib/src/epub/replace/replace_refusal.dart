/// Why a chosen hit was not replaced (#1537).
enum ReplaceRefusal {
  /// It stands in a block, or a chapter, that cannot be edited.
  locked,

  /// The text there is not the one that was searched.
  changed,

  /// Nothing would be left of its paragraph, which a chapter cannot hold.
  empties,

  /// A link would be left with no words, and be lost.
  link,

  /// The words cannot be written there as they are: a formula stands in
  /// them, or they would be read as something else.
  unwritable,

  /// Its chapter could not be opened.
  unopened,
}
