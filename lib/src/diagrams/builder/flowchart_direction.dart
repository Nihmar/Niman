/// Which way a flowchart, or a group in it, runs (#1415).
library;

/// A direction, with Mermaid's word for it.
enum FlowchartDirection {
  /// Top to bottom, `TD`.
  down('TD'),

  /// Left to right, `LR`.
  right('LR'),

  /// Bottom to top, `BT`.
  up('BT'),

  /// Right to left, `RL`.
  left('RL');

  new(this.keyword);

  /// The word after `flowchart` or `direction`.
  final String keyword;

  /// The direction [keyword] names, `TB` for `TD` too; null for no word of
  /// Mermaid's.
  static FlowchartDirection? of(String keyword) => switch (keyword) {
    'TD' || 'TB' => down,
    'LR' => right,
    'BT' => up,
    'RL' => left,
    _ => null,
  };
}
