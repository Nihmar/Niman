/// Blocks the editor took out (#1534): their source goes, and an `id` in it
/// moves to the next block that stays, or the one before it.
library;

import 'package:niman/src/epub/edit/chapter_boxes.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_rules.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_write_context.dart';

typedef _Gone = ({int start, int end, XEl? element, XEl? list, int line});

/// Takes out every block of the chapter the edit has no block for.
void planRemovals(WriteContext c) {
  final gone = <_Gone>[];
  void leafOf(MdLeaf leaf) {
    _checkLeaf(c, leaf);
    final site = leaf.site!;
    gone.add((
      start: site.start,
      end: site.end,
      element: site.element,
      list: null,
      line: leaf.line,
    ));
    c.note(
      ChapterChangeKind.removed,
      from: leaf,
      insertLine: _lineAfter(c, leaf),
    );
  }

  void boxOf(MdBox box) {
    void check(MdNode node) {
      switch (node) {
        case MdLeaf():
          _checkLeaf(c, node);
          c.note(
            ChapterChangeKind.removed,
            from: node,
            insertLine: _lineAfter(c, node),
          );
        case MdBox():
          node.children.forEach(check);
      }
    }

    if (box.kind == MdBoxKind.list) {
      for (final item in box.children) {
        if (item is MdBox) _removeBox(c, item, gone, check);
      }
      return;
    }
    _removeBox(c, box, gone, check);
  }

  void visit(MdNode node) {
    switch (node) {
      case MdLeaf():
        if (c.pairing.newOfOld[node] == null) leafOf(node);
      case MdBox():
        if (c.pairing.newBoxOfOld[node] == null) {
          boxOf(node);
        } else {
          node.children.forEach(visit);
        }
    }
  }

  c.old.nodes.forEach(visit);
  _emit(c, gone);
}

void _removeBox(
  WriteContext c,
  MdBox box,
  List<_Gone> gone,
  void Function(MdNode) check,
) {
  check(box);
  final element = boxElement(box);
  if (element == null) {
    throw ChapterWriteFailure(
      ChapterFailureReason.readOnly,
      box.line,
      '',
      'a block of the chapter that cannot be traced would be taken out',
      original: true,
    );
  }
  gone.add((
    start: element.start,
    end: element.end,
    element: element,
    list: element.parent,
    line: box.line,
  ));
}

void _checkLeaf(WriteContext c, MdLeaf leaf) {
  if (leaf.lock != null || leaf.site == null) {
    throw ChapterWriteFailure(
      ChapterFailureReason.readOnly,
      leaf.line,
      c.old.lines[leaf.line].trim(),
      'it is read-only (${leaf.lock}) and was taken out',
      original: true,
    );
  }
}

int _lineAfter(WriteContext c, MdLeaf leaf) {
  // Where the block stood in the edited text: after the block before it that
  // stayed.
  final leaves = c.old.leaves;
  for (var i = leaves.indexOf(leaf) - 1; i >= 0; i--) {
    final mate = c.pairing.newOfOld[leaves[i]];
    if (mate != null) {
      return (mate.lastLine < mate.line ? mate.line : mate.lastLine) + 2;
    }
  }
  return 0;
}

void _emit(WriteContext c, List<_Gone> all) {
  // An emptied list goes whole.
  final byList = <XEl, List<_Gone>>{};
  for (final item in all) {
    if (item.element?.local == 'li' && item.list != null) {
      (byList[item.list!] ??= <_Gone>[]).add(item);
    }
  }
  final ranges = [...all];
  byList.forEach((list, items) {
    final total = list.children
        .whereType<XEl>()
        .where((e) => e.local == 'li')
        .length;
    if (items.length == total) {
      ranges.add((
        start: list.start,
        end: list.end,
        element: list,
        list: list.parent,
        line: items.first.line,
      ));
    }
  });
  ranges.sort(
    (a, b) => a.start != b.start
        ? a.start.compareTo(b.start)
        : b.end.compareTo(a.end),
  );
  final kept = <_Gone>[];
  for (final range in ranges) {
    if (kept.isNotEmpty && range.end <= kept.last.end) continue;
    kept.add(range);
  }
  final notes = c.source.notes!.definitions.values.toSet();
  for (final range in kept) {
    _checkNeighbours(c, range);
    final ids = [
      for (final e in c.markup.elements)
        if (e.start >= range.start &&
            e.end <= range.end &&
            e.id.isNotEmpty &&
            !notes.contains(e))
          e.id,
    ];
    final home = ids.isEmpty ? null : _home(c, range.start, range.end);
    if (ids.isNotEmpty && home == null) {
      c.splices.replace(range.start, range.end, _anchors(ids));
      continue;
    }
    c.splices.removeBlock(range.start, range.end);
    if (home != null) c.splices.insert(home, _anchors(ids));
  }
}

String _anchors(List<String> ids) =>
    [for (final id in ids) '<a id="${escapeAttribute(id)}"/>'].join();

/// Where the ids of a block taken out go: the start of the words of the next
/// block that stays, else of the one before.
int? _home(WriteContext c, int start, int end) {
  Site? before;
  for (final leaf in c.old.leaves) {
    final site = leaf.site;
    if (site == null ||
        site.element == null ||
        c.pairing.newOfOld[leaf] == null) {
      continue;
    }
    if (site.kind == SiteKind.table ||
        site.kind == SiteKind.code ||
        site.kind == SiteKind.rule ||
        site.kind == SiteKind.other) {
      continue;
    }
    if (site.start >= end) return site.contentStart;
    if (site.end <= start) before = site;
  }
  return before?.contentStart;
}

/// Taking a block out must not run the text on either side of it into one
/// paragraph: two runs of text with nothing but it between them are two
/// paragraphs only because it stands there.
void _checkNeighbours(WriteContext c, _Gone range) {
  final element = range.element;
  if (element == null || element.local == 'li') return;
  final siblings = element.parent?.children ?? const <XNode>[];
  final at = siblings.indexOf(element);
  bool text(Iterable<XNode> nodes) {
    for (final node in nodes) {
      if (node is XEl && blockTags.contains(node.local)) return false;
      if (hasVisible(node, c.text)) return true;
    }
    return false;
  }

  if (at > 0 &&
      at + 1 < siblings.length &&
      text(siblings.sublist(0, at).reversed) &&
      text(siblings.sublist(at + 1))) {
    throw ChapterWriteFailure(
      ChapterFailureReason.unsupported,
      range.line,
      c.old.lines[range.line].trim(),
      'taking this block out would run the text before and after it into '
      'one paragraph',
      original: true,
    );
  }
}
