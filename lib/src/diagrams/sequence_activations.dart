/// Who is active along a sequence's lifelines while it is laid out: the
/// bars `activate` and a message's `+` open, and `deactivate` and `-`
/// close.
library;

import 'dart:ui';

/// The width of a bar.
const double _barWidth = 10;

/// The bars of a sequence, opened and closed from the top down.
///
/// A bar opened while another is open on the same lifeline sits on it, half
/// a bar to the right, as Mermaid draws it. A closing with nothing open is
/// stepped over.
final class SequenceActivations {
  final Map<int, List<({double x, double top, int order})>> _open = {};
  final List<({int order, Rect rect})> _bars = [];
  int _count = 0;

  /// The bars closed so far, in the order they were opened.
  List<Rect> get bars => [
    for (final bar in [..._bars]..sort((a, b) => a.order.compareTo(b.order)))
      bar.rect,
  ];

  /// Opens a bar at [y] on the lifeline of column [column], at [centerX].
  void open(int column, double centerX, double y) {
    final stack = _open.putIfAbsent(column, () => []);
    stack.add((
      x: centerX + stack.length * _barWidth / 2,
      top: y,
      order: _count++,
    ));
  }

  /// Closes the last bar opened on [column], at [y].
  void close(int column, double y) {
    final stack = _open[column];
    if (stack == null || stack.isEmpty) return;
    _add(stack.removeLast(), y);
  }

  /// Closes every bar still open, at [y].
  void closeAll(double y) {
    for (final stack in _open.values) {
      for (final bar in stack) {
        _add(bar, y);
      }
      stack.clear();
    }
  }

  /// Where a line meets the lifeline of [column], at [centerX]: on the right
  /// or the left side of the bars open on it.
  double edge(int column, double centerX, {required bool right}) {
    final stack = _open[column];
    if (stack == null || stack.isEmpty) return centerX;
    return right ? stack.last.x + _barWidth / 2 : stack.first.x - _barWidth / 2;
  }

  void _add(({double x, double top, int order}) bar, double y) => _bars.add((
    order: bar.order,
    // A bar opened and closed at once is still seen.
    rect: Rect.fromLTRB(
      bar.x - _barWidth / 2,
      bar.top,
      bar.x + _barWidth / 2,
      y - bar.top < _barWidth ? bar.top + _barWidth : y,
    ),
  ));
}
