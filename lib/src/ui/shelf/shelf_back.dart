/// What on the Shelf takes the system's Back before the shell does (#1523).
final class ShelfBack {
  /// Asks the Shelf to take a Back; set by what can, and null while nothing
  /// there can.
  bool Function()? taker;

  /// Gives the Back to the Shelf: true when something there took it, and the
  /// shell leaves it at that.
  bool take() => taker?.call() ?? false;
}
