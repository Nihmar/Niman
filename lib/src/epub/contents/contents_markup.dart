import 'dart:typed_data';

import 'package:niman/src/epub/contents/contents_damaged.dart';
import 'package:niman/src/epub/contents/contents_item.dart';
import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/edit/chapter_encoding.dart';
import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_markup_parser.dart';
import 'package:niman/src/epub/epub_text_bytes.dart';
import 'package:niman/src/epub/package/markup_edits.dart';
import 'package:path/path.dart' as p;

/// A document that holds a book's contents list, as text to edit in place:
/// the items of the list, and where each stands.
///
/// Every item is one, the ones a reader does not show too.
sealed class ContentsMarkup {
  new _(this.path, this.encoding, this.document);

  /// Its path in the zip.
  final String path;

  /// How its file is encoded.
  final ChapterEncoding encoding;

  /// Its elements, over its text.
  final XDoc document;

  /// The element that holds the items; null when it has none.
  XEl? get container;

  /// Its items, the nested ones too, in the order they are written.
  final List<ContentsItem> items = [];

  /// The items at the top.
  final List<ContentsItem> top = [];

  /// The folder its hrefs start from.
  String get dir => p.posix.dirname(path);

  /// Its text.
  String get source => document.source;

  /// The first element named [local], whatever its prefix.
  XEl? named(String local) {
    final name = local.toLowerCase();
    return document.elements.where((e) => localNameOf(e) == name).firstOrNull;
  }

  /// The words of [element], one blank between each.
  String wordsOf(XEl? element) {
    if (element == null) return '';
    final out = StringBuffer();
    void walk(XNode node) {
      switch (node) {
        case XText():
          out.write(decodeEntities(source.substring(node.start, node.end)));
        case XCdata():
          out.write(source.substring(node.start + 9, node.end - 3));
        case XOther():
          break;
        case XEl():
          node.children.forEach(walk);
      }
    }

    walk(element);
    return contentsTitle(out.toString());
  }
}

/// The navigation document of an EPUB 3.
final class NavMarkup extends ContentsMarkup {
  new _(super.path, super.encoding, super.document) : super._() {
    final navs = [
      for (final element in document.elements)
        if (element.local == 'nav') element,
    ];
    final at = contentsNavOf([for (final nav in navs) nav.attr('epub:type')]);
    nav = at < 0 ? null : navs[at];
    container = nav?.descendants
        .where((element) => element.local == 'ol')
        .firstOrNull;
    if (container case final list?) _walk(list, null, 0);
  }

  /// The navigation document at [path] of the zip, whose file is [bytes].
  /// Throws a [ContentsDamaged] when it cannot be edited in place.
  factory read(String path, Uint8List bytes) {
    final (encoding, document) = _parsed(path, bytes);
    return NavMarkup._(path, encoding, document);
  }

  /// The `<nav>` that is the contents list; null when it has none.
  late final XEl? nav;

  @override
  late final XEl? container;

  void _walk(XEl list, ContentsItem? parent, int level) {
    for (final li in list.children.whereType<XEl>()) {
      if (li.local != 'li' || li.selfClosed) continue;
      final label = _labelOf(li);
      final href = label?.local == 'a' ? label?.attribute('href') : null;
      final item = ContentsItem(
        li,
        index: items.length,
        level: level,
        title: wordsOf(label),
        label: label,
        href: href,
        target: href == null ? null : contentsTarget(dir, href.value),
      );
      if (href == null) {
        final first = li.descendants
            .where((e) => e.local == 'a' && e.attribute('href') != null)
            .firstOrNull;
        if (first != null) {
          item.opens = contentsTarget(dir, first.attr('href')!);
        }
      }
      items.add(item);
      (parent?.children ?? top).add(item);
      for (final nested in li.children.whereType<XEl>()) {
        if (nested.local != 'ol') continue;
        item.nested ??= nested;
        _walk(nested, item, level + 1);
      }
    }
  }

  /// The link or the label of [li], as the reader finds it (`navContents`).
  static XEl? _labelOf(XEl li) {
    final own = li.children
        .whereType<XEl>()
        .where((child) => child.local == 'a' || child.local == 'span')
        .firstOrNull;
    if (own != null) return own;
    for (final link in li.descendants) {
      if (link.local != 'a') continue;
      var up = link.parent;
      while (up != null && up != li && up.local != 'ol') {
        up = up.parent;
      }
      if (up == li) return link;
    }
    return null;
  }
}

/// The NCX, the contents list of EPUB 2.
final class NcxMarkup extends ContentsMarkup {
  new _(super.path, super.encoding, super.document) : super._() {
    container = named('navMap');
    if (container case final map?) _walk(map, null, 0);
  }

  /// The NCX at [path] of the zip, whose file is [bytes].
  /// Throws a [ContentsDamaged] when it cannot be edited in place.
  factory read(String path, Uint8List bytes) {
    final (encoding, document) = _parsed(path, bytes);
    return NcxMarkup._(path, encoding, document);
  }

  @override
  late final XEl? container;

  /// The number [element] says it is read at; null when it says none.
  static int? orderOf(XEl element) =>
      int.tryParse(element.attr('playOrder')?.trim() ?? '');

  /// Where [element], a target of any of its lists, points.
  static XAttr? sourceOf(XEl element) =>
      childNamed(element, 'content')?.attribute('src');

  void _walk(XEl parent, ContentsItem? above, int level) {
    for (final point in parent.children.whereType<XEl>()) {
      if (localNameOf(point) != 'navpoint' || point.selfClosed) continue;
      final said = childNamed(point, 'navlabel');
      final src = sourceOf(point);
      final item = ContentsItem(
        point,
        index: items.length,
        level: level,
        title: wordsOf(said),
        label: said == null ? null : childNamed(said, 'text') ?? said,
        href: src,
        target: src == null ? null : contentsTarget(dir, src.value),
      );
      items.add(item);
      (above?.children ?? top).add(item);
      _walk(point, item, level + 1);
    }
  }
}

/// The first child of [element] named [local], in lower case, whatever its
/// prefix.
XEl? childNamed(XEl element, String local) => element.children
    .whereType<XEl>()
    .where((child) => localNameOf(child) == local)
    .firstOrNull;

(ChapterEncoding, XDoc) _parsed(String path, Uint8List bytes) {
  final encoding = ChapterEncoding.of(bytes);
  final source = decodeEpubText(bytes);
  if (!_same(encoding.encode(source), bytes)) {
    throw ContentsDamaged('"$path" cannot be written back as it is');
  }
  try {
    return (encoding, parseChapterMarkup(source));
  } on ChapterMarkupError catch (error) {
    throw ContentsDamaged('"$path" is not XML: $error');
  }
}

bool _same(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
