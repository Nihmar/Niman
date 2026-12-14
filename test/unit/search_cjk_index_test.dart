// Chinese, Japanese and Korean words in the index (#1509): a run of CJK
// characters is written as its bigrams, so a word inside a sentence is found,
// and every reader of the index — the search, its passages, Contains, the
// wikilink finder, the unlinked mentions, the replace and the exact-name rule
// — works on CJK names and text.
import 'dart:io';

import 'package:drift/drift.dart' show Variable, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/links/note_finder.dart';
import 'package:niman/src/links/unlinked_mention_reader.dart';
import 'package:niman/src/links/unlinked_mentions.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/query/query_matches.dart';
import 'package:niman/src/search/query/query_needles.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/replace.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/vocab/vocabulary_job.dart';
import 'package:niman/src/search/vocab/vocabulary_request.dart';
import 'package:niman/src/search/vocab/vocabulary_runner.dart';
import 'package:path/path.dart' as p;

/// A vocabulary no question reaches: CJK pieces are answered by the bigrams,
/// and a piece mixed with other characters by reading the notes.
final class _NoVocabulary implements VocabularyRunner {
  const new();

  @override
  VocabularyJob<T> start<T>(VocabularyRequest<T> request) =>
      throw StateError('a CJK piece asked the vocabulary');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory root;
  late IndexDatabase db;
  late Indexer indexer;
  late SearchRepo search;

  setUp(() {
    root = Directory.systemTemp.createTempSync('niman_cjk_');
    db = IndexDatabase(NativeDatabase.memory());
    indexer = Indexer(db);
    search = SearchRepo(db, root: root.path);
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  Future<void> library(Map<String, String> notes) async {
    for (final MapEntry(:key, :value) in notes.entries) {
      File(p.join(root.path, key))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(value);
    }
    await indexer.fullScan(root.path);
  }

  Future<List<String>> found(String text) async => [
    for (final hit in await search.search(parseQuery(text), id: null)) hit.path,
  ];

  final notes = <String, String>{
    'diary.md': '今日は天気がいいです。明日は雨の予報です。\n',
    'weather.md':
        '---\ntitle: 天気予報\naliases: [気象情報]\ntags: [天気]\n---\n'
        '# 今週の天気\n本文はここにあります。\n',
    'spaced.md': '今日は 天気 です\n',
    'latin.md': 'The iPhone手机 case is here\n',
    'hangul.md': '문장입니다 단어입니다\n',
    'single.md': '猫\n',
    'plain.md': 'nothing in it but latin words\n',
  };

  group('a word inside a sentence', () {
    test('two characters are found where they stand', () async {
      await library(notes);
      expect((await found('天気')).toSet(), {
        'diary.md',
        'weather.md',
        'spaced.md',
      });
      expect((await found('予報')).toSet(), {'diary.md', 'weather.md'});
    });

    test(
      'longer words are a phrase of their bigrams: in order, adjacent',
      () async {
        await library(notes);
        expect((await found('今日は天気')).toSet(), {'diary.md'});
        expect((await found('天気予報')).toSet(), {'weather.md'});
        // The characters of a word, not in its order or not together.
        expect(await found('気天'), isEmpty);
        expect(await found('天予'), isEmpty);
      },
    );

    test('one character is a word', () async {
      await library(notes);
      expect((await found('雨')).toSet(), {'diary.md'});
      expect((await found('猫')).toSet(), {'single.md'});
      // At the end of a run, where no bigram starts with it.
      expect((await found('報')).toSet(), {
        'weather.md',
        'diary.md',
      }, reason: 'in 予報');
      expect((await found('す')).toSet(), {
        'diary.md',
        'spaced.md',
        'weather.md',
      });
    });

    test(
      'Hangul and kana, a word inside what is written without a gap',
      () async {
        await library(notes);
        expect(await found('문장'), ['hangul.md']);
        expect(await found('입니다'), ['hangul.md']);
        expect(await found('ひ'), isEmpty);
      },
    );

    test('a word that mixes scripts asks both', () async {
      await library(notes);
      expect(await found('iPhone手机'), ['latin.md']);
      expect(await found('手机'), ['latin.md']);
      expect(await found('iPhone天気'), isEmpty);
    });

    test('a quoted phrase keeps its words next to each other', () async {
      await library(notes);
      expect(await found('"今日は 天気"'), ['spaced.md']);
      expect(await found('"iPhone 手机"'), ['latin.md']);
      expect(await found('"手机 case"'), ['latin.md']);
    });

    test('an exclusion and alternatives, filters and the Latin words go '
        'with them', () async {
      await library(notes);
      expect(await found('天気 -予報'), ['spaced.md']);
      expect((await found('猫 OR 雨')).toSet(), {'single.md', 'diary.md'});
      expect(await found('天気 #天気'), ['weather.md']);
      expect(await found('天気 case'), isEmpty);
    });

    test(
      'a word in the title weighs as a title, in an alias as an alias',
      () async {
        await library({
          for (var i = 0; i < 30; i++) 'f$i.md': 'ただの文章 $i\n',
          'body.md': '今週の天気 ${'x' * 5}\n',
          'title.md': '---\ntitle: 天気予報\n---\nただの文章\n',
          'alias.md': '---\naliases: [天気予報]\n---\nただの文章\n',
        });
        expect((await found('天気予報')).take(2), ['title.md', 'alias.md']);
        expect(await found('天気'), ['title.md', 'alias.md', 'body.md']);
      },
    );
  });

  group('the exact name goes first', () {
    test('a CJK file name, over notes that say it many times', () async {
      await library({
        '天気予報.md': '短い\n',
        'a.md': '天気予報 ${'天気予報 ' * 20}\n',
        'b.md': '---\ntitle: 天気予報について\n---\n天気予報\n',
      });
      expect((await found('天気予報')).first, '天気予報.md');
    });
  });

  group('the passages mark the word inside the sentence', () {
    test('two characters, counted', () async {
      await library(notes);
      final query = parseQuery('天気');
      final hit = (await search.search(
        query,
        id: null,
      )).firstWhere((hit) => hit.path == 'diary.md');
      final set = await search.passages(hit, passageNeedlesOf(query));
      expect(set!.best, contains('今日は<mark>天気</mark>がいいです'));
      expect(set.count, 1);
    });

    test('one character, and Hangul', () async {
      await library(notes);
      for (final (word, path, marked) in [
        ('雨', 'diary.md', '<mark>雨</mark>'),
        ('문장', 'hangul.md', '<mark>문장</mark>입니다'),
        ('手机', 'latin.md', 'iPhone<mark>手机</mark>'),
      ]) {
        final query = parseQuery(word);
        final hit = (await search.search(
          query,
          id: null,
        )).firstWhere((hit) => hit.path == path);
        final set = await search.passages(hit, passageNeedlesOf(query));
        expect(set!.best, contains(marked), reason: word);
      }
    });

    test('the parts of a mixed word are marked wherever each is', () async {
      final query = parseQuery('iPhone\u624b\u673a');
      final matches = queryMatchesOf(
        query,
        filters: false,
        contains: false,
        insideWords: false,
      );
      expect(matches.terms, ['iPhone', '\u624b\u673a']);
      expect(
        [for (final needle in matches.needles) (needle.text, needle.mode)],
        [('iPhone', PassageMode.word), ('\u624b\u673a', PassageMode.prefix)],
      );
      // A phrase is looked for as one.
      expect(
        passageNeedlesOf(parseQuery('"iPhone\u624b\u673a"')).single.text,
        'iPhone\u624b\u673a',
      );
    });

    test('a Latin word keeps its boundaries', () async {
      await library({'a.md': 'concatenate cat zz\n'});
      final query = parseQuery('cat zz');
      final hit = (await search.search(query, id: null)).single;
      final set = await search.passages(hit, passageNeedlesOf(query));
      expect(set!.best, contains('concatenate <mark>cat</mark>'));
      expect(set.count, 2);
    });
  });

  group('Contains', () {
    Future<Set<String>> contains(String piece, {bool indexed = true}) async {
      final repo = indexed
          ? SearchRepo(db, root: root.path, vocabulary: const _NoVocabulary())
          : SearchRepo(db, root: root.path);
      final hits = await repo.searchContains(piece, id: repo.begin());
      return {for (final hit in hits) hit.path};
    }

    test('a piece of one, two, three or more characters is answered by the '
        'bigrams, as the notes themselves answer it', () async {
      await library(notes);
      for (final piece in ['天', '天気', '今日は天気', '天気予報', '문장', '猫']) {
        final scan = await contains(piece, indexed: false);
        expect(scan, isNotEmpty, reason: piece);
        expect(await contains(piece), scan, reason: piece);
      }
    });

    test('a piece with anything else beside the run reads the notes', () async {
      await library(notes);
      for (final piece in ['e手机', '天気 予報', 'iPhone手', '手机 c']) {
        final scan = await contains(piece, indexed: false);
        expect(await contains(piece), scan, reason: piece);
      }
      expect(await contains('e手机'), {'latin.md'});
    });
  });

  group('the wikilink finder', () {
    test(
      'finds a title by a CJK word inside it, and by one character',
      () async {
        await library({
          'n1.md': '---\ntitle: 天気予報について\n---\n本文\n',
          'n2.md': '---\ntitle: Weather\n---\n本文\n',
        });
        final finder = NoteFinder(db);
        expect(await finder.paths('気予'), ['n1.md']);
        expect(await finder.paths('天気予報'), ['n1.md']);
        expect(await finder.paths('報'), ['n1.md']);
        expect(await finder.paths('天'), ['n1.md']);
        expect(await finder.paths('w'), isEmpty, reason: 'a lone Latin letter');
      },
    );

    test('and a name by its file name', () async {
      await library({'天気予報.md': '本文\n'});
      expect(await NoteFinder(db).paths('天気'), ['天気予報.md']);
    });
  });

  group('the unlinked mentions', () {
    Future<List<String?>> read(List<String> paths, List<String> names) async =>
        [
          for (final path in paths)
            firstUnlinkedContext(
              File(p.join(root.path, path)).readAsStringSync(),
              names,
            ),
        ];

    test('a CJK name is found inside a sentence, and in no link', () async {
      await library({
        '東京.md': '---\naliases: [とうきょう]\n---\n本文\n',
        'trip.md': '私は東京に行きます。\n',
        'linked.md': '私は[[東京]]に行きます。\n',
        'other.md': '大阪に行きます。\n',
        'kana.md': '今日はとうきょうです\n',
      });
      final reader = UnlinkedMentionReader(db, read: read);
      final mentions = await reader.unlinkedMentionsOf('東京.md');
      expect(
        {for (final item in mentions.items) item.path},
        {'trip.md', 'kana.md'},
      );
      expect(mentions.names, containsAll(['東京', 'とうきょう']));
    });

    test(
      'a Latin name keeps its boundaries and its three characters',
      () async {
        await library({
          'Cat.md': 'the note\n',
          'a.md': 'a cat sat\n',
          'b.md': 'concatenate\n',
        });
        final reader = UnlinkedMentionReader(db, read: read);
        final mentions = await reader.unlinkedMentionsOf('Cat.md');
        expect({for (final item in mentions.items) item.path}, {'a.md'});
      },
    );
  });

  group('the replace', () {
    test('the index names the notes that hold a CJK term, anywhere in a '
        'sentence', () async {
      await library(notes);
      final phrase = ftsPhraseOf('天気予報')!;
      final rows = await db
          .customSelect(
            'SELECT notes.path FROM notes_fts '
            'JOIN notes ON notes.id = notes_fts.rowid '
            'WHERE notes_fts MATCH ?1',
            variables: [Variable<String>(phrase)],
          )
          .get();
      expect(
        {for (final row in rows) row.read<String>('path')},
        {'weather.md'},
      );
      expect(ftsPhraseOf('"'), isNull);
    });

    test('whole words read a CJK term as they always did, inside words '
        'rewrites it anywhere', () async {
      await library({
        'spaced.md': '今日は 天気 です\n',
        'sentence.md': '今日は天気がいいです\n',
      });
      final replace = ReplaceRunner(db, root.path);
      final words = await replace.previewMatches('天気', caseSensitive: false);
      expect(words.map((n) => n.path), ['spaced.md']);
      final inside = await replace.previewMatches(
        '天気',
        caseSensitive: false,
        mode: ReplaceMode.contains,
      );
      expect(inside.map((n) => n.path).toSet(), {'spaced.md', 'sentence.md'});
      final report = await replace.replaceAll(
        term: '天気',
        replacement: '空',
        caseSensitive: false,
      );
      expect(report.notesChanged, 1);
      expect(
        File(p.join(root.path, 'sentence.md')).readAsStringSync(),
        '今日は天気がいいです\n',
      );
      expect(
        File(p.join(root.path, 'spaced.md')).readAsStringSync(),
        '今日は 空 です\n',
      );
    });

    test('a scoped replace of a CJK term goes through the index', () async {
      await library({'a.md': '今日は 天気 です\n', 'b.md': 'Latin only\n'});
      final replace = ReplaceRunner(db, root.path);
      final preview = await replace.previewMatches(
        '天気',
        caseSensitive: false,
        scope: parseQuery('天気'),
      );
      expect(preview.map((n) => n.path), ['a.md']);
    });
  });
}
