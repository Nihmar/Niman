/// The one list edit the drafts share (#1415).
library;

/// [list] with the item at [from] moved so that it ends at index [to] of
/// the result.
List<T> moveInList<T>(List<T> list, int from, int to) {
  final moved = [...list];
  moved.insert(to, moved.removeAt(from));
  return moved;
}
