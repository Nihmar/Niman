/// Which note of the book is which note of the edited text when their words
/// do not tell (#1537): a note is often a word or two, and with those
/// replaced it has nothing in common with what it was but its label.
library;

import 'package:niman/src/epub/edit/chapter_align.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/markdown/inline/link_references.dart';

/// [entries], the alignment of [olds] with [news], with the notes that do
/// not read the same paired by their labels.
///
/// A note that reads the same stays paired whatever its label is: the notes
/// were numbered anew. So do two notes that share their words, when the edit
/// took a note out or added one, which numbers the others anew too.
List<BlockAlign> notesByLabel(
  List<BlockAlign> entries,
  List<MdLeaf> olds,
  List<MdLeaf> news,
) {
  final labels = _labels(olds);
  final sameNotes =
      labels.length == _labels(news).length &&
      labels.containsAll(_labels(news));
  // The notes to pair, and what they were paired with by their words.
  final free = <String, int>{};
  final open = <int>[];
  final byWords = <int, int>{};
  for (final e in entries) {
    final o = e.oldIndex < 0 ? null : olds[e.oldIndex];
    final n = e.newIndex < 0 ? null : news[e.newIndex];
    final wasNote = o?.kind == MdKind.note;
    final isNote = n?.kind == MdKind.note;
    if (!wasNote && !isNote) continue;
    if (o != null && n != null) {
      if (e.kind == AlignKind.kept || !sameNotes) continue;
      if (wasNote && isNote && _label(o) == _label(n)) continue;
      byWords[e.newIndex] = e.oldIndex;
    }
    if (wasNote) free.putIfAbsent(_label(o!), () => e.oldIndex);
    if (isNote) open.add(e.newIndex);
  }
  final pairs = <int, int>{};
  for (final j in open) {
    if (free.remove(_label(news[j])) case final i?) pairs[j] = i;
  }
  if (pairs.isEmpty) return entries;
  final taken = pairs.values.toSet();
  for (final MapEntry(key: j, value: i) in byWords.entries) {
    if (!pairs.containsKey(j) && taken.add(i)) pairs[j] = i;
  }
  return _rebuilt(entries, pairs, taken, byWords);
}

/// [entries] with the new notes of [pairs] paired as it says; [taken] are
/// the old notes in it, [byWords] the pairs that may be undone.
List<BlockAlign> _rebuilt(
  List<BlockAlign> entries,
  Map<int, int> pairs,
  Set<int> taken,
  Map<int, int> byWords,
) {
  final out = <BlockAlign>[];
  for (final e in entries) {
    final paired = pairs[e.newIndex];
    if (paired != null) {
      out.add(BlockAlign(AlignKind.changed, paired, e.newIndex));
    } else if (byWords.containsKey(e.newIndex)) {
      out.add(BlockAlign(AlignKind.added, -1, e.newIndex));
    } else if (e.newIndex >= 0 || !taken.contains(e.oldIndex)) {
      out.add(e);
    }
  }
  // A note moved when a block that stayed is on its other side now.
  bool stays(BlockAlign e) => e.oldIndex >= 0 && e.newIndex >= 0 && !e.moved;
  final next = List<int>.filled(out.length + 1, 1 << 52);
  for (var at = out.length - 1; at >= 0; at--) {
    final e = out[at];
    next[at] = stays(e) && !pairs.containsKey(e.newIndex)
        ? e.oldIndex
        : next[at + 1];
  }
  var last = -1;
  for (final (at, e) in out.indexed) {
    if (!stays(e)) continue;
    if (e.oldIndex < last || e.oldIndex > next[at]) {
      out[at] = BlockAlign(e.kind, e.oldIndex, e.newIndex, moved: true);
    } else {
      last = e.oldIndex;
    }
  }
  // The old block of a pair undone that no other has is gone from where it
  // was.
  for (final was in byWords.values) {
    if (!taken.add(was)) continue;
    final after = out.indexWhere((e) => e.oldIndex > was && !e.moved);
    var at = after < 0 ? out.length : after;
    while (at > 0 && out[at - 1].kind == AlignKind.added) {
      at--;
    }
    out.insert(at, BlockAlign(AlignKind.removed, was, -1));
  }
  return out;
}

Set<String> _labels(List<MdLeaf> leaves) => {
  for (final leaf in leaves)
    if (leaf.kind == MdKind.note) _label(leaf),
};

String _label(MdLeaf leaf) => LinkReferences.normalize(leaf.label);
