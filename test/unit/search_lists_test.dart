// What the recent and the saved searches do to their lists, and how a saved
// search reads from and writes to the settings file (#1462).
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/saved_search.dart';
import 'package:niman/src/search/search_lists.dart';

void main() {
  group('recent searches', () {
    test('the newest comes first', () {
      var recent = <String>[];
      recent = withRecent(recent, 'one');
      recent = withRecent(recent, 'two');
      expect(recent, ['two', 'one']);
    });

    test('the same text, trimmed, is there once and moves to the head', () {
      var recent = withRecent(withRecent(const [], 'one'), 'two');
      recent = withRecent(recent, '  one ');
      expect(recent, ['one', 'two']);
    });

    test('text that differs is a search of its own', () {
      expect(withRecent(const ['Budget'], 'budget'), ['budget', 'Budget']);
    });

    test('an empty text is not remembered', () {
      expect(withRecent(const ['a'], '   '), ['a']);
    });

    test('the list is bounded and loses its oldest', () {
      var recent = <String>[];
      for (var i = 0; i < recentSearchLimit + 5; i++) {
        recent = withRecent(recent, 'q$i');
      }
      expect(recent, hasLength(recentSearchLimit));
      expect(recent.first, 'q${recentSearchLimit + 4}');
      expect(recent.last, 'q5');
    });

    test('one is taken out', () {
      expect(withoutRecent(const ['a', 'b', 'c'], 'b'), ['a', 'c']);
    });
  });

  group('saved searches', () {
    List<String> queries(List<SavedSearch> saved) => [
      for (final search in saved) search.query,
    ];

    test('a new one goes to the end, once', () {
      var saved = withSaved(const [], 'in:Projects ');
      saved = withSaved(saved, '#work');
      saved = withSaved(saved, ' #work ');
      expect(queries(saved), ['in:Projects', '#work']);
    });

    test('is saved asks the trimmed text', () {
      final saved = withSaved(const [], 'budget');
      expect(isSaved(saved, ' budget '), isTrue);
      expect(isSaved(saved, 'budgets'), isFalse);
    });

    test('one is taken out', () {
      final saved = withSaved(withSaved(const [], 'a b'), 'c d');
      expect(queries(withoutSaved(saved, 'a b')), ['c d']);
    });

    test('a name is given, and cleared by an empty one', () {
      var saved = withSaved(const [], 'budget');
      saved = renamedSaved(saved, 'budget', '  Money ');
      expect(saved.single.name, 'Money');
      expect(saved.single.label, 'Money');
      saved = renamedSaved(saved, 'budget', '');
      expect(saved.single.label, 'budget');
    });

    test('a pinned one is first, the rest keep their order', () {
      var saved = const <SavedSearch>[];
      for (final text in ['a b', 'c d', 'e f', 'g h']) {
        saved = withSaved(saved, text);
      }
      expect(queries(savedFirst(saved, 'e f')), ['e f', 'a b', 'c d', 'g h']);
      // Already first, or not there: the list is as it was.
      expect(savedFirst(saved, 'a b'), saved);
      expect(savedFirst(saved, 'x y'), saved);
    });
  });

  group('the settings file', () {
    test('an entry is its query, its name and what it does not know', () {
      final search = SavedSearch.fromJson({
        'query': 'in:Projects #work',
        'name': 'Work',
        'colour': 'red',
        'pinned': {'at': 3},
      })!;
      expect(search.query, 'in:Projects #work');
      expect(search.name, 'Work');
      expect(search.toJson(), {
        'query': 'in:Projects #work',
        'name': 'Work',
        'colour': 'red',
        'pinned': {'at': 3},
      });
    });

    test('renaming keeps the keys it does not know', () {
      final search = SavedSearch.fromJson({'query': 'a b', 'future': 1})!;
      expect(search.named('A').toJson(), {
        'query': 'a b',
        'name': 'A',
        'future': 1,
      });
    });

    test('a bare string is a query; what is not one is dropped', () {
      final saved = savedSearchesFrom([
        'plain words',
        {'query': 'x y'},
        {'query': ''},
        {'name': 'no query'},
        7,
        null,
        {'query': 'x y', 'name': 'a second one'},
        '   ',
      ]);
      expect([for (final s in saved) s.query], ['plain words', 'x y']);
      expect(saved.last.name, isEmpty);
    });

    test('anything but a list is no searches', () {
      expect(savedSearchesFrom(null), isEmpty);
      expect(savedSearchesFrom({'query': 'a'}), isEmpty);
      expect(savedSearchesFrom('a'), isEmpty);
    });

    test('a nameless search writes no name', () {
      expect(const SavedSearch('a b').toJson(), {'query': 'a b'});
    });

    test('two with the same content are equal', () {
      expect(
        const SavedSearch('a', name: 'n'),
        SavedSearch.fromJson({'query': 'a', 'name': 'n'}),
      );
      expect(
        const SavedSearch('a'),
        isNot(SavedSearch.fromJson({'query': 'a', 'x': 1})),
      );
    });
  });
}
