// A word search finds the other forms of its words (#1508): a note that holds
// `case` is found by `casa`, after the notes that hold `casa` itself; every
// word of a query needs the note to hold it or one of its forms; a phrase and
// an exclusion stay exact.
import 'dart:io';

import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/search/query/query_needles.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/replace.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

final class _Statements extends QueryInterceptor {
  final selects = <String>[];

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    selects.add(statement);
    return executor.runSelect(statement, args);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory root;
  late IndexDatabase db;
  late Indexer indexer;
  late SearchRepo search;
  late _Statements statements;

  setUp(() async {
    root = Directory.systemTemp.createTempSync('niman_search_stems_');
    statements = _Statements();
    db = IndexDatabase(NativeDatabase.memory().interceptWith(statements));
    indexer = Indexer(db);
    await indexer.setStemLanguages({StemLanguage.italian});
    search = SearchRepo(
      db,
      root: root.path,
      stemLanguages: () => indexer.stemLanguages,
    );
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  Future<void> library(Map<String, String> notes) async {
    for (final MapEntry(:key, :value) in notes.entries) {
      final file = File(p.join(root.path, key));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(value);
    }
    await indexer.fullScan(root.path);
  }

  Future<List<String>> found(
    String text, {
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
  }) async => [
    for (final hit in await search.search(
      parseQuery(text),
      id: null,
      limit: limit,
      order: order,
    ))
      hit.path,
  ];

  group('the forms of a word', () {
    test(
      'a note with another form is found, after the one with the word',
      () async {
        await library({
          'forms.md': 'dieci case in fila\n',
          'exact.md': 'la mia casa\n',
          'none.md': 'un giardino\n',
        });
        expect(await found('casa'), ['exact.md', 'forms.md']);
      },
    );

    test('exact first, whatever the column the other form is in', () async {
      await library({
        'a.md': '---\ntitle: Case\n---\ntesto lontano\n',
        'b.md': 'in fondo una casa ' * 3,
      });
      // The word in a body comes before another form in a title.
      expect(await found('casa'), ['b.md', 'a.md']);
    });

    test('the stem itself as a word is found too', () async {
      await library({'a.md': 'cas è un prefisso\n', 'b.md': 'altro\n'});
      expect(await found('casa'), ['a.md']);
    });

    test('every word needs the note to hold it or a form of it', () async {
      await library({
        'both.md': 'i gatti dormono in casa\n',
        'exact.md': 'il gatto in casa\n',
        'onlycat.md': 'i gatti dormono\n',
        'onlyhouse.md': 'una casa grande\n',
        'forms.md': 'i gatti nelle case\n',
      });
      expect((await found('gatto casa')).toSet(), {
        'both.md',
        'exact.md',
        'forms.md',
      });
      expect((await found('gatto casa')).first, 'exact.md');
    });

    test('a word and a form in two tables of one note meet', () async {
      // `gatto` as written, `casa` only as `case`: neither table alone holds
      // both words.
      await library({'a.md': 'un gatto nelle case\n'});
      expect(await found('gatto casa'), ['a.md']);
    });

    test('a quoted phrase is exact', () async {
      await library({
        'phrase.md': 'il gatto nero dorme\n',
        'forms.md': 'i gatti neri dormono\n',
      });
      expect(await found('"gatto nero"'), ['phrase.md']);
    });

    test('an exclusion is exact', () async {
      await library({
        'plain.md': 'il gatto dorme\n',
        'forms.md': 'i gatti dormono\n',
        'other.md': 'il cane abbaia\n',
      });
      // `-gatto` leaves out the notes that hold the word as written.
      expect(await found('dorm -gatto'), ['forms.md']);
      // A word searched finds the forms; the exclusion keeps the exact notes
      // out of them as well.
      expect(await found('gatto -gatti'), ['plain.md']);
    });

    test('the word being typed keeps its prefix', () async {
      await library({
        'prefix.md': 'una casetta di legno\n',
        'forms.md': 'le case\n',
        'none.md': 'un ponte\n',
      });
      expect((await found('cas')).toSet(), {'prefix.md', 'forms.md'});
      // A finished word is not a prefix: `cas` as a whole word is no `casetta`.
      expect(await found('cas ponte'), isEmpty);
    });

    test('alternatives and filters go with the forms', () async {
      await library({
        'a.md': '---\ntags: [x]\n---\ni gatti\n',
        'b.md': 'le case\n',
        'sub/c.md': 'i gatti e le case\n',
      });
      expect((await found('gatto OR casa')).toSet(), {
        'a.md',
        'b.md',
        'sub/c.md',
      });
      expect(await found('gatto #x'), ['a.md']);
      expect(await found('gatto in:sub'), ['sub/c.md']);
      expect(await found('gatto casa in:sub'), ['sub/c.md']);
    });

    test(
      'by date and by name every match counts, the forms among them',
      () async {
        await library({
          'a.md': 'la casa\n',
          'b.md': 'le case\n',
          'c.md': 'una casetta\n',
        });
        for (final order in [SearchOrder.modified, SearchOrder.name]) {
          expect((await found('casa', order: order)).toSet(), {
            'a.md',
            'b.md',
          }, reason: order.name);
        }
        expect(await found('casa', order: SearchOrder.name), ['a.md', 'b.md']);
      },
    );

    test('a note that names its language is found by its own stems', () async {
      await library({
        'en.md': '---\nlang: en\n---\nthe cats were running\n',
        'it.md': 'i gatti correvano\n',
      });
      expect(await found('cat'), ['en.md']);
      expect(await found('running'), ['en.md']);
      expect(await found('correre'), ['it.md']);
      // The notes' languages count even where the library has none for them.
      expect(await found('gatto'), ['it.md']);
    });

    test('with no language there are no forms', () async {
      final plain = SearchRepo(db, root: root.path);
      await library({'a.md': 'le case\n'});
      expect(await plain.search(parseQuery('casa'), id: null), isEmpty);
      expect(await found('casa'), ['a.md']);
    });
  });

  group('the order of the statements', () {
    test('the stems are asked only when the exact words fall short of the '
        'limit', () async {
      await library({
        'a.md': 'casa uno\n',
        'b.md': 'casa due\n',
        'c.md': 'le case\n',
      });
      statements.selects.clear();
      expect(await found('casa', limit: 2), ['a.md', 'b.md'].toList()..sort());
      expect(
        statements.selects.where((s) => s.contains('stems_fts')),
        isEmpty,
        reason: 'two exact notes fill a limit of two',
      );
      statements.selects.clear();
      expect(await found('casa', limit: 3), hasLength(3));
      expect(
        statements.selects.where((s) => s.contains('stems_fts')),
        hasLength(1),
      );
    });

    test('the notes the exact statement gave are not asked again', () async {
      await library({'a.md': 'casa\n', 'b.md': 'case\n'});
      final hits = await found('casa');
      expect(hits, ['a.md', 'b.md']);
      expect(hits.toSet(), hasLength(2));
    });
  });

  group('the passages mark the form found', () {
    Future<PassageSet?> passages(String word, String path) async {
      final hit = (await search.search(
        parseQuery(word),
        id: null,
      )).firstWhere((hit) => hit.path == path);
      return await search.passages(hit, passageNeedlesOf(parseQuery(word)));
    }

    test('a note found by another form shows it, marked and counted', () async {
      await library({
        'a.md': 'Le case del paese, una grande casa e le case.\n',
      });
      final set = await passages('casa', 'a.md');
      expect(set!.best, contains('<mark>case</mark>'));
      expect(set.best, contains('<mark>casa</mark>'));
      expect(set.count, 3);
      expect(set.forms, ['case', 'casa']);
    });

    test('a note with only another form is found at that form', () async {
      await library({'a.md': 'Dieci case in fila.\n'});
      final set = await passages('casa', 'a.md');
      expect(set!.count, 1);
      expect(set.forms, ['case']);
      expect(set.best, contains('<mark>case</mark>'));
    });

    test('a word is another form in the language of its note', () async {
      await library({
        'en.md': '---\nlang: en\n---\nthe case, the cases, a casa\n',
        'it.md': 'the case, the cases, a casa\n',
        'cats.md': '---\nlang: en\n---\ncats and a cat\n',
      });
      // Stemmed in English `case` and `cases` are not forms of `casa`, in
      // Italian `case` is.
      final english = await passages('casa', 'en.md');
      expect(english!.count, 1);
      expect(english.forms, ['casa']);
      final italian = await passages('casa', 'it.md');
      expect(italian!.count, 2);
      expect(italian.forms, ['case', 'casa']);
      final cats = await passages('cat', 'cats.md');
      expect(cats!.count, 2);
      expect(cats.forms, ['cats', 'cat']);
    });

    test('a word that is one of the stems is marked, whatever its own stem '
        'is', () async {
      // The index asks the exact columns for `univers`, the Italian stem of
      // `universo`, and finds it in a note in French, where its own stem is
      // another: the passage marks it too.
      await library({'fr.md': '---\nlang: fr\n---\nl univers entier\n'});
      final set = await passages('universo', 'fr.md');
      expect(set!.count, 1);
      expect(set.forms, ['univers']);
      expect(set.best, contains('<mark>univers</mark>'));
    });

    test('a phrase has no other forms', () async {
      await library({'a.md': 'il gatto nero e i gatti neri\n'});
      final hit = (await search.search(
        parseQuery('"gatto nero"'),
        id: null,
      )).single;
      final set = await search.passages(
        hit,
        passageNeedlesOf(parseQuery('"gatto nero"')),
      );
      expect(set!.count, 1);
      expect(set.forms, isEmpty);
    });
  });

  group('replace stays exact', () {
    test(
      'a note found by a stem alone is neither previewed nor rewritten',
      () async {
        await library({'a.md': 'la casa\n', 'b.md': 'le case\n'});
        final replace = ReplaceRunner(db, root.path);
        final preview = await replace.previewMatches(
          'casa',
          caseSensitive: false,
        );
        expect(preview.map((n) => n.path), ['a.md']);
        final scoped = await replace.previewMatches(
          'casa',
          caseSensitive: false,
          scope: parseQuery('casa'),
        );
        expect(scoped.map((n) => n.path), ['a.md']);
        final report = await replace.replaceAll(
          term: 'casa',
          replacement: 'villa',
          caseSensitive: false,
          scope: parseQuery('casa'),
        );
        expect(report.notesChanged, 1);
        expect(File(p.join(root.path, 'b.md')).readAsStringSync(), 'le case\n');
        expect(
          File(p.join(root.path, 'a.md')).readAsStringSync(),
          'la villa\n',
        );
      },
    );
  });
}
