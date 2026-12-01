/// What a folding command does to the note's folds (#1396).
enum FoldCommand {
  /// Fold the range the caret is in, or unfold it when it is folded.
  toggle,

  /// Fold every range of the note that can be folded.
  foldAll,

  /// Unfold every fold.
  unfoldAll,
}
