import 'dart:typed_data';

import 'package:niman/src/core/percent.dart';
import 'package:niman/src/epub/contents/contents_indents.dart';
import 'package:niman/src/epub/contents/contents_item.dart';
import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/contents/contents_markup.dart';
import 'package:niman/src/epub/contents/contents_node.dart';
import 'package:niman/src/epub/contents/contents_rebuild.dart';
import 'package:niman/src/epub/contents/label_edit.dart';
import 'package:niman/src/epub/contents/nav_writer.dart';
import 'package:niman/src/epub/contents/play_order.dart';
import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';
import 'package:niman/src/epub/package/markup_edits.dart';

/// The NCX [markup] with [nodes] as its contents list, as its file's bytes;
/// null when that changes nothing.
///
/// Its page list, its other lists and its title are left alone, and its head
/// but for the depth it gives.
Uint8List? writtenNcx(NcxMarkup markup, List<ContentsNode> nodes) =>
    _NcxWriter(markup).write(nodes);

final class _NcxWriter {
  new(this.markup);

  final NcxMarkup markup;
  final Splices edits = Splices();

  /// The prefix its elements are written with.
  late final String _prefix = prefixOf(
    markup.container ?? markup.document.elements.first,
  );

  late final Set<String> _ids = {
    for (final element in markup.document.elements)
      if (element.id.isNotEmpty) element.id,
  };

  /// How the NCX already names each place it names: two spellings of one
  /// place would be two places to it.
  late final Map<(String, String), String> _spelled = () {
    final out = <(String, String), String>{};
    for (final element in markup.document.elements) {
      final src = NcxMarkup.sourceOf(element)?.value;
      if (src == null) continue;
      out.putIfAbsent(_place(contentsTarget(markup.dir, src)), () => src);
    }
    return out;
  }();

  /// The number each node is read at, once the list is put together again.
  Map<ContentsNode, int?>? _orders;

  static (String, String) _place(EpubTarget target) =>
      (target.file, percentDecoded(target.fragment));

  Uint8List? write(List<ContentsNode> nodes) {
    final rebuild = ContentsRebuild(
      markup: markup,
      edits: edits,
      indents: ContentsIndents(
        markup,
        host: markup.document.elements.first,
        steps: 1,
      ),
      itemOf: _itemOf,
      changes: _changes,
      fresh: _fresh,
      listName: null,
    );
    if (!rebuild.isAsItWas(nodes)) {
      final all = [for (final node in nodes) ...node.all];
      final orders = playOrders(markup, [
        for (final node in all)
          (
            src: _srcOf(node),
            now: switch (_itemOf(node)) {
              final item? => NcxMarkup.orderOf(item.element),
              null => null,
            },
          ),
      ]);
      _orders = {for (final (index, node) in all.indexed) node: orders[index]};
      _setDepth(all);
    }
    if (markup.container == null) {
      _newMap(rebuild, nodes);
    } else {
      rebuild.write(nodes);
    }
    return edits.isEmpty
        ? null
        : markup.encoding.encode(edits.applyTo(markup.source));
  }

  ContentsItem? _itemOf(ContentsNode node) => switch (node.ncx) {
    final index? => markup.items[index],
    null => null,
  };

  /// Where [node] points, as the NCX writes it: as it does already where that
  /// is the place.
  String _srcOf(ContentsNode node) {
    final landing = node.landing!;
    final item = _itemOf(node);
    if (item?.target case final target?
        when _place(target) == _place(landing)) {
      return item!.href!.value;
    }
    return _spelled[_place(landing)] ?? hrefOf(landing, markup.dir);
  }

  /// `navMap` after the title and the authors of an NCX that has none.
  void _newMap(ContentsRebuild rebuild, List<ContentsNode> nodes) {
    final root = markup.document.elements.first;
    if (root.selfClosed) return;
    final before = root.children
        .whereType<XEl>()
        .where(
          (e) =>
              const {'head', 'doctitle', 'docauthor'}.contains(localNameOf(e)),
        )
        .lastOrNull;
    final indents = rebuild.indents;
    final line = indents.inLines ? '${indents.newline}${indents.list(0)}' : '';
    edits.insert(
      before?.end ?? root.openEnd,
      '$line<${_prefix}navMap>${rebuild.wholeItems(nodes)}'
      '$line</${_prefix}navMap>',
    );
  }

  /// Has the head say how deep the list goes, where it says it.
  void _setDepth(List<ContentsNode> all) {
    final meta = markup.document.elements
        .where(
          (e) =>
              localNameOf(e) == 'meta' && e.attr('name')?.trim() == 'dtb:depth',
        )
        .firstOrNull;
    if (meta == null) return;
    final deepest = all.fold(0, (d, node) => node.level > d ? node.level : d);
    setAttribute(edits, meta, 'content', '${deepest + 1}');
  }

  List<Splice> _changes(ContentsNode node, ContentsItem item) {
    final point = item.element;
    final out = <Splice>[];
    if (node.title != item.title || item.label == null) {
      out.add(switch (item.label) {
        null => Splice(point.openEnd, point.openEnd, _labelOf(node)),
        final label when localNameOf(label) != 'text' => Splice(
          label.start,
          label.end,
          _labelOf(node),
        ),
        final label => titleEdit(markup.source, label, node.title),
      });
    }
    final src = _srcOf(node);
    final href = item.href;
    if (href == null) {
      final after = childNamed(point, 'navlabel')?.end ?? point.openEnd;
      out.add(Splice(after, after, _contentOf(src)));
    } else if (href.value != src) {
      out.add(Splice(href.valueStart, href.valueEnd, quotedAttribute(src)));
    }
    if (_orders case final orders?) {
      final order = orders[node];
      final now = point.attribute('playOrder');
      if (order == null) {
        if (now != null) {
          out.add(Splice(_blanksBefore(now.start), now.end, ''));
        }
      } else if (now == null) {
        final at = point.attributes.isEmpty
            ? point.start + 1 + point.name.length
            : point.attributes.last.end;
        out.add(Splice(at, at, ' playOrder="$order"'));
      } else if (now.value.trim() != '$order') {
        out.add(Splice(now.valueStart, now.valueEnd, '$order'));
      }
    }
    return out;
  }

  int _blanksBefore(int at) {
    var from = at;
    while (markup.source[from - 1].trim().isEmpty) {
      from--;
    }
    return from;
  }

  String _labelOf(ContentsNode node) =>
      '<${_prefix}navLabel><${_prefix}text>${escapeText(node.title)}'
      '</${_prefix}text></${_prefix}navLabel>';

  String _contentOf(String src) =>
      '<${_prefix}content src="${quotedAttribute(src)}"/>';

  FreshItem _fresh(ContentsNode node) {
    final order = _orders?[node];
    return (
      open:
          '<${_prefix}navPoint id="${_freeId()}"'
          '${order == null ? '' : ' playOrder="$order"'}>',
      head: '${_labelOf(node)}${_contentOf(_srcOf(node))}',
      close: '</${_prefix}navPoint>',
    );
  }

  int _made = 0;

  String _freeId() {
    String id;
    do {
      id = 'navPoint-${++_made}';
    } while (!_ids.add(id));
    return id;
  }
}
