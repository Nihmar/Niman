/// Reading what a book says of itself, to edit it or to show it.
library;

import 'package:archive/archive_io.dart' show InputFileStream;
import 'package:niman/src/core/plain_text.dart';
import 'package:niman/src/epub/details/epub_author.dart';
import 'package:niman/src/epub/details/epub_details.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_info.dart';
import 'package:niman/src/epub/package/package_metadata.dart';
import 'package:xml/xml.dart';

/// The details of the book at [path], off its package document. Synchronous,
/// for an isolate; throws an [EpubRefused] when it is no book.
EpubDetails readEpubDetailsNow(String path) {
  final input = InputFileStream(path);
  try {
    final archive = EpubArchive.open(input, maxBytes: _anySize);
    return epubDetailsOf(archive.xml(archive.packagePath()));
  } finally {
    input.closeSync();
  }
}

/// The details the package document [opf] gives.
EpubDetails epubDetailsOf(XmlDocument opf) {
  final metadata = PackageMetadata.of(opf);
  if (metadata == null) return const EpubDetails();
  final info = epubInfoOf(opf, (_) => null);
  final description = metadata.first('description');
  return EpubDetails(
    title: info.title ?? '',
    authors: [
      for (final (place, (element: _, :creator)) in metadata.creators.indexed)
        if (creator.isAuthor)
          EpubAuthor(creator.name, fileAs: creator.fileAs ?? '', place: place),
    ],
    series: info.series ?? '',
    seriesIndex: epubSeriesPlace(info.seriesIndex),
    year: epubYearOf(info.published),
    publisher: info.publisher ?? '',
    language: info.language ?? '',
    description: description == null
        ? ''
        : epubDescriptionOf(description) ?? '',
    descriptionHasMarkup:
        description != null &&
        (description.childElements.isNotEmpty ||
            looksLikeHtml(description.innerText)),
    subjects: info.subjects,
    isbn: info.isbn ?? '',
    identifier: info.identifier ?? '',
  ).tidied;
}

/// The year in [date], as a book writes it: `1923`, `2004-05-17T00:00Z`,
/// `May 1923`; null when it says none. Calibre writes the first of January
/// of the year 101 for a date it does not know.
int? epubYearOf(String? date) {
  if (date == null || date.startsWith(_unknownDate)) return null;
  final written =
      _compactDate.firstMatch(date)?[1] ?? _yearDigits.firstMatch(date)?[0];
  final year = int.tryParse(written ?? '');
  return year == 0 ? null : year;
}

/// The text of a book's [description], which is markup of its own, markup
/// escaped into text, or text; null when nothing is left.
String? epubDescriptionOf(XmlElement description) =>
    description.childElements.isNotEmpty
    ? plainTextInside(description)
    : plainTextOf(description.innerText);

/// The place in a series a book has [written]; empty for none. `3.0`, which
/// Calibre writes, is `3`.
String epubSeriesPlace(String? written) {
  final place = PackageMetadata.cleanText(written ?? '');
  return _wholePlace.firstMatch(place)?[1] ?? place;
}

const String _unknownDate = '0101-01-01';
final RegExp _compactDate = RegExp(r'^\s*(\d{4})\d{4}\s*$');
final RegExp _yearDigits = RegExp(r'(?<!\d)\d{4}(?!\d)');
final RegExp _wholePlace = RegExp(r'^(\d+)\.0+$');

/// The zip's own budget does not apply: only its package document is
/// inflated.
const int _anySize = 1 << 50;
