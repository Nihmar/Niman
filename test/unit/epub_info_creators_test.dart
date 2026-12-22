// How a package document files and credits its creators (#1522), and which
// of them the Shelf takes for the authors. The XML is written in pieces.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_creator.dart';
import 'package:niman/src/epub/epub_info.dart';
import 'package:niman/src/shelf/epub_authors.dart';
import 'package:xml/xml.dart';

EpubInfo _info(String metadata, {String namespaces = ''}) => epubInfoOf(
  XmlDocument.parse(
    '<package xmlns="http://www.idpf.org/2007/opf" '
    'xmlns:dc="http://purl.org/dc/elements/1.1/" '
    'xmlns:opf="http://www.idpf.org/2007/opf" $namespaces>'
    '<metadata>$metadata</metadata></package>',
  ),
  (_) => null,
);

void main() {
  group('the creators of a package document', () {
    test('EPUB 2 files and credits them in attributes of the element', () {
      final info = _info(
        '<dc:creator opf:file-as="Svevo, Italo" opf:role="aut">'
        'Italo Svevo</dc:creator>'
        '<dc:creator opf:role="trl">A. Translator</dc:creator>',
      );
      expect(info.creators, const [
        EpubCreator('Italo Svevo', fileAs: 'Svevo, Italo', role: 'aut'),
        EpubCreator('A. Translator', role: 'trl'),
      ]);
      expect(info.authors, ['Italo Svevo', 'A. Translator']);
    });

    test('EPUB 3 files and credits them in refinements', () {
      final info = _info(
        '<dc:creator id="c1">Italo Svevo</dc:creator>'
        '<meta refines="#c1" property="file-as">Svevo, Italo</meta>'
        '<meta refines="#c1" property="role" scheme="marc:relators">aut</meta>'
        '<dc:creator id="c2">An Illustrator</dc:creator>'
        '<meta refines="#c2" property="role">ill</meta>'
        '<meta refines="#other" property="role">edt</meta>',
      );
      expect(info.creators, const [
        EpubCreator('Italo Svevo', fileAs: 'Svevo, Italo', role: 'aut'),
        EpubCreator('An Illustrator', role: 'ill'),
      ]);
    });

    test('a creator with no name is left out', () {
      final info = _info(
        '<dc:creator>  </dc:creator><dc:creator>A</dc:creator>',
      );
      expect(info.creators, const [EpubCreator('A')]);
    });
  });

  group('of several', () {
    test('the main title is the title, and all are kept', () {
      final info = _info(
        '<dc:title id="a">A Subtitle</dc:title>'
        '<meta refines="#a" property="title-type">subtitle</meta>'
        '<dc:title>The Title</dc:title>',
      );
      expect(info.title, 'The Title');
      expect(info.titles, ['A Subtitle', 'The Title']);
    });

    test('the date is the one it was published on', () {
      final info = _info(
        '<dc:date opf:event="creation">2010</dc:date><dc:date>1923</dc:date>',
      );
      expect(info.published, '1923');
    });

    test('the series is the collection that says so', () {
      final info = _info(
        '<meta property="belongs-to-collection" id="a">A Shelf</meta>'
        '<meta refines="#a" property="collection-type">set</meta>'
        '<meta property="belongs-to-collection" id="b">A Saga</meta>'
        '<meta refines="#b" property="collection-type">series</meta>'
        '<meta refines="#b" property="group-position">2</meta>',
      );
      expect((info.series, info.seriesIndex), ('A Saga', '2'));
    });
  });

  group('the authors among the creators', () {
    test('leave out whoever only illustrated, translated or edited', () {
      final authors = epubAuthors(const [
        EpubCreator('Writer', role: 'aut'),
        EpubCreator('Pictures', role: 'ILL'),
        EpubCreator('Translator', role: 'trl'),
        EpubCreator('Editor', role: 'edt'),
        EpubCreator('Co-writer'),
      ]);
      expect(authors.map((a) => a.name), ['Writer', 'Co-writer']);
    });

    test('keep them all when none would remain', () {
      final authors = epubAuthors(const [
        EpubCreator('Pictures', role: 'ill'),
        EpubCreator('Translator', role: 'trl'),
      ]);
      expect(authors.map((a) => a.name), ['Pictures', 'Translator']);
    });

    test('keep how each is filed, and a name once', () {
      final authors = epubAuthors(const [
        EpubCreator('Italo Svevo', fileAs: 'Svevo, Italo'),
        EpubCreator('Italo Svevo'),
      ]);
      expect(authors.map((a) => '${a.name}|${a.fileAs}'), [
        'Italo Svevo|Svevo, Italo',
      ]);
    });

    test('a role the book gives that is not a known one is no reason', () {
      final authors = epubAuthors(const [EpubCreator('Someone', role: 'cre')]);
      expect(authors, hasLength(1));
    });
  });
}
