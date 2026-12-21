/// What the phone's Search page lists under its chips.
library;

/// The chips that choose a list: the notes the query found, the open tasks
/// holding its words, or the commands and settings matching it.
enum SearchPhoneChip {
  /// The notes: the list Search has always shown.
  notes,

  /// The open tasks.
  tasks,

  /// The commands, the settings and the Home's actions.
  commands,
}

/// The count a chip wears: nothing while it is not known, `99+` past ninety
/// nine, and a `+` after the number when more is there to be read.
String? searchCountLabel(int? count, {bool more = false}) {
  if (count == null) return null;
  if (count > 99) return '99+';
  return more ? '$count+' : '$count';
}
