/// A block whose formatting changed, its inside written again (#1534): the
/// element and its attributes stay, the words that stayed are written as
/// the source has them, and the tags of the inline elements that still
/// dress the same words are the ones the book has — an `<i class="a">`
/// does not become `<em>` because a bold was added elsewhere.
library;

import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_old_inline.dart';
import 'package:niman/src/epub/edit/chapter_patch.dart';
import 'package:niman/src/epub/edit/chapter_rules.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_token_diff.dart';
import 'package:niman/src/epub/edit/chapter_tokens.dart';

/// The inside of a block that says [neu], written where [site] had [old]; or
/// null when the block is one this cannot write again.
String? rewriteWords({
  required String source,
  required Site site,
  required OldRun old,
  required List<Tok> neu,
  required TokenMatch match,
  required NoteRules notes,
  required AtomWriter writeAtom,
  String? cutCore,
}) {
  final tokens = old.tokens;
  // Two blocks run into one text cannot be written as one.
  if (tokens.any((t) => t.virtual)) return null;
  if (site.flatten &&
      old.elements.any((e) => blockTags.contains(e.local) && e.local != 'br')) {
    return null;
  }
  final gone = [
    for (var i = 0; i < tokens.length; i++)
      if (match.oldToNew[i] < 0) tokens[i],
  ];
  // The new index each old boundary comes to.
  final boundary = List<int>.filled(tokens.length + 1, neu.length);
  for (var i = tokens.length - 1; i >= 0; i--) {
    final j = match.oldToNew[i];
    boundary[i] = j >= 0 ? j : boundary[i + 1];
  }
  int oldBoundary(int offset) {
    var lo = 0;
    var hi = tokens.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (tokens[mid].start < offset) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  final window = source.substring(site.contentStart, site.contentEnd);
  final lead = RegExp(r'^\s*').firstMatch(window)![0]!;
  final trail = lead.length == window.length
      ? ''
      : RegExp(r'\s*$').firstMatch(window)![0]!;

  final decorations = <_Dec>[];
  final anchors = <int, List<String>>{};
  final atomRanges = [
    for (final t in tokens)
      if (t.element != null) (t.start, t.end),
  ];
  var order = 0;
  // Where the last element that stayed for its own sake ends: what is in it
  // is written with it.
  var keptTo = -1;
  for (final element in old.elements) {
    order++;
    if (element.start < keptTo) continue;
    if (const {'br', 'img', 'image', 'svg', 'input'}.contains(element.local)) {
      continue;
    }
    if (atomRanges.any((r) => element.start >= r.$1 && element.end <= r.$2)) {
      continue;
    }
    final first = oldBoundary(element.start);
    var last = first;
    while (last < tokens.length && tokens[last].end <= element.end) {
      last++;
    }
    var from = 1 << 30;
    var to = -1;
    for (var i = first; i < last; i++) {
      final j = match.oldToNew[i];
      if (j >= 0) {
        if (j < from) from = j;
        if (j > to) to = j;
      }
    }
    if (to >= 0) {
      decorations.add(_Dec(element, order, from, to));
    } else if (first == last) {
      // Holds no words: an anchor, a page break, a note's link back. It
      // stays where it was.
      keptTo = element.end;
      var stays = _withoutText(source, element, notes.backlinks);
      if (_holdsAny(element, notes.backlinks)) {
        // The space between it and the words is not in the Markdown either.
        // No word is between the two: what is not a tag is white space.
        if (first > 0) {
          final gap = source.substring(tokens[first - 1].end, element.start);
          stays = '${gap.substring(gap.lastIndexOf('>') + 1)}$stays';
        } else if (tokens.isNotEmpty) {
          final gap = source.substring(element.end, tokens.first.start);
          stays = '$stays${gap.split('<').first}';
        }
      }
      (anchors[boundary[first]] ??= <String>[]).add(stays);
    } else {
      for (final id in [
        if (element.id.isNotEmpty) element.id,
        for (final inner in element.descendants)
          if (inner.id.isNotEmpty) inner.id,
      ]) {
        (anchors[boundary[first]] ??= <String>[]).add(
          '<a id="${escapeAttribute(id)}"/>',
        );
      }
    }
  }
  // Comments and CDATA sections: no words, and the book's.
  void keep(List<XNode> nodes) {
    for (final node in nodes) {
      if (node is XOther || node is XCdata) {
        (anchors[boundary[oldBoundary(node.end)]] ??= <String>[]).add(
          source.substring(node.start, node.end),
        );
      } else if (node is XEl && node.children.isNotEmpty) {
        keep(node.children);
      }
    }
  }

  keep(site.content);
  // Ids in the tags that two blocks that are one now stood apart by.
  for (var i = 0; i < tokens.length; i++) {
    if (!tokens[i].joint) continue;
    for (final id in tokens[i].ids) {
      (anchors[boundary[i]] ??= <String>[]).add(
        '<a id="${escapeAttribute(id)}"/>',
      );
    }
  }
  // Ids of pictures, notes and breaks that went with their words.
  for (final t in gone) {
    final element = t.element;
    if (element == null) continue;
    final at = boundary[tokens.indexOf(t)];
    for (final id in [
      if (element.id.isNotEmpty) element.id,
      for (final inner in element.descendants)
        if (inner.id.isNotEmpty) inner.id,
    ]) {
      (anchors[at] ??= <String>[]).add('<a id="${escapeAttribute(id)}"/>');
    }
  }

  final intervals = <_Interval>[];
  for (final dec in decorations) {
    if (dec.flag == 0 && dec.href == null) {
      intervals.add(
        _Interval(
          dec.from,
          dec.to + 1,
          _openOf(source, dec.element),
          '</${dec.element.name}>',
          100 + dec.order,
          dec.element,
        ),
      );
      dec.used = true;
    }
  }
  void runs(
    bool Function(Fmt fmt) has,
    bool Function(_Dec dec) fits,
    String Function() open,
    String close,
    int rank, {
    String Function(_Dec dec)? reopened,
  }) {
    var j = 0;
    while (j < neu.length) {
      if (!has(neu[j].fmt)) {
        j++;
        continue;
      }
      var e = j;
      while (e < neu.length && has(neu[e].fmt)) {
        e++;
      }
      _Dec? reuse;
      for (final dec in decorations) {
        if (!dec.used && fits(dec) && dec.from < e && dec.to >= j) {
          reuse = dec;
          break;
        }
      }
      if (reuse != null) {
        reuse.used = true;
        final tag = reopened == null
            ? _openOf(source, reuse.element)
            : reopened(reuse);
        intervals.add(
          _Interval(
            j,
            e,
            tag,
            '</${reuse.element.name}>',
            // A link is outside what it holds: the converter reads
            // a `code` that holds a link as the code alone.
            reuse.href != null ? rank : 100 + reuse.order,
            reuse.element,
          ),
        );
      } else {
        intervals.add(_Interval(j, e, open(), close, rank, null));
      }
      j = e;
    }
  }

  const kinds = [
    (fmtStrike, 'del', 1),
    (fmtMark, 'mark', 2),
    (fmtBold, 'strong', 3),
    (fmtItalic, 'em', 4),
    (fmtSup, 'sup', 5),
    (fmtSub, 'sub', 6),
    (fmtCode, 'code', 7),
  ];
  for (final (flag, tag, rank) in kinds) {
    runs(
      (fmt) => fmt.flags & flag != 0,
      (dec) => dec.flag == flag,
      () => '<$tag>',
      '</$tag>',
      rank,
    );
  }
  final hrefs = {
    for (final t in neu)
      if (t.fmt.href != null) t.fmt.href!,
  };
  for (final href in hrefs) {
    runs(
      (fmt) => fmt.href == href,
      (dec) =>
          dec.href == href || (dec.href != null && !hrefs.contains(dec.href)),
      () => '<a href="${escapeAttribute(href)}">',
      '</a>',
      0,
      reopened: (dec) => withAttribute(source, dec.element, 'href', href),
    );
  }
  // What no new words of the same kind take over, an element with an id
  // leaves as an anchor.
  for (final dec in decorations) {
    if (dec.used) continue;
    for (final id in [
      if (dec.element.id.isNotEmpty) dec.element.id,
      for (final inner in dec.element.descendants)
        if (inner.id.isNotEmpty) inner.id,
    ]) {
      (anchors[dec.from] ??= <String>[]).add(
        '<a id="${escapeAttribute(id)}"/>',
      );
    }
  }
  intervals.sort((a, b) {
    final by = a.start.compareTo(b.start);
    if (by != 0) return by;
    final longer = b.end.compareTo(a.end);
    return longer != 0 ? longer : a.rank.compareTo(b.rank);
  });

  final out = StringBuffer(lead);
  final stack = <_Interval>[];
  var next = 0;
  void closeEnded(int j) {
    while (true) {
      final at = stack.indexWhere((iv) => iv.end <= j);
      if (at < 0) return;
      final again = <_Interval>[];
      while (stack.length > at) {
        final iv = stack.removeLast();
        out.write(iv.close);
        if (iv.end > j) again.add(iv);
      }
      for (final iv in again.reversed) {
        out.write(iv.reopen);
        stack.add(iv);
      }
    }
  }

  for (var j = 0; j <= neu.length; j++) {
    closeEnded(j);
    // An anchor is never a link in a link: inside one it is a span.
    final inLink = stack.any((iv) => iv.close == '</a>');
    for (final anchor in anchors[j] ?? const <String>[]) {
      out.write(inLink ? anchor.replaceFirst('<a ', '<span ') : anchor);
    }
    if (j == neu.length) break;
    while (next < intervals.length && intervals[next].start == j) {
      final iv = intervals[next++];
      out.write(iv.open);
      stack.add(iv);
    }
    final token = neu[j];
    final i = match.newToOld[j];
    if (token is CutTok) {
      // Where the one block becomes two: the elements open are closed, and
      // opened again in the next.
      final open = [...stack];
      while (stack.isNotEmpty) {
        out.write(stack.removeLast().close);
      }
      out.write(cutCore);
      for (final iv in open) {
        out.write(iv.reopen);
        stack.add(iv);
      }
    } else if (i >= 0 && tokens[i].joint) {
      // Nothing else here writes the white space the source has by it.
      out.write(' ');
    } else if (i >= 0) {
      out.write(source.substring(tokens[i].start, tokens[i].end));
    } else if (token.atom != null) {
      out.write(writeAtom(token, gone));
    } else {
      out.write(escapeText(String.fromCharCode(token.cp)));
    }
  }
  return (out..write(trail)).toString();
}

/// Whether [element] is one of [links] or has one in it.
bool _holdsAny(XEl element, Set<XEl> links) =>
    links.contains(element) || element.descendants.any(links.contains);

/// [element] as it is in [source], its white space left out: where it
/// stays may be inside a word, and a space there is one the book has not.
/// The words of [links], which the Markdown does not have, stay.
String _withoutText(String source, XEl element, Set<XEl> links) {
  if (element.selfClosed || links.contains(element)) {
    return source.substring(element.start, element.end);
  }
  final out = StringBuffer(source.substring(element.start, element.openEnd));
  for (final child in element.children) {
    switch (child) {
      case XEl():
        out.write(_withoutText(source, child, links));
      case XOther() || XCdata():
        out.write(source.substring(child.start, child.end));
      case XText():
        break;
    }
  }
  return (out..write(source.substring(element.closeStart, element.end)))
      .toString();
}

String _openOf(String source, XEl element) =>
    source.substring(element.start, element.openEnd);

final class _Dec {
  new(this.element, this.order, this.from, this.to)
    : flag = formatOf(element),
      href = element.local == 'a' && (element.attr('href') ?? '').isNotEmpty
          ? element.attr('href')
          : null;

  final XEl element;
  final int order;
  final int from;
  final int to;
  final int flag;
  final String? href;
  bool used = false;
}

final class _Interval {
  new(this.start, this.end, this.open, this.close, this.rank, this.element);

  final int start;
  final int end;
  final String open;
  final String close;
  final int rank;
  final XEl? element;

  /// The open tag again, for the second part of an element a run of another
  /// kind cut in two: its `id` stays with the first.
  String get reopen => open.replaceAll(
    RegExp(
      r'\s+id\s*=\s*("[^"]*"|'
      "'[^']*')",
    ),
    '',
  );
}

/// The start tag of [element] with its attribute [name] set to [value]: the
/// tag as the source has it but for that one value.
String withAttribute(String source, XEl element, String name, String value) {
  final tag = source.substring(element.start, element.openEnd);
  final attribute = element.attribute(name);
  final written = escapeAttribute(value);
  if (attribute != null) {
    return tag.replaceRange(
      attribute.valueStart - element.start,
      attribute.valueEnd - element.start,
      written,
    );
  }
  final at = 1 + element.name.length;
  return '${tag.substring(0, at)} $name="$written"${tag.substring(at)}';
}
