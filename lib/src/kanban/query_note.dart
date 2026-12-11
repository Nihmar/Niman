/// One note of a query board (#1489): a card.
final class QueryNote {
  /// Creates a card.
  const new({
    required this.path,
    required this.title,
    required this.modified,
    this.value,
  });

  /// The note's library-relative path.
  final String path;

  /// What the card shows: the note's title or its file name.
  final String title;

  /// The note's modification time as the index has it: what tells a card
  /// the index has read again since the board wrote it.
  final DateTime modified;

  /// What the note's field holds, or null when it has none.
  final String? value;

  /// This card with its field holding [value] instead.
  QueryNote withValue(String? value) =>
      QueryNote(path: path, title: title, modified: modified, value: value);
}
