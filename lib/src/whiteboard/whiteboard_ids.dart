/// The ids of new cards and arrows (#1608).
library;

import 'dart:math';

/// A new id of 16 hex digits, as Obsidian makes them, that is not in
/// [taken].
///
/// Random and not counted up: two devices that each add a card would count to
/// the same id, and the merge would take the two cards for one (#1613).
String newWhiteboardId(Set<String> taken, {Random? random}) {
  final source = random ?? _random;
  while (true) {
    final id = [
      for (var i = 0; i < 16; i++) source.nextInt(16).toRadixString(16),
    ].join();
    if (!taken.contains(id)) return id;
  }
}

final Random _random = Random.secure();
