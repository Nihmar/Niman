/// What the diagram builder edits (#1415): a diagram as a person thinks of
/// it, not as Mermaid writes it.
library;

/// A diagram the builder can make, open and write as Mermaid: a
/// `PieDraft`, a `FlowchartDraft`, a `SequenceDraft` or one that is a list
/// of rows, a `RowsDraft`.
///
/// A draft is immutable; every edit returns a new one. It is written with
/// `writeDraft` and read back with `readDraft`.
abstract interface class DiagramDraft {
  /// Whether the draft is enough to be drawn: a pie needs a slice, a
  /// sequence a participant. A draft that is not complete is written all
  /// the same, but the drawing parser refuses it.
  bool get isComplete;
}
