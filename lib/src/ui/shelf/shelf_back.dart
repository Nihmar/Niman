/// What on the Shelf takes the system's Back before the shell does (#1523).
final class ShelfBack {
  /// Asks the page standing in the grid's place — a book's, a catalog's — to
  /// go up a level; set by that page, and null while the grid shows.
  bool Function()? taker;

  /// Asks the grid's open search to close; set by its header.
  bool Function()? search;

  /// Asked before [taker]: the selection of the books, which lies over
  /// whatever else could take it.
  bool Function()? first;

  /// Gives the Back to the Shelf: true when something there took it, and the
  /// shell leaves it at that.
  bool take() =>
      (first?.call() ?? false) || leavePage() || (search?.call() ?? false);

  /// Goes up a level, as the arrow at the top of the page does: true when a
  /// page stood in the grid's place, false on the grid, where the mouse's
  /// button, the key and the arrows go on to the notes.
  bool leavePage() => taker?.call() ?? false;
}
