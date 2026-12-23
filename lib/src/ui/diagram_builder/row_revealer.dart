import 'package:flutter/material.dart';

/// Brings a row of a form's list into view (#1583): the row of what was
/// selected on the drawing.
///
/// The list builds only the rows near the view, so a row it has not built
/// is walked to: from the nearest built one, as far as rows of that size
/// would take, until it is there.
final class RowRevealer {
  /// The list's scroll position.
  final ScrollController scroll = ScrollController();

  final Map<Object, GlobalKey> _keys = {};

  /// The most jumps one reveal makes: a list the walk does not converge on
  /// is left where it got to.
  static const int _maxJumps = 24;

  /// The widget key of the row [id] names.
  GlobalKey keyOf(Object id) => _keys.putIfAbsent(id, GlobalKey.new);

  /// Forgets the keys of the rows that are not among [ids] any more.
  void keepOnly(Iterable<Object> ids) {
    final kept = ids.toSet();
    _keys.removeWhere((id, _) => !kept.contains(id));
  }

  /// Shows the row at [index] of [ids] once this frame is laid out.
  void reveal(List<Object> ids, int index) => _after(ids, index, _maxJumps);

  /// Shows the top of the list, where its header is.
  void revealTop() {
    if (scroll.hasClients) scroll.jumpTo(scroll.position.minScrollExtent);
  }

  void _after(List<Object> ids, int index, int jumps) {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _reveal(ids, index, jumps),
    );
  }

  void _reveal(List<Object> ids, int index, int jumps) {
    if (index < 0 || index >= ids.length || !scroll.hasClients) return;
    final row = _keys[ids[index]]?.currentContext;
    if (row != null) {
      Scrollable.ensureVisible(row, alignment: 0.3);
      return;
    }
    if (jumps == 0) return;
    final position = scroll.position;
    final nearest = _nearestBuilt(ids, index);
    final height = nearest == null
        ? 0.0
        : _keys[ids[nearest]]!.currentContext!.size?.height ?? 0.0;
    final by = nearest == null
        ? position.viewportDimension
        : (index - nearest) * height;
    final to = (position.pixels + by).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (to == position.pixels) return;
    scroll.jumpTo(to);
    _after(ids, index, jumps - 1);
  }

  int? _nearestBuilt(List<Object> ids, int index) {
    int? nearest;
    for (var i = 0; i < ids.length; i++) {
      if (_keys[ids[i]]?.currentContext == null) continue;
      if (nearest == null || (i - index).abs() < (nearest - index).abs()) {
        nearest = i;
      }
    }
    return nearest;
  }

  /// Frees the scroll position.
  void dispose() => scroll.dispose();
}
