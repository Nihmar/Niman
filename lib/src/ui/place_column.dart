/// The left column of a place on the wide shell: which list the left island
/// holds for the place on screen, in one table.
///
/// The rail, the island, the sidebar's toggle and the rule that pressing the
/// active place shows or hides its column all ask [placeColumnOf]; none keeps
/// an answer of its own.
///
/// Giving a place its column is a new [PlaceColumn] value and an entry in
/// [placeColumnOf] and in the wide body's list of columns (`ShellWideBody`).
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

  /// The journal's month, with today and the latest entries.
  journal,

  /// The Shelf's: the read states, the catalogs.
  books,

  /// The projects, and what is in each.
  projects,
}

/// Whether [tab] is its column: the notes, the search, the decks and the
/// projects are the list in the left island, not a page with a list beside it.
/// Where the island lies over the panes, arriving on one of them opens it.
bool opensItsColumn(ShellTab tab) =>
    tab == ShellTab.files || sidebarViews.contains(tab);

/// The places that show in the left island in place of the notes, with the
/// panes and the dock beside them.
const Set<ShellTab> sidebarViews = {
  ShellTab.search,
  ShellTab.study,
  ShellTab.projects,
};

/// The column [tab] shows on a wide window, or null for a place that has
/// none: its page takes the island's width.
PlaceColumn? placeColumnOf(ShellTab tab) => switch (tab) {
  ShellTab.files || ShellTab.quickNote => PlaceColumn.notes,
  ShellTab.search => PlaceColumn.search,
  ShellTab.study => PlaceColumn.study,
  ShellTab.todo => PlaceColumn.todo,
  ShellTab.journal => PlaceColumn.journal,
  ShellTab.shelf => PlaceColumn.books,
  ShellTab.projects => PlaceColumn.projects,
  // Home and the Statistics are pages of their own; Settings floats over the
  // shell.
  ShellTab.home || ShellTab.statistics || ShellTab.settings => null,
};
