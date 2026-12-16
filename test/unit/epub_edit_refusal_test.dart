// Which books may be edited (#1533): the verdict reads the zip's directory
// and `META-INF/` only, and DRM is never worked around.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart' show InputMemoryStream;
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/epub_edit_check.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_zip.dart';
import '../fakes/zip_builder.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_refusal_'));
  tearDown(() => dir.deleteSync(recursive: true));

  EpubEditRefusal? verdict(List<ZipPart> parts) {
    final file = buildZip(parts).writeTo(p.join(dir.path, 'book.epub'));
    return epubEditRefusalOf(file.path);
  }

  Map<String, String> meta(String name, String text) => {name: text};

  group('a book that may be edited', () {
    test('EPUB 2 and EPUB 3', () {
      expect(verdict(epubParts(version: 2)), isNull);
      expect(verdict(epubParts()), isNull);
    });

    test('a streamed zip, with extra fields', () {
      expect(verdict(epubParts(streamed: true, extras: true)), isNull);
    });

    test('obfuscated fonts, by either algorithm', () {
      final parts = epubParts(
        extraFiles: {
          'OEBPS/a.otf': List.filled(2000, 1),
          'OEBPS/b.otf': List.filled(2000, 2),
        },
        metaInf: meta(
          'encryption.xml',
          encryptionXml({
            'OEBPS/a.otf': idpfObfuscation,
            'OEBPS/b.otf': adobeObfuscation,
          }),
        ),
      );
      expect(verdict(parts), isNull);
      final check = checkEpubEdit(p.join(dir.path, 'book.epub'));
      expect(check.obfuscated, {'OEBPS/a.otf', 'OEBPS/b.otf'});
    });

    test('an encryption.xml that lists nothing', () {
      expect(
        verdict(
          epubParts(metaInf: meta('encryption.xml', encryptionXml(const {}))),
        ),
        isNull,
      );
    });
  });

  group('refused', () {
    test('another algorithm than the two obfuscations is DRM', () {
      for (final algorithm in [
        'http://www.w3.org/2001/04/xmlenc#aes128-cbc',
        'http://www.w3.org/2001/04/xmlenc#kw-aes128',
        '',
      ]) {
        expect(
          verdict(
            epubParts(
              metaInf: meta(
                'encryption.xml',
                encryptionXml({
                  'OEBPS/c1.xhtml': algorithm,
                  'OEBPS/f.otf': idpfObfuscation,
                }),
              ),
            ),
          ),
          EpubEditRefusal.protected,
          reason: algorithm,
        );
      }
    });

    test('one DRM file among the obfuscated fonts is enough', () {
      expect(
        verdict(
          epubParts(
            metaInf: meta(
              'encryption.xml',
              encryptionXml({
                'a.otf': idpfObfuscation,
                'b.otf': adobeObfuscation,
                'OEBPS/c3.xhtml': 'http://www.w3.org/2001/04/xmlenc#aes256-cbc',
              }),
            ),
          ),
        ),
        EpubEditRefusal.protected,
      );
    });

    test('an encryption.xml that does not parse is a refusal', () {
      const broken = '<encryption><EncryptedData><CipherData';
      // The reader answers "nothing encrypted" for it, which is right for
      // reading and wrong for writing.
      final file = buildZip(epubParts(metaInf: meta('encryption.xml', broken)))
          .writeTo(p.join(dir.path, 'book.epub'));
      final archive = EpubArchive.open(
        InputMemoryStream(file.readAsBytesSync()),
      );
      expect(archive.encrypted(), isEmpty);
      expect(epubEditRefusalOf(file.path), EpubEditRefusal.protected);
    });

    test('an encryption.xml with a key, or one that names no method', () {
      const xmlenc = 'xmlns:e="http://www.w3.org/2001/04/xmlenc#"';
      const data =
          '<e:EncryptedData><e:CipherData>'
          '<e:CipherReference URI="OEBPS/c1.xhtml"/></e:CipherData>'
          '</e:EncryptedData>';
      for (final text in [
        '<encryption $xmlenc><e:EncryptedKey/></encryption>',
        '<encryption $xmlenc>$data</encryption>',
      ]) {
        expect(
          verdict(epubParts(metaInf: meta('encryption.xml', text))),
          EpubEditRefusal.protected,
        );
      }
    });

    test('a signed book', () {
      expect(
        verdict(epubParts(metaInf: meta('signatures.xml', '<signatures/>'))),
        EpubEditRefusal.signed,
      );
    });

    test('a licensed book: rights.xml, license.lcpl', () {
      for (final name in ['rights.xml', 'license.lcpl']) {
        expect(
          verdict(epubParts(metaInf: meta(name, '<rights/>'))),
          EpubEditRefusal.protected,
          reason: name,
        );
      }
    });

    test('the markers are known in whatever case they are written', () {
      expect(
        verdict(epubParts(metaInf: meta('Signatures.XML', '<a/>'))),
        EpubEditRefusal.signed,
      );
      expect(
        verdict(
          epubParts(
            metaInf: meta('ENCRYPTION.xml', encryptionXml({'x': 'urn:other'})),
          ),
        ),
        EpubEditRefusal.protected,
      );
    });

    test('a zip this writer does not handle', () {
      expect(
        verdict([
          ...epubParts(),
          ZipPart('OEBPS/c1.xhtml', const [1]),
        ]),
        EpubEditRefusal.unsupportedZip,
      );
      expect(
        verdict(
          epubParts()
              .map((part) => ZipPart(part.name, part.content, flags: 1))
              .toList(),
        ),
        EpubEditRefusal.unsupportedZip,
      );
    });

    test('not a zip, a missing file', () {
      final file = File(p.join(dir.path, 'x.epub'))
        ..writeAsBytesSync(List.filled(300, 9));
      expect(epubEditRefusalOf(file.path), EpubEditRefusal.notABook);
      expect(
        epubEditRefusalOf(p.join(dir.path, 'gone.epub')),
        EpubEditRefusal.unreadable,
      );
    });
  });

  test('it runs in an isolate, from the path alone', () async {
    final file = buildZip(epubParts(metaInf: meta('signatures.xml', '<a/>')))
        .writeTo(p.join(dir.path, 'book.epub'));
    final path = file.path;
    expect(
      await Isolate.run(() => epubEditRefusalOf(path)),
      EpubEditRefusal.signed,
    );
  });

  test('it reads the directory and META-INF, not the book', () {
    // The chapters' data is garbage: only what the verdict reads is intact.
    final built = buildZip(epubParts());
    final bytes = Uint8List.fromList(built.bytes);
    final (start, end) = built.records['OEBPS/c1.xhtml']!;
    bytes.fillRange(start + 60, end, 0xEE);
    File(p.join(dir.path, 'book.epub')).writeAsBytesSync(bytes);
    expect(epubEditRefusalOf(p.join(dir.path, 'book.epub')), isNull);
  });
}
