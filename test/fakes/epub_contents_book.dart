// A book for the tests of its contents list (#1539): its files as text, each
// of the shape the test gives it, and what a plan makes of them.
//
// XML is written in pieces, and a space between two would be text of the
// book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_plan.dart';

/// When the tests change a book.
final DateTime contentsChangedAt = DateTime.utc(2026, 12, 23, 10, 30);

/// The files of a zip, by their paths.
typedef BookFiles = Map<String, Uint8List>;

/// The chapters most tests read: the first has three headings, one with an
/// `id`, and a paragraph with one.
const Map<String, String> contentsChapters = {
  'one.xhtml':
      '<h1>One</h1><p>It begins here.</p>\n'
      '<h2 id="inn">The inn</h2><p id="p1">A long night.</p>\n'
      '<h2>The road</h2><p>And they <em>walked</em> on.</p>',
  'two.xhtml': '<h1>Two</h1><p>Then it rains.</p>',
  'three.xhtml': '<h1>Three</h1><p>The end.</p>',
};

/// A book whose package is `OEBPS/content.opf`, of the chapters [chapters]
/// (their bodies, by their paths beside it). [nav] and [ncx] are whole files,
/// a text or its bytes; [navPath] and [ncxPath] say where they are.
BookFiles contentsBook({
  Map<String, String> chapters = contentsChapters,
  Object? nav,
  Object? ncx,
  String version = '3.0',
  String navPath = 'nav.xhtml',
  String ncxPath = 'toc.ncx',
  bool navInSpine = false,
  String language = 'en',
}) {
  Uint8List bytes(Object text) =>
      text is String ? utf8.encode(text) : text as Uint8List;
  String href(String path) =>
      path.split('/').map(Uri.encodeComponent).join('/');
  String item(String id, String path, String type, [String more = '']) =>
      '    <item id="$id" href="${href(path)}"$more media-type="$type"/>\n';
  const page = 'application/xhtml+xml';
  final items = [
    for (final (index, path) in chapters.keys.indexed)
      item('c$index', path, page),
    if (nav != null) item('nav', navPath, page, ' properties="nav"'),
    if (ncx != null) item('ncx', ncxPath, 'application/x-dtbncx+xml'),
  ].join();
  final spine = [
    if (navInSpine) '    <itemref idref="nav"/>\n',
    for (var i = 0; i < chapters.length; i++) '    <itemref idref="c$i"/>\n',
  ].join();
  final modified = version == '3.0'
      ? '    <meta property="dcterms:modified">2020-01-01T00:00:00Z</meta>\n'
      : '';
  return {
    'mimetype': utf8.encode('application/epub+zip'),
    'META-INF/container.xml': utf8.encode(
      '<?xml version="1.0"?>\n'
      '<container version="1.0" '
      'xmlns="urn:oasis:names:tc:opendocument:xmlns:container">\n'
      '  <rootfiles><rootfile full-path="OEBPS/content.opf" '
      'media-type="application/oebps-package+xml"/></rootfiles>\n'
      '</container>\n',
    ),
    'OEBPS/content.opf': utf8.encode(
      '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<package xmlns="http://www.idpf.org/2007/opf" version="$version" '
      'unique-identifier="uid" '
      'xmlns:dc="http://purl.org/dc/elements/1.1/">\n'
      '  <metadata>\n'
      '    <dc:identifier id="other">urn:isbn:9</dc:identifier>\n'
      '    <dc:identifier id="uid"> urn:uuid:1 </dc:identifier>\n'
      '    <dc:title>Salt &amp; sand</dc:title>\n'
      '    <dc:language>$language</dc:language>\n$modified'
      '  </metadata>\n'
      '  <manifest>\n$items  </manifest>\n'
      '  <spine${ncx == null ? '' : ' toc="ncx"'}>\n$spine  </spine>\n'
      '</package>\n',
    ),
    for (final MapEntry(key: path, value: body) in chapters.entries)
      'OEBPS/$path': utf8.encode(chapterFile(body)),
    if (nav != null) 'OEBPS/$navPath': bytes(nav),
    if (ncx != null) 'OEBPS/$ncxPath': bytes(ncx),
  };
}

/// A chapter's file around [body].
String chapterFile(String body) =>
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<html xmlns="http://www.w3.org/1999/xhtml" '
    'xmlns:epub="http://www.idpf.org/2007/ops">\n'
    '<head><title>x</title></head>\n<body>$body</body>\n</html>\n';

/// A navigation document with [list] in its contents, landmarks before it
/// and a page list after it.
String navFile(String list) =>
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<!DOCTYPE html>\n'
    '<html xmlns="http://www.w3.org/1999/xhtml" '
    'xmlns:epub="http://www.idpf.org/2007/ops">\n'
    '<head><title>Contents</title></head>\n'
    '<body>\n'
    '  <nav epub:type="landmarks" hidden=""><ol>'
    '<li><a epub:type="bodymatter" href="one.xhtml">Start</a></li></ol></nav>\n'
    '  <nav epub:type="toc" id="toc">\n'
    '    <h1>Contents</h1>\n'
    '    $list\n'
    '  </nav>\n'
    '  <nav epub:type="page-list"><ol>'
    '<li><a href="one.xhtml#p1">1</a></li></ol></nav>\n'
    '</body>\n'
    '</html>\n';

/// An NCX with [points] in its `navMap`, and [after] after it.
String ncxFile(String points, {String after = '', String depth = '1'}) =>
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<!DOCTYPE ncx PUBLIC "-//NISO//DTD ncx 2005-1//EN" '
    '"http://www.daisy.org/z3986/2005/ncx-2005-1.dtd">\n'
    '<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1">\n'
    '  <head>\n'
    '    <meta name="dtb:uid" content="urn:uuid:1"/>\n'
    '    <meta name="dtb:depth" content="$depth"/>\n'
    '  </head>\n'
    '  <docTitle><text>Salt</text></docTitle>\n'
    '  <navMap>$points\n  </navMap>$after\n'
    '</ncx>\n';

/// Writes [files] as the zip at [path].
File writeBook(String path, BookFiles files) {
  final archive = Archive();
  for (final MapEntry(key: name, value: content) in files.entries) {
    archive.add(
      name == 'mimetype'
          ? ArchiveFile.noCompress(name, content.length, content)
          : ArchiveFile.bytes(name, content),
    );
  }
  return File(path)..writeAsBytesSync(ZipEncoder().encodeBytes(archive));
}

/// [files] as [plan] changes them.
BookFiles planned(BookFiles files, EpubRewritePlan plan) => {
  for (final MapEntry(key: name, value: content) in files.entries)
    if (!plan.removed.contains(name)) name: plan.replaced[name] ?? content,
  ...plan.added,
};
