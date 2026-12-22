import 'package:flutter/material.dart';

/// Where a thumb finds a command of a selection.
enum SelectionPlace {
  /// The bar's first row: the four colours.
  colours,

  /// The bar's first row, after the colours.
  top,

  /// The bar's second row, an icon over its name.
  bar,

  /// The sheet behind the bar's *More*.
  more,

  /// The end of that sheet, where Android has *Other apps*: what the system
  /// itself does with a text (iOS).
  system,
}

/// What a command of a selection does: where a thumb finds it, and its icon.
/// The order is the one they are drawn in.
enum SelectionCommandKind {
  /// Highlights the passage.
  highlight(SelectionPlace.colours, Icons.border_color_outlined),

  /// Annotates the passage.
  annotate(SelectionPlace.top, Icons.edit_note),

  /// Looks the words up in the dictionaries.
  lookUp(SelectionPlace.bar, Icons.menu_book_outlined),

  /// Copies the text.
  copy(SelectionPlace.bar, Icons.copy_outlined),

  /// Reads aloud from here.
  listen(SelectionPlace.bar, Icons.record_voice_over_outlined),

  /// Copies a link to the passage.
  copyLink(SelectionPlace.more, Icons.link),

  /// Hands the text to the system's share sheet.
  share(SelectionPlace.more, Icons.share_outlined),

  /// Selects all of it.
  selectAll(SelectionPlace.more, Icons.select_all),

  /// Edits the book from here.
  edit(SelectionPlace.more, Icons.edit_outlined),

  /// The system's own dictionary.
  systemLookUp(SelectionPlace.system, Icons.travel_explore_outlined),

  /// The system's own search of the web.
  searchWeb(SelectionPlace.system, Icons.search);

  new(this.place, this.icon);

  /// Where a thumb finds it.
  final SelectionPlace place;

  /// Its icon.
  final IconData icon;
}

/// A command the thumb's selection bar offers.
@immutable
final class SelectionCommand {
  /// Does [kind], called [label], by [run].
  const new({required this.kind, required this.label, required this.run});

  /// What it does.
  final SelectionCommandKind kind;

  /// What it is called where it is drawn: short in the bar.
  final String label;

  /// Does it on the selection, and lets the selection go when it is done
  /// with it.
  final VoidCallback run;
}
