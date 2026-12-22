import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/epub/details/epub_author.dart';
import 'package:niman/src/shelf/book_author.dart';
import 'package:niman/src/shelf/grid/shelf_name.dart';
import 'package:niman/src/shelf/shelf_book_queries.dart';
import 'package:niman/src/ui/strings.dart';

/// What the library already has of a kind, to be offered while one is typed:
/// a saga, or an author, is then spelled one way.
final class DetailsSuggestions {
  /// What the books [_books] asks have; nothing but the languages without it.
  const new([this._books]);

  final ShelfBookQueries? _books;

  /// The most offered at once.
  static const int most = 8;

  /// The authors with [typed] in their name, with how they are sorted where
  /// it is not how a name of theirs would be.
  Future<List<EpubAuthor>> authors(String typed) async => [
    for (final author in await _found(_books?.authors, typed))
      EpubAuthor(author.name, fileAs: sortedAs(author)),
  ];

  /// The series with [typed] in their name.
  Future<List<String>> series(String typed) => _names(_books?.series, typed);

  /// The publishers with [typed] in their name.
  Future<List<String>> publishers(String typed) =>
      _names(_books?.publishers, typed);

  /// The codes of the languages whose name, in itself, or code starts with
  /// [typed].
  static List<String> languages(String typed) {
    final start = nameSortKey(typed.trim());
    if (start.isEmpty) return const [];
    return [
      for (final language in AppLanguage.values)
        if (language != AppLanguage.system)
          if (language.id.toLowerCase().startsWith(start) ||
              nameSortKey(AppStrings.languageName(language)).startsWith(start))
            language.id,
    ].take(most).toList();
  }

  Future<List<String>> _names(
    Future<List<ShelfName>> Function({String matching, int limit})? ask,
    String typed,
  ) async => [for (final name in await _found(ask, typed)) name.name];

  static Future<List<ShelfName>> _found(
    Future<List<ShelfName>> Function({String matching, int limit})? ask,
    String typed,
  ) async => ask == null || typed.trim().isEmpty
      ? const []
      : await ask(matching: typed, limit: most);

  /// How [author] is sorted: their name turned round where its key says it
  /// starts, `García Márquez, Gabriel`; empty when that is what the name alone
  /// would make of it, or the key is another name's.
  static String sortedAs(ShelfName author) {
    if (BookAuthor(author.name).sortKey == author.key) return '';
    final words = author.name.trim().split(RegExp(r'\s+'));
    for (var i = 0; i < words.length; i++) {
      final last = words.sublist(i).join(' ');
      final first = words.sublist(0, i).join(' ');
      final written = first.isEmpty ? last : '$last, $first';
      if (BookAuthor(author.name, fileAs: written).sortKey == author.key) {
        return written;
      }
    }
    return '';
  }
}
