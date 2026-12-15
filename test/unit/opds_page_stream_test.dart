// OPDS-PSE (#1526): the stream link of an entry, read from the feeds Komga
// and Kavita write, and the addresses it makes.
// The XML bodies are written as adjacent literals, one element a line.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_entry_kind.dart';
import 'package:niman/src/opds/opds_feed_parser.dart';
import 'package:niman/src/opds/opds_page_stream.dart';
import 'package:path/path.dart' as p;

OpdsEntry fixtureEntry(String file, String url, String id) {
  final feed = OpdsFeedParser.parse(
    File(p.join('test', 'fixtures', 'opds', file)).readAsBytesSync(),
    Uri.parse(url),
  );
  return feed.entries.firstWhere((e) => e.id == id);
}

/// The entry of a feed that holds [links].
OpdsEntry entryWith(String links, {String namespaces = ''}) {
  final xml =
      '<feed xmlns="http://www.w3.org/2005/Atom" $namespaces>'
      '<title>t</title><id>f</id>'
      '<entry><title>Saga</title><id>e1</id>$links</entry>'
      '</feed>';
  return OpdsFeedParser.parse(
    utf8.encode(xml),
    Uri.parse('https://c.example/opds/feed'),
  ).entries.single;
}

OpdsPageTemplate? templateOf(OpdsEntry entry) {
  final stream = entry.pageStream;
  return stream is OpdsPageTemplate ? stream : null;
}

void main() {
  group('reading the stream link', () {
    test("Komga's: the pages' address, their count, beside the file", () {
      final entry = fixtureEntry(
        'komga-series.xml',
        'https://komga.example.org/opds/v1.2/series/1',
        '0F4RVT1P1AAAA',
      );
      final stream = templateOf(entry)!;
      expect(stream.count, 160);
      expect(stream.lastRead, isNull);
      expect(stream.takesWidth, isFalse);
      expect(
        stream.urlOf(0).toString(),
        'https://komga.example.org/opds/v1.2/books/0F4RVT1P1AAAA/pages/0'
        '?convert=jpeg',
      );
      expect(entry.acquisitions, hasLength(1));
      expect(entry.kind, OpdsEntryKind.acquisition);
    });

    test("Kavita's: count on the stream link, and on the files, which are "
        'no stream', () {
      final entry = fixtureEntry(
        'kavita-recently-added.xml',
        'https://kavita.example.org/api/opds/key/',
        entryIdOfFirstStream(),
      );
      final stream = templateOf(entry)!;
      expect(stream.count, 160);
      expect(stream.urlOf(7).path, endsWith('/image'));
      expect(stream.urlOf(7).queryParameters['pageNumber'], '7');
    });

    test('an entry with only the stream is a publication', () {
      final entry = entryWith(
        '<link rel="http://vaemendis.net/opds-pse/stream" '
        'type="image/jpeg" href="/pages/{pageNumber}?w={maxWidth}" '
        'xmlns:pse="http://vaemendis.net/opds-pse/ns" pse:count="35"/>',
      );
      expect(entry.kind, OpdsEntryKind.acquisition);
      expect(entry.isAcquisition, isTrue);
      expect(entry.acquisitions, isEmpty);
      expect(templateOf(entry)!.count, 35);
    });

    test('any prefix for the namespace, or none on the attribute', () {
      final prefixed = entryWith(
        '<link rel="http://vaemendis.net/opds-pse/stream" href="/p/{pageNumber}" '
        'x:count="12" x:lastRead="3"/>',
        namespaces: 'xmlns:x="http://vaemendis.net/opds-pse/ns"',
      );
      expect(templateOf(prefixed)!.count, 12);
      expect(templateOf(prefixed)!.lastRead, 3);
      final bare = entryWith(
        '<link rel="http://vaemendis.net/opds-pse/stream" href="/p/{pageNumber}" '
        'count="12"/>',
      );
      expect(templateOf(bare)!.count, 12);
    });

    test('a link with no usable count, or no place for the page, is none', () {
      for (final attributes in [
        // No count.
        'href="/p/{pageNumber}"',
        // A count that is not one.
        'href="/p/{pageNumber}" pse:count="many"',
        // Nothing to read.
        'href="/p/{pageNumber}" pse:count="0"',
        // No {pageNumber}.
        'href="/p/first" pse:count="5"',
        // Another namespace's count.
        'href="/p/{pageNumber}" o:count="5"',
      ]) {
        final link =
            '<link rel="http://vaemendis.net/opds-pse/stream" $attributes/>';
        final entry = entryWith(
          link,
          namespaces:
              'xmlns:pse="http://vaemendis.net/opds-pse/ns" '
              'xmlns:o="http://other.example/ns"',
        );
        expect(entry.pageStream, isNull, reason: link);
      }
    });

    test('the first usable link wins', () {
      final entry = entryWith(
        '<link rel="http://vaemendis.net/opds-pse/stream" href="/a/{pageNumber}"/>'
        '<link rel="http://vaemendis.net/opds-pse/stream" href="/b/{pageNumber}" '
        'pse:count="4"/>',
        namespaces: 'xmlns:pse="http://vaemendis.net/opds-pse/ns"',
      );
      expect(templateOf(entry)!.urlOf(1).path, '/b/1');
    });

    test('an entry with no stream link has none', () {
      final entry = entryWith(
        '<link rel="http://opds-spec.org/acquisition" type="application/zip" '
        'href="/f.cbz"/>',
      );
      expect(entry.pageStream, isNull);
    });
  });

  group('the addresses of the pages', () {
    OpdsPageTemplate template(String text, {int? lastRead}) => OpdsPageTemplate(
      template: text,
      base: Uri.parse('https://c.example/opds/feed'),
      count: 10,
      lastRead: lastRead,
    );

    test('pages are counted from 0, and the address resolves against the '
        "feed's", () {
      final stream = template('../pages/{pageNumber}');
      expect(stream.urlOf(0).toString(), 'https://c.example/pages/0');
      expect(stream.urlOf(9).toString(), 'https://c.example/pages/9');
    });

    test('a width is put where the template holds it, and asked for only '
        'where it can be', () {
      final wide = template('/p?page={pageNumber}&width={maxWidth}');
      expect(wide.takesWidth, isTrue);
      expect(wide.urlOf(2, maxWidth: 1024).query, 'page=2&width=1024');
      final plain = template('/p?page={pageNumber}');
      expect(plain.takesWidth, isFalse);
      expect(plain.urlOf(2, maxWidth: 1024).query, 'page=2');
    });

    test('with no bound the width is the widest a page is drawn', () {
      final wide = template('/p/{pageNumber}/{maxWidth}');
      expect(wide.urlOf(1).path, '/p/1/${OpdsPageTemplate.widestPicture}');
    });

    test('lastRead is kept as the feed wrote it, counted from 1', () {
      expect(template('/p/{pageNumber}', lastRead: 10).lastRead, 10);
    });
  });
}

/// The id of the first entry of the Kavita fixture that streams.
String entryIdOfFirstStream() {
  final feed = OpdsFeedParser.parse(
    File(p.join('test', 'fixtures', 'opds', 'kavita-recently-added.xml'))
        .readAsBytesSync(),
    Uri.parse('https://kavita.example.org/api/opds/key/'),
  );
  return feed.entries.firstWhere((e) => e.pageStream != null).id;
}
