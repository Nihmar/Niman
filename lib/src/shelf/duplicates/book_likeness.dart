/// Which books are the same book twice: by their content, by what identifies
/// them, or by their title and author.
///
/// Plain values in and out: it runs on an isolate over every book of the
/// library.
library;

import 'dart:convert';

import 'package:niman/src/search/tokens/unicode61_tokens.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:path/path.dart' as p;

/// What makes the books of a group look like one book, the surest first.
enum BookLikeness {
  /// The files are the same, byte by byte.
  identical,

  /// The files differ and give themselves the same identifier.
  identifier,

  /// The titles are the same, and one of the authors is.
  title,
}

/// What a book is compared by. `authors` is the JSON list the index holds;
/// `content` is the same for the files found identical, and null for a file
/// like no other.
typedef BookTraits = ({
  int id,
  BookKind kind,
  String path,
  String? title,
  String? authors,
  String? seriesIndex,
  String? language,
  String? identifier,
  String? content,
});

/// The ids of some books that look like one.
typedef AlikeBooks = ({List<int> ids, BookLikeness likeness});

/// The groups among [books], in no order. Two books that are together in one
/// of [apart] are no duplicates, for the user said so: only a third one brings
/// them into a group.
///
/// A file's name counts as its title and author when another book says those
/// words of itself: a PDF seldom says anything. Two names alone make nothing,
/// or every `slides.pdf` would be one book.
List<AlikeBooks> findAlike(
  List<BookTraits> books, {
  List<Set<int>> apart = const [],
}) {
  final asides = <int, Set<int>>{};
  for (final (i, ids) in apart.indexed) {
    for (final id in ids) {
      (asides[id] ??= {}).add(i);
    }
  }
  bool together(BookTraits a, BookTraits b) {
    final one = asides[a.id];
    final other = asides[b.id];
    return one == null || other == null || one.intersection(other).isEmpty;
  }

  final parent = [for (var i = 0; i < books.length; i++) i];
  int rootOf(int i) {
    var at = i;
    while (parent[at] != at) {
      at = parent[at] = parent[parent[at]];
    }
    return at;
  }

  void join(Iterable<List<int>> sets, bool Function(int a, int b) alike) {
    for (final set in sets) {
      for (var i = 0; i < set.length; i++) {
        for (var j = i + 1; j < set.length; j++) {
          final (a, b) = (set[i], set[j]);
          if (rootOf(a) != rootOf(b) &&
              alike(a, b) &&
              together(books[a], books[b])) {
            parent[rootOf(b)] = rootOf(a);
          }
        }
      }
    }
  }

  final contents = <String, List<int>>{};
  final identifiers = <String, List<int>>{};
  // By the words, each book and whether it says them of itself.
  final titles = <String, Map<int, bool>>{};
  final keys = [for (final book in books) identifierKey(book.identifier)];
  for (final (i, book) in books.indexed) {
    if (book.content case final content?) {
      (contents[content] ??= []).add(i);
    }
    if (keys[i] case final key?) (identifiers[key] ??= []).add(i);
    for (final words in _said(book)) {
      (titles[words] ??= {})[i] = true;
    }
    final named = _sorted(bookWords(p.url.basenameWithoutExtension(book.path)));
    if (named.isNotEmpty) (titles[named] ??= {}).putIfAbsent(i, () => false);
  }
  join(contents.values, (_, _) => true);
  join(
    identifiers.values,
    (a, b) => !_differ(_place(books[a]), _place(books[b])),
  );
  for (final said in titles.values) {
    join(
      [said.keys.toList()],
      (a, b) =>
          (said[a]! || said[b]!) &&
          !_differ(_place(books[a]), _place(books[b])) &&
          !_otherLanguage(books[a].language, books[b].language),
    );
  }

  final groups = <int, List<int>>{};
  for (var i = 0; i < books.length; i++) {
    (groups[rootOf(i)] ??= []).add(i);
  }
  bool shared(List<int> group, String? Function(int i) key) =>
      key(group.first) != null && group.every((i) => key(i) == key(group[0]));
  return [
    for (final group in groups.values)
      if (group.length > 1)
        (
          ids: [for (final i in group) books[i].id],
          likeness: shared(group, (i) => books[i].content)
              ? BookLikeness.identical
              : shared(group, (i) => keys[i])
              ? BookLikeness.identifier
              : BookLikeness.title,
        ),
  ];
}

/// The words a book says of itself, once for each author: two editions seldom
/// list all of them, or in one order. An EPUB with no author says its title
/// alone; of a PDF that is more often the program's than the book's.
Iterable<String> _said(BookTraits book) sync* {
  final title = bookWords(book.title ?? '');
  if (title.isEmpty) return;
  final authors = switch (book.authors) {
    final names? => (jsonDecode(names) as List<Object?>).cast<String>(),
    null => const <String>[],
  };
  var named = false;
  for (final author in authors) {
    final words = bookWords(author);
    if (words.isEmpty) continue;
    named = true;
    yield _sorted([...title, ...words]);
  }
  if (!named && book.kind == BookKind.epub) yield _sorted(title);
}

String _sorted(List<String> words) => (words.toList()..sort()).join(' ');

final RegExp _leadingZeros = RegExp(r'^0+(?=\d)');

/// The words of [text] with no case, accents or punctuation: initials are one
/// word however they are spaced (`J.K.`, `J. K.`, `JK`), and a number has no
/// zeros before it.
List<String> bookWords(String text) {
  final words = <String>[];
  var initials = '';
  void flush() {
    if (initials.isNotEmpty) words.add(initials);
    initials = '';
  }

  for (final token in tokensOf(text)) {
    if (token.length == 1 && int.tryParse(token) == null) {
      initials += token;
    } else {
      flush();
      words.add(token.replaceFirst(_leadingZeros, ''));
    }
  }
  flush();
  return words;
}

final RegExp _notAlphanumeric = RegExp('[^a-z0-9]');
final RegExp _scheme = RegExp('^(urn)?(uuid|isbn)?');
final RegExp _isbn10 = RegExp(r'^\d{9}[\dx]$');
final RegExp _isbn13 = RegExp(r'^97[89]\d{10}$');
final RegExp _digit = RegExp(r'\d');

/// What [identifier] is compared by: an ISBN is the same in ten digits and in
/// thirteen. Null for one that tells no book apart: none, a short number a
/// program counts its books by, the zeros it fills an empty field with.
String? identifierKey(String? identifier) {
  final text = (identifier ?? '')
      .toLowerCase()
      .replaceAll(_notAlphanumeric, '')
      .replaceFirst(_scheme, '');
  // The last digit is made from the others, and differs between the two.
  if (_isbn10.hasMatch(text)) return 'isbn 978${text.substring(0, 9)}';
  if (_isbn13.hasMatch(text)) return 'isbn ${text.substring(0, 12)}';
  if (text.length < 8 ||
      !_digit.hasMatch(text) ||
      text.split('').toSet().length < 3) {
    return null;
  }
  return text;
}

/// The book's place in its series, a number when it is one.
Object? _place(BookTraits book) {
  final text = book.seriesIndex?.trim() ?? '';
  return text.isEmpty
      ? null
      : double.tryParse(text.replaceFirst(',', '.')) ?? text;
}

/// Whether both are known, and are not the same.
bool _differ(Object? a, Object? b) => a != null && b != null && a != b;

bool _otherLanguage(String? a, String? b) {
  String? primary(String? tag) {
    final language = (tag ?? '').trim().toLowerCase().split(RegExp('[-_]'))[0];
    return const {'', 'und', 'mul', 'zxx'}.contains(language) ? null : language;
  }

  final one = primary(a);
  final other = primary(b);
  // `it` and `ita` are one language: two lengths tell nothing.
  return one?.length == other?.length && _differ(one, other);
}
