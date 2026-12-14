// #1502: which typed queries run, and the pages of a query of filters.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/search_query_pager.dart';
import 'package:niman/src/ui/search_query_rules.dart';

import '../fakes/fake_search_source.dart';

void main() {
  bool words(String text) => canSearchQuery(parseQuery(text), contains: false);
  bool contains(String text) =>
      canSearchQuery(parseQuery(text), contains: true);

  test('a word search with nothing is retried inside words only for one run '
      'of words that Contains would run', () {
    bool retried(String text) => retriesInsideWords(parseQuery(text));
    expect(retried('recieve'), isTrue);
    expect(retried('lo wor #tag'), isTrue);
    expect(retried('a OR b'), isFalse, reason: 'alternatives');
    expect(retried('x'), isFalse, reason: 'too short for Contains');
    expect(retried('#tag'), isFalse, reason: 'no words');
  });

  group('Contains', () {
    test('one CJK character is a piece, the floor stays for the others', () {
      expect(contains('天'), isTrue);
      expect(contains('a'), isFalse);
      expect(contains('ab'), isTrue);
    });
  });

  group('Words', () {
    test('two characters, the word being typed too', () {
      expect(words(''), isFalse);
      expect(words('a'), isFalse);
      expect(words('ab'), isTrue);
      expect(words('budget a'), isFalse);
      expect(words('budget ab'), isTrue);
    });

    test('one CJK character is a word, the floor stays for the others', () {
      expect(words('天'), isTrue);
      expect(words('猫'), isTrue);
      expect(words('ひ'), isTrue);
      expect(words('한'), isTrue);
      expect(words('天 a'), isFalse, reason: 'a lone letter after it');
      expect(words('a'), isFalse);
      expect(words('é'), isFalse);
      expect(words('天気'), isTrue);
    });

    test('a finished one-letter word is not a prefix, and runs', () {
      expect(words('a #work'), isTrue);
      expect(words('a -old'), isTrue);
    });

    test('filters alone run, however short', () {
      expect(words('x:1'), isTrue);
      expect(words('#a'), isTrue);
      expect(words('-a'), isTrue);
    });

    test('text with no word, filter or exclusion in it does not', () {
      expect(words('&&'), isFalse);
      expect(words('""'), isFalse);
    });
  });

  group('Contains', () {
    test('two characters of text, as typed', () {
      expect(contains('a'), isFalse);
      expect(contains('ell'), isTrue);
      expect(contains('&&'), isTrue);
      expect(contains('#work a'), isFalse);
      expect(contains('#work ell'), isTrue);
    });

    test('filters alone are a list, not a scan', () {
      expect(contains('#work'), isTrue);
      expect(scansNotes(parseQuery('#work'), contains: true), isFalse);
      expect(scansNotes(parseQuery('#work ell'), contains: true), isTrue);
      expect(scansNotes(parseQuery('#work ell'), contains: false), isFalse);
    });
  });

  group('QueryPager', () {
    SearchHit hit(int i) => SearchHit(
      noteId: i,
      path: 'n${i.toString().padLeft(4, '0')}.md',
      title: 'n$i',
      snippet: '',
    );

    test(
      'a short list is whole after the first page, and never counted',
      () async {
        final source = FakeSearchSource(
          hits: [for (var i = 0; i < 3; i++) hit(i)],
        );
        final pager = QueryPager(source, parseQuery('#work'));

        expect((await pager.first()).length, 3);
        expect(pager.hasMore, isFalse);
        expect(pager.total, 3);
        expect(await pager.loadTotal(), isFalse);
      },
    );

    test('a full page is counted after it, then read on', () async {
      final source = FakeSearchSource(
        hits: [for (var i = 0; i < 1200; i++) hit(i)],
      );
      final pager = QueryPager(source, parseQuery('#work'));

      expect((await pager.first()).length, QueryPager.pageSize);
      expect(pager.hasMore, isTrue);
      expect(pager.total, QueryPager.pageSize, reason: 'until it is counted');
      expect(await pager.loadTotal(), isTrue);
      expect(pager.total, 1200);
      final second = await pager.next();
      expect(second.first.path, 'n0500.md');
      expect(second, hasLength(QueryPager.pageSize));
      final third = await pager.next();
      expect(third, hasLength(200));
      expect(pager.hasMore, isFalse);
      expect(await pager.next(), isEmpty);
    });
  });
}
