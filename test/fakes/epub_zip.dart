// The parts of a small EPUB 2 or 3, for the tests of what writes a book
// back: hand-made so that each can be given the shape of a real writer's
// zip (data descriptors, extra fields), which `writeTestEpub` does not.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:convert';

import 'zip_builder.dart';

/// The chapters of the test book, by path under `OEBPS/`, and their text.
const Map<String, String> testChapters = {
  'c1.xhtml': '<h1>One</h1><p>First chapter.</p>',
  'c2.xhtml': '<h1>Two</h1><p>Second chapter.</p>',
  'c3.xhtml': '<h1>Three</h1><p>Third chapter.</p>',
};

String chapterXhtml(String body) =>
    '<?xml version="1.0" encoding="UTF-8"?>'
    '<html xmlns="http://www.w3.org/1999/xhtml"><head><title>x</title></head>'
    '<body>$body</body></html>';

/// The parts of an EPUB of [version] 2 or 3, `mimetype` first and stored as
/// the format asks, then the container, the package, the chapters and a
/// picture. [streamed] writes every entry but `mimetype` with a data
/// descriptor, [extras] gives the entries an extra field in both headers,
/// [extraFiles] adds entries (by full path), [metaInf] adds files to
/// `META-INF/`.
List<ZipPart> epubParts({
  int version = 3,
  Map<String, String> chapters = testChapters,
  bool streamed = false,
  bool extras = false,
  Map<String, List<int>> extraFiles = const {},
  Map<String, String> metaInf = const {},
  String identifier = 'urn:uuid:12345678-aaaa-bbbb-cccc-1234567890ab',
}) {
  final manifest = StringBuffer();
  final spine = StringBuffer();
  for (final (i, path) in chapters.keys.indexed) {
    manifest.write(
      '<item id="c$i" href="$path" media-type="application/xhtml+xml"/>',
    );
    spine.write('<itemref idref="c$i"/>');
  }
  final opf =
      '<?xml version="1.0" encoding="UTF-8"?>'
      '<package xmlns="http://www.idpf.org/2007/opf" '
      'version="${version == 2 ? '2.0' : '3.0'}" unique-identifier="id">'
      '<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">'
      '<dc:title>A Test Book</dc:title><dc:identifier id="id">$identifier'
      '</dc:identifier></metadata>'
      '<manifest>$manifest</manifest><spine>$spine</spine></package>';
  ZipPart part(
    String name,
    List<int> content, {
    bool deflate = true,
    bool descriptor = false,
  }) => ZipPart(
    name,
    content,
    deflate: deflate,
    descriptor: descriptor || streamed,
    localExtra: extras ? timestampExtra(1700000000) : const [],
    centralExtra: extras ? timestampExtra(1700000000) : const [],
    externalAttributes: 0x81A40000,
    versionMadeBy: 0x031E,
  );
  return [
    ZipPart('mimetype', ascii.encode('application/epub+zip'), deflate: false),
    part(
      'META-INF/container.xml',
      utf8.encode(
        '<?xml version="1.0"?>'
        '<container version="1.0" '
        'xmlns="urn:oasis:names:tc:opendocument:xmlns:container">'
        '<rootfiles><rootfile full-path="OEBPS/content.opf" '
        'media-type="application/oebps-package+xml"/></rootfiles>'
        '</container>',
      ),
    ),
    for (final MapEntry(key: name, value: text) in metaInf.entries)
      part('META-INF/$name', utf8.encode(text)),
    part('OEBPS/content.opf', utf8.encode(opf)),
    for (final MapEntry(key: path, value: body) in chapters.entries)
      part('OEBPS/$path', utf8.encode(chapterXhtml(body))),
    part(
      'OEBPS/picture.png',
      List.generate(300, (i) => i % 251),
      deflate: false,
    ),
    for (final MapEntry(key: name, value: bytes) in extraFiles.entries)
      part(name, bytes),
  ];
}

/// An `encryption.xml` that lists one `EncryptedData` per [algorithms] entry,
/// each for the file it maps to.
String encryptionXml(Map<String, String> algorithms) {
  final data = StringBuffer();
  for (final MapEntry(key: uri, value: algorithm) in algorithms.entries) {
    data.write(
      '<enc:EncryptedData><enc:EncryptionMethod Algorithm="$algorithm"/>'
      '<enc:CipherData><enc:CipherReference URI="$uri"/></enc:CipherData>'
      '</enc:EncryptedData>',
    );
  }
  return '<?xml version="1.0"?>'
      '<encryption xmlns="urn:oasis:names:tc:opendocument:xmlns:container" '
      'xmlns:enc="http://www.w3.org/2001/04/xmlenc#">$data</encryption>';
}

/// IDPF font obfuscation.
const String idpfObfuscation = 'http://www.idpf.org/2008/embedding';

/// Adobe font obfuscation.
const String adobeObfuscation = 'http://ns.adobe.com/pdf/enc#RC';
