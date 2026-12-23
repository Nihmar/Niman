// What a book says of itself, changed in its package document: each field in
// both versions of EPUB, what refines it, and every other byte as it was.
//
// XML is written in pieces, and a space between two would be text of the
// book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/details/epub_author.dart';
import 'package:niman/src/epub/details/epub_details.dart';
import 'package:niman/src/epub/details/epub_details_plan.dart';
import 'package:niman/src/epub/details/epub_details_read.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_text_bytes.dart';
import 'package:xml/xml.dart';

final DateTime _at = DateTime.utc(2026, 5, 4, 3, 2, 1);

const String _modified =
    '<meta property="dcterms:modified">2026-05-04T03:02:01Z</meta>';

const String _dc = 'xmlns:dc="http://purl.org/dc/elements/1.1/"';
const String _opfNs = 'xmlns:opf="http://www.idpf.org/2007/opf"';

String _package(
  String metadata, {
  int version = 3,
  String attributes = '$_dc $_opfNs',
}) =>
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<!-- kept -->\n'
    '<package xmlns="http://www.idpf.org/2007/opf" version="$version.0" '
    "unique-identifier='uid'>\n"
    '  <metadata $attributes>$metadata</metadata>\n'
    '  <manifest><item id="a" href="a.xhtml"/></manifest>\n'
    '</package>\n';

EpubDetails _read(String package) => epubDetailsOf(XmlDocument.parse(package));

Uint8List? _writtenBytes(
  Uint8List package,
  EpubDetails Function(EpubDetails was) change,
) {
  final was = _read(decodeEpubText(package));
  final now = change(was).tidied;
  return writtenEpubDetails(
    'content.opf',
    package,
    now,
    now.changedFrom(was),
    _at,
  );
}

/// The metadata of [metadata]'s package once [change] is written; the rest of
/// the package is held to be as it was.
String? _written(
  String metadata,
  EpubDetails Function(EpubDetails was) change, {
  int version = 3,
  String attributes = '$_dc $_opfNs',
}) {
  final before = _package(metadata, version: version, attributes: attributes);
  final bytes = _writtenBytes(utf8.encode(before), change);
  if (bytes == null) return null;
  final after = utf8.decode(bytes);
  final open = before.indexOf('>$metadata</metadata>') + 1;
  final tail = before.substring(open + metadata.length);
  expect(after.substring(0, open), before.substring(0, open));
  expect(after, endsWith(tail));
  return after.substring(open, after.length - tail.length);
}

/// A book's details with what is given in the place of their own.
EpubDetails Function(EpubDetails) _with({
  String? title,
  List<EpubAuthor> Function(List<EpubAuthor> was)? authors,
  String? series,
  String? seriesIndex,
  int? year,
  bool noYear = false,
  String? publisher,
  String? language,
  String? description,
  List<String>? subjects,
}) =>
    (was) => EpubDetails(
      title: title ?? was.title,
      authors: authors?.call(was.authors) ?? was.authors,
      series: series ?? was.series,
      seriesIndex: seriesIndex ?? was.seriesIndex,
      year: noYear ? null : year ?? was.year,
      publisher: publisher ?? was.publisher,
      language: language ?? was.language,
      description: description ?? was.description,
      descriptionHasMarkup: was.descriptionHasMarkup,
      subjects: subjects ?? was.subjects,
    );

void main() {
  group('nothing is written', () {
    const metadata =
        '<dc:title>A</dc:title><dc:creator>B</dc:creator>'
        '<dc:date>1923-05-01</dc:date>'
        '<dc:description>&lt;p&gt;Some &lt;b&gt;bold&lt;/b&gt;&lt;/p&gt;'
        '</dc:description><dc:subject>Sea</dc:subject>';

    test('when nothing changed', () {
      expect(_written(metadata, (was) => was), isNull);
      expect(_read(_package(metadata)).description, 'Some bold');
      expect(_read(_package(metadata)).descriptionHasMarkup, isTrue);
    });

    test('for blanks, the same year, or subjects in another order', () {
      expect(_written(metadata, _with(title: '  A ', year: 1923)), isNull);
      const two = '$metadata<dc:subject>Air</dc:subject>';
      expect(_written(two, _with(subjects: ['Air', 'Sea', 'Air'])), isNull);
    });
  });

  group('the title', () {
    test('is changed where it is, and escaped', () {
      expect(
        _written(
          '\n    <dc:title id="t" xml:lang="en">Old</dc:title>\n  ',
          _with(title: 'Salt & <Pepper>'),
          version: 2,
        ),
        '\n    <dc:title id="t" xml:lang="en">'
        'Salt &amp; &lt;Pepper&gt;</dc:title>\n  ',
      );
    });

    test('in CDATA is changed too', () {
      expect(
        _written('<dc:title><![CDATA[Q & A]]></dc:title>', (was) {
          expect(was.title, 'Q & A');
          return _with(title: 'A & Q')(was);
        }, version: 2),
        '<dc:title>A &amp; Q</dc:title>',
      );
    });

    test('is the main one; the others stay', () {
      const metadata =
          '<dc:title id="t2">A Subtitle</dc:title>'
          '<meta refines="#t2" property="title-type">subtitle</meta>'
          '<dc:title id="t1">Old</dc:title>'
          '<meta refines="#t1" property="title-type">main</meta>'
          '<meta property="dcterms:modified">2001-01-01T00:00:00Z</meta>';
      expect(
        _written(metadata, _with(title: 'New')),
        metadata
            .replaceFirst('>Old<', '>New<')
            .replaceFirst('2001-01-01T00:00:00Z', '2026-05-04T03:02:01Z'),
      );
    });

    test('loses what sorted the old one', () {
      expect(
        _written(
          '<dc:title id="t">The Old</dc:title>'
          '<meta refines="#t" property="file-as">Old, The</meta>',
          _with(title: 'New'),
        ),
        '<dc:title id="t">New</dc:title>$_modified',
      );
      expect(
        _written(
          '<dc:title opf:file-as="Old, The">The Old</dc:title>'
          '<meta name="calibre:title_sort" content="Old, The"/>',
          _with(title: 'New'),
          version: 2,
        ),
        '<dc:title>New</dc:title>',
      );
    });

    test('is put in when the book has none, or an empty one', () {
      expect(
        _written('<dc:language>en</dc:language>', _with(title: 'New')),
        '<dc:language>en</dc:language><dc:title>New</dc:title>$_modified',
      );
      expect(
        _written('<dc:title />', _with(title: 'New'), version: 2),
        '<dc:title >New</dc:title>',
      );
      expect(
        _written('', _with(title: 'New'), version: 2),
        '<dc:title>New</dc:title>',
      );
    });
  });

  group('the authors', () {
    const two =
        '<dc:title>T</dc:title>\n'
        '    <dc:creator opf:role="aut" opf:file-as="Svevo, Italo">'
        'Italo Svevo</dc:creator>\n'
        '    <dc:creator opf:role="trl">A Translator</dc:creator>\n'
        '    <dc:creator id="b">Umberto Saba</dc:creator>\n';

    test('are who wrote it, with where the book has them', () {
      expect(_read(_package(two, version: 2)).authors, const [
        EpubAuthor('Italo Svevo', fileAs: 'Svevo, Italo', place: 0),
        EpubAuthor('Umberto Saba', place: 2),
      ]);
      expect(
        _read(
          _package(
            '<dc:creator id="x">Both</dc:creator>'
            '<meta refines="#x" property="role">ill</meta>'
            '<meta refines="#x" property="role">aut</meta>'
            '<dc:creator id="y">Pictures</dc:creator>'
            '<meta refines="#y" property="role">ill</meta>',
          ),
        ).authors,
        const [EpubAuthor('Both', place: 0)],
      );
    });

    test('EPUB 2: one renamed keeps their part, and is sorted anew', () {
      expect(
        _written(
          two,
          _with(
            authors: (was) => [
              const EpubAuthor(
                'Ettore Schmitz',
                fileAs: 'Schmitz, Ettore',
                place: 0,
              ),
              was[1],
            ],
          ),
          version: 2,
        ),
        two
            .replaceFirst('Svevo, Italo', 'Schmitz, Ettore')
            .replaceFirst('Italo Svevo', 'Ettore Schmitz'),
      );
    });

    test('EPUB 2: one put in comes after the one before', () {
      expect(
        _written(
          two,
          _with(
            authors: (was) => [
              was[0],
              const EpubAuthor('Carlo "C" Levi', fileAs: 'Levi, Carlo'),
              was[1],
            ],
          ),
          version: 2,
        ),
        two.replaceFirst(
          'Italo Svevo</dc:creator>\n',
          'Italo Svevo</dc:creator>\n'
              '    <dc:creator opf:role="aut" opf:file-as="Levi, Carlo">'
              'Carlo "C" Levi</dc:creator>\n',
        ),
      );
    });

    test('EPUB 2: in another order, the translator stays where they are', () {
      expect(
        _written(
          two,
          _with(
            authors: (was) => [
              const EpubAuthor('Saba', fileAs: 'Saba', place: 2),
              was[0],
            ],
          ),
          version: 2,
        ),
        '<dc:title>T</dc:title>\n'
        '    <dc:creator id="b" opf:file-as="Saba">Saba</dc:creator>\n'
        '    <dc:creator opf:role="trl">A Translator</dc:creator>\n'
        '    <dc:creator opf:role="aut" opf:file-as="Svevo, Italo">'
        'Italo Svevo</dc:creator>\n',
      );
    });

    test('EPUB 2: one taken out goes with their line', () {
      expect(
        _written(two, _with(authors: (was) => [was[1]]), version: 2),
        '<dc:title>T</dc:title>\n'
        '    <dc:creator opf:role="trl">A Translator</dc:creator>\n'
        '    <dc:creator id="b">Umberto Saba</dc:creator>\n',
      );
    });

    test('EPUB 2: others in the place of all of them', () {
      expect(
        _written(
          two,
          _with(authors: (_) => const [EpubAuthor('X'), EpubAuthor('Y')]),
          version: 2,
        ),
        '<dc:title>T</dc:title>\n'
        '    <dc:creator opf:role="aut">X</dc:creator>\n'
        '    <dc:creator opf:role="aut">Y</dc:creator>\n'
        '    <dc:creator opf:role="trl">A Translator</dc:creator>\n',
      );
    });

    const three =
        '\n<dc:title>T</dc:title>'
        '\n<dc:creator id="c1">Italo Svevo</dc:creator>'
        '\n<meta refines="#c1" property="role" scheme="marc:relators">aut</meta>'
        '\n<meta refines="#c1" property="file-as" id="f">Svevo, Italo</meta>'
        '\n<meta refines="#f" property="note">of the note</meta>'
        '\n<meta refines="#c1" property="display-seq">1</meta>'
        '\n<dc:creator id="c2">Umberto Saba</dc:creator>'
        '\n<meta refines="#c2" property="display-seq">2</meta>'
        '\n<meta property="dcterms:modified">2026-05-04T03:02:01Z</meta>\n';

    test('EPUB 3: one taken out goes with all that refines them', () {
      expect(
        _written(three, _with(authors: (was) => [was[1]])),
        '\n<dc:title>T</dc:title>'
        '\n<dc:creator id="c2">Umberto Saba</dc:creator>'
        '\n<meta refines="#c2" property="display-seq">2</meta>'
        '\n<meta property="dcterms:modified">2026-05-04T03:02:01Z</meta>\n',
      );
    });

    test('EPUB 3: in another order, the numbers stay with the places', () {
      final after = _written(
        three,
        _with(authors: (was) => was.reversed.toList()),
      )!;
      expect(
        after,
        three
            .replaceFirst(
              '<dc:creator id="c1">Italo Svevo</dc:creator>',
              '<one/>',
            )
            .replaceFirst(
              '<dc:creator id="c2">Umberto Saba</dc:creator>',
              '<dc:creator id="c1">Italo Svevo</dc:creator>',
            )
            .replaceFirst(
              '<one/>',
              '<dc:creator id="c2">Umberto Saba</dc:creator>',
            )
            .replaceFirst('"display-seq">1', '"display-seq">*')
            .replaceFirst('"display-seq">2', '"display-seq">1')
            .replaceFirst('"display-seq">*', '"display-seq">2'),
      );
    });

    test('EPUB 3: one put in says their part in a refinement', () {
      expect(
        _written(
          '\n<dc:title>T</dc:title>\n<dc:creator>A</dc:creator>\n',
          _with(
            authors: (was) => [
              const EpubAuthor('New', fileAs: 'New, The'),
              EpubAuthor(was[0].name, fileAs: 'A, The', place: 0),
            ],
          ),
        ),
        '\n<dc:title>T</dc:title>'
        '\n<dc:creator id="creator">New</dc:creator>'
        '\n<meta refines="#creator" property="role" '
        'scheme="marc:relators">aut</meta>'
        '\n<meta refines="#creator" property="file-as">New, The</meta>'
        '\n<dc:creator id="file-as">A</dc:creator>'
        '\n<meta refines="#file-as" property="file-as">A, The</meta>'
        '\n$_modified\n',
      );
    });

    test('a book by no one takes one after its title', () {
      expect(
        _written(
          '<dc:title>T</dc:title><dc:creator opf:role="ill">P</dc:creator>',
          (was) {
            expect(was.authors, isEmpty);
            return _with(authors: (_) => const [EpubAuthor('W')])(was);
          },
          version: 2,
        ),
        '<dc:title>T</dc:title>'
        '<dc:creator opf:role="aut">W</dc:creator>'
        '<dc:creator opf:role="ill">P</dc:creator>',
      );
    });

    test('without a name to sort by, it goes', () {
      expect(
        _written(
          two,
          _with(
            authors: (was) => [
              const EpubAuthor('Italo Svevo', place: 0),
              was[1],
            ],
          ),
          version: 2,
        ),
        two.replaceFirst(' opf:file-as="Svevo, Italo"', ''),
      );
    });
  });

  group('the series', () {
    const calibre =
        '<dc:title>T</dc:title>'
        "<meta content='Saga' name='calibre:series'/>"
        '<meta name="calibre:series_index" content="3.0"/>';
    const collection =
        '<dc:title>T</dc:title>'
        '<meta property="belongs-to-collection" id="s">Saga</meta>'
        '<meta refines="#s" property="collection-type">series</meta>'
        '<meta refines="#s" property="group-position">3</meta>';

    test('EPUB 2: is what Calibre writes', () {
      final was = _read(_package(calibre, version: 2));
      expect((was.series, was.seriesIndex), ('Saga', '3'));
      expect(
        _written(
          calibre,
          _with(series: 'The "Other"', seriesIndex: '4'),
          version: 2,
        ),
        '<dc:title>T</dc:title>'
        "<meta content='The &quot;Other&quot;' name='calibre:series'/>"
        '<meta name="calibre:series_index" content="4"/>',
      );
      expect(
        _written(calibre, _with(seriesIndex: ''), version: 2),
        '<dc:title>T</dc:title>'
        "<meta content='Saga' name='calibre:series'/>",
      );
      expect(
        _written(calibre, _with(series: ''), version: 2),
        '<dc:title>T</dc:title>',
      );
      expect(
        _written(
          '<dc:title>T</dc:title>',
          _with(series: 'S', seriesIndex: '1'),
          version: 2,
        ),
        '<dc:title>T</dc:title>'
        '<meta name="calibre:series" content="S"/>'
        '<meta name="calibre:series_index" content="1"/>',
      );
    });

    test('EPUB 3: is a collection', () {
      expect(
        _written(collection, _with(series: 'Other', seriesIndex: '2.5')),
        '<dc:title>T</dc:title>'
        '<meta property="belongs-to-collection" id="s">Other</meta>'
        '<meta refines="#s" property="collection-type">series</meta>'
        '<meta refines="#s" property="group-position">2.5</meta>$_modified',
      );
      expect(
        _written(collection, _with(series: '')),
        '<dc:title>T</dc:title>$_modified',
      );
      expect(
        _written(
          '<dc:title>T</dc:title>',
          _with(series: 'S', seriesIndex: '1'),
        ),
        '<dc:title>T</dc:title>'
        '<meta property="belongs-to-collection" id="series">S</meta>'
        '<meta refines="#series" property="collection-type">series</meta>'
        '<meta refines="#series" property="group-position">1</meta>'
        '$_modified',
      );
    });

    test('EPUB 3: what Calibre wrote is kept in step', () {
      final both = collection + calibre.substring(22);
      expect(
        _written(both, _with(series: 'New')),
        '${both.replaceAll('Saga', 'New')}$_modified',
      );
      expect(
        _written(both, _with(series: '')),
        '<dc:title>T</dc:title>$_modified',
      );
      final alone = _written(calibre, _with(seriesIndex: '4'))!;
      expect(alone, contains('name="calibre:series_index" content="4"'));
      expect(alone, contains('property="group-position">4<'));
    });

    test('a book out of one series is still in its other', () {
      const other =
          '<meta property="belongs-to-collection" id="z">Shelf</meta>'
          '<meta refines="#z" property="collection-type">set</meta>';
      final after = _written(collection + other, _with(series: ''))!;
      expect(after, '<dc:title>T</dc:title>$other$_modified');
      expect(_read(_package(after)).series, 'Shelf');
    });
  });

  group('the year', () {
    test('takes the place of the whole date', () {
      expect(
        _written('<dc:date>1923-05-01</dc:date>', (was) {
          expect(was.year, 1923);
          return _with(title: 'T', year: 1924)(was);
        }, version: 2),
        '<dc:date>1924</dc:date><dc:title>T</dc:title>',
      );
      expect(
        _written('<dc:title>T</dc:title><dc:date>x</dc:date>', _with(year: 80)),
        '<dc:title>T</dc:title><dc:date>0080</dc:date>$_modified',
      );
    });

    test('is the one it was published on', () {
      const dates =
          '<dc:title>T</dc:title>'
          '<dc:date opf:event="creation">2010-01-01</dc:date>'
          '<dc:date opf:event="publication">1923</dc:date>'
          '<dc:date>2011</dc:date>';
      expect(_read(_package(dates, version: 2)).year, 1923);
      expect(
        _written(dates, _with(year: 1924), version: 2),
        dates.replaceFirst('>1923<', '>1924<'),
      );
      expect(
        _written(dates, _with(noYear: true), version: 2),
        dates.replaceFirst(
          '<dc:date opf:event="publication">1923</dc:date>',
          '',
        ),
      );
    });

    test('says so beside the date of something else', () {
      const made =
          '<dc:title>T</dc:title>'
          '<dc:date opf:event="modification">2010-01-01</dc:date>';
      expect(_read(_package(made, version: 2)).year, isNull);
      expect(
        _written(made, _with(year: 1923), version: 2),
        '$made<dc:date opf:event="publication">1923</dc:date>',
      );
    });

    test('is read however it is written', () {
      expect(epubYearOf('May 1923'), 1923);
      expect(epubYearOf('19230501'), 1923);
      expect(epubYearOf('2004-05-17T00:00:00+00:00'), 2004);
      expect(epubYearOf('0101-01-01T00:00:00+00:00'), isNull);
      expect(epubYearOf('12345'), isNull);
      expect(epubYearOf(null), isNull);
    });
  });

  group('the other fields', () {
    test('publisher, language and description, changed and cleared', () {
      const metadata =
          '<dc:title>T</dc:title>\n'
          '<dc:publisher>P</dc:publisher>\n'
          '<dc:language>en</dc:language>\n'
          '<dc:language>la</dc:language>\n'
          '<dc:description><p>One</p><p>Two <b>x</b></p></dc:description>\n';
      expect(_read(_package(metadata)).description, 'One\n\nTwo x');
      expect(
        _written(
          metadata,
          _with(publisher: 'Q', language: 'it', description: 'A\r\n\r\nB & C'),
          version: 2,
        ),
        '<dc:title>T</dc:title>\n'
        '<dc:publisher>Q</dc:publisher>\n'
        '<dc:language>it</dc:language>\n'
        '<dc:language>la</dc:language>\n'
        '<dc:description>A\n\nB &amp; C</dc:description>\n',
      );
      expect(
        _written(
          metadata,
          _with(publisher: '', language: '', description: ''),
          version: 2,
        ),
        '<dc:title>T</dc:title>\n<dc:language>la</dc:language>\n',
      );
    });

    test('a book has to say a language, known or not', () {
      expect(
        _written(
          '<dc:title>T</dc:title><dc:language>en</dc:language>',
          _with(language: ''),
          version: 2,
        ),
        '<dc:title>T</dc:title><dc:language>und</dc:language>',
      );
      expect(
        _read(_package('<dc:language>UND</dc:language>')).language,
        isEmpty,
      );
    });

    test('a description about tags reads back with them', () {
      final after = _written(
        '<dc:title>T</dc:title>',
        _with(description: 'How <b> works & why\nand when'),
        version: 2,
      )!;
      expect(
        _read(_package(after)).description,
        'How <b> works & why\nand when',
      );
    });

    test('subjects are added and taken out one by one', () {
      expect(
        _written(
          '<dc:title>T</dc:title>\n'
          '<dc:subject id="s">Sea</dc:subject>\n'
          '<meta refines="#s" property="term">1</meta>\n'
          '<dc:subject>Air, thin</dc:subject>\n'
          '<dc:type>x</dc:type>\n',
          _with(subjects: ['Air, thin', 'Fire']),
          version: 2,
        ),
        '<dc:title>T</dc:title>\n'
        '<dc:subject>Air, thin</dc:subject>\n'
        '<dc:subject>Fire</dc:subject>\n'
        '<dc:type>x</dc:type>\n',
      );
    });

    test('a character XML cannot hold is left out', () {
      expect(
        _written(
          '<dc:title>T</dc:title>',
          _with(title: 'A\u0000B\u0008', publisher: 'P\u001fQ'),
          version: 2,
        ),
        '<dc:title>AB</dc:title><dc:publisher>PQ</dc:publisher>',
      );
    });
  });

  group('the names of the package', () {
    test('its own prefixes are used', () {
      const package =
          '<o:package xmlns:o="http://www.idpf.org/2007/opf" version="2.0" '
          'xmlns:d="http://purl.org/dc/elements/1.1/"><o:metadata>'
          '<d:title>T</d:title></o:metadata>'
          '<o:manifest><o:item id="a" href="a"/></o:manifest></o:package>';
      final bytes = _writtenBytes(
        utf8.encode(package),
        _with(
          authors: (_) => const [EpubAuthor('A', fileAs: 'B')],
          series: 'S',
        ),
      )!;
      expect(
        utf8.decode(bytes),
        package.replaceFirst(
          '</d:title>',
          '</d:title><d:creator o:role="aut" o:file-as="B">A</d:creator>'
              '<o:meta name="calibre:series" content="S"/>',
        ),
      );
    });

    test('what is not declared is, on what needs it', () {
      expect(
        _written(
          '<dc:title $_dc>T</dc:title>',
          _with(authors: (_) => const [EpubAuthor('A')], publisher: 'P'),
          version: 2,
          attributes: '',
        ),
        '<dc:title $_dc>T</dc:title>'
        '<dc:creator $_dc $_opfNs opf:role="aut">A</dc:creator>'
        '<dc:publisher $_dc>P</dc:publisher>',
      );
    });

    test('the first EPUBs, with their own two parts', () {
      expect(
        _written(
          '<dc-metadata><dc:Title>Old</dc:Title></dc-metadata>'
          '<x-metadata><meta name="a" content="b"/></x-metadata>',
          _with(title: 'New', publisher: 'P', series: 'S'),
          version: 2,
        ),
        '<dc-metadata><dc:Title>New</dc:Title>'
        '<dc:publisher>P</dc:publisher></dc-metadata>'
        '<x-metadata><meta name="a" content="b"/>'
        '<meta name="calibre:series" content="S"/></x-metadata>',
      );
    });

    test('a package without metadata is refused', () {
      const none =
          '<package version="3.0"><manifest><item/></manifest></package>';
      expect(
        () => _writtenBytes(utf8.encode(none), _with(title: 'T')),
        throwsA(isA<EpubRefused>()),
      );
    });

    test('its encoding stays, with a reference for what it lacks', () {
      final latin = latin1.encode(
        '<?xml version="1.0" encoding="ISO-8859-1"?>'
        '<package xmlns="http://www.idpf.org/2007/opf" version="2.0">'
        '<metadata $_dc><dc:title>Perch\u00e9</dc:title></metadata>'
        '<manifest><item id="a" href="a"/></manifest></package>',
      );
      final bytes = _writtenBytes(latin, _with(title: 'Citt\u00e0 \u{1F30A}'))!;
      expect(latin1.decode(bytes), contains('>Citt\u00e0 &#127754;<'));
      expect(_read(decodeEpubText(bytes)).title, 'Citt\u00e0 \u{1F30A}');
    });
  });

  test('the identifier is read and never written', () {
    const metadata =
        '<dc:identifier id="uid">urn:isbn:978-3-16-148410-0</dc:identifier>'
        '<dc:title>T</dc:title>';
    expect(_read(_package(metadata)).isbn, '9783161484100');
    const uuid = '<dc:identifier id="uid">urn:uuid:1f-2e</dc:identifier>';
    expect(_read(_package(uuid)).isbn, isEmpty);
    expect(_read(_package(uuid)).identifier, 'urn:uuid:1f-2e');
    expect(
      _written(metadata, _with(title: 'U'), version: 2),
      metadata.replaceFirst('>T<', '>U<'),
    );
  });
}
