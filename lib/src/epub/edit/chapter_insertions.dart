/// Blocks the editor added (#1534): written beside the block of the book
/// they come after, or before, and dressed as the blocks near them are.
library;

import 'package:niman/src/epub/edit/chapter_align.dart';
import 'package:niman/src/epub/edit/chapter_boxes.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_render.dart';
import 'package:niman/src/epub/edit/chapter_write_context.dart';

/// Writes every block of the edited Markdown the chapter has none for.
void planInsertions(WriteContext c) {
  final index = Map<MdLeaf, int>.identity();
  for (final (i, leaf) in c.old.leaves.indexed) {
    index[leaf] = i;
  }
  _siblings(c, c.edited.nodes, null, index);
}

/// The old element and range of [node], when it is a block of the book.
({int start, int end, int near, MdLeaf? leaf})? _present(
  WriteContext c,
  MdNode node,
  Map<MdLeaf, int> index,
) {
  switch (node) {
    case MdLeaf():
      final old = c.pairing.oldOfNew[node];
      final site = old?.site;
      if (old == null || site == null) return null;
      return (
        start: site.start,
        end: site.end,
        near: index[old] ?? 0,
        leaf: old,
      );
    case MdBox():
      final old = c.pairing.oldBoxOfNew[node];
      final element = old == null ? null : boxElement(old);
      if (old == null || element == null) return null;
      MdLeaf? any;
      void first(MdNode n) {
        if (any != null) return;
        if (n is MdLeaf) {
          any = n;
        } else if (n is MdBox) {
          n.children.forEach(first);
        }
      }

      first(old);
      return (
        start: element.start,
        end: element.end,
        near: index[any] ?? 0,
        leaf: any,
      );
  }
}

void _siblings(
  WriteContext c,
  List<MdNode> all,
  MdBox? parent,
  Map<MdLeaf, int> index,
) {
  // The notes are at the end of the chapter's text and wherever the book
  // keeps them: a block is never written beside one.
  final nodes = [
    for (final node in all)
      if (!(node is MdBox && node.kind == MdBoxKind.note)) node,
  ];
  for (final node in all) {
    if (node is MdBox &&
        node.kind == MdBoxKind.note &&
        c.pairing.oldBoxOfNew[node] == null) {
      _note(c, node);
      NodeRenderer(c, 0).render(node);
    }
  }
  var i = 0;
  while (i < nodes.length) {
    final here = _present(c, nodes[i], index);
    if (here != null) {
      if (nodes[i] is MdBox) {
        _siblings(c, (nodes[i] as MdBox).children, nodes[i] as MdBox, index);
      }
      i++;
      continue;
    }
    var end = i;
    while (end < nodes.length && _present(c, nodes[end], index) == null) {
      end++;
    }
    final run = nodes.sublist(i, end);
    final next = end < nodes.length ? _present(c, nodes[end], index) : null;
    final before = i > 0 ? _present(c, nodes[i - 1], index) : null;
    _insertRun(c, run, parent, before, next, index);
    i = end;
  }
}

void _insertRun(
  WriteContext c,
  List<MdNode> run,
  MdBox? parent,
  ({int start, int end, int near, MdLeaf? leaf})? before,
  ({int start, int end, int near, MdLeaf? leaf})? next,
  Map<MdLeaf, int> index,
) {
  final near = next?.near ?? before?.near ?? _parentNear(c, parent, index);
  final renderer = NodeRenderer(
    c,
    near,
    itemNear: before?.near ?? next?.near,
    before: before?.leaf,
    next: next?.leaf,
    splits: _splits(run, before?.leaf, next?.leaf),
  );
  for (final node in run) {
    _note(c, node);
  }
  if (next != null) {
    final indent = c.indentAt(next.start);
    final text = run.map(renderer.render).join('${c.newline}$indent');
    c.splices.insert(next.start, '$text${c.newline}$indent');
    return;
  }
  if (before != null) {
    final indent = c.indentAt(before.start);
    final text = run.map(renderer.render).join('${c.newline}$indent');
    final at = parent?.kind == MdBoxKind.item && _isHead(c, parent!, before)
        ? _itemEnd(c, parent)
        : before.end;
    c.splices.insert(at, '${c.newline}$indent$text');
    return;
  }
  // Nothing of the chapter beside them: inside what holds them.
  final holder = parent == null
      ? c.markup.body
      : (c.pairing.oldBoxOfNew[parent] == null
            ? null
            : boxElement(c.pairing.oldBoxOfNew[parent]!));
  if (holder == null) {
    throw c.fail(
      ChapterFailureReason.noPlace,
      run.first.line,
      'there is no place in the chapter for this block',
    );
  }
  final indent = c.indentAt(holder.start);
  final text = run.map(renderer.render).join('${c.newline}$indent');
  c.splices.insert(
    holder.closeStart,
    '${c.newline}$indent$text${c.newline}$indent',
  );
}

bool _isHead(
  WriteContext c,
  MdBox parent,
  ({int start, int end, int near, MdLeaf? leaf}) place,
) {
  final old = c.pairing.oldBoxOfNew[parent];
  final element = old == null ? null : boxElement(old);
  return element != null &&
      element.start == place.start &&
      element.end == place.end;
}

int _itemEnd(WriteContext c, MdBox parent) =>
    boxElement(c.pairing.oldBoxOfNew[parent]!)!.closeStart;

int _parentNear(WriteContext c, MdBox? parent, Map<MdLeaf, int> index) {
  final old = parent == null ? null : c.pairing.oldBoxOfNew[parent];
  MdLeaf? any;
  void first(MdNode n) {
    if (any != null) return;
    if (n is MdLeaf) {
      any = n;
    } else if (n is MdBox) {
      n.children.forEach(first);
    }
  }

  if (old != null) first(old);
  return index[any] ?? 0;
}

void _note(WriteContext c, MdNode node) {
  switch (node) {
    case MdLeaf() when c.pairing.movedFromOld.containsKey(node):
      break;
    case MdLeaf():
      if (node.kind == MdKind.opaque) {
        throw c.fail(
          ChapterFailureReason.notStorable,
          node.line,
          'a chapter has no way to say ${node.opaque?.name}',
          lock: ChapterLock(node.opaque ?? ChapterLockReason.appBlock),
        );
      }
      c.note(ChapterChangeKind.added, to: node);
    case MdBox():
      for (final child in node.children) {
        _note(c, child);
      }
  }
}

/// The blocks of [run] split from the block of the chapter next to them: the
/// first from the one before, the last from the one after, when most of
/// their words are in it.
Map<MdNode, MdLeaf> _splits(List<MdNode> run, MdLeaf? before, MdLeaf? next) {
  final out = <MdNode, MdLeaf>{};
  bool part(MdNode node, MdLeaf? old) {
    if (node is! MdLeaf || old == null || node.kind != MdKind.paragraph) {
      return false;
    }
    final words = wordsOf(node.text);
    if (words.length < 2) return false;
    final there = wordsOf(old.text).toSet();
    return words.where(there.contains).length * 10 >= words.length * 6;
  }

  if (part(run.first, before)) out[run.first] = before!;
  if (part(run.last, next)) out[run.last] = next!;
  return out;
}
