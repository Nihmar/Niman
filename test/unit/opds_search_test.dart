// The XML bodies are written as adjacent literals, one element a line.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_search_description.dart';
import 'package:niman/src/opds/opds_search_template.dart';
import 'package:path/path.dart' as p;

OpdsSearchDescription read(String name) => OpdsSearchDescription.parse(
  File(p.join('test', 'fixtures', 'opds', name)).readAsStringSync(),
);

void main() {
  final base = Uri.parse('https://cat.example/opds/root');

  group('expanding a template', () {
    test('{searchTerms} in a query is percent-encoded', () {
      const template = OpdsSearchTemplate('/search?q={searchTerms}');
      expect(
        template.expand('war & peace', base).toString(),
        'https://cat.example/search?q=war%20%26%20peace',
      );
    });

    test('{searchTerms} in a path is encoded so a slash stays a letter', () {
      const template = OpdsSearchTemplate('/opds/search/{searchTerms}');
      expect(
        template.expand('a/b+c', base).toString(),
        'https://cat.example/opds/search/a%2Fb%2Bc',
      );
    });

    test('non-ASCII terms are encoded as UTF-8', () {
      const template = OpdsSearchTemplate('search?q={searchTerms}');
      expect(
        template.expand('caffè', base).toString(),
        'https://cat.example/opds/search?q=caff%C3%A8',
      );
    });

    test(
      'a relative template resolves against the feed, an absolute one not',
      () {
        expect(
          const OpdsSearchTemplate('s?q={searchTerms}').expand('x', base).path,
          '/opds/s',
        );
        expect(
          const OpdsSearchTemplate('http://other.example/s?q={searchTerms}')
              .expand('x', base)
              .toString(),
          'http://other.example/s?q=x',
        );
      },
    );

    test('optional parameters are left out, required ones get defaults', () {
      const template = OpdsSearchTemplate(
        '/s?q={searchTerms}&page={startPage?}&per={count}&lang={language?}'
        '&author={atom:author?}&start={startIndex}',
      );
      expect(
        template.expand('x', base).toString(),
        'https://cat.example/s?q=x&per=25&start=1',
      );
      expect(
        template.expand('x', base, startIndex: 51, count: 10).toString(),
        'https://cat.example/s?q=x&per=10&start=51',
      );
    });

    test('a parameter the client does not know is left out', () {
      const template = OpdsSearchTemplate(
        '/s?q={searchTerms}&x={vendor:thing}',
      );
      expect(
        template.expand('x', base).toString(),
        'https://cat.example/s?q=x',
      );
    });

    test('an empty query is still a valid address', () {
      const template = OpdsSearchTemplate('/s?q={searchTerms}');
      expect(template.expand('', base).toString(), 'https://cat.example/s');
    });

    test('a fixed query part stays', () {
      const template = OpdsSearchTemplate(
        '/opds/search/{searchTerms}?library_id=Calibre_Library',
      );
      expect(
        template.expand('dune', base).toString(),
        'https://cat.example/opds/search/dune?library_id=Calibre_Library',
      );
      expect(template.hasSearchTerms, isTrue);
      expect(const OpdsSearchTemplate('/s').hasSearchTerms, isFalse);
    });
  });

  group('OpenSearch descriptions', () {
    test('Standard Ebooks: the OPDS template wins over HTML, Atom, JSON', () {
      final description = read('standardebooks-opensearch.xml');
      expect(description.shortName, 'Standard Ebooks');
      expect(description.templates, hasLength(5));
      final best = description.best!;
      expect(best.type, contains('opds-catalog'));
      expect(
        best
            .expand('dorian gray', Uri.parse('https://standardebooks.org/'))
            .toString(),
        'https://standardebooks.org/feeds/opds/all'
        '?query=dorian%20gray&per-page=25&page=1',
      );
    });

    test('Jellyfin: the HTML template is passed over for the Atom one', () {
      final description = read('jellyfin-search-description.xml');
      expect(description.templates, hasLength(2));
      expect(
        description.best!
            .expand('hail mary', Uri.parse('https://jelly.example.org/opds'))
            .toString(),
        'https://jelly.example.org/opds/search?query=hail%20mary',
      );
    });

    test('Komga: the description lives in the OpenSearch namespace', () {
      final description = read('komga-search-description.xml');
      expect(description.shortName, 'Search');
      expect(
        description.best!
            .expand(
              'saga',
              Uri.parse('https://komga.example.org/opds/v1.2/search'),
            )
            .toString(),
        'https://komga.example.org/opds/v1.2/series?search=saga',
      );
    });

    test('Kavita: children in no namespace are read by name', () {
      final description = read('kavita-search-description.xml');
      expect(description.shortName, 'Search');
      expect(
        description.best!
            .expand('saga', Uri.parse('https://kavita.example/api/opds/k'))
            .toString(),
        'https://kavita.example/api/opds/'
        '11111111-2222-3333-4444-555555555555/series?query=saga',
      );
    });

    test('a description with only an HTML template has no best one', () {
      const xml =
          '<OpenSearchDescription xmlns="http://a9.com/-/spec/opensearch/1.1/">'
          '<ShortName>x</ShortName>'
          '<Url type="text/html" template="/s?q={searchTerms}"/>'
          '<Url type="application/opds+json" template="/j?q={searchTerms}"/>'
          '</OpenSearchDescription>';
      expect(OpdsSearchDescription.parse(xml).best, isNull);
    });

    test('a Url that is not for results is ignored', () {
      const xml =
          '<OpenSearchDescription xmlns="http://a9.com/-/spec/opensearch/1.1/">'
          '<Url type="application/atom+xml" rel="suggestions" '
          'template="/sug?q={searchTerms}"/>'
          '<Url type="application/atom+xml" template="/s?q={searchTerms}"/>'
          '</OpenSearchDescription>';
      final description = OpdsSearchDescription.parse(xml);
      expect(description.templates, hasLength(1));
      expect(description.best!.template, '/s?q={searchTerms}');
    });

    test('anything else is a parse failure', () {
      expect(
        () => OpdsSearchDescription.parse('<feed/>'),
        throwsA(isA<OpdsParseFailure>()),
      );
      expect(
        () => OpdsSearchDescription.parse('<html>'),
        throwsA(isA<OpdsParseFailure>()),
      );
    });
  });
}
