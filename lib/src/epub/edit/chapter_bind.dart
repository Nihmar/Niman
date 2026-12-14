/// Which block of the XHTML each block of the Markdown is (#1534).
library;

import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_rules.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_site_builder.dart';
import 'package:niman/src/epub/edit/chapter_trace.dart';

/// Gives every leaf of [md] its [Site] and, when it has none that can be
/// edited, the reason why.
void bindLeaves(
  MdDoc md,
  NoteRules notes,
  TraceResult trace,
  SiteBuilder builder,
) {
  final byLine = <int, TraceCandidate>{
    for (final entry in trace.anchorLines.entries)
      entry.value: trace.candidates[entry.key],
  };
  for (final leaf in md.leaves) {
    switch (leaf.kind) {
      case MdKind.opaque:
        leaf.lock = _opaque(leaf);
      case MdKind.paragraph || MdKind.heading || MdKind.item || MdKind.note:
        _bindWords(leaf, md, notes, trace, builder);
      case MdKind.table || MdKind.code || MdKind.rule:
        final candidate = byLine[leaf.line];
        final element = candidate?.element;
        final want = switch (leaf.kind) {
          MdKind.table => 'table',
          MdKind.code => 'pre',
          _ => 'hr',
        };
        if (element == null || element.local != want) {
          // A block of the same line that is another kind of element: a
          // definition term is a bold paragraph.
          leaf.lock = candidate == null ? _untraced : _elsewhere;
          continue;
        }
        leaf.site = builder.byId(element);
        leaf.lock = leaf.kind == MdKind.code
            ? const ChapterLock(ChapterLockReason.code, 'code is not edited')
            : leaf.site!.lock;
    }
    if (leaf.site?.nav != null) leaf.lock = _contents;
  }
}

const ChapterLock _contents = ChapterLock(
  ChapterLockReason.contents,
  'it is in the contents list of the book',
);

const ChapterLock _untraced = ChapterLock(
  ChapterLockReason.notTraced,
  'it could not be traced to its place in the book',
);

const ChapterLock _elsewhere = ChapterLock(
  ChapterLockReason.severalElements,
  'it is not what its place in the book says',
);

ChapterLock _opaque(MdLeaf leaf) => ChapterLock(
  leaf.opaque ?? ChapterLockReason.appBlock,
  'a chapter has no way to say ${leaf.opaque?.name}',
);

void _bindWords(
  MdLeaf leaf,
  MdDoc md,
  NoteRules notes,
  TraceResult trace,
  SiteBuilder builder,
) {
  final found = <TraceCandidate>[];
  for (var line = leaf.line; line <= leaf.lastLine; line++) {
    for (final id in trace.markedLines[line] ?? const <int>[]) {
      found.add(trace.candidates[id]);
    }
  }
  // A block's own mark is the outermost of the marks in its lines: the
  // paragraphs inside an item are marked, and so is the item.
  final top = [
    for (final c in found)
      if (!found.any((o) => o.contains(c))) c,
  ];
  if (top.isEmpty) {
    leaf.lock = _byTerm(leaf, trace, builder) ?? _untraced;
    return;
  }
  if (top.length > 1 && top.map((c) => c.from).toSet().length > 1) {
    leaf.lock = const ChapterLock(
      ChapterLockReason.severalElements,
      'it is made of more than one element of the book',
    );
    return;
  }
  final candidate = top.first;
  if (leaf.kind == MdKind.note) {
    var up = candidate.element ?? candidate.container;
    while (up != null && !notes.definitions.containsValue(up)) {
      up = up.parent;
    }
    if (up == null) {
      leaf.lock = _untraced;
      return;
    }
    leaf.site = builder.note(up);
    leaf.lock = leaf.site!.lock;
    return;
  }
  final site = builder.fromCandidate(candidate);
  final fits = switch (leaf.kind) {
    MdKind.paragraph => site.kind == SiteKind.paragraph,
    MdKind.heading => site.kind == SiteKind.heading,
    _ => site.kind == SiteKind.item,
  };
  if (!fits) {
    leaf.lock = _elsewhere;
    return;
  }
  leaf
    ..site = site
    ..lock = site.lock;
}

/// A paragraph that is a definition term, which is traced by its `id`.
ChapterLock? _byTerm(MdLeaf leaf, TraceResult trace, SiteBuilder builder) {
  if (leaf.kind != MdKind.paragraph) return null;
  for (final entry in trace.anchorLines.entries) {
    if (entry.value != leaf.line) continue;
    final element = trace.candidates[entry.key].element;
    if (element != null && element.local != 'table' && element.local != 'pre') {
      leaf.site = builder.byId(element);
      return leaf.site!.lock;
    }
  }
  return null;
}

/// Locks every leaf of [md] for [lock]: the chapter as a whole is not
/// edited.
void lockLeaves(MdDoc md, ChapterLock lock) {
  for (final leaf in md.leaves) {
    leaf.lock = leaf.kind == MdKind.opaque ? _opaque(leaf) : lock;
  }
}
