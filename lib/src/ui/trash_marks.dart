import 'package:flutter/foundation.dart';
import 'package:niman/src/library/note_trash.dart';

/// Which rows of the trash are marked (#1456), and the filter over them.
///
/// A value: every change returns a new one. The rows are told apart by the
/// name each has in the trash, which no two share.
@immutable
final class TrashMarks {
  /// The rows named [names] marked, [anchor] the one a range runs from.
  const new([this.names = const <String>{}, this.anchor]);

  /// The names of the marked rows.
  final Set<String> names;

  /// The row marked last, where `Shift`+click's range starts.
  final String? anchor;

  /// Whether no row is marked.
  bool get isEmpty => names.isEmpty;

  /// How many rows are marked.
  int get length => names.length;

  /// Whether the row [name] is marked.
  bool contains(String name) => names.contains(name);

  /// [name] marked if it was not, let go if it was.
  TrashMarks toggled(String name) => contains(name)
      ? TrashMarks({...names}..remove(name), anchor == name ? null : anchor)
      : TrashMarks({...names, name}, name);

  /// The rows from the anchor to [name] marked, in [shown] — the rows as
  /// they are on screen; [name] alone without an anchor to run from.
  TrashMarks rangeTo(String name, List<String> shown) {
    final from = anchor == null ? -1 : shown.indexOf(anchor!);
    final to = shown.indexOf(name);
    if (from < 0 || to < 0) return TrashMarks({...names, name}, name);
    final low = from < to ? from : to;
    final high = from < to ? to : from;
    return TrashMarks({...names, ...shown.sublist(low, high + 1)}, anchor);
  }

  /// Only the rows still among [shown]: a filter, or a reload, took the rest
  /// out of sight, and a row not seen is not acted on.
  TrashMarks within(Iterable<String> shown) {
    final keep = shown.toSet();
    final kept = {
      for (final name in names)
        if (keep.contains(name)) name,
    };
    return kept.length == names.length
        ? this
        : TrashMarks(kept, keep.contains(anchor) ? anchor : null);
  }

  @override
  bool operator ==(Object other) =>
      other is TrashMarks &&
      other.anchor == anchor &&
      setEquals(other.names, names);

  @override
  int get hashCode => Object.hash(anchor, Object.hashAllUnordered(names));
}

/// The items of the trash whose name or original place has [filter] in it,
/// whatever the case; all of them for a blank filter.
List<TrashItem> trashMatching(List<TrashItem> items, String filter) {
  final wanted = filter.trim().toLowerCase();
  if (wanted.isEmpty) return items;
  return [
    for (final item in items)
      if (item.name.toLowerCase().contains(wanted) ||
          item.originalPath.toLowerCase().contains(wanted))
        item,
  ];
}
