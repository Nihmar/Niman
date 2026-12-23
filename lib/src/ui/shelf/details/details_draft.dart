import 'package:flutter/widgets.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/epub/details/epub_author.dart';
import 'package:niman/src/epub/details/epub_details.dart';
import 'package:niman/src/epub/details/epub_details_field.dart';
import 'package:niman/src/ui/shelf/details/author_row.dart';
import 'package:niman/src/ui/strings.dart';

/// What is typed in the form of a book's details, and what is wrong with it.
final class DetailsDraft extends ChangeNotifier {
  /// The form of a book that says [_was].
  new(this._was) {
    _fill(EpubDetailsField.values.toSet());
    for (final field in _fields) {
      field.addListener(notifyListeners);
    }
  }

  EpubDetails _was;

  /// What the book said when it was read.
  EpubDetails get was => _was;

  /// The title.
  final TextEditingController title = TextEditingController();

  /// The series.
  final TextEditingController series = TextEditingController();

  /// The place in the series.
  final TextEditingController number = TextEditingController();

  /// The year.
  final TextEditingController year = TextEditingController();

  /// The publisher.
  final TextEditingController publisher = TextEditingController();

  /// The language's code.
  final TextEditingController language = TextEditingController();

  /// The description.
  final TextEditingController description = TextEditingController();

  /// The subject being typed, not among [subjects] yet.
  final TextEditingController subject = TextEditingController();

  List<AuthorRow> _authors = [];
  List<String> _subjects = [];

  /// The authors, in order.
  List<AuthorRow> get authors => _authors;

  /// The subjects.
  List<String> get subjects => _subjects;

  List<TextEditingController> get _fields => [
    title,
    series,
    number,
    year,
    publisher,
    language,
    description,
    subject,
  ];

  // Puts what the book says in [fields] of the form.
  void _fill(Set<EpubDetailsField> fields) {
    void text(TextEditingController field, String value) {
      if (field.text != value) field.text = value;
    }

    for (final field in fields) {
      switch (field) {
        case EpubDetailsField.title:
          text(title, _was.title);
        case EpubDetailsField.authors:
          _authors.forEach(_release);
          _authors = [for (final author in _was.authors) _row(author)];
        case EpubDetailsField.series:
          text(series, _was.series);
          text(number, _was.seriesIndex);
        case EpubDetailsField.year:
          text(year, '${_was.year ?? ''}');
        case EpubDetailsField.publisher:
          text(publisher, _was.publisher);
        case EpubDetailsField.language:
          text(language, _was.language);
        case EpubDetailsField.description:
          text(description, _was.description);
        case EpubDetailsField.subjects:
          _subjects = [..._was.subjects];
      }
    }
  }

  AuthorRow _row([EpubAuthor author = const EpubAuthor('')]) {
    final row = AuthorRow(author);
    row.name.addListener(() {
      row.renamed();
      notifyListeners();
    });
    row.fileAs.addListener(notifyListeners);
    return row;
  }

  // A field going away is unmounted first: it still has the row's text.
  void _release(AuthorRow row) =>
      WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());

  /// The details as typed, a subject not added yet among them.
  EpubDetails get now => EpubDetails(
    title: title.text,
    authors: [for (final row in _authors) row.author],
    series: series.text,
    seriesIndex: number.text.trim().replaceAll(',', '.'),
    year: int.tryParse(year.text.trim()),
    publisher: publisher.text,
    language: languageCode,
    description: description.text,
    descriptionHasMarkup: _was.descriptionHasMarkup,
    subjects: [..._subjects, subject.text],
    isbn: _was.isbn,
    identifier: _was.identifier,
  ).tidied;

  /// The fields that say something else than the book.
  Set<EpubDetailsField> get changed => now.changedFrom(_was);

  /// The language typed, as its code: a language's own name stands for it.
  String get languageCode {
    final typed = language.text.trim();
    for (final known in AppLanguage.values) {
      if (known != AppLanguage.system &&
          AppStrings.languageName(known).toLowerCase() == typed.toLowerCase()) {
        return known.id;
      }
    }
    return typed.replaceAll('_', '-');
  }

  /// What is wrong with the title, in words; null when nothing is.
  String? get titleError =>
      now.title.isEmpty ? AppStrings.epubDetailsTitleMissing : null;

  /// What is wrong with the place in the series. One the book has already is
  /// let be, whatever it is: `Annual 1`.
  String? get numberError {
    final typed = now.seriesIndex;
    return typed.isEmpty || typed == _was.seriesIndex || _number.hasMatch(typed)
        ? null
        : AppStrings.epubDetailsNumberWrong;
  }

  /// What is wrong with the year.
  String? get yearError {
    final typed = year.text.trim();
    final value = int.tryParse(typed);
    return typed.isEmpty || (value != null && value > 0 && value <= 9999)
        ? null
        : AppStrings.epubDetailsYearWrong;
  }

  /// What is wrong with the language.
  String? get languageError {
    final typed = languageCode;
    return typed.isEmpty || typed == _was.language || _language.hasMatch(typed)
        ? null
        : AppStrings.epubDetailsLanguageWrong;
  }

  /// Whether the book can be written with what is typed.
  bool get isValid =>
      titleError == null &&
      numberError == null &&
      yearError == null &&
      languageError == null;

  /// Puts an author in, last, and the cursor in their name.
  void addAuthor() {
    final row = _row();
    _authors.add(row);
    notifyListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_authors.contains(row)) row.focus.requestFocus();
    });
  }

  /// Takes [row] out.
  void removeAuthor(AuthorRow row) {
    if (!_authors.remove(row)) return;
    _release(row);
    notifyListeners();
  }

  /// Moves [row] by [places], down when positive.
  void moveAuthor(AuthorRow row, int places) {
    final from = _authors.indexOf(row);
    final to = from + places;
    if (from < 0 || to < 0 || to >= _authors.length) return;
    _authors
      ..removeAt(from)
      ..insert(to, row);
    notifyListeners();
  }

  /// Has [row] be [author], picked among those of the library.
  void takeAuthor(AuthorRow row, EpubAuthor author) {
    row.take(author);
    notifyListeners();
  }

  /// Shows the field for how [row] is sorted.
  void showFileAs(AuthorRow row) {
    row.askFileAs();
    notifyListeners();
  }

  /// Puts the subject typed among the others. The whole of it is one: a
  /// subject can have commas.
  void addSubject() {
    final typed = subject.text.trim();
    if (typed.isEmpty) return;
    if (!_subjects.contains(typed)) _subjects.add(typed);
    subject.clear();
  }

  /// Takes [subject] out.
  void removeSubject(String subject) {
    _subjects.remove(subject);
    notifyListeners();
  }

  /// The book turned out to say [fresh]: what was not changed here follows it,
  /// and what was typed stays.
  void rebase(EpubDetails fresh) {
    final typed = changed;
    for (final row in _authors) {
      final place = row.place;
      if (place == null) continue;
      final name = _was.authors.firstWhere((a) => a.place == place).name;
      row.place = fresh.authors.where((a) => a.name == name).firstOrNull?.place;
    }
    _was = fresh;
    _fill(EpubDetailsField.values.toSet().difference(typed));
    notifyListeners();
  }

  static final RegExp _number = RegExp(r'^\d+(\.\d+)*$');
  static final RegExp _language = RegExp(
    r'^[A-Za-z]{2,8}(-[A-Za-z0-9]{1,8})*$',
  );

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    for (final row in _authors) {
      row.dispose();
    }
    super.dispose();
  }
}
