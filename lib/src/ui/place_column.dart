/// The left column of a place on the wide shell: which list the left island
/// holds for the place on screen, in one table.
///
/// The rail, the island, the sidebar's toggle and the rule that pressing the
/// active place shows or hides its column all ask [placeColumnOf]; none keeps
/// an answer of its own.
///
/// A place whose column is not here yet keeps what it had: the Journal the
/// notes' tree, the Books their own slot. Giving one its column is a new
/// [PlaceColumn] value and an entry in [placeColumnOf] and in the wide
/// body's list of columns (`ShellWideBody`).
library;

import 'package:niman/src/ui/shell_navigation.dart';

/// The lists the left island can hold.
enum PlaceColumn {
  /// The notes' tree or grid.
  notes,

  /// The search, with its tags.
  search,

  /// The decks' tree.
  study,

  /// The task list's own views: due ranges, projects, contexts and tags.
  todo,
}

/// Whether [tab] is its column: the notes, the search and the decks are the
/// list in the left island, not a page with a list beside it. Where the
/// island lies over the panes, arriving on one of them opens it.
bool opensItsColumn(ShellTab tab) =>
    tab == ShellTab.files || tab == ShellTab.search || tab == ShellTab.study;

/// The column [tab] shows on a wide window, or null for a place that has
/// none: its page takes the island's width.
PlaceColumn? placeColumnOf(ShellTab tab) => switch (tab) {
  ShellTab.files ||
  ShellTab.quickNote ||
  // No column of its own yet: the tree stays beside the calendar.
  ShellTab.journal => PlaceColumn.notes,
  ShellTab.search => PlaceColumn.search,
  ShellTab.study => PlaceColumn.study,
  ShellTab.todo => PlaceColumn.todo,
  // Home is a page of its own; the Books have a slot of their own, which
  // covers the island; Settings floats over the shell.
  ShellTab.home || ShellTab.shelf || ShellTab.settings => null,
};
