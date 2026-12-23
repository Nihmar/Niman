// A picture written into an EPUB as its cover: what the package says in each
// version, the page that shows it, the old picture kept or taken away, and
// every other file as it was.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/cover/epub_cover_picture.dart';
import 'package:niman/src/epub/cover/epub_cover_plan.dart';
import 'package:niman/src/epub/edit/zip_patch.dart';
import 'package:niman/src/shelf/covers/epub_cover.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

import '../fakes/cover_pictures.dart';
import '../fakes/epub_builder.dart';
import '../fakes/zip_inspect.dart';

const TestChapter _text = (path: 'ch1.xhtml', body: '<p>Once upon a time.</p>');

const String _opf = 'OEBPS/content.opf';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_set_cover_'));
  tearDown(() => dir.deleteSync(recursive: true));

  final old = solidPng(60, 90);
  final jpeg = solidJpeg(300, 480);
  final newJpeg = EpubCoverPicture(
    bytes: jpeg,
    extension: '.jpg',
    width: 300,
    height: 480,
  );
  final png = solidPng(200, 320, green: 200);
  final newPng = EpubCoverPicture(
    bytes: png,
    extension: '.png',
    width: 200,
    height: 320,
  );

  /// Gives [book] the cover; the plan and the two books, before and after.
  ({EpubCoverPlan plan, ZipInspection before, ZipInspection after, String path})
  set(File book, EpubCoverPicture picture) {
    final out = p.join(dir.path, 'out.epub');
    final plan = planEpubCover(
      book.path,
      picture,
      DateTime.utc(2026, 5, 4, 3, 2, 1),
    );
    patchZip(
      book.path,
      plan.replaced,
      out,
      added: plan.added,
      removed: plan.removed,
    );
    return (
      plan: plan,
      before: ZipInspection.read(book.path),
      after: ZipInspection.read(out),
      path: out,
    );
  }

  String at(String name) => p.join(dir.path, name);

  XmlDocument package(ZipInspection book) =>
      XmlDocument.parse(utf8.decode(book.contents[_opf]!));

  /// What the package of [book] says of the cover: the path and the type of
  /// the item its `<meta>` names, and the paths of the items that are
  /// `cover-image`, one after the other.
  ({String? named, String? type, String marked}) said(ZipInspection book) {
    final opf = package(book);
    final items = opf.descendantElements.where((e) => e.localName == 'item');
    final id = opf.descendantElements
        .where(
          (e) => e.localName == 'meta' && e.getAttribute('name') == 'cover',
        )
        .map((e) => e.getAttribute('content'))
        .toList();
    expect(id, hasLength(1));
    // The ids of the items are the ones of the book, and one each.
    final ids = [for (final item in items) item.getAttribute('id')];
    expect(ids.toSet(), hasLength(ids.length));
    final item = items.where((e) => e.getAttribute('id') == id.single).single;
    return (
      named: item.getAttribute('href'),
      type: item.getAttribute('media-type'),
      marked: [
        for (final item in items)
          if ((item.getAttribute('properties') ?? '')
              .split(' ')
              .contains('cover-image'))
            item.getAttribute('href')!,
      ].join(' '),
    );
  }

  /// Every file of the book but [changed] is the bytes it was, its record
  /// and its row too, in the same order, `mimetype` first and stored.
  void expectOthersKept(
    ZipInspection before,
    ZipInspection after,
    Set<String> changed,
  ) {
    final kept = [
      for (final name in before.fileOrder)
        if (!changed.contains(name)) name,
    ];
    expect([
      for (final name in after.fileOrder)
        if (!changed.contains(name)) name,
    ], kept);
    for (final name in kept) {
      expect(after.records[name], before.records[name], reason: name);
      expect(after.rows[name], before.rows[name], reason: name);
    }
    expect(after.fileOrder.first, 'mimetype');
    expect(after.records['mimetype']!.sublist(8, 10), [0, 0]);
    expect(
      ascii.decode(after.records['mimetype']!.sublist(38)),
      'application/epub+zip',
    );
  }

  group('a book with no cover', () {
    test('EPUB 3 gets the item, its cover-image and the meta', () async {
      final book = writeTestEpub(at('a.epub'), chapters: [_text]);
      final done = set(book, newJpeg);
      expect(done.plan.cover, 'OEBPS/cover.jpg');
      expect(done.after.contents['OEBPS/cover.jpg'], jpeg);
      expect(said(done.after), (
        named: 'cover.jpg',
        type: 'image/jpeg',
        marked: 'cover.jpg',
      ));
      expectOthersKept(done.before, done.after, {_opf, 'OEBPS/cover.jpg'});
      expect(await epubCoverPicture(done.path), jpeg);
    });

    test('EPUB 3 says when it was changed, once; EPUB 2 does not', () {
      List<String> modified(ZipInspection book) => [
        for (final e in package(book).descendantElements)
          if (e.getAttribute('property') == 'dcterms:modified') e.innerText,
      ];
      final none = writeTestEpub(at('none.epub'), chapters: [_text]);
      expect(modified(set(none, newJpeg).after), ['2026-05-04T03:02:01Z']);
      final has = writeTestEpub(
        at('has.epub'),
        chapters: [_text],
        metadata:
            '<meta property="dcterms:modified">2001-01-01T00:00:00Z</meta>',
      );
      expect(modified(set(has, newJpeg).after), ['2026-05-04T03:02:01Z']);
      final old = writeTestEpub(
        at('old.epub'),
        chapters: [_text],
        version: '2.0',
      );
      expect(modified(set(old, newJpeg).after), isEmpty);
    });

    test('EPUB 2 gets the item and the meta, and no properties', () async {
      final book = writeTestEpub(
        at('a.epub'),
        chapters: [_text],
        version: '2.0',
        ncx: ncxPoint('One', 'ch1.xhtml'),
        prefix: true,
      );
      final done = set(book, newJpeg);
      final now = said(done.after);
      expect(now.named, 'cover.jpg');
      expect(now.marked, isEmpty);
      expect(
        utf8.decode(done.after.contents[_opf]!),
        allOf(
          contains('<opf:item id="cover-image" '),
          contains('<opf:meta name="cover" content="cover-image"/>'),
        ),
      );
      expect(await epubCoverPicture(done.path), jpeg);
    });

    test('it is given no cover page, and its spine is as it was', () {
      final book = writeTestEpub(at('a.epub'), chapters: [_text]);
      final done = set(book, newJpeg);
      List<String?> spine(ZipInspection book) => [
        for (final e in package(book).descendantElements)
          if (e.localName == 'itemref') e.getAttribute('idref'),
      ];
      expect(spine(done.after), spine(done.before));
    });

    test('a name and an id the book has are not taken', () {
      final book = writeTestEpub(
        at('a.epub'),
        chapters: [
          _text,
          (path: 'ch2.xhtml', body: '<img src="Cover.JPG" alt=""/>'),
        ],
        items:
            '<item id="cover-image" href="ch3.xhtml" '
            'media-type="application/xhtml+xml"/>',
        files: {
          'OEBPS/Cover.JPG': old,
          // Not in the manifest, and in the zip all the same.
          'OEBPS/cover-2.jpg': old,
        },
      );
      final done = set(book, newJpeg);
      expect(done.plan.cover, 'OEBPS/cover-3.jpg');
      expect(done.after.contents['OEBPS/Cover.JPG'], old);
      expect(done.after.contents['OEBPS/cover-2.jpg'], old);
      expect(said(done.after).named, 'cover-3.jpg');
      expect(
        utf8.decode(done.after.contents[_opf]!),
        contains('id="cover-image-2"'),
      );
    });

    test('it goes where the book keeps its pictures', () {
      final book = writeTestEpub(
        at('a.epub'),
        chapters: [_text],
        files: {'OEBPS/my images/map.png': old},
      );
      final done = set(book, newJpeg);
      expect(done.plan.cover, 'OEBPS/my images/cover.jpg');
      expect(said(done.after).named, 'my%20images/cover.jpg');
    });
  });

  group('a book with a cover', () {
    /// A book whose cover is `images/front.png`, shown by its first page.
    File withCover(
      String name, {
      String version = '3.0',
      String page = '<div><img src="images/front.png" alt="Cover"/></div>',
      List<TestChapter> more = const [],
      Map<String, List<int>> files = const {},
      Map<String, String> types = const {},
      String guide = '',
    }) => writeTestEpub(
      at(name),
      version: version,
      chapters: [(path: 'cover.xhtml', body: page), _text, ...more],
      metadata: '<meta name="cover" content="f0"/>',
      files: {'OEBPS/images/front.png': old, ...files},
      types: types,
      guide: guide,
    );

    test('of the same type: the new one takes its place', () async {
      final done = set(withCover('a.epub'), newPng);
      expect(done.plan.cover, 'OEBPS/images/front.png');
      expect(done.plan.added, isEmpty);
      expect(done.plan.removed, isEmpty);
      expect(done.after.contents['OEBPS/images/front.png'], png);
      expect(said(done.after), (
        named: 'images/front.png',
        type: 'image/png',
        marked: 'images/front.png',
      ));
      expectOthersKept(done.before, done.after, {
        _opf,
        'OEBPS/images/front.png',
      });
      expect(await epubCoverPicture(done.path), png);
    });

    test('of another type: the old goes, the page shows the new', () async {
      final done = set(withCover('a.epub', version: '2.0'), newJpeg);
      expect(done.plan.cover, 'OEBPS/images/cover.jpg');
      expect(done.plan.removed, {'OEBPS/images/front.png'});
      expect(
        done.after.contents.containsKey('OEBPS/images/front.png'),
        isFalse,
      );
      expect(said(done.after), (
        named: 'images/cover.jpg',
        type: 'image/jpeg',
        marked: '',
      ));
      // The item is the same one: whatever names it follows.
      expect(utf8.decode(done.after.contents[_opf]!), contains('id="f0"'));
      expect(
        utf8.decode(done.after.contents['OEBPS/cover.xhtml']!),
        utf8
            .decode(done.before.contents['OEBPS/cover.xhtml']!)
            .replaceAll('images/front.png', 'images/cover.jpg'),
      );
      expectOthersKept(done.before, done.after, {
        _opf,
        'OEBPS/cover.xhtml',
        'OEBPS/images/front.png',
        'OEBPS/images/cover.jpg',
      });
      expect(await epubCoverPicture(done.path), jpeg);
    });

    test('used by a chapter too: the old stays, and stays there', () {
      final done = set(
        withCover(
          'a.epub',
          more: const [
            (path: 'ch2.xhtml', body: '<p><img src="images/front.png"/></p>'),
          ],
        ),
        newPng,
      );
      expect(done.plan.cover, 'OEBPS/images/cover.png');
      expect(done.after.contents['OEBPS/images/front.png'], old);
      expect(done.after.contents['OEBPS/images/cover.png'], png);
      expect(said(done.after).marked, 'images/cover.png');
      expect(
        utf8.decode(done.after.contents['OEBPS/cover.xhtml']!),
        contains('src="images/cover.png"'),
      );
      expect(
        done.after.records['OEBPS/ch2.xhtml'],
        done.before.records['OEBPS/ch2.xhtml'],
      );
    });

    test('used by a style sheet, its name escaped: the old stays', () {
      final done = set(
        withCover(
          'a.epub',
          files: {
            'OEBPS/style.css': utf8.encode(
              'body { background: url(images/fron%74.png) }',
            ),
          },
          types: {'OEBPS/style.css': 'text/css'},
        ),
        newJpeg,
      );
      expect(done.after.contents['OEBPS/images/front.png'], old);
      expect(said(done.after).named, 'images/cover.jpg');
    });

    test('the cover-image of another picture is taken from it', () {
      final book = writeTestEpub(
        at('a.epub'),
        chapters: [
          _text,
          (path: 'ch2.xhtml', body: '<img src="front.png" alt=""/>'),
        ],
        items:
            '<item id="front" href="front.png" media-type="image/png" '
            'properties="cover-image"/>',
        files: {'other/x.txt': utf8.encode('x'), 'OEBPS/map.png': old},
      );
      final done = set(book, newJpeg);
      expect(said(done.after).marked, 'cover.jpg');
      expect(
        utf8.decode(done.after.contents[_opf]!),
        contains('<item id="front" href="front.png" media-type="image/png"/>'),
      );
    });

    test('the drawing round it takes the new shape', () {
      final done = set(
        withCover(
          'a.epub',
          page:
              '<svg xmlns="http://www.w3.org/2000/svg" '
              'xmlns:xlink="http://www.w3.org/1999/xlink" width="100%" '
              'height="100%" viewBox="0 0 60 90" preserveAspectRatio="none">\n'
              '<title>Cover</title><image width="60" height="90" '
              'xlink:href="images/front.png"/></svg>',
        ),
        newJpeg,
      );
      expect(
        utf8.decode(done.after.contents['OEBPS/cover.xhtml']!),
        allOf(
          contains('viewBox="0 0 300 480"'),
          contains(
            '<image width="300" height="480" xlink:href="images/cover.jpg"/>',
          ),
          contains('width="100%" height="100%"'),
        ),
      );
    });

    test('a picture given in pixels keeps its width, not its shape', () {
      final done = set(
        withCover(
          'a.epub',
          page: '<img width="600" height="900" src="images/front.png"/>',
        ),
        newJpeg,
      );
      expect(
        utf8.decode(done.after.contents['OEBPS/cover.xhtml']!),
        contains('<img width="600" height="960" src="images/cover.jpg"/>'),
      );
    });

    test('a guide that names the picture itself follows it', () {
      final done = set(
        withCover(
          'a.epub',
          version: '2.0',
          guide:
              '<guide><reference type="cover" title="Cover" '
              'href="images/front.png"/></guide>',
        ),
        newJpeg,
      );
      expect(
        utf8.decode(done.after.contents[_opf]!),
        contains('title="Cover" href="images/cover.jpg"/>'),
      );
    });

    test('set twice, it is the last', () async {
      final first = set(withCover('a.epub'), newJpeg);
      final again = p.join(dir.path, 'again.epub');
      File(first.path).renameSync(again);
      final done = set(File(again), newPng);
      expect(done.plan.cover, 'OEBPS/images/cover.png');
      expect(done.plan.removed, {'OEBPS/images/cover.jpg'});
      expect(await epubCoverPicture(done.path), png);
      expect(done.after.fileOrder.where((name) => name.contains('images/')), [
        'OEBPS/images/cover.png',
      ]);
    });
  });

  group('the cover page of a book that names no cover', () {
    test('a first page that is a picture alone', () async {
      final book = writeTestEpub(
        at('a.epub'),
        chapters: [
          (path: 'front.xhtml', body: '<p>&#160;<img src="a.png"/></p>'),
          _text,
        ],
        files: {'OEBPS/a.png': old},
      );
      final done = set(book, newJpeg);
      expect(done.plan.removed, {'OEBPS/a.png'});
      expect(
        utf8.decode(done.after.contents['OEBPS/front.xhtml']!),
        contains('src="cover.jpg"'),
      );
      expect(await epubCoverPicture(done.path), jpeg);
    });

    test('a first page with words is not one', () {
      final book = writeTestEpub(
        at('a.epub'),
        chapters: [
          (path: 'front.xhtml', body: '<p>Chapter one</p><img src="a.png"/>'),
        ],
        files: {'OEBPS/a.png': old},
      );
      final done = set(book, newJpeg);
      expect(done.after.contents['OEBPS/a.png'], old);
      expectOthersKept(done.before, done.after, {_opf, 'OEBPS/cover.jpg'});
    });

    test('a page the guide calls the cover is one, words or not', () {
      final book = writeTestEpub(
        at('a.epub'),
        version: '2.0',
        chapters: [
          _text,
          (path: 'last.xhtml', body: '<p>A Book</p><img src="a.png"/>'),
        ],
        files: {'OEBPS/a.png': old},
        guide:
            '<guide><reference type="cover" title="Cover" href="last.xhtml"/>\n'
            '</guide>',
      );
      final done = set(book, newJpeg);
      expect(
        utf8.decode(done.after.contents['OEBPS/last.xhtml']!),
        contains('src="cover.jpg"'),
      );
    });

    test('so is one the landmarks call the cover', () {
      final book = writeTestEpub(
        at('a.epub'),
        chapters: [
          _text,
          (path: 'last.xhtml', body: '<p>A Book</p><img src="a.png"/>'),
        ],
        files: {'OEBPS/a.png': old},
        nav:
            '<ol><li><a href="ch1.xhtml">One</a></li></ol></nav>\n'
            '<nav epub:type="landmarks"><ol><li>\n'
            '<a epub:type="cover" href="last.xhtml">Cover</a></li></ol>',
      );
      final done = set(book, newJpeg);
      expect(
        utf8.decode(done.after.contents['OEBPS/last.xhtml']!),
        contains('src="cover.jpg"'),
      );
      expect(done.plan.removed, {'OEBPS/a.png'});
    });
  });

  test('a page in another encoding is written in it', () {
    final book = writeTestEpub(
      at('a.epub'),
      chapters: [(path: 'cover.xhtml', body: ''), _text],
      metadata: '<meta name="cover" content="f0"/>',
      files: {'OEBPS/front.png': old},
      encoded: {
        'cover.xhtml': latin1.encode(
          '<?xml version="1.0" encoding="ISO-8859-1"?>\n'
          '<html xmlns="http://www.w3.org/1999/xhtml"><head><title>Citt\u00e0\n'
          '</title></head><body><img src="front.png"/></body></html>',
        ),
      },
    );
    final done = set(book, newJpeg);
    expect(
      latin1.decode(done.after.contents['OEBPS/cover.xhtml']!),
      allOf(contains('Citt\u00e0'), contains('src="cover.jpg"')),
    );
  });

  test('bytes given are bytes kept: the picture is stored as it is', () {
    final book = writeTestEpub(at('a.epub'), chapters: [_text]);
    final done = set(book, newJpeg);
    final record = done.after.records['OEBPS/cover.jpg']!;
    expect(Uint8List.sublistView(record, 30 + 'OEBPS/cover.jpg'.length), jpeg);
  });
}
