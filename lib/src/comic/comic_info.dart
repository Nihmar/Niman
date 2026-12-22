/// What a comic's `ComicInfo.xml` says of it (#1420): the metadata the
/// ComicRack and ComicTagger family of tools writes into an archive.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/comic/comic_manga.dart';
import 'package:xml/xml.dart';

/// The fields of a `ComicInfo.xml` the reader uses, and the pages it marks.
@immutable
final class ComicInfo {
  /// The information of a comic.
  const new({
    this.title,
    this.series,
    this.number,
    this.writer,
    this.languageIso,
    this.year,
    this.publisher,
    this.summary,
    this.manga = ComicManga.unknown,
    this.format,
    this.doublePages = const {},
    this.frontCovers = const {},
  });

  /// Reads the information from the JSON of [toJson]; null when it is not
  /// that.
  static ComicInfo? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    Set<int> pages(Object? value) => {
      if (value is List<Object?>)
        for (final page in value)
          if (page is int) page,
    };
    String? text(String key) =>
        json[key] is String ? json[key]! as String : null;
    return ComicInfo(
      title: text('title'),
      series: text('series'),
      number: text('number'),
      writer: text('writer'),
      languageIso: text('languageIso'),
      year: json['year'] is int ? json['year']! as int : null,
      publisher: text('publisher'),
      summary: text('summary'),
      manga: ComicManga.parse(text('manga')),
      format: text('format'),
      doublePages: pages(json['doublePages']),
      frontCovers: pages(json['frontCovers']),
    );
  }

  /// Reads the `ComicInfo.xml` written as [xml]; null when it is not XML or
  /// not a `ComicInfo` document.
  static ComicInfo? parse(String xml) {
    final XmlDocument document;
    try {
      document = XmlDocument.parse(xml);
    } on XmlException {
      return null;
    }
    final root = document.rootElement;
    if (root.localName != 'ComicInfo') return null;
    String? field(String name) {
      final text = root.getElement(name)?.innerText.trim();
      return text == null || text.isEmpty ? null : text;
    }

    final doublePages = <int>{};
    final frontCovers = <int>{};
    final pages = root.getElement('Pages')?.findElements('Page') ?? const [];
    for (final page in pages) {
      final image = int.tryParse(page.getAttribute('Image') ?? '');
      if (image == null || image < 0) continue;
      if (page.getAttribute('DoublePage')?.toLowerCase() == 'true') {
        doublePages.add(image);
      }
      final type = page.getAttribute('Type') ?? '';
      if (type.split(' ').contains('FrontCover')) frontCovers.add(image);
    }
    return ComicInfo(
      title: field('Title'),
      series: field('Series'),
      number: field('Number'),
      writer: field('Writer'),
      languageIso: field('LanguageISO'),
      // The tools write -1 for a year they do not know.
      year: switch (int.tryParse(field('Year') ?? '')) {
        final year? when year > 0 => year,
        _ => null,
      },
      publisher: field('Publisher'),
      summary: field('Summary'),
      manga: ComicManga.parse(field('Manga')),
      format: field('Format'),
      doublePages: doublePages,
      frontCovers: frontCovers,
    );
  }

  /// `Title`.
  final String? title;

  /// `Series`.
  final String? series;

  /// `Number`, as written: an issue can be `12.5` or `Annual 1`.
  final String? number;

  /// `Writer`: the people who wrote it, separated by commas.
  final String? writer;

  /// `LanguageISO`: the language it is written in, `en`.
  final String? languageIso;

  /// `Year`: when it came out.
  final int? year;

  /// `Publisher`.
  final String? publisher;

  /// `Summary`: what it is about, as written.
  final String? summary;

  /// `Manga`.
  final ComicManga manga;

  /// `Format`, free text: `Web`, `Webtoon`, `TBP`.
  final String? format;

  /// The pages marked `DoublePage="True"`, by their `Image` index.
  final Set<int> doublePages;

  /// The pages whose `Type` is `FrontCover`, by their `Image` index.
  final Set<int> frontCovers;

  /// This as JSON, for the cache of a comic's manifest.
  Map<String, Object?> toJson() => {
    'title': ?title,
    'series': ?series,
    'number': ?number,
    'writer': ?writer,
    'languageIso': ?languageIso,
    'year': ?year,
    'publisher': ?publisher,
    'summary': ?summary,
    'manga': manga.name,
    'format': ?format,
    if (doublePages.isNotEmpty) 'doublePages': doublePages.toList()..sort(),
    if (frontCovers.isNotEmpty) 'frontCovers': frontCovers.toList()..sort(),
  };

  @override
  bool operator ==(Object other) =>
      other is ComicInfo &&
      other.title == title &&
      other.series == series &&
      other.number == number &&
      other.writer == writer &&
      other.languageIso == languageIso &&
      other.year == year &&
      other.publisher == publisher &&
      other.summary == summary &&
      other.manga == manga &&
      other.format == format &&
      _sameSet(other.doublePages, doublePages) &&
      _sameSet(other.frontCovers, frontCovers);

  @override
  int get hashCode => Object.hash(
    title,
    series,
    number,
    writer,
    languageIso,
    year,
    publisher,
    summary,
    manga,
    format,
    Object.hashAllUnordered(doublePages),
    Object.hashAllUnordered(frontCovers),
  );
}

bool _sameSet(Set<int> a, Set<int> b) =>
    a.length == b.length && a.containsAll(b);
