/// How a sequence draft's rows are moved, joined in blocks and taken out
/// (#1584).
///
/// A block is a run of rows, from the one that opens it to its `end`, so
/// each edit here keeps every `end` with its opening and every section
/// inside a block of its kind.
library;

import 'dart:math';

import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';

/// Where each block of [items] ends: by the index of every row that opens
/// one, or starts a section or ends in one, the index of the opening row
/// and of the `end`.
Map<int, ({int open, int end})> blocksOf(List<SequenceItemDraft> items) {
  final blocks = <int, ({int open, int end})>{};
  final open = <List<int>>[];
  for (final (i, item) in items.indexed) {
    switch (item) {
      case BlockDraft():
        open.add([i]);
      case SectionDraft() when open.isNotEmpty:
        open.last.add(i);
      case BlockEndDraft() when open.isNotEmpty:
        final rows = open.removeLast()..add(i);
        for (final row in rows) {
          blocks[row] = (open: rows.first, end: i);
        }
      case _:
    }
  }
  return blocks;
}

/// How many blocks are round each of [items]; a block's own rows stand
/// outside it.
List<int> depthsOf(List<SequenceItemDraft> items) {
  final depths = <int>[];
  var depth = 0;
  for (final item in items) {
    if (item is BlockEndDraft && depth > 0) depth--;
    depths.add(item is SectionDraft && depth > 0 ? depth - 1 : depth);
    if (item is BlockDraft) depth++;
  }
  return depths;
}

/// The indices of the rows of [items] that end an activation nobody
/// started: a `deactivate`, or a message marked `-`. Another Mermaid
/// refuses the diagram for one.
Set<int> strayDeactivations(List<SequenceItemDraft> items) {
  final active = <String, int>{};
  final stray = <int>{};
  void end(String id, int index) {
    final count = active[id] ?? 0;
    if (count == 0) {
      stray.add(index);
    } else {
      active[id] = count - 1;
    }
  }

  void start(String id) => active[id] = (active[id] ?? 0) + 1;
  for (final (i, item) in items.indexed) {
    switch (item) {
      case ActivationDraft(:final participant, active: true):
        start(participant);
      case ActivationDraft(:final participant):
        end(participant, i);
      case MessageDraft(:final to, activates: true):
        start(to);
      case MessageDraft(:final from, deactivates: true):
        end(from, i);
      case _:
    }
  }
  return stray;
}

/// The edits of a sequence's rows.
extension SequenceRows on SequenceDraft {
  /// This sequence without the row at [index].
  ///
  /// A block goes with its sections and its `end`, and what it held stays;
  /// a section goes and what it held joins the one before. What ended an
  /// activation the row started goes with it. A line kept after the row
  /// stays where it was.
  SequenceDraft removeItem(int index) {
    final block = items[index] is SectionDraft ? null : blocksOf(items)[index];
    if (block == null) return withoutRows({index});
    return withoutRows({
      for (final MapEntry(key: row, value: other) in blocksOf(items).entries)
        if (other == block) row,
    });
  }

  /// This sequence without the rows at [rows], and without what ended the
  /// activations they started.
  SequenceDraft withoutRows(Set<int> rows) {
    final before = strayDeactivations(items);
    final left = <SequenceItemDraft>[];
    final from = <int>[];
    for (final (i, item) in items.indexed) {
      if (rows.contains(i)) continue;
      left.add(item);
      from.add(i);
    }
    final after = strayDeactivations(left);
    return copyWith(
      items: [
        for (final (i, item) in left.indexed)
          if (!after.contains(i) || before.contains(from[i]))
            item
          else if (item is MessageDraft)
            item.marked(),
      ],
    );
  }

  /// This sequence with the row at [from] moved to index [to] of the list it
  /// ends up in, taking the lines kept after it.
  ///
  /// A block's opening row takes the whole block. Its `end` and its sections
  /// move alone, which is how rows are taken in and left out. A move that
  /// would leave a block open, or a section outside one, changes nothing.
  SequenceDraft moveItem(int from, int to) {
    if (from == to || items[from] is KeptLineDraft) return this;
    var last = from;
    if (items[from] is BlockDraft) last = blocksOf(items)[from]?.end ?? from;
    while (last + 1 < items.length && items[last + 1] is KeptLineDraft) {
      last++;
    }
    // Before which row of the list as it is: down, past what follows the
    // rows that move, and never between a row and the lines kept after it.
    var before = to > from ? max(to + 1, last + 2) : to;
    if (before > items.length) before = items.length;
    if (to < from) {
      while (before > 0 && items[before] is KeptLineDraft) {
        before--;
      }
    }
    while (before < items.length && items[before] is KeptLineDraft) {
      before++;
    }
    if (before >= from && before <= last + 1) return this;
    final moved = [
      ...items.sublist(0, from < before ? from : before),
      if (before < from) ...[
        ...items.sublist(from, last + 1),
        ...items.sublist(before, from),
        ...items.sublist(last + 1),
      ] else ...[
        ...items.sublist(last + 1, before),
        ...items.sublist(from, last + 1),
        ...items.sublist(before),
      ],
    ];
    return areBlocksWhole(moved) ? copyWith(items: moved) : this;
  }

  /// This sequence with a block of [kind] round the row at [index], or round
  /// the whole block that row opens, and the lines kept after it.
  SequenceDraft wrapItem(int index, BlockKind kind, {String label = ''}) {
    var last = index;
    if (items[index] is BlockDraft) last = blocksOf(items)[index]!.end;
    while (last + 1 < items.length && items[last + 1] is KeptLineDraft) {
      last++;
    }
    return copyWith(
      items: [
        ...items.sublist(0, index),
        BlockDraft(kind: kind, label: label),
        ...items.sublist(index, last + 1),
        const BlockEndDraft(),
        ...items.sublist(last + 1),
      ],
    );
  }

  /// This sequence with another section at the end of the block the row at
  /// [index] is part of, and where it stands.
  (SequenceDraft, int) addSection(int index) {
    final end = blocksOf(items)[index]!.end;
    return (insertItem(end, const SectionDraft()), end);
  }
}

/// Whether every block of [items] is closed, and every section in a block
/// that has more than one.
bool areBlocksWhole(List<SequenceItemDraft> items) {
  final open = <BlockKind>[];
  for (final item in items) {
    switch (item) {
      case BlockDraft(:final kind):
        open.add(kind);
      case SectionDraft() when open.isEmpty || open.last.divider == null:
        return false;
      case BlockEndDraft():
        if (open.isEmpty) return false;
        open.removeLast();
      case _:
    }
  }
  return open.isEmpty;
}
