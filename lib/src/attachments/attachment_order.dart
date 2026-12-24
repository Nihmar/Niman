/// The orders the attachments are paged in (#1580). Each reads an index of its
/// own from where the page before ended (`attachments_table.dart`).
enum AttachmentOrder {
  /// The largest first.
  size('size', descending: true),

  /// The last changed first.
  modified('modified', descending: true),

  /// By name.
  name('name_key');

  new(this.column, {this.descending = false});

  /// The column of the table it goes by; the id breaks the ties.
  final String column;

  /// Whether the greatest comes first.
  final bool descending;
}
