/// The ids of new cards and arrows (#1608).
library;

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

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

/// An id of 16 hex digits made from [content], not in [taken]: the same for
/// the same content, so that merging the same files again, or on another
/// device, gives the same whiteboard (#1613).
String derivedWhiteboardId(String content, Set<String> taken) {
  for (var round = 0; ; round++) {
    final seed = round == 0 ? content : '$round\n$content';
    final id = sha256.convert(utf8.encode(seed)).toString().substring(0, 16);
    if (!taken.contains(id)) return id;
  }
}
