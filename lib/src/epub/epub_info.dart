/// What a book says about itself (#1138): its package document's metadata,
/// read into the keys a folder's `index.md` gives a book back when it is
/// exported (`epub_package.dart`, `epubMetadataOf`), so a book converted to
/// notes and exported again keeps its title, authors, series and cover.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/epub/epub_creator.dart';
import 'package:niman/src/epub/package/package_metadata.dart';
import 'package:xml/xml.dart';

/// A book's metadata, as its package document gives it.
@immutable
final class EpubInfo {
  /// The metadata of a book.
  const new({
    this.title,
    this.titles = const [],
    this.authors = const [],
    this.creators = const [],
    this.language,
    this.publisher,
    this.published,
    this.identifier,
    this.isbn,
    this.description,
    this.subjects = const [],
    this.series,
    this.seriesIndex,
    this.rights,
    this.cover,
  });

  /// The main `dc:title`.
  final String? title;

  /// Every `dc:title`, a subtitle among them, in order.
  final List<String> titles;

  /// Every `dc:creator`, in order.
  final List<String> authors;

  /// The same creators with how each is filed and the part each had.
  final List<EpubCreator> creators;

  /// `dc:language`.
  final String? language;

  /// `dc:publisher`.
  final String? publisher;

  /// The `dc:date` it was published on, as written.
  final String? published;

  /// The book's identifier when it is not an ISBN.
  final String? identifier;

  /// The book's ISBN, its digits alone.
  final String? isbn;

  /// `dc:description`, its markup taken out.
  final String? description;

  /// Every `dc:subject`.
  final List<String> subjects;

  /// The series it belongs to: EPUB 3's `belongs-to-collection`, or
  /// Calibre's `calibre:series`.
  final String? series;

  /// Its place in [series].
  final String? seriesIndex;

  /// `dc:rights`.
  final String? rights;

  /// The cover picture's path in the zip.
  final String? cover;
}

/// The metadata of the package document [opf], whose manifest maps item ids
/// to paths in the zip through [pathOf].
EpubInfo epubInfoOf(XmlDocument opf, String? Function(String id) pathOf) {
  final metadata = PackageMetadata.of(opf);
  if (metadata == null) return const EpubInfo();
  String? said(XmlElement? element) => switch (element) {
    null => null,
    final element => switch (PackageMetadata.textOf(element)) {
      '' => null,
      final text => text,
    },
  };
  final identifier = _identifier(opf, metadata);
  final creators = [
    for (final (:creator, element: _) in metadata.creators) creator,
  ];
  return EpubInfo(
    title: said(metadata.title),
    titles: metadata.texts('title'),
    authors: [for (final creator in creators) creator.name],
    creators: creators,
    language: said(metadata.first('language')),
    publisher: said(metadata.first('publisher')),
    published: said(metadata.published),
    identifier: identifier.isbn == null ? identifier.value : null,
    isbn: identifier.isbn,
    description: switch (said(metadata.first('description'))) {
      final text? => _clean(text.replaceAll(_markup, ' ')),
      null => null,
    },
    subjects: metadata.texts('subject'),
    series: metadata.series?.name,
    seriesIndex: metadata.series?.index,
    rights: said(metadata.first('rights')),
    cover: _cover(opf, metadata.named('meta'), pathOf),
  );
}

/// The book's own identifier: the one the package names as unique, else
/// the first; and its ISBN when it is one.
({String? value, String? isbn}) _identifier(
  XmlDocument opf,
  PackageMetadata metadata,
) {
  final unique = opf.rootElement.getAttribute('unique-identifier');
  final ids = metadata.named('identifier');
  final chosen =
      ids.where((id) => id.getAttribute('id') == unique).firstOrNull ??
      ids.firstOrNull;
  // An ISBN wherever one is written: the unique id is often a UUID beside it.
  for (final id in [?chosen, ...ids]) {
    final scheme = (id.getAttribute('opf:scheme') ?? id.getAttribute('scheme'))
        ?.toLowerCase();
    final text = _clean(id.innerText);
    final digits = text.replaceAll(_isbnNoise, '');
    final looksLike =
        text.toLowerCase().startsWith('urn:isbn:') ||
        (scheme == 'isbn' && _isbnDigits.hasMatch(digits));
    if (looksLike && _isbnDigits.hasMatch(digits)) {
      return (
        value: chosen == null ? null : _clean(chosen.innerText),
        isbn: digits,
      );
    }
  }
  final value = chosen == null ? null : _clean(chosen.innerText);
  return (value: value == null || value.isEmpty ? null : value, isbn: null);
}

/// The cover picture's path: EPUB 3's `cover-image` item, else EPUB 2's
/// `<meta name="cover">` naming one.
String? _cover(
  XmlDocument opf,
  List<XmlElement> metas,
  String? Function(String id) pathOf,
) {
  for (final item in opf.descendantElements) {
    if (item.localName != 'item') continue;
    final properties = (item.getAttribute('properties') ?? '').split(' ');
    if (!properties.contains('cover-image')) continue;
    if (item.getAttribute('id') case final id?) return pathOf(id);
  }
  final id = metas
      .where((meta) => meta.getAttribute('name') == 'cover')
      .map((meta) => meta.getAttribute('content'))
      .nonNulls
      .firstOrNull;
  return id == null ? null : pathOf(id);
}

String _clean(String text) => PackageMetadata.cleanText(text);

final RegExp _markup = RegExp('<[^>]*>');
final RegExp _isbnNoise = RegExp(r'urn:isbn:|[\s-]', caseSensitive: false);
final RegExp _isbnDigits = RegExp(r'^(\d{9}[\dXx]|\d{13})$');
