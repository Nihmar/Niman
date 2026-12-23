import 'dart:math' as math;

import 'package:niman/src/epub/contents/contents_markup.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';

/// How a contents document lays its list out: what a line at each level
/// starts with, as its own items show it.
final class ContentsIndents {
  /// The layout of [_markup]'s list, or of the one [host] is to hold when it
  /// has none. [_steps] is how many steps in one level is of the next: two
  /// where a list stands between.
  new(this._markup, {required XEl? host, required this._steps}) {
    for (final item in _markup.items) {
      final blank = blankOf(item.element);
      if (blank != null) _items.putIfAbsent(item.level, () => blank);
      if (item.nested case final list?) {
        final blank = blankOf(list);
        if (blank != null) _lists.putIfAbsent(item.level + 1, () => blank);
      }
    }
    final container = _markup.container;
    if (container != null) {
      _outside = blankOf(container);
      _step = _stepOf();
    } else {
      final blank = host == null ? null : blankOf(host);
      _step = (blank ?? '').contains('\t') ? '\t' : '  ';
      _outside = blank == null ? null : '$blank$_step';
    }
  }

  final ContentsMarkup _markup;
  final int _steps;
  final Map<int, String> _items = {};
  final Map<int, String> _lists = {};
  late final String? _outside;
  late final String _step;

  /// The line break of the document.
  late final String newline = _markup.source.contains('\r\n') ? '\r\n' : '\n';

  /// Whether the list is laid out in lines; else it is all on one.
  bool get inLines =>
      _items.isNotEmpty || (_markup.items.isEmpty && _outside != null);

  /// The blanks before [node] on its line; null when something else is
  /// before it there.
  String? blankOf(XNode node) {
    final source = _markup.source;
    var from = node.start;
    while (from > 0 && (source[from - 1] == ' ' || source[from - 1] == '\t')) {
      from--;
    }
    if (from == 0 || source[from - 1] != '\n') return null;
    return source.substring(from, node.start);
  }

  /// What a line with an item [level] deep starts with.
  String item(int level) =>
      _items[level] ??
      switch (_items[0]) {
        final first? => '$first${_step * (_steps * level)}',
        null => '${_outside ?? ''}${_step * (_steps * level + 1)}',
      };

  /// What a line with the list of the items [level] deep starts with.
  String list(int level) =>
      _lists[level] ??
      (level == 0 ? _outside ?? '' : '${item(level - 1)}$_step');

  /// One step in, from the levels there are.
  String _stepOf() {
    String? beyond(String? inner, String? outer) =>
        inner != null && outer != null && inner.startsWith(outer)
        ? inner.substring(outer.length)
        : null;
    final deeper = beyond(_items[1], _items[0]);
    if (deeper != null && deeper.isNotEmpty) {
      return deeper.substring(0, math.max(1, deeper.length ~/ _steps));
    }
    final first = beyond(_items[0], _outside);
    if (first != null && first.isNotEmpty) return first;
    return (_items[0] ?? _outside ?? '').contains('\t') ? '\t' : '  ';
  }
}
