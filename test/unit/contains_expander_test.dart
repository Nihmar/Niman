// A Contains piece turned into the FTS5 sub-expression of the terms that
// hold it (#1504), or into the reason the notes have to be read instead.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/vocab/contains_expander.dart';
import 'package:niman/src/search/vocab/contains_expression.dart';
import 'package:niman/src/search/vocab/contains_piece.dart';
import 'package:niman/src/search/vocab/contains_plan.dart';
import 'package:niman/src/search/vocab/inline_vocabulary.dart';
import 'package:niman/src/search/vocab/isolate_vocabulary.dart';
import 'package:niman/src/search/vocab/vocabulary_job.dart';
import 'package:niman/src/search/vocab/vocabulary_request.dart';
import 'package:niman/src/search/vocab/vocabulary_runner.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'vocab_fixture_support.dart';

/// Counts the walks of the vocabulary that reach the index.
final class _Counting implements VocabularyRunner {
  new(this._inner);

  final VocabularyRunner _inner;
  int walks = 0;

  @override
  VocabularyJob<T> start<T>(VocabularyRequest<T> request) {
    walks++;
    return _inner.start(request);
  }
}

void main() {
  group('a piece as typed', () {
    ContainsFallbackReason? declined(String piece) =>
        ContainsPiece.parse(piece).declined;

    test('is folded, and cut at its spaces', () {
      expect(ContainsPiece.parse('ELL').words, ['ell']);
      expect(ContainsPiece.parse('Perché').words, ['perche']);
      expect(ContainsPiece.parse('lo wor').words, ['lo', 'wor']);
      expect(ContainsPiece.parse('a bc de fg').words, ['a', 'bc', 'de', 'fg']);
      expect(ContainsPiece.parse('日本語').words, ['日本語']);
    });

    test('a character the index does not keep is read from the notes', () {
      for (final piece in ['C++', 'a.b', 'a_b', 'a-b', "l'a", 'a\tb', 'a\nb']) {
        expect(
          declined(piece),
          ContainsFallbackReason.punctuation,
          reason: piece,
        );
      }
      expect(declined('a b'), ContainsFallbackReason.punctuation);
    });

    test('a space at an end, or two together, is read from the notes', () {
      expect(declined(' ell'), ContainsFallbackReason.spacing);
      expect(declined('ell '), ContainsFallbackReason.spacing);
      expect(declined('lo  wor'), ContainsFallbackReason.spacing);
    });

    test('nothing to look for is nothing', () {
      expect(declined(''), ContainsFallbackReason.empty);
      expect(declined('   '), ContainsFallbackReason.empty);
      // A lone combining accent is dropped by the fold.
      expect(declined('́'), ContainsFallbackReason.empty);
    });

    test('too many words, or a last word of a letter, are read as well', () {
      expect(declined('a bc de fg hi'), ContainsFallbackReason.tooManyWords);
      expect(declined('lo w'), ContainsFallbackReason.shortPrefix);
      expect(declined('l wo'), isNull);
    });
  });

  group('over a library', () {
    late VocabFixture lib;
    late sqlite.Database read;
    late _Counting runner;
    var clock = DateTime(2026);

    ContainsExpander expander({
      int maxTerms = defaultMaxTerms,
      ContainsColumns columns = ContainsColumns.body,
    }) => ContainsExpander(
      runner,
      maxTerms: maxTerms,
      columns: columns,
      now: () => clock,
    );

    setUp(() async {
      clock = DateTime(2026);
      lib = await VocabFixture.open();
      addTearDown(lib.close);
      await lib.addNote('a.md', 'hello world, a cellula in the bello');
      await lib.addNote('b.md', 'Hello Wörld');
      read = lib.openRead();
      addTearDown(read.close);
      runner = _Counting(InlineVocabulary(read));
    });

    Future<ContainsPlan> plan(ContainsExpander e, String piece) =>
        e.expand(piece).plan;

    test('a piece is the terms that hold it, quoted and OR-ed', () async {
      final answer = await plan(expander(), 'ELL') as ContainsExpansion;

      expect(answer.expression, 'body : ("bello" OR "cellula" OR "hello")');
      expect(answer.termCount, 3);
      expect(answer.exact, isTrue);
      expect(await lib.matching(answer.expression!), {'a.md', 'b.md'});
    });

    test('one term is one quoted term', () async {
      final answer = await plan(expander(), 'cellu') as ContainsExpansion;

      expect(answer.expression, 'body : "cellula"');
    });

    test('a piece no term holds finds no note', () async {
      final answer = await plan(expander(), 'zzz') as ContainsExpansion;

      expect(answer.isEmpty, isTrue);
      expect(answer.termCount, 0);
    });

    test('a piece is folded as the index folds it', () async {
      final answer = await plan(expander(), 'WORL') as ContainsExpansion;

      // `Wörld` is the term `world`.
      expect(answer.expression, 'body : "world"');
    });

    test('a piece across words is a phrase: a suffix, then a prefix', () async {
      final answer = await plan(expander(), 'lo wor') as ContainsExpansion;

      expect(answer.expression, 'body : ("bello wor" * OR "hello wor" *)');
      expect(answer.exact, isFalse);
      expect(await lib.matching(answer.expression!), {'a.md', 'b.md'});
    });

    test('the words between stand whole', () async {
      final answer = await plan(expander(), 'lo world, a') as ContainsFallback;
      expect(answer.reason, ContainsFallbackReason.punctuation);

      final three = await plan(expander(), 'lo wor ld') as ContainsExpansion;
      expect(three.expression, 'body : ("bello wor ld" * OR "hello wor ld" *)');
    });

    test(
      'a piece held by more terms than the cap is read from the notes',
      () async {
        final answer = await plan(expander(maxTerms: 2), 'ell');

        expect(answer, isA<ContainsFallback>());
        expect(
          (answer as ContainsFallback).reason,
          ContainsFallbackReason.tooManyTerms,
        );
        // At the cap it is still a sub-expression.
        expect(
          await plan(expander(maxTerms: 3), 'ell'),
          isA<ContainsExpansion>(),
        );
      },
    );

    test('the title too, when it is asked for', () async {
      final answer = await plan(
        expander(columns: ContainsColumns.all),
        'cellu',
      ) as ContainsExpansion;

      expect(answer.expression, '"cellula"');
    });

    test('a piece typed on from the last is answered from its terms', () async {
      final e = expander();
      await plan(e, 'ell');
      expect(runner.walks, 1);

      final longer = await plan(e, 'ello') as ContainsExpansion;
      expect(longer.expression, 'body : ("bello" OR "hello")');
      expect(runner.walks, 1, reason: 'no new walk of the vocabulary');

      // Another piece is a walk of its own.
      await plan(e, 'cell');
      expect(runner.walks, 2);
    });

    test("a phrase's first word is kept the same way", () async {
      final e = expander();
      await plan(e, 'lo wor');
      await plan(e, 'lo worl');
      await plan(e, 'o wo');
      expect(runner.walks, 2, reason: '`o` ends more terms than `lo`');
    });

    test(
      'the kept terms go after a while, or when the index changes',
      () async {
        final e = expander();
        await plan(e, 'ell');
        clock = clock.add(termsKept + const Duration(seconds: 1));
        await plan(e, 'ello');
        expect(runner.walks, 2);

        e.invalidate();
        await plan(e, 'ellu');
        expect(runner.walks, 3);
      },
    );

    test('a note written since is found once the terms are dropped', () async {
      final e = expander();
      await plan(e, 'ell');
      await lib.addNote('c.md', 'a jello');

      final stale = await plan(e, 'ello') as ContainsExpansion;
      expect(stale.expression, isNot(contains('jello')));
      e.invalidate();
      final fresh = await plan(e, 'ello') as ContainsExpansion;
      expect(fresh.expression, contains('jello'));
    });

    test(
      'a cancelled lookup says so: not a piece to read the notes for',
      () async {
        final lookup = ContainsExpander(
          IsolateVocabulary(lib.indexFile.path),
        ).expand('ell')..cancel();

        final answer = await lookup.plan as ContainsFallback;

        expect(answer.reason, ContainsFallbackReason.cancelled);
      },
    );

    test('a vocabulary that cannot be read is read from the notes', () async {
      final bare = sqlite.sqlite3.openInMemory();
      addTearDown(bare.close);

      final answer = await plan(
        ContainsExpander(InlineVocabulary(bare)),
        'ell',
      ) as ContainsFallback;

      expect(answer.reason, ContainsFallbackReason.unavailable);
    });

    test(
      'a piece declined for what it holds never reaches the index',
      () async {
        final answer = await plan(expander(), 'c++') as ContainsFallback;

        expect(answer.reason, ContainsFallbackReason.punctuation);
        expect(runner.walks, 0);
      },
    );
  });
}
