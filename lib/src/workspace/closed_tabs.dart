import 'package:flutter/foundation.dart';

/// A tab the reader closed (#1452): the note and the pane it was in.
///
/// Where the note was left (scroll, caret) is not kept here: the workspace's
/// `NotePlaces` holds it for every note that is not open, and a note opened
/// again starts there.
@immutable
final class ClosedTab {
  /// The tab of [path] that was in pane [pane].
  const new(this.path, this.pane);

  /// The library-relative path of the note.
  final String path;

  /// The index of the pane the tab was in.
  final int pane;

  @override
  bool operator ==(Object other) =>
      other is ClosedTab && other.path == path && other.pane == pane;

  @override
  int get hashCode => Object.hash(path, pane);

  @override
  String toString() => 'ClosedTab($path, pane $pane)';
}

/// The tabs closed last, newest at the end: what *Reopen closed tab* brings
/// back, one after the other (#1452).
@immutable
final class ClosedTabs {
  /// The stack [_entries] says, oldest first.
  const new([this._entries = const <ClosedTab>[]]);

  /// Reads a stored form; anything malformed reads as absent.
  factory fromJson(Object? json) {
    if (json is! List) return const ClosedTabs();
    final entries = <ClosedTab>[];
    for (final raw in json) {
      if (raw is! Map) continue;
      final path = raw['path'];
      final pane = raw['pane'];
      if (path is! String || path.isEmpty) continue;
      entries.add(ClosedTab(path, pane is int && pane >= 0 ? pane : 0));
    }
    return ClosedTabs(_trimmed(_onePerNote(entries)));
  }

  /// How many closed tabs are kept: the oldest is forgotten past it.
  static const int capacity = 20;

  final List<ClosedTab> _entries;

  /// How many are kept.
  int get length => _entries.length;

  /// Whether none is.
  bool get isEmpty => _entries.isEmpty;

  /// The tabs, oldest first.
  Iterable<ClosedTab> get entries => _entries;

  /// The one closed last, or null.
  ClosedTab? get last => _entries.isEmpty ? null : _entries.last;

  /// [closed] on top. A note is in the stack once: closing it again moves
  /// its entry to the top.
  ClosedTabs pushed(Iterable<ClosedTab> closed) {
    if (closed.isEmpty) return this;
    final paths = {for (final tab in closed) tab.path};
    return ClosedTabs(
      _trimmed([
        for (final tab in _entries)
          if (!paths.contains(tab.path)) tab,
        ...closed,
      ]),
    );
  }

  /// The stack without its top.
  ClosedTabs popped() =>
      _entries.isEmpty ? this : ClosedTabs(_entries.sublist(0, length - 1));

  /// Without the entries at [paths], or under one when it is a folder.
  ClosedTabs forgetting(Set<String> paths) {
    final kept = [
      for (final tab in _entries)
        if (!paths.any(
          (path) => tab.path == path || tab.path.startsWith('$path/'),
        ))
          tab,
    ];
    return kept.length == _entries.length ? this : ClosedTabs(kept);
  }

  /// The entries at [from], or under it when it is a folder, moved to [to].
  ClosedTabs moved(String from, String to) {
    if (from == to) return this;
    final prefix = '$from/';
    var changed = false;
    final entries = <ClosedTab>[];
    for (final tab in _entries) {
      if (tab.path == from) {
        entries.add(ClosedTab(to, tab.pane));
        changed = true;
      } else if (tab.path.startsWith(prefix)) {
        entries.add(
          ClosedTab('$to/${tab.path.substring(prefix.length)}', tab.pane),
        );
        changed = true;
      } else {
        entries.add(tab);
      }
    }
    return changed ? ClosedTabs(_onePerNote(entries)) : this;
  }

  /// The stored form, oldest first.
  List<Map<String, Object>> toJson() => [
    for (final tab in _entries) {'path': tab.path, 'pane': tab.pane},
  ];

  static List<ClosedTab> _onePerNote(List<ClosedTab> entries) {
    final seen = <String>{};
    return [
      for (final tab in entries.reversed)
        if (seen.add(tab.path)) tab,
    ].reversed.toList();
  }

  static List<ClosedTab> _trimmed(List<ClosedTab> entries) =>
      entries.length <= capacity
      ? entries
      : entries.sublist(entries.length - capacity);

  @override
  bool operator ==(Object other) =>
      other is ClosedTabs && listEquals(other._entries, _entries);

  @override
  int get hashCode => Object.hashAll(_entries);
}
