// Contains answered from the index's terms, wired into the search source
// (#1504): the expansion is the word part of one ranked statement with the
// filters and exclusions; what the vocabulary cannot answer reads the notes;
// a lookup that was dropped reads nothing; the terms and folders kept follow
// the index's changes.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/query/folder_index.dart';
import 'package:niman/src/search/query/query_compiler.dart';
import 'package:niman/src/search/query/query_needles.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/vocab/inline_vocabulary.dart';
import 'package:niman/src/search/vocab/vocabulary_cancelled.dart';
import 'package:niman/src/search/vocab/vocabulary_job.dart';
import 'package:niman/src/search/vocab/vocabulary_request.dart';
import 'package:niman/src/search/vocab/vocabulary_runner.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'vocab_fixture_support.dart';

/// A runner whose questions stay open until they are cancelled.
final class _HangingRunner implements VocabularyRunner {
  int asked = 0;
  int cancelled = 0;

  @override
  VocabularyJob<T> start<T>(VocabularyRequest<T> request) {
    asked++;
    final answer = Completer<T>();
    unawaited(answer.future.then<void>((_) {}, onError: (_) {}));
    return VocabularyJob<T>(
      answer.future,
      onCancel: () {
        cancelled++;
        answer.completeError(const VocabularyCancelled());
      },
    );
  }
}

/// A runner that cannot be started.
final class _BrokenRunner implements VocabularyRunner {
  @override
  VocabularyJob<T> start<T>(VocabularyRequest<T> request) =>
      throw StateError('no vocabulary');
}

void main() {
  late VocabFixture lib;
  late sqlite.Database read;
  late StreamController<void> changes;
  late SearchRepo search;

  setUp(() async {
    lib = await VocabFixture.open();
    addTearDown(lib.close);
    read = lib.openRead();
    addTearDown(read.close);
    changes = StreamController<void>.broadcast();
    addTearDown(changes.close);
    search = SearchRepo(
      lib.db,
      root: lib.root.path,
      vocabulary: InlineVocabulary(read),
      changes: changes.stream,
    );
    addTearDown(search.close);
    Directory(p.join(lib.root.path, 'docs')).createSync();
    await lib.db.customStatement(
      'INSERT INTO notes (path, parent, name, name_key, is_dir, size, '
      'modified, created) VALUES (?1, 0, ?2, ?2, 1, 0, 0, 0)',
      ['docs', 'docs'],
    );
    await lib.addNote('docs/a.md', 'a hello there, and jello too');
    await lib.addNote('docs/b.md', 'hello hello hello hello', title: 'Hello');
    await lib.addNote('c.md', 'hello from the root, and zebra');
    await lib.addNote('d.md', 'nothing of the kind');
  });

  Future<List<ContainsProgress>> run(String piece, {String within = ''}) =>
      search
          .searchContainsStream(
            piece,
            id: search.begin(),
            within: within.isEmpty ? null : parseQuery(within),
          )
          .toList();

  test('the index answers: no note is read', () async {
    // The files are gone: only the index can say where `ell` is.
    for (final entity in lib.root.listSync(recursive: true)) {
      if (entity is File) entity.deleteSync();
    }
    final events = await run('ell');
    expect(events.first.looking, isTrue);
    final last = events.last;
    expect(last.done, isTrue);
    expect(
      last.hits.map((hit) => hit.path),
      unorderedEquals(['docs/a.md', 'docs/b.md', 'c.md']),
    );
    expect(last.hits.map((hit) => hit.snippet), everyElement(isEmpty));
    expect(events.where((e) => !e.looking && !e.done), isEmpty);
  });

  test('its filters and exclusions are in the same statement', () async {
    expect(
      (await run('ell', within: 'in:docs')).last.hits.map((h) => h.path),
      unorderedEquals(['docs/a.md', 'docs/b.md']),
    );
    expect(
      (await run('ell', within: '-zebra')).last.hits.map((h) => h.path),
      unorderedEquals(['docs/a.md', 'docs/b.md']),
    );
    expect(
      (await run('ell', within: 'in:docs -jello')).last.hits.map((h) => h.path),
      ['docs/b.md'],
    );
  });

  test('a piece no term holds names no note, and reads none', () async {
    final events = await run('qqqq');
    expect(events.last.done, isTrue);
    expect(events.last.hits, isEmpty);
  });

  test('what the vocabulary cannot answer reads the notes', () async {
    await lib.addNote('code.md', 'int main() { return a++b; }');
    final events = await run('a++b');
    // `+` is not a character the index keeps: the notes are read, and their
    // progress is the scan's own.
    expect(events.first.looking, isTrue);
    expect(events.any((e) => !e.looking && !e.done), isTrue);
    expect(events.last.done, isTrue);
    expect(events.last.hits.map((hit) => hit.path), ['code.md']);
    expect(events.last.hits.single.snippet, contains('<mark>a++b</mark>'));
  });

  test('a lookup that was dropped does not start the disk scan', () async {
    final hanging = _HangingRunner();
    final repo = SearchRepo(lib.db, root: lib.root.path, vocabulary: hanging);
    addTearDown(repo.close);
    final events = <ContainsProgress>[];
    final done = repo
        .searchContainsStream('ell', id: repo.begin())
        .forEach(events.add);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(hanging.asked, 1);
    // A new query: the lookup is dropped, and the notes are not read for it.
    repo.begin();
    await done;
    expect(hanging.cancelled, 1);
    expect(events, hasLength(1));
    expect(events.single.looking, isTrue);
  });

  test('Stop, which is a new begin, drops it the same way', () async {
    final hanging = _HangingRunner();
    final repo = SearchRepo(lib.db, root: lib.root.path, vocabulary: hanging);
    addTearDown(repo.close);
    final events = <ContainsProgress>[];
    final done = repo
        .searchContainsStream('ell', id: repo.begin())
        .forEach(events.add);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    repo.begin();
    await done;
    expect(events.where((e) => e.done), isEmpty);
    expect(events.where((e) => !e.looking), isEmpty);
  });

  test('without a vocabulary the notes are read, as before', () async {
    final plain = SearchRepo(lib.db, root: lib.root.path);
    final events = await plain
        .searchContainsStream('ell', id: plain.begin())
        .toList();
    expect(events.where((e) => e.looking), isEmpty);
    expect(events.last.hits.map((h) => h.path), [
      'c.md',
      'docs/a.md',
      'docs/b.md',
    ]);
    expect(events.last.hits.first.snippet, contains('<mark>'));
  });

  test('the terms kept are dropped when the index changes', () async {
    expect((await run('ell')).last.hits, hasLength(3));
    await lib.addNote('e.md', 'a yellow cab');
    // `ello` holds `ell`: it is answered from the terms of the piece before,
    // which do not have `yellow` yet.
    expect((await run('ello')).last.hits, hasLength(3));
    changes.add(null);
    await Future<void>.delayed(Duration.zero);
    expect((await run('ello')).last.hits.map((h) => h.path), contains('e.md'));
  });

  test('the folders are read once, until the index changes', () async {
    final folders = FolderIndex(lib.db, cached: true);
    final query = parseQuery('in:DOCS in:Later');
    expect(await folders.resolve(query), {
      'DOCS': ['docs'],
      'Later': <String>[],
    });
    await lib.db.customStatement(
      'INSERT INTO notes (path, parent, name, name_key, is_dir, size, '
      'modified, created) VALUES (?1, 0, ?2, ?2, 1, 0, 0, 0)',
      ['later', 'later'],
    );
    expect((await folders.resolve(query))['Later'], isEmpty);
    folders.invalidate();
    expect((await folders.resolve(query))['Later'], ['later']);
    // Uncached, the library is read each time.
    expect(
      (await FolderIndex(lib.db).resolve(parseQuery('in:later')))['later'],
      ['later'],
    );
  });

  test('a search with in: sees a folder that came after the first', () async {
    expect(
      await search.search(parseQuery('hello in:newdir'), id: search.begin()),
      isEmpty,
    );
    await lib.db.customStatement(
      'INSERT INTO notes (path, parent, name, name_key, is_dir, size, '
      'modified, created) VALUES (?1, 0, ?2, ?2, 1, 0, 0, 0)',
      ['newdir', 'newdir'],
    );
    Directory(p.join(lib.root.path, 'newdir')).createSync();
    await lib.addNote('newdir/n.md', 'hello in the new folder');
    changes.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(
      (await search.search(
        parseQuery('hello in:newdir'),
        id: search.begin(),
      )).map((h) => h.path),
      ['newdir/n.md'],
    );
  });

  group(
    'a word search that found nothing, looked for inside words (#1504)',
    () {
      Future<List<ContainsProgress>> inside(String text, {SearchRepo? repo}) {
        final source = repo ?? search;
        return source
            .searchInsideWords(parseQuery(text), id: source.begin())
            .toList();
      }

      test('each word is its own piece, all of them in one note', () async {
        // `ell` is in the three notes, `oo` in `too` and `root`: and not next
        // to each other, as one piece across words would need.
        final events = await inside('ell oo');
        expect(events.first.looking, isTrue);
        expect(events.last.done, isTrue);
        expect(events.last.needsScan, isFalse);
        expect(
          events.last.hits.map((h) => h.path),
          unorderedEquals(['docs/a.md', 'c.md']),
        );
      });

      test('with the exclusions and the filters of the query', () async {
        expect((await inside('ell oo -zebra')).last.hits.map((h) => h.path), [
          'docs/a.md',
        ]);
        expect((await inside('ell oo in:docs')).last.hits.map((h) => h.path), [
          'docs/a.md',
        ]);
      });

      test('a word no term holds names no note, and offers no scan', () async {
        final last = (await inside('ell qqqq')).last;
        expect(last.done, isTrue);
        expect(last.hits, isEmpty);
        expect(last.needsScan, isFalse);
      });

      test('a word inside too many terms is looked for as typed', () async {
        await lib.addNote(
          'many.md',
          [for (var i = 0; i < 600; i++) 'x${i}di'].join(' '),
        );
        await lib.addNote('cake.md', 'torta di ricotta');
        await lib.addNote('cheese.md', 'solo ricotta');
        final events = await inside('di icott');
        expect(events.last.hits.map((h) => h.path), ['cake.md']);
        // On its own, or with no note found, the index has not answered.
        expect((await inside('di')).last.needsScan, isTrue);
        expect((await inside('di ebr')).last.needsScan, isTrue);
      });

      test(
        'where the index cannot answer it reads nothing and says so',
        () async {
          // The files are gone: a scan would have nothing to say either.
          await lib.addNote('code.md', 'a++b');
          for (final word in ['a++b', 'ell a++b']) {
            final events = await inside(word);
            expect(events, hasLength(2), reason: word);
            expect(events.first.looking, isTrue);
            expect(events.last.needsScan, isTrue, reason: word);
            expect(events.last.done, isTrue);
            expect(events.last.hits, isEmpty);
          }
        },
      );

      test(
        'without a vocabulary, or when it cannot be read, likewise',
        () async {
          final plain = SearchRepo(lib.db, root: lib.root.path);
          expect((await inside('ell', repo: plain)).last.needsScan, isTrue);
          final broken = SearchRepo(
            lib.db,
            root: lib.root.path,
            vocabulary: _BrokenRunner(),
          );
          addTearDown(broken.close);
          final events = await inside('ell', repo: broken);
          expect(events.map((e) => e.needsScan), [false, true]);
        },
      );

      test('a lookup dropped by a new query ends it with nothing', () async {
        final hanging = _HangingRunner();
        final repo = SearchRepo(
          lib.db,
          root: lib.root.path,
          vocabulary: hanging,
        );
        addTearDown(repo.close);
        final events = <ContainsProgress>[];
        final done = repo
            .searchInsideWords(parseQuery('ell'), id: repo.begin())
            .forEach(events.add);
        await Future<void>.delayed(const Duration(milliseconds: 50));
        repo.begin();
        await done;
        expect(hanging.cancelled, 1);
        expect(events, hasLength(1));
        expect(events.single.looking, isTrue);
      });
    },
  );

  group('what the rows mark', () {
    test('a piece across words, whatever stands between them', () async {
      // The index finds `lo wor` through a comma and a line break, and so
      // does the passage; a `lo` or a `wor` on its own is not a match.
      await lib.addNote('across.md', 'a low lo, word: hello,\nworld now');
      final hit = (await run('lo wor')).last.hits
          .singleWhere((h) => h.path == 'across.md');
      final found = await search.passages(hit, containsNeedlesOf('lo wor'));
      expect(found?.best, contains('<mark>'));
      expect(found?.count, 2);
      expect(containsNeedlesOf('  ').isEmpty, isTrue);
    });

    test('in a retry, each word on its own', () {
      expect(
        insideWordsNeedlesOf(parseQuery('ell oo -zebra in:docs'))
            .map((n) => (n.text, n.mode)),
        [('ell', PassageMode.contains), ('oo', PassageMode.contains)],
      );
    });
  });

  group('suggestions for a word that found little (#1503)', () {
    setUp(() async {
      await lib.addNote('r.md', 'please receive the parcel');
    });

    test(
      'the nearest term of the notes, for a word they do not hold',
      () async {
        expect((await search.suggest('recieve')).map((s) => s.term), [
          'receive',
        ]);
        // The word still being typed is held by the term it starts.
        expect(await search.suggest('recei', prefix: true), isEmpty);
        // A word the notes hold is not corrected.
        expect(await search.suggest('parcel'), isEmpty);
      },
    );

    test('without a vocabulary there is none', () async {
      final plain = SearchRepo(lib.db, root: lib.root.path);
      expect(await plain.suggest('recieve'), isEmpty);
    });

    test('a new query drops the questions on', () async {
      final hanging = _HangingRunner();
      final repo = SearchRepo(lib.db, root: lib.root.path, vocabulary: hanging);
      addTearDown(repo.close);
      final asked = repo.suggest('recieve');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(hanging.asked, 1);
      repo.begin();
      expect(await asked, isEmpty);
      expect(hanging.cancelled, 1);
    });
  });

  group('the compiler takes an expression for the words', () {
    test('it is the match, with what the query leaves out', () {
      const expression = 'body : ("hello" OR "jello")';
      expect(
        compileQuery(parseQuery('in:docs'), wordsExpression: expression).match,
        expression,
      );
      expect(
        compileQuery(
          parseQuery('-zebra #x'),
          wordsExpression: expression,
        ).match,
        '($expression) NOT ("zebra")',
      );
    });

    test('a short prefix of its own words does not cut it', () {
      final query = parseQuery('he');
      expect(compileQuery(query).endsInShortPrefix, isTrue);
      expect(
        compileQuery(
          query.withoutWords,
          wordsExpression: 'body : ("hello")',
        ).endsInShortPrefix,
        isFalse,
      );
    });
  });
}
