import 'dart:typed_data';

import 'package:niman/src/epub/contents/contents_indents.dart';
import 'package:niman/src/epub/contents/contents_item.dart';
import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/contents/contents_markup.dart';
import 'package:niman/src/epub/contents/contents_node.dart';
import 'package:niman/src/epub/contents/contents_rebuild.dart';
import 'package:niman/src/epub/contents/label_edit.dart';
import 'package:niman/src/epub/cover/epub_cover_markup.dart';
import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';
import 'package:niman/src/epub/package/markup_edits.dart';

/// How a contents document in the folder [dir] names [target].
String hrefOf(EpubTarget target, String dir) {
  final file = hrefTo(target.file, dir);
  return target.fragment.isEmpty ? file : '$file#${target.fragment}';
}

/// The navigation document [markup] with [nodes] as its contents list, as its
/// file's bytes; null when that changes nothing. Its other lists, its head
/// and its headings are left alone.
Uint8List? writtenNav(NavMarkup markup, List<ContentsNode> nodes) {
  final edits = Splices();
  final body = markup.document.body;
  final rebuild = ContentsRebuild(
    markup: markup,
    edits: edits,
    indents: ContentsIndents(markup, host: markup.nav ?? body, steps: 2),
    itemOf: (node) => switch (node.nav) {
      final index? => markup.items[index],
      null => null,
    },
    changes: (node, item) => _changes(markup, node, item),
    fresh: (node) => _fresh(markup, node),
    listName: 'ol',
  );
  if (markup.container != null) {
    rebuild.write(nodes);
  } else if (nodes.isNotEmpty) {
    _newList(markup, rebuild, edits, nodes, body);
  }
  return edits.isEmpty
      ? null
      : markup.encoding.encode(edits.applyTo(markup.source));
}

/// Puts a list in a document that has none: in its contents `<nav>`, or in a
/// new one at the start of the page.
void _newList(
  NavMarkup markup,
  ContentsRebuild rebuild,
  Splices edits,
  List<ContentsNode> nodes,
  XEl? body,
) {
  final indents = rebuild.indents;
  final list = rebuild.wholeList(nodes);
  final line = indents.inLines ? '${indents.newline}${indents.list(0)}' : '';
  final nav = markup.nav;
  if (nav != null && !nav.selfClosed) {
    final words = markup.source
        .substring(nav.openEnd, nav.closeStart)
        .trimRight()
        .length;
    edits.insert(nav.openEnd + words, '$line$list');
    return;
  }
  if (nav != null) {
    final open = markup.source.substring(nav.start, nav.end - 2).trimRight();
    edits.replace(nav.start, nav.end, '$open>$list</${nav.name}>');
    return;
  }
  if (body == null || body.selfClosed) return;
  final declared = markup.document.elements.first.attributes.any(
    (a) => a.name == 'xmlns:epub',
  );
  final space = declared ? '' : ' xmlns:epub="http://www.idpf.org/2007/ops"';
  edits.insert(body.openEnd, '$line<nav$space epub:type="toc">$list</nav>');
}

List<Splice> _changes(NavMarkup markup, ContentsNode node, ContentsItem item) {
  final label = item.label;
  final target = node.target;
  // A label whose entries are all gone opens where they did, as a link: a
  // reader lists no label with neither.
  final link =
      item.href == null &&
      item.children.isNotEmpty &&
      node.children.isEmpty &&
      target != null;
  if (label == null) {
    if (node.title.isEmpty && !link) return const [];
    final text = _label(markup, node, link ? target : null);
    return [Splice(item.element.openEnd, item.element.openEnd, text)];
  }
  final edits = <Splice>[];
  final renamed = node.title != item.title;
  if (link && label.selfClosed) {
    return [Splice(label.start, label.end, _label(markup, node, target))];
  }
  if (link) {
    final from = label.start + 1;
    edits
      ..add(
        Splice(
          from,
          from + label.name.length,
          'a href="${quotedAttribute(hrefOf(target, markup.dir))}"',
        ),
      )
      ..add(
        Splice(
          label.closeStart + 2,
          label.closeStart + 2 + label.name.length,
          'a',
        ),
      );
  }
  if (renamed) edits.add(titleEdit(markup.source, label, node.title));
  return edits;
}

FreshItem _fresh(NavMarkup markup, ContentsNode node) =>
    (open: '<li>', head: _label(markup, node, node.target), close: '</li>');

String _label(NavMarkup markup, ContentsNode node, EpubTarget? target) {
  final title = escapeText(node.title);
  return target == null
      ? '<span>$title</span>'
      : '<a href="${quotedAttribute(hrefOf(target, markup.dir))}">$title</a>';
}
