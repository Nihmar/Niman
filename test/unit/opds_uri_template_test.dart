import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/opds_search_template.dart';
import 'package:niman/src/opds/opds_uri_template.dart';

OpdsSearchTemplate rfc(String template) =>
    OpdsSearchTemplate(template, syntax: OpdsTemplateSyntax.uriTemplate);

void main() {
  final base = Uri.parse('https://cat.example/opds/v2/root');

  group('RFC 6570 expansion', () {
    test('{?query,title} with one value is one parameter', () {
      expect(
        OpdsUriTemplate.expand('/s{?query,title}', {'query': 'a b'}),
        '/s?query=a%20b',
      );
    });

    test('a query that has no value at all is nothing', () {
      expect(OpdsUriTemplate.expand('/s{?query}', {}), '/s');
      expect(OpdsUriTemplate.expand('/s?x=1{&query}', {}), '/s?x=1');
    });

    test('{&x} continues a query, {x} fills a path, {+x} keeps reserved', () {
      expect(
        OpdsUriTemplate.expand('/s?x=1{&query}', {'query': 'q'}),
        '/s?x=1&query=q',
      );
      expect(
        OpdsUriTemplate.expand('/s/{query}', {'query': 'a/b'}),
        '/s/a%2Fb',
      );
      expect(OpdsUriTemplate.expand('/s/{+query}', {'query': 'a/b'}), '/s/a/b');
    });

    test('the other operators', () {
      const values = {'a': '1', 'b': '2'};
      expect(OpdsUriTemplate.expand('/x{.a,b}', values), '/x.1.2');
      expect(OpdsUriTemplate.expand('/x{/a,b}', values), '/x/1/2');
      expect(OpdsUriTemplate.expand('/x{;a,b}', values), '/x;a=1;b=2');
      expect(OpdsUriTemplate.expand('/x{#a}', values), '/x#1');
      expect(OpdsUriTemplate.expand('/x{a,b}', values), '/x1,2');
    });

    test('values are UTF-8 and every non-unreserved character is encoded', () {
      expect(
        OpdsUriTemplate.expand('{?query}', {'query': "caffè's (x)!"}),
        '?query=caff%C3%A8%27s%20%28x%29%21',
      );
    });

    test('modifiers do not change the name', () {
      expect(OpdsUriTemplate.variables('/s{?query*,title:3}'), [
        'query',
        'title',
      ]);
    });
  });

  group('a search template written as RFC 6570', () {
    test('takes the terms from query', () {
      final template = rfc('/search{?query,language,limit}');
      expect(template.hasSearchTerms, isTrue);
      expect(
        template.expand('war & peace', base).toString(),
        'https://cat.example/search?query=war%20%26%20peace',
      );
    });

    test('takes them from searchTerms too', () {
      expect(
        rfc('/s{?searchTerms}').expand('x', base).toString(),
        'https://cat.example/s?searchTerms=x',
      );
    });

    test('a template that has no place for the terms cannot search', () {
      expect(rfc('/s{?title}').hasSearchTerms, isFalse);
    });

    test('an OpenSearch one is read as before', () {
      const template = OpdsSearchTemplate('/s?q={searchTerms}&p={startPage?}');
      expect(template.hasSearchTerms, isTrue);
      expect(
        template.expand('x', base).toString(),
        'https://cat.example/s?q=x',
      );
    });
  });
}
