// "Did you mean…" from the index's vocabulary (#1503): the terms the notes
// hold that lie near a word that found little or nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/vocab/inline_vocabulary.dart';
import 'package:niman/src/search/vocab/isolate_vocabulary.dart';
import 'package:niman/src/search/vocab/vocabulary_cancelled.dart';
import 'package:niman/src/search/vocab/vocabulary_runner.dart';
import 'package:niman/src/search/vocab/word_suggester.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'vocab_fixture_support.dart';

void main() {
  late VocabFixture lib;
  late sqlite.Database read;
  late VocabularyRunner runner;

  setUp(() async {
    lib = await VocabFixture.open();
    addTearDown(lib.close);
    // `receive` in five notes, `receipt` in three, `recipe` in two,
    // `beleive` — a typo of the notes' own — in one.
    for (var i = 0; i < 5; i++) {
      await lib.addNote(
        'r$i.md',
        'please receive it${i < 3 ? ' with the receipt' : ''}'
            '${i < 2 ? ' and a recipe' : ''}',
      );
    }
    await lib.addNote('b.md', 'I beleive the believe house, telephone');
    await lib.addNote('c.md', 'the cat and a cart, the house');
    read = lib.openRead();
    addTearDown(read.close);
    runner = InlineVocabulary(read);
  });

  Future<List<String>> suggest(
    String word, {
    int limit = 5,
    int minDocs = 1,
  }) async => [
    for (final s in await WordSuggester(
      runner,
      limit: limit,
      minDocs: minDocs,
    ).suggest(word).result)
      s.term,
  ];

  test('a swap of two letters is one edit away', () async {
    final found = await WordSuggester(runner).suggest('recieve').result;

    expect(found.first.term, 'receive');
    expect(found.first.distance, 1);
    expect(found.first.docs, 5);
  });

  test('the nearest comes first, then the one most notes hold', () async {
    // `receipt` and `recipe` are each one edit from `recipt`; the first is
    // in three notes, the second in two.
    expect(await suggest('recipt'), ['receipt', 'recipe']);
    // `receipt` is one edit from `receit`, `receive` two: the nearest first,
    // though `receive` is in more notes.
    final found = await WordSuggester(runner).suggest('receit').result;
    expect([for (final s in found) s.term], ['receipt', 'receive']);
    expect([for (final s in found) s.distance], [1, 2]);
  });

  test('a short word is held to one edit, a longer one to two', () async {
    expect(WordSuggester.maxDistanceOf(2), 0);
    expect(WordSuggester.maxDistanceOf(3), 1);
    expect(WordSuggester.maxDistanceOf(5), 1);
    expect(WordSuggester.maxDistanceOf(6), 2);

    // Five letters, one edit: `house` for `hoose`, not for `hxyse`.
    expect(await suggest('hoose'), ['house']);
    expect(await suggest('hxyse'), isEmpty);
    // Eight letters, two edits: `telefone` is `telephone` with `ph` for `f`.
    expect(await suggest('telefone'), ['telephone']);
    // Three letters: `cat` is one from `cart`, and `ca` has no suggestion.
    expect(await suggest('cta'), ['cat']);
    expect(await suggest('cat'), ['cart']);
    expect(await suggest('ca'), isEmpty);
  });

  test('the word itself is not suggested to itself', () async {
    expect(await suggest('receive'), isNot(contains('receive')));
    expect(await suggest('believe'), ['beleive']);
  });

  test('it folds what was typed, as the index folds it', () async {
    expect(await suggest('RECIEVE'), contains('receive'));
    expect(await suggest('récieve'), contains('receive'));
  });

  test('a term held by few notes can be left out', () async {
    expect(await suggest('believe'), ['beleive']);
    expect(await suggest('believe', minDocs: 2), isEmpty);
    expect(await suggest('recipt', minDocs: 3), ['receipt']);
  });

  test('only so many are offered', () async {
    expect(await suggest('recipt', limit: 1), ['receipt']);
  });

  test('a first letter mistyped is not corrected', () async {
    expect(await suggest('xeceive'), isEmpty);
  });

  test(
    'what is not one word of letters and digits has no suggestion',
    () async {
      for (final typed in [
        '',
        'a',
        're cieve',
        'rec-ieve',
        'c++',
        'rec.ieve',
      ]) {
        expect(await suggest(typed), isEmpty, reason: typed);
      }
    },
  );

  test('a term no note holds any longer is not suggested', () async {
    for (var i = 0; i < 5; i++) {
      await lib.deleteNote('r$i.md');
    }

    expect(await suggest('recieve'), isEmpty);
  });

  test('a letter past the first plane counts as one letter', () async {
    // `a𝐜b` is three letters and four UTF-16 units: `ab`, two letters, is one
    // edit from it, and a window cut by units would be [3, 5] and miss it.
    await lib.addNote('m.md', 'ab a\u{1D41C}bd a\u{1D41C}');

    expect(await suggest('a\u{1D41C}b'), ['ab', 'a\u{1D41C}', 'a\u{1D41C}bd']);
  });

  test('an isolate of its own gives the same answer', () async {
    final onIsolate = IsolateVocabulary(lib.indexFile.path);
    final found = await WordSuggester(onIsolate).suggest('recipt').result;

    expect([for (final s in found) s.term], ['receipt', 'recipe']);
  });

  test('a cancelled question fails at once', () async {
    final job = WordSuggester(
      IsolateVocabulary(lib.indexFile.path),
    ).suggest('recieve')..cancel();

    await expectLater(job.result, throwsA(isA<VocabularyCancelled>()));
  });

  group('check: a word the notes hold has no suggestion', () {
    test('a term is not mistyped, however near another lies', () async {
      // `receive` is one edit from nothing here, but `cat` is one from `cart`.
      final cat = await WordSuggester(runner).check('cat').result;
      expect(cat.known, isTrue);
      expect(cat.suggestions, isEmpty);
      final typo = await WordSuggester(runner).check('recieve').result;
      expect(typo.known, isFalse);
      expect(typo.suggestions.first.term, 'receive');
    });

    test('a word still being typed is held by the term it starts', () async {
      final started = await WordSuggester(runner)
          .check('recei', prefix: true)
          .result;
      expect(started.known, isTrue);
      expect(started.suggestions, isEmpty);
      final whole = await WordSuggester(runner).check('recei').result;
      expect(whole.known, isFalse);
    });

    test('it folds the word, and asks nothing of a short or odd one', () async {
      expect((await WordSuggester(runner).check('CAT').result).known, isTrue);
      for (final typed in ['ca', 're cieve', 'c++']) {
        final check = await WordSuggester(runner).check(typed).result;
        expect(check.known, isFalse, reason: typed);
        expect(check.suggestions, isEmpty, reason: typed);
      }
    });
  });
}
