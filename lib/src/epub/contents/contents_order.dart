import 'package:niman/src/epub/contents/contents_chapter.dart';
import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/contents_tree.dart';

/// Where the entries of a list stand in the order the book is read, to put
/// others among them.
final class ContentsOrder {
  /// The order of a book read in [spine]'s, of whose chapters [chapters] are
  /// known. An entry in a chapter that is not is taken to open at its start.
  new(List<String> spine, this.chapters) {
    for (final (index, file) in spine.indexed) {
      _places.putIfAbsent(file, () => index);
    }
  }

  /// The chapters known.
  final Map<String, ContentsChapter> chapters;

  final Map<String, int> _places = {};

  /// Whether the reader opens [file].
  bool isRead(String file) => _places.containsKey(file);

  /// The line [entry] opens its chapter at; null for a label.
  int? _lineOf(ContentsEntry entry) => switch (entry) {
    ContentsEntry(:final place?) => place.line,
    ContentsEntry(:final target?) =>
      chapters[target.file]?.lineOf(target.fragment) ?? 0,
    _ => null,
  };

  /// Where [entry] is in the book, a number that grows with the reading; null
  /// for one that is nowhere.
  int? _keyOf(ContentsEntry entry) {
    final line = _lineOf(entry);
    return line == null ? null : _key(entry.file!, line);
  }

  int? _key(String file, int line) => switch (_places[file]) {
    final place? => place << 32 | line,
    null => null,
  };

  /// Those of [spots] no entry of [entries] opens at yet. An entry that opens
  /// a chapter is at its first words, whatever picture stands before them.
  List<ContentsSpot> notIn(
    List<ContentsEntry> entries,
    List<ContentsSpot> spots,
  ) {
    int? opened(String file, int line) {
      final chapter = chapters[file];
      final first = chapter != null && line <= chapter.opening;
      return _key(file, first ? chapter.start : line);
    }

    final there = {
      for (final entry in entries)
        if (_lineOf(entry) case final line?) opened(entry.file!, line),
    };
    return [
      for (final spot in spots)
        if (!there.contains(opened(spot.file, spot.line))) spot,
    ];
  }

  /// [entries] with one for each of [spots], where each falls in the reading,
  /// numbered from [id].
  ///
  /// A heading is as deep as its rank makes it beside the headings of the
  /// entries before it. Any other place is as deep as the entry before it.
  List<ContentsEntry> withSpots(
    List<ContentsEntry> entries,
    List<ContentsSpot> spots, {
    required int id,
  }) {
    var out = entries;
    final keys = [for (final entry in entries) _keyOf(entry)];
    for (final (index, spot) in spots.indexed) {
      final key = _key(spot.file, spot.line);
      final at = _placeOf(out, keys, key);
      final rank = spot.rank;
      final level = rank == null
          ? levelBetween(out, at, at == 0 ? 0 : out[at - 1].level)
          : _levelOf(out, at, rank);
      out = inserted(out, at, spot.entry(id + index, level: level));
      keys.insert(at, key);
    }
    return out;
  }

  int _placeOf(List<ContentsEntry> entries, List<int?> keys, int? key) {
    if (key == null) return entries.length;
    var last = -1;
    int? nearest;
    for (final (index, other) in keys.indexed) {
      if (other == null || other > key) continue;
      if (nearest == null || other >= nearest) {
        nearest = other;
        last = index;
      }
    }
    if (last >= 0) return last + 1;
    // Before all of them, and before the label the first is under.
    var first = keys.indexWhere((other) => other != null);
    if (first < 0) return entries.length;
    while (first > 0 && keys[first - 1] == null) {
      first--;
    }
    return first;
  }

  int _levelOf(List<ContentsEntry> entries, int at, int rank) {
    for (var i = at - 1; i >= 0; i = parentOf(entries, i)) {
      final own = _rankOf(entries[i]);
      if (own == rank) return entries[i].level;
      if (own < rank) return entries[i].level + 1;
    }
    return 0;
  }

  /// The rank of the heading [entry] opens at; where there is none, what its
  /// level would be the rank of.
  int _rankOf(ContentsEntry entry) {
    final chapter = chapters[entry.file];
    final line = _lineOf(entry);
    if (chapter == null || line == null) return entry.level + 1;
    return chapter.headings[line <= chapter.opening ? chapter.opening : line] ??
        entry.level + 1;
  }
}
