/// The order a search lists its notes in (#1462, #1506).
enum SearchOrder {
  /// The best match first; a query of filters, with no words to match, in
  /// path order.
  relevance,

  /// The note modified last first.
  modified,

  /// By name, as the tree orders names.
  name,
}
