import 'package:niman/src/epub/contents/contents_indents.dart';
import 'package:niman/src/epub/contents/contents_item.dart';
import 'package:niman/src/epub/contents/contents_markup.dart';
import 'package:niman/src/epub/contents/contents_node.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';

/// A new item as markup: what opens it, what it says, what closes it.
typedef FreshItem = ({String open, String head, String close});

/// Writes a contents list in the place of the one a document has.
///
/// While the items are the ones there were, nested as they were, only what
/// changed in each is written. Else the list is put together again: an item
/// that was there brings its own markup, the blanks and the comment before
/// it, and only its line is moved in or out with its level.
final class ContentsRebuild {
  /// Writes into [edits] of [markup]. [itemOf] gives the item a node had,
  /// [changes] what changes in it, and [fresh] a node that had none.
  /// [listName] is the element a level is wrapped in, null for none.
  new({
    required this.markup,
    required this.edits,
    required this.indents,
    required this.itemOf,
    required this.changes,
    required this.fresh,
    required this.listName,
  });

  /// The document.
  final ContentsMarkup markup;

  /// The edits made to it.
  final Splices edits;

  /// Its layout.
  final ContentsIndents indents;

  /// The item of a node; null for a new one.
  final ContentsItem? Function(ContentsNode node) itemOf;

  /// What changes in the item of a node.
  final List<Splice> Function(ContentsNode node, ContentsItem item) changes;

  /// The markup of a new node.
  final FreshItem Function(ContentsNode node) fresh;

  /// The element each level is in: an `<ol>`; null where items are nested
  /// one in another.
  final String? listName;

  String get _source => markup.source;

  /// Whether [nodes] are the items there were, nested as they were.
  bool isAsItWas(List<ContentsNode> nodes) => _same(nodes, markup.top);

  bool _same(List<ContentsNode> nodes, List<ContentsItem> items) {
    if (nodes.length != items.length) return false;
    for (final (index, node) in nodes.indexed) {
      final item = items[index];
      if (!identical(itemOf(node), item) ||
          !_same(node.children, item.children)) {
        return false;
      }
    }
    return true;
  }

  /// Has the document's list be [nodes].
  void write(List<ContentsNode> nodes) {
    if (isAsItWas(nodes)) {
      for (final node in nodes.expand((node) => node.all)) {
        edits.addAll(changes(node, itemOf(node)!));
      }
      return;
    }
    final container = markup.container!;
    if (container.selfClosed) {
      final open = _source.substring(container.start, container.end - 2);
      edits.replace(
        container.start,
        container.end,
        '${open.trimRight()}>${_items(nodes)}${_line(indents.list(0))}'
        '</${container.name}>',
      );
      return;
    }
    final first = markup.top.firstOrNull;
    final last = markup.top.lastOrNull;
    final from = first == null
        ? _wordsEnd(container.openEnd, container.closeStart)
        : _leadStart(first.element);
    final to = last?.element.end ?? from;
    // What closes the list keeps its line; a list that had no line gets one.
    final tail = first == null && indents.inLines
        ? _line(indents.list(0))
        : _source.substring(to, container.closeStart);
    edits.replace(from, container.closeStart, '${_items(nodes)}$tail');
  }

  /// [nodes] as a list of their own, for a document that has none.
  String wholeList(List<ContentsNode> nodes) =>
      '<$listName>${wholeItems(nodes)}${_line(indents.list(0))}</$listName>';

  /// The items of [nodes], with nothing round them.
  String wholeItems(List<ContentsNode> nodes) => _items(nodes);

  String _items(List<ContentsNode> nodes) => nodes.map(_item).join();

  String _item(ContentsNode node) {
    final item = itemOf(node);
    if (item != null) return _kept(node, item);
    final made = fresh(node);
    final inside = node.children.isEmpty
        ? ''
        : '${_newList(node)}${_line(indents.item(node.level))}';
    return '${_line(indents.item(node.level))}'
        '${made.open}${made.head}$inside${made.close}';
  }

  /// What is nested in [node], which had nothing nested in it.
  String _newList(ContentsNode node) {
    final items = _items(node.children);
    if (listName == null) return items;
    final line = _line(indents.list(node.level + 1));
    return '$line<$listName>$items$line</$listName>';
  }

  /// [item] with what changes in it and what is nested in it now.
  String _kept(ContentsNode node, ContentsItem item) {
    final element = item.element;
    final own = changes(node, item);
    String piece(int from, int to) => _atLevel(
      node,
      item,
      (Splices()..addAll(own.where((s) => s.start >= from && s.end <= to)))
          .applyWithin(_source, from, to),
    );
    final lead = piece(_leadStart(element), element.start);
    final open = piece(element.start, element.openEnd);
    final close = _source.substring(element.closeStart, element.end);
    final list = item.nested;
    final String inside;
    if (list != null) {
      final after = piece(_listsEnd(element), element.closeStart);
      inside = node.children.isEmpty
          ? '${piece(element.openEnd, _wordsEnd(element.openEnd, list.start))}'
                '$after'
          : '${piece(element.openEnd, list.start)}'
                '${_sameList(node, item, list, piece)}$after';
    } else if (item.children.isNotEmpty) {
      inside =
          '${piece(element.openEnd, _leadStart(item.children.first.element))}'
          '${_items(node.children)}'
          '${piece(item.children.last.element.end, element.closeStart)}';
    } else if (node.children.isEmpty) {
      inside = piece(element.openEnd, element.closeStart);
    } else {
      final end = _wordsEnd(element.openEnd, element.closeStart);
      final after = piece(end, element.closeStart);
      inside =
          '${piece(element.openEnd, end)}${_newList(node)}'
          '${after.contains('\n') ? after : _line(indents.item(node.level))}';
    }
    return '$lead$open$inside$close';
  }

  /// The [list] of [item], with what is nested in [node] now.
  String _sameList(
    ContentsNode node,
    ContentsItem item,
    XEl list,
    String Function(int from, int to) piece,
  ) {
    final line = _line(indents.list(node.level + 1));
    if (list.selfClosed) {
      final items = _items(node.children);
      return '<$listName>$items$line</$listName>';
    }
    final last = item.children.lastOrNull?.element;
    final after = last != null && last.parent == list
        ? piece(last.end, list.closeStart)
        : line;
    return '${piece(list.start, list.openEnd)}${_items(node.children)}'
        '$after${piece(list.closeStart, list.end)}';
  }

  /// [text] of [item], its lines moved in or out as its level is.
  String _atLevel(ContentsNode node, ContentsItem item, String text) {
    if (node.level == item.level) return text;
    final was = indents.blankOf(item.element);
    if (was == null) return text;
    return text.replaceAll('\n$was', '\n${indents.item(node.level)}');
  }

  String _line(String blank) =>
      indents.inLines ? '${indents.newline}$blank' : '';

  /// The end of the last list directly in [element].
  int _listsEnd(XEl element) =>
      element.children.whereType<XEl>().lastWhere((e) => e.local == 'ol').end;

  /// Where `[from, to)` ends without the blanks at its end.
  int _wordsEnd(int from, int to) =>
      from + _source.substring(from, to).trimRight().length;

  final Map<XEl, int> _leads = {};
  final Set<XEl> _led = {};

  /// Where the blanks and the comments right before [element] start: they go
  /// where it goes.
  int _leadStart(XEl element) {
    final parent = element.parent!;
    if (_led.add(parent)) {
      int? from;
      for (final node in parent.children) {
        if (node is XEl) _leads[node] = from ?? node.start;
        final blank =
            node is XOther ||
            (node is XText &&
                _source.substring(node.start, node.end).trim().isEmpty);
        from = blank ? from ?? node.start : null;
      }
    }
    return _leads[element]!;
  }
}
