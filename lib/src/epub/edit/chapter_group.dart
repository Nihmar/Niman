/// Blocks of the book that became more or fewer blocks of the edited text,
/// written from their own source (#1534): two paragraphs joined are one
/// block that holds both insides, tags, classes, entities and anchors
/// included; one split is two blocks the one's inside was cut into.
library;

import 'package:niman/src/epub/edit/chapter_align.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_dress.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_insertions.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_md_canon.dart';
import 'package:niman/src/epub/edit/chapter_pairing.dart';
import 'package:niman/src/epub/edit/chapter_rules.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_tokens.dart';
import 'package:niman/src/epub/edit/chapter_words_edit.dart';
import 'package:niman/src/epub/edit/chapter_write_context.dart';

/// Finds the groups of the edit, in the pairing: where a block paired with
/// a block has blocks next to it that are the same words, in the book, taken
/// in by it, or in the edited text, cut from it.
void findGroups(WriteContext c) {
  if (!c.fromSource) return;
  final taken = Set<MdLeaf>.identity();
  final olds = c.old.leaves;
  final news = c.edited.leaves;
  for (var at = 0; at < news.length; at++) {
    final n = news[at];
    final o = c.pairing.oldOfNew[n];
    if (o == null ||
        taken.contains(o) ||
        !_fit(o) ||
        o.kind != n.kind ||
        rawKey(o) == rawKey(n)) {
      continue;
    }
    final joined = <MdLeaf>[o];
    bool free(MdLeaf leaf) =>
        _fit(leaf) &&
        leaf.kind == o.kind &&
        _holder(leaf) == _holder(o) &&
        _unpaired(c, leaf, n) &&
        _movedTo(c, leaf, n) &&
        !taken.contains(leaf) &&
        _within(leaf, n);
    for (var i = olds.indexOf(o) - 1; i >= 0; i--) {
      if (!free(olds[i]) || !_beside(c, olds[i], joined.first)) break;
      joined.insert(0, olds[i]);
    }
    for (var i = olds.indexOf(o) + 1; i < olds.length; i++) {
      final next = olds[i];
      if (!_fit(next) ||
          next.kind != o.kind ||
          _holder(next) != _holder(o) ||
          !_unpaired(c, next, n) ||
          !_movedTo(c, next, n) ||
          taken.contains(next) ||
          !_beside(c, joined.last, next) ||
          !_within(next, n)) {
        break;
      }
      joined.add(next);
    }
    final cut = <MdLeaf>[n];
    if (o.kind == MdKind.paragraph || o.kind == MdKind.item) {
      for (var i = at - 1; i >= 0; i--) {
        if (!_extra(c, news[i], n, o)) break;
        cut.insert(0, news[i]);
      }
      for (var i = at + 1; i < news.length; i++) {
        if (!_extra(c, news[i], n, o)) break;
        cut.add(news[i]);
      }
    }
    if (joined.length == 1 && cut.length == 1) continue;
    if (joined.length > 1 &&
        c.reader.readJoined([for (final j in joined) j.site!]).lock != null) {
      continue;
    }
    for (final j in joined) {
      final m = c.pairing.newOfOld[j];
      if (m != null && m != n) {
        c.pairing.newOfOld.remove(j);
        c.pairing.oldOfNew.remove(m);
      }
    }
    for (final j in joined) {
      final to = c.pairing.movedToNew.remove(j);
      if (to != null) c.pairing.movedFromOld.remove(to);
    }
    taken.addAll(joined);
    final group = Group(joined, cut);
    c.pairing.groups.add(group);
    for (final j in joined) {
      c.pairing.groupOfOld[j] = group;
    }
    for (final m in cut) {
      c.pairing.groupOfNew[m] = group;
    }
  }
}

/// Whether the block of the book [leaf] was not moved, or was moved to [n],
/// or to a block that is no copy of it: what the edit joined is not a block
/// that went elsewhere.
bool _movedTo(WriteContext c, MdLeaf leaf, MdLeaf n) {
  final to = c.pairing.movedToNew[leaf];
  return to == null || to == n || !(_within(to, leaf) && _within(leaf, to));
}

/// Whether the block of the book [leaf] has no block of the edited text, or
/// has one that is not what it says, when [n] holds all that [leaf] says:
/// the pairing by place in a run of changed blocks is no more than a guess.
bool _unpaired(WriteContext c, MdLeaf leaf, MdLeaf n) {
  final m = c.pairing.newOfOld[leaf];
  if (m == null) return true;
  return m != n &&
      m.kind == MdKind.paragraph &&
      leaf.kind == MdKind.paragraph &&
      !c.pairing.groupOfNew.containsKey(m) &&
      !_within(m, leaf) &&
      !_within(leaf, m);
}

/// What holds the block [leaf] with those it may be joined to: its quote,
/// or, for an item, its list.
MdNode? _holder(MdLeaf leaf) =>
    leaf.kind == MdKind.item ? leaf.parent?.parent : leaf.parent;

/// Whether the block of the book [leaf] is one a group can take: a
/// paragraph or an item of its own element, that has nothing nested in it.
bool _fit(MdLeaf leaf) {
  final site = leaf.site;
  if (site == null || site.element == null || leaf.lock != null) return false;
  if (strictGroupOf(site) != null) return false;
  if (site.kind != SiteKind.paragraph && site.kind != SiteKind.item) {
    return false;
  }
  if (leaf.kind == MdKind.item) {
    final box = leaf.parent;
    return box != null && box.children.length == 1 && leaf.task == null;
  }
  return leaf.kind == MdKind.paragraph;
}

/// Whether [next] stands right after [prev] in the XHTML, in the same
/// element, with white space between.
bool _beside(WriteContext c, MdLeaf prev, MdLeaf next) {
  final a = prev.site!.element!;
  final b = next.site!.element!;
  final parent = a.parent;
  if (parent == null || b.parent != parent || b.start < a.end) return false;
  // Nothing between them that is read: white space, a comment, an anchor,
  // an empty paragraph.
  final siblings = parent.children;
  for (var i = siblings.indexOf(a) + 1; i < siblings.length; i++) {
    final node = siblings[i];
    if (node == b) return true;
    if (hasVisible(node, c.text)) return false;
  }
  return false;
}

/// Whether most of what [part] says is in [whole]: its words, or, when it
/// was cut in the middle of one, its letters.
bool _within(MdLeaf part, MdLeaf whole) {
  final words = wordsOf(part.text);
  if (words.isEmpty) return false;
  final there = <String, int>{};
  for (final w in wordsOf(whole.text)) {
    there[w] = (there[w] ?? 0) + 1;
  }
  var found = 0;
  for (final w in words) {
    final left = there[w] ?? 0;
    if (left > 0) {
      there[w] = left - 1;
      found++;
    }
  }
  if (found * 10 >= words.length * 9) return true;
  String letters(String text) =>
      text.replaceAll(RegExp(r'[^\p{L}\p{N} ]', unicode: true), '');
  final small = letters(part.text);
  final kept = keptRuns(
    letters(whole.text),
    small,
  ).fold<int>(0, (n, run) => n + run.length);
  return small.length > 2 && kept * 10 >= small.length * 9;
}

/// Whether the edited block [m] is a block cut from the block of the book
/// [o], that the block [n] was paired with.
bool _extra(WriteContext c, MdLeaf m, MdLeaf n, MdLeaf o) =>
    m != n &&
    m.kind == o.kind &&
    (m.kind == MdKind.item
        ? m.parent?.children.length == 1 &&
              m.task == null &&
              m.parent?.parent == n.parent?.parent
        : m.parent == n.parent) &&
    !c.pairing.oldOfNew.containsKey(m) &&
    !c.pairing.groupOfNew.containsKey(m) &&
    !c.pairing.movedFromOld.containsKey(m) &&
    _within(m, o);

/// Makes the blocks of [group] its edited ones, from the XHTML of the first
/// block of the book: a composite of what the blocks held, run into one
/// text, that the words of the edited blocks are made, a cut where a block
/// ends and the next begins.
ChapterChangeKind editGroup(WriteContext c, Group group) {
  c.usedSource = true;
  if (c.sourceFails) {
    throw c.fail(ChapterFailureReason.mismatch, group.news.first.line, 'test');
  }
  final first = group.olds.first.site!;
  final last = group.olds.last.site!;
  final composite = Site(
    first.kind,
    start: first.start,
    end: last.end,
    element: first.element,
    inner: first.inner,
    content: [for (final o in group.olds) ...o.site!.content],
    contentStart: first.contentStart,
    contentEnd: last.contentEnd,
    flatten: first.flatten,
    joined: [for (final o in group.olds) o.site!],
  );
  List<Tok> spaced(Iterable<List<Tok>> parts, Tok Function() between) {
    final out = <Tok>[];
    for (final part in parts) {
      if (out.isNotEmpty) out.add(between());
      out.addAll(part);
    }
    settleSpaces(out);
    return out;
  }

  final was = spaced([
    for (final o in group.olds) c.oldReading.tokens(o),
  ], () => Tok.char(0x20, Fmt.plain));
  final now = spaced([
    for (final n in group.news) c.newReading.tokens(n),
  ], () => CutTok(Fmt.plain));
  final head = bareTag(c.text.substring(first.start, first.contentStart));
  final tail = c.text.substring(first.contentEnd, first.end);
  final core = '$tail${c.newline}${c.indentAt(first.start)}$head';
  final kind = editInline(
    c,
    composite,
    was,
    now,
    group.news.first.line,
    cutCore: core,
  );
  if (group.olds.length > 1) {
    // The last block closes the one block there now is as the first does.
    c.splices.replace(last.contentEnd, last.end, tail);
  }
  // Blocks that became more or fewer are changed, whatever the words.
  return kind == null
      ? ChapterChangeKind.reformatted
      : ChapterChangeKind.changed;
}
