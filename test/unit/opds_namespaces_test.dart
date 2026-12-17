// The old spelling of the OPDS namespace, as Ebooks libres et gratuits
// declares it, is the same vocabulary.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/opds_feed_parser.dart';

String _feed(String opds) =>
    '<feed xmlns="http://www.w3.org/2005/Atom" xmlns:opds="$opds" '
    'xmlns:thr="http://purl.org/syndication/thread/1.0">'
    '<title>t</title>'
    '<link rel="http://opds-spec.org/facet" href="/a" title="A" '
    'opds:facetGroup="Languages" opds:activeFacet="true" thr:count="3"/>'
    '<link rel="http://opds-spec.org/facet" href="/b" title="B" '
    'opds:facetGroup="Languages" thr:count="1"/>'
    '</feed>';

void main() {
  for (final namespace in [
    'http://opds-spec.org/2010/catalog',
    'http://opds-spec.org/',
  ]) {
    test('facets are read in $namespace', () {
      final feed = OpdsFeedParser.parse(
        utf8.encode(_feed(namespace)),
        Uri.parse('https://cat.example/opds'),
      );
      final group = feed.facetGroups.single;
      expect(group.name, 'Languages');
      expect(group.active!.title, 'A');
      expect(group.facets.map((f) => f.count), [3, 1]);
    });
  }

  test('another namespace is not the vocabulary', () {
    final feed = OpdsFeedParser.parse(
      utf8.encode(_feed('http://example.org/other')),
      Uri.parse('https://cat.example/opds'),
    );
    expect(feed.facetGroups.single.name, '');
    expect(feed.facetGroups.single.active, isNull);
  });
}
