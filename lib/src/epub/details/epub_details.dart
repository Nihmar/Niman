import 'package:flutter/foundation.dart';
import 'package:niman/src/core/plain_text.dart';
import 'package:niman/src/epub/details/epub_author.dart';
import 'package:niman/src/epub/details/epub_details_field.dart';
import 'package:niman/src/epub/package/package_metadata.dart';

/// What a book says of itself, as it is edited: a field it does not have is
/// empty.
@immutable
final class EpubDetails {
  /// These details, as given: [EpubDetails.tidied] is what a book can hold.
  const new({
    this.title = '',
    this.authors = const [],
    this.series = '',
    this.seriesIndex = '',
    this.year,
    this.publisher = '',
    this.language = '',
    this.description = '',
    this.descriptionHasMarkup = false,
    this.subjects = const [],
    this.isbn = '',
    this.identifier = '',
  });

  /// The title.
  final String title;

  /// The authors, in the book's order; who only translated or illustrated it
  /// is not among them.
  final List<EpubAuthor> authors;

  /// The series it is in.
  final String series;

  /// Its place in [series]: `3`, `2.5`.
  final String seriesIndex;

  /// The year it was published.
  final int? year;

  /// Who published it.
  final String publisher;

  /// The language, as its code: `it`, `pt-BR`.
  final String language;

  /// The description, as text.
  final String description;

  /// Whether the book has [description] with formatting, which the text has
  /// not.
  final bool descriptionHasMarkup;

  /// What it is about.
  final List<String> subjects;

  /// Its ISBN, which is only read.
  final String isbn;

  /// What identifies a book without an ISBN, as it writes it: a UUID, an
  /// address. Only read: the fonts a book scrambles are scrambled with it.
  final String identifier;

  /// These details with the [fields] of [other] in the place of their own.
  EpubDetails taking(EpubDetails other, Set<EpubDetailsField> fields) {
    EpubDetails of(EpubDetailsField field) =>
        fields.contains(field) ? other : this;
    return EpubDetails(
      title: of(EpubDetailsField.title).title,
      authors: of(EpubDetailsField.authors).authors,
      series: of(EpubDetailsField.series).series,
      seriesIndex: of(EpubDetailsField.series).seriesIndex,
      year: of(EpubDetailsField.year).year,
      publisher: of(EpubDetailsField.publisher).publisher,
      language: of(EpubDetailsField.language).language,
      description: of(EpubDetailsField.description).description,
      descriptionHasMarkup: of(EpubDetailsField.description)
          .descriptionHasMarkup,
      subjects: of(EpubDetailsField.subjects).subjects,
      isbn: isbn,
      identifier: identifier,
    );
  }

  /// These details as a book would say them once written: no blanks around a
  /// field, no control character, no author without a name, a subject once,
  /// no number without a series, no code for a language that is not known.
  EpubDetails get tidied {
    final series = _line(this.series);
    return EpubDetails(
      title: _line(title),
      authors: [
        for (final author in authors)
          if (_line(author.name) case final name when name.isNotEmpty)
            EpubAuthor(name, fileAs: _line(author.fileAs), place: author.place),
      ],
      series: series,
      seriesIndex: series.isEmpty ? '' : _line(seriesIndex),
      year: year,
      publisher: _line(publisher),
      language: _known(_line(language)),
      description: tidyPlainText(_writable(description)) ?? '',
      descriptionHasMarkup: descriptionHasMarkup,
      subjects: {
        for (final subject in subjects)
          if (_line(subject) case final text when text.isNotEmpty) text,
      }.toList(),
      isbn: isbn,
      identifier: identifier,
    );
  }

  /// Whether [field] reads the same in [other]: [same], wherever the book
  /// has its authors.
  bool says(EpubDetailsField field, EpubDetails other) =>
      field == EpubDetailsField.authors
      ? authors.length == other.authors.length &&
            authors.indexed.every((one) => one.$2.saysAs(other.authors[one.$1]))
      : same(field, other);

  /// Whether [field] is the same in [other].
  bool same(EpubDetailsField field, EpubDetails other) => switch (field) {
    EpubDetailsField.title => title == other.title,
    EpubDetailsField.authors => listEquals(authors, other.authors),
    EpubDetailsField.series =>
      series == other.series && seriesIndex == other.seriesIndex,
    EpubDetailsField.year => year == other.year,
    EpubDetailsField.publisher => publisher == other.publisher,
    EpubDetailsField.language => language == other.language,
    EpubDetailsField.description => description == other.description,
    EpubDetailsField.subjects => setEquals(
      subjects.toSet(),
      other.subjects.toSet(),
    ),
  };

  /// The fields that are not the same in [other].
  Set<EpubDetailsField> changedFrom(EpubDetails other) => {
    for (final field in EpubDetailsField.values)
      if (!same(field, other)) field,
  };

  static String _line(String text) =>
      PackageMetadata.cleanText(_writable(text));

  static String _known(String language) =>
      language.toLowerCase() == undefinedLanguage ? '' : language;

  /// What a book whose language is not known has to write.
  static const String undefinedLanguage = 'und';

  /// [text] without the characters XML cannot hold.
  static String _writable(String text) => text.replaceAll(_unwritable, '');

  static final RegExp _unwritable = RegExp(
    r'[\u0000-\u0008\u000B\u000C\u000E-\u001F\uFFFE\uFFFF]|\p{Cs}',
    unicode: true,
  );
}
