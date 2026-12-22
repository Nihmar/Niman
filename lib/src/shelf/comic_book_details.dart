/// What a comic's description says, as the Shelf's details (#1522).
library;

import 'package:niman/src/comic/comic_info.dart';
import 'package:niman/src/shelf/book_author.dart';
import 'package:niman/src/shelf/book_details.dart';

/// The details [info] gives a comic: its `Title`, else its `Series` with its
/// `Number`; the `Writer`s as its authors; its `Year` and `Publisher`.
/// [fingerprint] is the file's.
///
/// A comic whose archive carries no `ComicInfo.xml` ([info] null) has the
/// details of nothing: the file's name stands for its title.
BookDetails comicBookDetails(ComicInfo? info, {String? fingerprint}) {
  if (info == null) return BookDetails(fingerprint: fingerprint);
  final series = info.series?.trim();
  final number = info.number?.trim();
  final named = series != null && series.isNotEmpty;
  final numbered = number != null && number.isNotEmpty;
  return BookDetails(
    title: _text(info.title) ?? _titled(series, number),
    authors: [
      for (final name in (info.writer ?? '').split(','))
        if (name.trim().isNotEmpty) BookAuthor(name.trim()),
    ],
    series: named ? series : null,
    seriesIndex: named && numbered ? number : null,
    year: info.year,
    publisher: info.publisher,
    language: info.languageIso,
    fingerprint: fingerprint,
  );
}

String? _text(String? value) {
  final text = value?.trim() ?? '';
  return text.isEmpty ? null : text;
}

/// `Saga 12`: the series and the number it has, or the series alone.
String? _titled(String? series, String? number) {
  if (series == null || series.isEmpty) return null;
  return number == null || number.isEmpty ? series : '$series $number';
}
