/// Which block of the book's Markdown is which block of the edited one
/// (#1534): leaves by what they say, then the quotes, lists and items they
/// stand in by the leaves that are the same.
library;

import 'package:niman/src/epub/edit/chapter_align.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_md_canon.dart';
import 'package:niman/src/epub/edit/chapter_note_pairs.dart';

/// Blocks of the book and blocks of the edited text that are the same words.
final class Group {
  /// A group of [olds], whose first is the block the new block paired with,
  /// and [news].
  const new(this.olds, this.news);

  /// The blocks of the book, in order, side by side in the XHTML.
  final List<MdLeaf> olds;

  /// The blocks of the edited text, in order.
  final List<MdLeaf> news;
}

/// The pairing of two documents' blocks.
final class Pairing {
  /// An empty pairing.
  new();

  /// The groups: blocks that became more or fewer blocks.
  final List<Group> groups = <Group>[];

  /// The group each block of the book in one is in.
  final Map<MdLeaf, Group> groupOfOld = Map<MdLeaf, Group>.identity();

  /// The group each block of the edited text in one is in.
  final Map<MdLeaf, Group> groupOfNew = Map<MdLeaf, Group>.identity();

  /// The old leaf each paired new leaf is.
  final Map<MdLeaf, MdLeaf> oldOfNew = Map<MdLeaf, MdLeaf>.identity();

  /// The new leaf each paired old leaf is.
  final Map<MdLeaf, MdLeaf> newOfOld = Map<MdLeaf, MdLeaf>.identity();

  /// The old container each paired new container is.
  final Map<MdBox, MdBox> oldBoxOfNew = Map<MdBox, MdBox>.identity();

  /// The new container each paired old container is.
  final Map<MdBox, MdBox> newBoxOfOld = Map<MdBox, MdBox>.identity();

  /// The old leaf each new leaf that moved is: a block that stands in
  /// another place, or another kind of block, than it did, whose own source
  /// is written where it goes.
  final Map<MdLeaf, MdLeaf> movedFromOld = Map<MdLeaf, MdLeaf>.identity();

  /// The new leaf each old leaf that moved became.
  final Map<MdLeaf, MdLeaf> movedToNew = Map<MdLeaf, MdLeaf>.identity();
}

/// The alignment of the leaves of [oldDoc] with those of [newDoc]: by what
/// they write first, then, where they differ, by what they say as
/// [oldShape] and [newShape] read it. A note none of whose words stayed is
/// still the note of its label.
List<BlockAlign> alignLeaves(
  MdDoc oldDoc,
  MdDoc newDoc,
  MdReading oldShape,
  MdReading newShape,
) {
  final oldLeaves = oldDoc.leaves;
  final newLeaves = newDoc.leaves;
  AlignBlock refine(MdReading reading, MdLeaf leaf) => AlignBlock.lazy(
    reading.shape(leaf),
    () => wordsOfLeaf(leaf),
    moveKey: () => reading.body(leaf),
  );
  final entries = alignBlocks(
    [
      for (final l in oldLeaves)
        AlignBlock.lazy(rawKey(l), () => wordsOfLeaf(l)),
    ],
    [
      for (final l in newLeaves)
        AlignBlock.lazy(rawKey(l), () => wordsOfLeaf(l)),
    ],
    refineOld: (i) => refine(oldShape, oldLeaves[i]),
    refineNew: (j) => refine(newShape, newLeaves[j]),
  );
  return notesByLabel(entries, oldLeaves, newLeaves);
}

/// Pairs the leaves of [oldDoc] with those of [newDoc], read as [oldShape]
/// and [newShape] read them.
Pairing pairDocuments(
  MdDoc oldDoc,
  MdDoc newDoc,
  MdReading oldShape,
  MdReading newShape,
) {
  final oldLeaves = oldDoc.leaves;
  final newLeaves = newDoc.leaves;
  final entries = alignLeaves(oldDoc, newDoc, oldShape, newShape);
  final pairing = Pairing();
  final moving = <(MdLeaf, MdLeaf)>[];
  for (final entry in entries) {
    if (entry.kind != AlignKind.kept && entry.kind != AlignKind.changed) {
      continue;
    }
    final o = oldLeaves[entry.oldIndex];
    final n = newLeaves[entry.newIndex];
    final notes = o.kind == MdKind.note && n.kind == MdKind.note;
    if (entry.moved && !notes) {
      moving.add((o, n));
      continue;
    }
    if (_alike(o, n) && _join(pairing, o, n)) {
      pairing.oldOfNew[n] = o;
      pairing.newOfOld[o] = n;
    } else if (!notes) {
      moving.add((o, n));
    }
  }
  // An item or a note whose words were all replaced is still that item.
  for (final entry in {...pairing.newBoxOfOld}.entries) {
    final o = entry.key.head;
    final n = entry.value.head;
    if (o != null &&
        n != null &&
        !pairing.newOfOld.containsKey(o) &&
        !pairing.oldOfNew.containsKey(n)) {
      pairing.oldOfNew[n] = o;
      pairing.newOfOld[o] = n;
    }
  }
  for (final (o, n) in moving) {
    if (pairing.newOfOld.containsKey(o) || pairing.oldOfNew.containsKey(n)) {
      continue;
    }
    if (!_movable(pairing, o, n)) continue;
    pairing.movedFromOld[n] = o;
    pairing.movedToNew[o] = n;
  }
  return pairing;
}

/// Whether the block [o] can be written again where [n] stands, with its
/// own source: it is the kind of block that has an element of its own and
/// is no more than another block's words.
bool _movable(Pairing pairing, MdLeaf o, MdLeaf n) {
  final site = o.site;
  if (site == null) return false;
  // The parts of the contents list and of a definition list stay where
  // they are.
  if (o.lock?.reason == ChapterLockReason.contents ||
      site.element?.parent?.local == 'dl') {
    return false;
  }
  const words = {MdKind.paragraph, MdKind.heading, MdKind.item};
  if (words.contains(o.kind) && words.contains(n.kind)) {
    // An item's words move on their own only with the whole item.
    return o.kind != MdKind.item || !pairing.newBoxOfOld.containsKey(o.parent);
  }
  return o.kind == n.kind &&
      (o.kind == MdKind.table ||
          o.kind == MdKind.code ||
          o.kind == MdKind.rule) &&
      site.element != null;
}

/// Whether [n] can be [o] changed: the same kind of block, or a paragraph
/// and a heading, which are one element renamed.
bool _alike(MdLeaf o, MdLeaf n) {
  if (o.kind == n.kind) return true;
  final words = {MdKind.paragraph, MdKind.heading};
  return words.contains(o.kind) &&
      words.contains(n.kind) &&
      o.site?.element != null;
}

List<MdBox> _chain(MdLeaf leaf) {
  final out = <MdBox>[];
  for (var up = leaf.parent; up != null; up = up.parent) {
    out.insert(0, up);
  }
  return out;
}

/// Pairs the containers of [o] and [n] when they stand alike, and says
/// whether they do.
bool _join(Pairing pairing, MdLeaf o, MdLeaf n) {
  final old = _chain(o);
  final neu = _chain(n);
  if (old.length != neu.length) return false;
  for (var i = 0; i < old.length; i++) {
    final a = old[i];
    final b = neu[i];
    if (a.kind != b.kind ||
        (a.kind == MdBoxKind.list && a.ordered != b.ordered)) {
      return false;
    }
    final seenOld = pairing.oldBoxOfNew[b];
    final seenNew = pairing.newBoxOfOld[a];
    // Two lists the edit left side by side are one list to the Markdown.
    final merged = a.kind == MdBoxKind.list;
    if ((seenOld != null && seenOld != a && !merged) ||
        (seenNew != null && seenNew != b)) {
      return false;
    }
  }
  for (var i = 0; i < old.length; i++) {
    pairing.oldBoxOfNew.putIfAbsent(neu[i], () => old[i]);
    pairing.newBoxOfOld[old[i]] = neu[i];
  }
  return true;
}
