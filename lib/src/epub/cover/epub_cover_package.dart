import 'dart:typed_data';

import 'package:niman/src/epub/cover/epub_cover_markup.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_path.dart';
import 'package:niman/src/epub/package/markup_edits.dart';
import 'package:niman/src/epub/package/package_document.dart';
import 'package:niman/src/epub/package/package_item.dart';

/// A book's package document as its cover is changed in it: where its items,
/// its cover and its guide stand.
final class CoverPackage {
  new _(this._package)
    : items = [
        for (final element in _package.manifest.descendants)
          if (localNameOf(element) == 'item')
            if (element.attr('href') case final href?)
              PackageItem(element, epubPathOf(_package.dir, href)),
      ];

  /// The package document at [path] of the zip, whose file is [bytes].
  ///
  /// Throws an [EpubRefused] when it is not one.
  factory read(String path, Uint8List bytes) =>
      CoverPackage._(PackageDocument.read(path, bytes));

  final PackageDocument _package;

  /// Its path in the zip.
  String get path => _package.path;

  XDoc get _document => _package.document;
  XEl get _metadata => _package.metadata;
  XEl get _manifest => _package.manifest;
  Splices get _edits => _package.edits;
  final Set<PackageItem> _dropped = {};

  /// The files it lists.
  final List<PackageItem> items;

  /// The folder its hrefs start from.
  String get dir => _package.dir;

  /// Whether it is EPUB 3, whose manifest names the cover; EPUB 2 has only
  /// the `<meta name="cover">`, and knows no `properties`.
  bool get isEpub3 => _package.isEpub3;

  late final List<XEl> _coverMetas = [
    for (final element in _metadata.descendants)
      if (localNameOf(element) == 'meta' && element.attr('name') == 'cover')
        element,
  ];

  /// The picture the package says is the cover: EPUB 3's `cover-image`, else
  /// EPUB 2's `<meta name="cover">`, which names an item by its id — or, in
  /// some books, by its href. Null when it names none.
  PackageItem? get cover {
    final marked = items
        .where((item) => item.properties.contains('cover-image'))
        .firstOrNull;
    if (marked != null) return marked.isPicture ? marked : null;
    for (final meta in _coverMetas) {
      final named = meta.attr('content')?.trim() ?? '';
      if (named.isEmpty) continue;
      final item =
          items.where((item) => item.id == named).firstOrNull ??
          itemAt(epubPathOf(dir, named));
      if (item != null && item.isPicture) return item;
    }
    return null;
  }

  /// The item of the file at [path], or null.
  PackageItem? itemAt(String path) =>
      items.where((item) => item.path == path).firstOrNull;

  /// The first document the book is read from, or null.
  String? get firstPage {
    for (final element in _document.elements) {
      if (localNameOf(element) != 'itemref') continue;
      final id = element.attr('idref');
      return items.where((item) => item.id == id).firstOrNull?.path;
    }
    return null;
  }

  /// What the guide calls the cover: a page, in most books.
  List<String> get guideCovers => [
    for (final element in _document.elements)
      if (localNameOf(element) == 'reference' &&
          element.attr('type')?.trim().toLowerCase() == 'cover')
        if (element.attribute('href') case final href?) ?targetOf(href, dir),
  ];

  /// The navigation document, or null.
  String? get navigation =>
      items.where((item) => item.properties.contains('nav')).firstOrNull?.path;

  /// Has every href outside the manifest that names the file at [from] name
  /// the one at [to].
  void follow(String from, String to) {
    for (final element in _document.elements) {
      if (element == _manifest || element.isUnder(_manifest)) continue;
      final href = element.attribute('href');
      if (href == null || targetOf(href, dir) != from) continue;
      setAttribute(_edits, element, 'href', hrefTo(to, dir));
    }
  }

  /// Makes [item] the item of the cover at [path], a [mediaType].
  void retarget(PackageItem item, String path, String mediaType) {
    if (item.path != path) {
      setAttribute(_edits, item.element, 'href', hrefTo(path, dir));
    }
    setAttribute(_edits, item.element, 'media-type', mediaType);
    _name(
      item.element,
      item.id.isEmpty ? _package.freeId('cover-image') : item.id,
    );
  }

  /// Lists the cover at [path], a [mediaType], as a new item.
  void add(String path, String mediaType) {
    final id = _package.freeId('cover-image');
    final last = items.isEmpty ? null : items.last.element;
    final at = last?.end ?? _manifest.openEnd;
    final properties = isEpub3 ? ' properties="cover-image"' : '';
    final item =
        '<${prefixOf(last ?? _manifest)}item id="$id" '
        'href="${hrefTo(path, dir)}" media-type="$mediaType"$properties/>';
    _edits.insert(at, '${_package.indentOf(last)}$item');
    _name(null, id);
  }

  /// Takes [item] out of the manifest, unless something of the package names
  /// it by its id. Whether it did. Before the cover is named ([retarget],
  /// [add]), which leaves an item taken out alone.
  bool drop(PackageItem item) {
    final id = item.id;
    final named =
        id.isNotEmpty &&
        _document.elements.any(
          (element) =>
              element != item.element &&
              !_coverMetas.contains(element) &&
              element.attributes.any(
                (a) =>
                    a.name != 'id' &&
                    a.value
                        .split(PackageItem.blank)
                        .any((word) => word == id || word == '#$id'),
              ),
        );
    if (named) return false;
    _edits.removeBlock(item.element.start, item.element.end);
    _dropped.add(item);
    return true;
  }

  /// Says that the book was changed [at], where its version can.
  void setModified(DateTime at) => _package.setModified(at);

  /// The document with its edits, as its file's bytes; null when there is
  /// none.
  Uint8List? get written => _package.written;

  /// Says that the item with [id] is the cover, in the way each version has:
  /// the item's `cover-image`, in EPUB 3 and on no other, and the `<meta>`,
  /// which EPUB 3 allows and many readers look for. [element] is the item
  /// when it is not a new one.
  void _name(XEl? element, String id) {
    for (final item in items) {
      if (_dropped.contains(item)) continue;
      final properties = item.properties;
      final marked = properties.contains('cover-image');
      if (item.element == element) {
        if (item.id != id) setAttribute(_edits, item.element, 'id', id);
        if (!marked && isEpub3) {
          setAttribute(
            _edits,
            item.element,
            'properties',
            [...properties, 'cover-image'].join(' '),
          );
        }
      } else if (marked) {
        final left = properties.where((p) => p != 'cover-image').join(' ');
        if (left.isEmpty) {
          removeAttribute(_edits, item.element, 'properties');
        } else {
          setAttribute(_edits, item.element, 'properties', left);
        }
      }
    }
    if (_coverMetas.isEmpty) {
      final last = _metadata.children.whereType<XEl>().lastOrNull;
      _edits.insert(
        last?.end ?? _metadata.openEnd,
        '${_package.indentOf(last)}'
        '<${prefixOf(_metadata)}meta name="cover" content="$id"/>',
      );
    } else {
      for (final meta in _coverMetas) {
        setAttribute(_edits, meta, 'content', id);
      }
    }
  }
}
