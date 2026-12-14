/// Blocks the editor added, written as the chapter's own blocks of their
/// kind are written (#1534): the element and the class of the nearest one,
/// never a first paragraph's or a drop cap's, and none of its `id`s.
library;

import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_old_inline.dart';
import 'package:niman/src/epub/edit/chapter_relocate.dart';
import 'package:niman/src/epub/edit/chapter_rewrite.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_token_diff.dart';
import 'package:niman/src/epub/edit/chapter_tokens.dart';
import 'package:niman/src/epub/edit/chapter_write_context.dart';

/// [tokens] as the inside of an element, with nothing of the book's to
/// keep.
String freshInline(WriteContext c, List<Tok> tokens, int line) {
  final text = rewriteWords(
    source: '',
    site: Site(SiteKind.paragraph, start: 0, end: 0),
    old: const OldRun(<OTok>[], <XEl>[], null),
    neu: tokens,
    match: TokenMatch(const <int>[], List<int>.filled(tokens.length, -1)),
    notes: c.source.notes!,
    writeAtom: (atom, gone) => c.atoms.write(atom, gone, line: line),
  );
  return text!;
}

/// One element's tags, to wrap a new block in.
typedef Wrap = ({String open, String close});

final RegExp _id = RegExp('\\s+id\\s*=\\s*("[^"]*"|\'[^\']*\')');

String _bare(String tag) => tag.replaceAll(_id, '');

/// The start tag [open] with the `id` [id].
String _withId(String open, String id) => open.replaceFirstMapped(
  RegExp(r'^<[^\s>/]+'),
  (m) => '${m[0]} id="${escapeAttribute(id)}"',
);

/// A new row, from [template], a row of the table, written for [cells].
String renderTableRow(WriteContext c, XEl template, List<List<Tok>> cells) {
  final cellTags = template.children
      .whereType<XEl>()
      .where((e) => e.local == 'td' || e.local == 'th')
      .toList();
  final out = StringBuffer(
    _bare(c.text.substring(template.start, template.openEnd)),
  );
  for (var i = 0; i < cells.length; i++) {
    final tag = cellTags[i];
    out
      ..write(_bare(c.text.substring(tag.start, tag.openEnd)))
      ..write(freshInline(c, cells[i], -1))
      ..write('</${tag.name}>');
  }
  return (out..write('</${template.name}>')).toString();
}

/// Writes new blocks.
final class NodeRenderer {
  /// A renderer for [c]; new blocks dress as the blocks near the old leaf
  /// at index [near].
  const new(
    this.c,
    this.near, {
    this.itemNear,
    this.before,
    this.next,
    this.splits = const <MdNode, MdLeaf>{},
  });

  /// The write-back.
  final WriteContext c;

  /// The index among the chapter's blocks of the one the new blocks are by.
  final int near;

  /// The one a new item is dressed as: that of the item it goes after.
  final int? itemNear;

  /// The block of the chapter before the new ones, and the one after.
  final MdLeaf? before;

  /// See [before].
  final MdLeaf? next;

  /// The block of the chapter a new one was split from.
  final Map<MdNode, MdLeaf> splits;

  MdLeaf? _nearest(bool Function(MdLeaf leaf) test, {int? from}) {
    final leaves = c.old.leaves;
    final at = from ?? near;
    for (var d = 0; d < leaves.length; d++) {
      for (final i in [at - d, at + d]) {
        if (i >= 0 && i < leaves.length && test(leaves[i])) return leaves[i];
      }
    }
    return null;
  }

  /// [node], a block of the first level of the run, as XHTML.
  String render(MdNode node) => _render(node, top: true);

  String _render(MdNode node, {required bool top}) {
    switch (node) {
      case MdLeaf():
        return _leaf(node, top: top);
      case MdBox(kind: MdBoxKind.quote):
        final quote = _nearestQuote();
        final open = quote ?? '<blockquote>';
        return '$open${c.newline}${_all(node.children)}${c.newline}</blockquote>';
      case MdBox(kind: MdBoxKind.list):
        return _list(node);
      case MdBox(kind: MdBoxKind.item):
        return _item(node);
      case MdBox():
        throw c.fail(
          ChapterFailureReason.noteAdded,
          node.line,
          'a note cannot be added to a chapter',
        );
    }
  }

  String _all(List<MdNode> nodes) =>
      nodes.map((n) => _render(n, top: false)).join(c.newline);

  String? _nearestQuote() {
    for (final element in c.markup.elements) {
      if (element.local == 'blockquote') {
        return _bare(c.text.substring(element.start, element.openEnd));
      }
    }
    return null;
  }

  String _leaf(MdLeaf leaf, {required bool top}) {
    final from = c.pairing.movedFromOld[leaf];
    if (from != null) {
      final element = relocatedElement(c, from, leaf);
      if (element != null) return element;
    }
    switch (leaf.kind) {
      case MdKind.paragraph:
        final dress = c.dress.paragraph(
          split: top ? splits[leaf] : null,
          before: top ? before : null,
          next: top ? next : null,
        );
        final id = from == null ? null : relocatedId(c, from);
        final open = id == null ? dress.open : _withId(dress.open, id);
        final inside = from == null
            ? _inline(leaf)
            : relocatedInside(c, from, leaf);
        return '$open$inside</${dress.name}>';
      case MdKind.heading:
        final site = _nearest(
          (l) =>
              l.kind == MdKind.heading &&
              l.level == leaf.level &&
              l.site?.element != null,
        )?.site;
        final name = 'h${leaf.level}';
        var open = site == null
            ? '<$name>'
            : _bare(
                c.text.substring(site.element!.start, site.element!.openEnd),
              );
        final id = from == null ? null : relocatedId(c, from);
        if (id != null) open = _withId(open, id);
        final inside = from == null
            ? _inline(leaf)
            : relocatedInside(c, from, leaf);
        return '$open$inside</$name>';
      case MdKind.table:
        return _table(leaf);
      case MdKind.code:
        final split = leaf.raw.indexOf('\n');
        final info = leaf.raw.substring(0, split).split(RegExp(r'\s+')).first;
        final code = leaf.raw.substring(split + 1);
        final type = info.isEmpty
            ? ''
            : ' class="language-${escapeAttribute(info)}"';
        return '<pre><code$type>${escapeText(code)}\n</code></pre>';
      case MdKind.rule:
        return '<hr/>';
      case MdKind.item || MdKind.note:
        return _item(leaf.parent!);
      case MdKind.opaque:
        throw c.fail(
          ChapterFailureReason.notStorable,
          leaf.line,
          'a chapter has no way to say ${leaf.opaque?.name}',
          lock: ChapterLock(leaf.opaque ?? ChapterLockReason.appBlock),
        );
    }
  }

  String _inline(MdLeaf leaf) =>
      freshInline(c, c.newReading.tokens(leaf), leaf.line);

  String _table(MdLeaf leaf) {
    final out = StringBuffer('<table>');
    for (var r = 0; r < leaf.rows.length; r++) {
      final cell = r == 0 ? 'th' : 'td';
      out.write('${c.newline}<tr>');
      for (final text in leaf.rows[r]) {
        out.write(
          '<$cell>${freshInline(c, c.newReading.cellTokens(text), leaf.line)}</$cell>',
        );
      }
      out.write('</tr>');
    }
    return (out..write('${c.newline}</table>')).toString();
  }

  String _list(MdBox list) {
    final site = _nearest(
      (l) =>
          l.kind == MdKind.item &&
          l.site?.element?.parent?.local == (list.ordered ? 'ol' : 'ul'),
    )?.site;
    final element = site?.element?.parent;
    final name = list.ordered ? 'ol' : 'ul';
    var open = element == null
        ? '<$name>'
        : _bare(c.text.substring(element.start, element.openEnd));
    if (list.ordered && element?.attribute('start') != null) {
      open = open.replaceAll(
        RegExp('\\s+start\\s*=\\s*("[^"]*"|\'[^\']*\')'),
        '',
      );
    }
    if (list.ordered && list.start != 1) {
      open = '${open.substring(0, open.length - 1)} start="${list.start}">';
    }
    return '$open${c.newline}${_all(list.children)}${c.newline}</$name>';
  }

  String _item(MdBox item) {
    if (item.unsupported != null) {
      throw c.fail(
        ChapterFailureReason.itemShape,
        item.line,
        'a chapter cannot say ${item.unsupported}',
      );
    }
    final head = item.head!;
    final site = _nearest(
      (l) => l.kind == MdKind.item && l.site?.element != null,
      from: itemNear,
    )?.site;
    final li = site?.element;
    final from = c.pairing.movedFromOld[head];
    // An item's `id` stays an anchor where it was: on an item, in a list of
    // notes, it would make of it a note.
    final open = li == null
        ? '<li>'
        : _bare(c.text.substring(li.start, li.openEnd));
    final inner = site?.inner;
    final wrapOpen = inner == null
        ? ''
        : _bare(c.text.substring(inner.start, inner.openEnd));
    final wrapClose = inner == null ? '' : '</${inner.name}>';
    final box = item.task == null
        ? ''
        : '<input type="checkbox"${item.task! ? ' checked="checked"' : ''} disabled="disabled"/> ';
    final nested = item.children.skip(1).map(render).join(c.newline);
    final inside = from == null
        ? _inline(head)
        : relocatedInside(c, from, head);
    return '$open$wrapOpen$box$inside$wrapClose'
        '${nested.isEmpty ? '' : c.newline + nested}</${li?.name ?? 'li'}>';
  }
}
