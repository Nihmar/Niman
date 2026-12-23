import 'dart:typed_data';

import 'package:niman/src/epub/cover/epub_cover_markup.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_info.dart';
import 'package:niman/src/epub/epub_path.dart';
import 'package:niman/src/epub/package/markup_edits.dart';
import 'package:niman/src/epub/package/package_document.dart';
import 'package:niman/src/epub/package/package_item.dart';
import 'package:niman/src/epub/package/package_metadata.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

/// A book's package document as its contents list is looked for in it, and
/// listed in it when the book had none.
final class ContentsPackage {
  new _(this._package)
    : items = [
        for (final element in _package.manifest.descendants)
          if (localNameOf(element) == 'item')
            if (element.attr('href') case final href?)
              PackageItem(element, epubPathOf(_package.dir, href)),
      ];

  /// The package document of the book in [archive].
  ///
  /// Throws an [EpubRefused] when it has none.
  factory of(EpubArchive archive) {
    final path = archive.packagePath();
    final bytes = archive.bytes(path, limit: epubMaxTextBytes);
    if (bytes == null) {
      throw EpubRefused(EpubRefusal.notABook, '"$path" is not in the book');
    }
    return ContentsPackage._(PackageDocument.read(path, bytes));
  }

  final PackageDocument _package;

  /// Its path in the zip.
  String get path => _package.path;

  /// Whether it is EPUB 3.
  bool get isEpub3 => _package.isEpub3;

  /// The files it lists.
  final List<PackageItem> items;

  late final XEl? _spine = _package.document.elements
      .where((element) => localNameOf(element) == 'spine')
      .firstOrNull;

  /// The files the book is read from, in order.
  late final List<String> spine = [
    for (final element in _spine?.descendants ?? const <XEl>[])
      if (localNameOf(element) == 'itemref')
        if (_byId(element.attr('idref')) case final item?) item.path,
  ];

  /// The navigation document it names, or null.
  late final String? nav = items
      .where((item) => item.properties.contains('nav'))
      .firstOrNull
      ?.path;

  /// The NCX it names, or null.
  late final String? ncx =
      (_byId(_spine?.attr('toc')) ??
              items.where((item) => item.mediaType == ncxType).firstOrNull)
          ?.path;

  /// The media type of an NCX.
  static const String ncxType = 'application/x-dtbncx+xml';

  late final Map<String, PackageItem> _ids = {
    for (final item in items)
      if (item.id.isNotEmpty) item.id: item,
  };

  PackageItem? _byId(String? id) => _ids[id];

  late final XmlDocument _opf = XmlDocument.parse(_package.document.source);
  late final EpubInfo _info = epubInfoOf(_opf, (_) => null);

  /// The book's title; empty when it says none.
  String get title => _info.title ?? '';

  /// The book's language; null when it says none.
  String? get language => _info.language;

  /// The identifier the package names as the book's own, as it is written;
  /// empty when it names none.
  String get identifier {
    final unique = _opf.rootElement.getAttribute('unique-identifier')?.trim();
    final named = PackageMetadata.of(_opf)?.named('identifier') ?? const [];
    final own =
        named
            .where((id) => id.getAttribute('id')?.trim() == unique)
            .firstOrNull ??
        named.firstOrNull;
    return own == null ? '' : PackageMetadata.textOf(own);
  }

  /// A path for a new file called [name] + [extension] beside the package,
  /// numbered when [taken], the files of the zip, or the manifest has it.
  String freePath(String name, String extension, Iterable<String> taken) {
    final all = {
      for (final path in taken) path.toLowerCase(),
      for (final item in items) item.path.toLowerCase(),
    };
    String named(String name) =>
        p.posix.normalize(p.posix.join(_package.dir, '$name$extension'));
    var path = named(name);
    for (var n = 2; all.contains(path.toLowerCase()); n++) {
      path = named('$name-$n');
    }
    return path;
  }

  /// Lists the navigation document at [path], which is not read as a chapter.
  void addNav(String path) => _add(
    path,
    id: _package.freeId('nav'),
    type: 'application/xhtml+xml',
    properties: 'nav',
  );

  /// Lists the NCX at [path], and names it in the spine.
  void addNcx(String path) {
    final id = _package.freeId('ncx');
    _add(path, id: id, type: ncxType);
    if (_spine case final spine?) {
      setAttribute(_package.edits, spine, 'toc', id);
    }
  }

  void _add(
    String path, {
    required String id,
    required String type,
    String? properties,
  }) {
    final last = items.lastOrNull?.element;
    _package.edits.insert(
      last?.end ?? _package.manifest.openEnd,
      '${_package.indentOf(last)}'
      '<${prefixOf(last ?? _package.manifest)}item id="$id" '
      'href="${hrefTo(path, _package.dir)}" media-type="$type"'
      '${properties == null ? '' : ' properties="$properties"'}/>',
    );
  }

  /// Says that the book was changed [at], where its version can.
  void setModified(DateTime at) => _package.setModified(at);

  /// The document with its edits, as its file's bytes; null when there is
  /// none.
  Uint8List? get written => _package.written;
}
