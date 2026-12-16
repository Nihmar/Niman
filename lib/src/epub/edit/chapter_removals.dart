/// Blocks the editor took out (#1534): their source goes, and an `id` in it
/// moves to the next block that stays, or the one before it.
library;

import 'package:niman/src/epub/edit/chapter_boxes.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_rules.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_write_context.dart';

typedef _Gone = ({int start, int end, XEl? element, XEl? list, int line});

/// Plans the taking out of every block of the chapter the edit has no block
/// for; the edits are made by what it returns, once the blocks that moved
/// have been written where they go: the `id`s they carry are not left as
/// anchors.
void Function() planRemovals(WriteContext c) {
  final gone = <_Gone>[];
  // A block the edit took into the one before it is written there.
  bool taken(MdLeaf leaf) {
    return c.pairing.groupOfOld.containsKey(leaf);
  }

  void leafOf(MdLeaf leaf) {
    if (taken(leaf)) {
      c.note(
        ChapterChangeKind.removed,
        from: leaf,
        insertLine: c.lineAfter(leaf),
      );
      return;
    }
    final moved = c.pairing.movedToNew.containsKey(leaf);
    if (!moved) _checkLeaf(c, leaf);
    final site = leaf.site!;
    gone.add((
      start: site.start,
      end: site.end,
      element: site.element,
      list: null,
      line: leaf.line,
    ));
    if (!moved) {
      c.note(
        ChapterChangeKind.removed,
        from: leaf,
        insertLine: c.lineAfter(leaf),
      );
    }
  }

  void boxOf(MdBox box) {
    final head = box.kind == MdBoxKind.item ? box.head : null;
    if (head != null && taken(head)) {
      leafOf(head);
      return;
    }
    void check(MdNode node) {
      switch (node) {
        case MdLeaf() when c.pairing.movedToNew.containsKey(node):
          break;
        case MdLeaf():
          _checkLeaf(c, node);
          c.note(
            ChapterChangeKind.removed,
            from: node,
            insertLine: c.lineAfter(node),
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
  return () => _emit(c, gone);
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
      lock: const ChapterLock(ChapterLockReason.notTraced),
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
  if (leaf.site?.element?.parent?.local == 'dl') {
    // A term without its meaning, or the reverse, is no definition list.
    throw ChapterWriteFailure(
      ChapterFailureReason.readOnly,
      leaf.line,
      c.old.lines[leaf.line].trim(),
      'a part of a definition list is not taken out alone',
      original: true,
      lock: const ChapterLock(ChapterLockReason.term),
    );
  }
  if (leaf.lock != null || leaf.site == null) {
    throw ChapterWriteFailure(
      ChapterFailureReason.readOnly,
      leaf.line,
      c.old.lines[leaf.line].trim(),
      'it is read-only (${leaf.lock}) and was taken out',
      original: true,
      lock: leaf.lock ?? const ChapterLock(ChapterLockReason.notTraced),
    );
  }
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
  final named = [
    for (final e in c.markup.elements)
      if (e.id.isNotEmpty && !notes.contains(e)) e,
  ];
  final homes = _homes(c);
  for (final range in kept) {
    _checkNeighbours(c, range);
    final ids = <String>[];
    for (var i = _firstAt(named, range.start); i < named.length; i++) {
      if (named[i].start >= range.end) break;
      if (named[i].end <= range.end && !c.carried.contains(named[i].id)) {
        ids.add(named[i].id);
      }
    }
    final home = ids.isEmpty ? null : _home(homes, range.start, range.end);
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

/// The first of [elements], in order of where they start, that starts at or
/// after [offset].
int _firstAt(List<XEl> elements, int offset) {
  var lo = 0;
  var hi = elements.length;
  while (lo < hi) {
    final mid = (lo + hi) >> 1;
    if (elements[mid].start < offset) {
      lo = mid + 1;
    } else {
      hi = mid;
    }
  }
  return lo;
}

/// Whether [leaf] stays: it is paired, or it is the first block of a group
/// that was written from its own source.
bool _stays(WriteContext c, MdLeaf leaf) {
  final group = c.pairing.groupOfOld[leaf];
  return group == null
      ? c.pairing.newOfOld[leaf] != null
      : group.olds.first == leaf;
}

/// The blocks that stay and can take an id in, in order.
List<Site> _homes(WriteContext c) => [
  for (final leaf in c.old.leaves)
    if (leaf.site case final site?
        when site.element != null &&
            site.nav == null &&
            _stays(c, leaf) &&
            (site.kind == SiteKind.paragraph ||
                site.kind == SiteKind.heading ||
                site.kind == SiteKind.item ||
                site.kind == SiteKind.note))
      site,
];

/// Where the ids of a block taken out go: the start of the words of the next
/// block that stays, else of the one before.
int? _home(List<Site> homes, int start, int end) {
  var lo = 0;
  var hi = homes.length;
  while (lo < hi) {
    final mid = (lo + hi) >> 1;
    if (homes[mid].start < end) {
      lo = mid + 1;
    } else {
      hi = mid;
    }
  }
  if (lo < homes.length) return homes[lo].contentStart;
  for (var i = homes.length - 1; i >= 0; i--) {
    if (homes[i].end <= start) return homes[i].contentStart;
  }
  return null;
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
      ChapterFailureReason.runsMerge,
      range.line,
      c.old.lines[range.line].trim(),
      'taking this block out would run the text before and after it into '
      'one paragraph',
      original: true,
    );
  }
}
