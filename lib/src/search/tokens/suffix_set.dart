/// Snowball's `among` over word endings: the longest of a list of suffixes
/// the word finishes with, and which group of the list it came from.
library;

import 'package:niman/src/search/tokens/stem_buffer.dart';

/// Suffixes in groups, found longest first. A group stands for the action a
/// step takes on its suffixes.
final class SuffixSet {
  /// [groups] are the suffixes of each action. Every suffix ends in a
  /// letter below U+0100, which holds for every language here.
  new(List<List<String>> groups) {
    final byLast = <int, List<_Entry>>{};
    for (var g = 0; g < groups.length; g++) {
      for (final suffix in groups[g]) {
        assert(
          suffix.codeUnitAt(suffix.length - 1) < 256,
          'a suffix ends below U+0100: $suffix',
        );
        byLast
            .putIfAbsent(suffix.codeUnitAt(suffix.length - 1), () => [])
            .add(_Entry(suffix, g));
      }
    }
    for (final entries in byLast.values) {
      entries.sort((a, b) => b.suffix.length.compareTo(a.suffix.length));
    }
    for (final MapEntry(:key, :value) in byLast.entries) {
      _byLast[key] = value;
    }
  }

  final List<List<_Entry>?> _byLast = List.filled(256, null);

  /// Where the suffix found by [find] begins.
  int start = 0;

  /// The group of the longest suffix [buffer] has before [end] that begins
  /// at [minStart] or after, or -1 when it has none. [start] is where that
  /// suffix begins.
  int find(StemBuffer buffer, int end, [int minStart = 0]) {
    if (end <= 0) return -1;
    final last = buffer[end - 1];
    if (last >= 256) return -1;
    final entries = _byLast[last];
    if (entries == null) return -1;
    for (final e in entries) {
      final from = end - e.suffix.length;
      if (from < minStart) continue;
      if (buffer.endsWith(e.suffix, end)) {
        start = from;
        return e.group;
      }
    }
    return -1;
  }
}

final class _Entry {
  const new(this.suffix, this.group);

  final String suffix;
  final int group;
}
