/// The identity of rows that have none of their own (#1415): slices, arrows,
/// messages and notes are plain values, so a list that reorders them keeps
/// a key for each, moved and removed with the row it names.
final class RowKeys {
  /// Keys for [count] rows.
  new(int count) : _keys = [for (var i = 0; i < count; i++) i] {
    _next = count;
  }

  final List<int> _keys;
  late int _next;

  /// The key of the row at [index].
  int operator [](int index) => _keys[index];

  /// How many rows there are.
  int get length => _keys.length;

  /// A row was added at the end; its key.
  int add() {
    _keys.add(_next);
    return _next++;
  }

  /// The row at [index] was removed.
  void removeAt(int index) => _keys.removeAt(index);

  /// The row at [from] was moved to [to] of the list it ends up in.
  void move(int from, int to) => _keys.insert(to, _keys.removeAt(from));
}
