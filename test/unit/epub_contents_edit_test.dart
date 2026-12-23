// The contents list of a book, edited: what is read of it, what can be done
// to it, and what is written in each of the documents it is in (#1539).
//
// XML is written in pieces, and a space between two would be text of the
// book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/contents/contents_damaged.dart';
import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/contents_find.dart';
import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/contents/contents_order.dart';
import 'package:niman/src/epub/contents/contents_rebase.dart';
import 'package:niman/src/epub/contents/contents_tree.dart';
import 'package:niman/src/epub/contents/epub_contents_list.dart';
import 'package:niman/src/epub/contents/epub_contents_plan.dart';
import 'package:niman/src/epub/contents/epub_contents_save.dart';
import 'package:niman/src/epub/edit/epub_save_failure.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_contents_book.dart';

const String _nav =
    '<ol>\n'
    '      <li><a href="one.xhtml">One</a>\n'
    '        <ol>\n'
    '          <li><a href="one.xhtml#inn">The inn</a></li>\n'
    '        </ol>\n'
    '      </li>\n'
    '      <!-- the storm -->\n'
    '      <li class="k" id="n2"><a class="x" href="two.xhtml">Two</a></li>\n'
    '      <li><a href="three.xhtml">Three</a></li>\n'
    '    </ol>';

const String _ncx =
    '\n    <navPoint id="a" playOrder="1">\n'
    '      <navLabel><text>One</text></navLabel>\n'
    '      <content src="one.xhtml"/>\n'
    '      <navPoint id="b" playOrder="2">\n'
    '        <navLabel><text>The inn</text></navLabel>\n'
    '        <content src="one.xhtml#inn"/>\n'
    '      </navPoint>\n'
    '    </navPoint>\n'
    '    <navPoint id="c" class="chapter" playOrder="3">\n'
    '      <navLabel><text>Two</text></navLabel>\n'
    '      <content src="two.xhtml"/>\n'
    '    </navPoint>\n'
    '    <navPoint id="d" playOrder="4">\n'
    '      <navLabel><text>Three</text></navLabel>\n'
    '      <content src="three.xhtml"/>\n'
    '    </navPoint>';

/// A page list whose one page is at the inn's first words, read [order].
String _pages(int order) =>
    '\n  <pageList><pageTarget id="pg1" type="normal" value="1" '
    'playOrder="$order"><navLabel><text>1</text></navLabel>'
    '<content src="one.xhtml#p1"/></pageTarget></pageList>';

/// The numbers of [ncx] are one for each place, as the format has them.
void _expectOrdered(String ncx) {
  final bySrc = <String, String>{};
  for (final match in RegExp(
    '<(?:navPoint|pageTarget)[^>]*playOrder="([^"]*)"[^>]*>'
    '(?:(?!<content).)*<content src="([^"]*)"',
    dotAll: true,
  ).allMatches(ncx)) {
    expect(bySrc.putIfAbsent(match[2]!, () => match[1]!), match[1]);
  }
  expect(bySrc.values.toSet(), hasLength(bySrc.length), reason: ncx);
}

void main() {
  late Directory dir;
  late String path;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('niman_contents_');
    path = p.join(dir.path, 'book.epub');
  });
  tearDown(() => dir.delete(recursive: true));

  /// The book on disk, edited: its files as the plan makes them, with the
  /// plan's own check of them passed.
  BookFiles edited(
    BookFiles files,
    List<ContentsEntry> Function(List<ContentsEntry> entries) edit,
  ) {
    writeBook(path, files);
    final list = readEpubContentsNow(path);
    final plan = planEpubContents(
      path,
      list.digest,
      edit(list.entries),
      contentsChangedAt,
    );
    final now = planned(files, plan);
    writeBook(path, now);
    plan.verify?.call(path, {...plan.replaced, ...plan.added});
    return now;
  }

  String textOf(BookFiles files, String name) =>
      utf8.decode(files['OEBPS/$name']!);

  /// The list as the two documents of [files] give it to a reader.
  List<EpubTocEntry> inNav(BookFiles files, [String name = 'nav.xhtml']) =>
      navContents(textOf(files, name), 'OEBPS/$name');
  List<EpubTocEntry> inNcx(BookFiles files, [String name = 'toc.ncx']) =>
      ncxContents(textOf(files, name), 'OEBPS/$name');

  /// Every file but [names] of `OEBPS/` is as it was.
  void expectOnly(BookFiles was, BookFiles now, Set<String> names) {
    for (final MapEntry(key: name, value: bytes) in was.entries) {
      if (names.contains(name.replaceFirst('OEBPS/', ''))) continue;
      expect(now[name], bytes, reason: name);
    }
  }

  String line(EpubTocEntry e) =>
      '${'  ' * e.depth}${e.title} ${p.posix.basename(e.file)}'
      '${e.fragment.isEmpty ? '' : '#${e.fragment}'}';

  int at(List<ContentsEntry> entries, String title) =>
      entries.indexWhere((entry) => entry.title == title);

  group('what can be done', () {
    ContentsEntry entry(int id, int level) =>
        ContentsEntry(id: id, title: '$id', level: level);
    // 0, 1 (2, 3), 4
    final list = [
      entry(0, 0),
      entry(1, 0),
      entry(2, 1),
      entry(3, 1),
      entry(4, 0),
    ];
    String shape(List<ContentsEntry> entries) =>
        entries.map((e) => '${e.id}:${e.level}').join(' ');

    test('an entry goes out alone, and what it held one level up', () {
      expect(shape(removed(list, 1)), '0:0 2:0 3:0 4:0');
    });

    test('a level more or less, with what is nested in it', () {
      expect(shape(indented(list, 1)), '0:0 1:1 2:2 3:2 4:0');
      expect(canIndent(list, 0), isFalse);
      expect(canIndent(list, 2), isFalse);
      expect(shape(outdented(list, 2)), '0:0 1:0 2:0 3:1 4:0');
      expect(canOutdent(list, 0), isFalse);
      expect(indented(list, 0), same(list));
    });

    test('an entry moves with what is nested in it', () {
      expect(shape(moved(list, 1, 0)), '1:0 2:1 3:1 0:0 4:0');
      expect(shape(moved(list, 1, 5)), '0:0 4:0 1:0 2:1 3:1');
      expect(moved(list, 1, 3), same(list));
      // Among nested ones it is nested too, or they would change parent.
      expect(shape(moved(list, 0, 3)), '1:0 2:1 0:1 3:1 4:0');
    });

    test('a step up or down passes a whole entry, then leaves its parent', () {
      expect(stepUp(list, 0), isNull);
      expect(stepDown(list, 4), isNull);
      expect(shape(moved(list, 4, stepUp(list, 4)!)), '0:0 4:0 1:0 2:1 3:1');
      expect(shape(moved(list, 0, stepDown(list, 0)!)), '1:0 2:1 3:1 0:0 4:0');
      expect(shape(moved(list, 3, stepUp(list, 3)!)), '0:0 1:0 3:1 2:1 4:0');
    });
  });

  group('what is read', () {
    test('every entry, the ones a reader does not show too', () {
      writeBook(
        path,
        contentsBook(
          nav: navFile(
            '<ol><li><span>Part</span><ol><li><a href="one.xhtml">One</a>'
            '</li></ol></li><li><span>Alone</span></li>'
            '<li><a href="gone.xhtml">Gone</a></li>'
            '<li><a href="two.xhtml"></a></li></ol>',
          ),
        ),
      );
      final list = readEpubContentsNow(path);
      expect(list.entries.map((e) => (e.title, e.level, e.target?.file)), [
        ('Part', 0, null),
        ('One', 1, 'OEBPS/one.xhtml'),
        ('Alone', 0, null),
        ('Gone', 0, 'OEBPS/gone.xhtml'),
        ('', 0, 'OEBPS/two.xhtml'),
      ]);
      expect(list.entries.first.opens?.file, 'OEBPS/one.xhtml');
      expect(list.differs, isFalse);
    });

    test('each entry is found in the NCX, which may say something else', () {
      writeBook(path, contentsBook(nav: navFile(_nav), ncx: ncxFile(_ncx)));
      final same = readEpubContentsNow(path);
      expect(same.differs, isFalse);
      expect(same.entries.map((e) => (e.nav, e.ncx)), [
        for (var i = 0; i < 4; i++) (i, i),
      ]);
      writeBook(
        path,
        contentsBook(
          nav: navFile(_nav),
          ncx: ncxFile(
            '<navPoint id="x"><navLabel><text>Second</text></navLabel>'
            '<content src="two.xhtml"/></navPoint>'
            '<navPoint id="y"><navLabel><text>One</text></navLabel>'
            '<content src="one.xhtml"/></navPoint>',
          ),
        ),
      );
      final other = readEpubContentsNow(path);
      expect(other.differs, isTrue);
      expect(other.entries.map((e) => e.ncx), [1, null, 0, null]);
    });

    test('a navigation document that is not XML is refused, not guessed', () {
      writeBook(path, contentsBook(nav: '<html><nav><ol><li></ol>'));
      expect(() => readEpubContentsNow(path), throwsA(isA<ContentsDamaged>()));
    });
  });

  group('both documents', () {
    BookFiles book({String after = ''}) => contentsBook(
      nav: navFile(_nav),
      ncx: ncxFile(_ncx, after: after, depth: '2'),
    );

    test('nothing changed, nothing is written', () {
      final files = book();
      expectOnly(files, edited(files, (entries) => entries), {});
    });

    test('two lists that differ say the same once saved as they are', () {
      final files = contentsBook(
        nav: navFile(_nav),
        ncx: ncxFile(
          '<navPoint id="x"><navLabel><text>Second</text></navLabel>'
          '<content src="two.xhtml"/></navPoint>',
        ),
      );
      final now = edited(files, (entries) => entries);
      expectOnly(files, now, {'toc.ncx', 'content.opf'});
      writeBook(path, now);
      final read = readEpubContentsNow(path);
      expect(read.differs, isFalse);
      expect(read.entries, hasLength(4));
    });

    test('a new title changes that title alone', () {
      final files = book();
      final now = edited(
        files,
        (all) => renamed(all, at(all, 'Two'), 'Two & <a half>'),
      );
      expectOnly(files, now, {'nav.xhtml', 'toc.ncx', 'content.opf'});
      for (final name in ['nav.xhtml', 'toc.ncx']) {
        expect(
          textOf(now, name),
          textOf(
            files,
            name,
          ).replaceFirst('>Two<', '>Two &amp; &lt;a half&gt;<'),
        );
      }
      expect(
        textOf(now, 'content.opf'),
        textOf(
          files,
          'content.opf',
        ).replaceFirst('2020-01-01T00:00:00Z', '2026-12-23T10:30:00Z'),
      );
    });

    test('an entry out of the list takes its own lines and no other', () {
      final files = book();
      final now = edited(files, (all) => removed(all, at(all, 'Two')));
      expect(
        textOf(now, 'nav.xhtml'),
        textOf(files, 'nav.xhtml').replaceFirst(
          '      <!-- the storm -->\n'
              '      <li class="k" id="n2">'
              '<a class="x" href="two.xhtml">Two</a></li>\n',
          '',
        ),
      );
      expect(inNcx(now).map(line), inNav(now).map(line));
      expect(textOf(now, 'toc.ncx'), isNot(contains('id="c"')));
      expect(
        textOf(now, 'toc.ncx'),
        contains('<navPoint id="d" playOrder="3"'),
      );
    });

    test('one put elsewhere keeps its markup, on lines of its new level', () {
      final now = edited(book(), (all) => indented(all, at(all, 'Two')));
      expect(inNav(now).map(line), [
        'One one.xhtml',
        '  The inn one.xhtml#inn',
        '  Two two.xhtml',
        'Three three.xhtml',
      ]);
      expect(
        textOf(now, 'nav.xhtml'),
        contains(
          '          <li><a href="one.xhtml#inn">The inn</a></li>\n'
          '          <!-- the storm -->\n'
          '          <li class="k" id="n2">'
          '<a class="x" href="two.xhtml">Two</a></li>\n'
          '        </ol>\n'
          '      </li>\n',
        ),
      );
      expect(
        textOf(now, 'toc.ncx'),
        contains(
          '      <navPoint id="c" class="chapter" playOrder="3">\n'
          '        <navLabel><text>Two</text></navLabel>\n'
          '        <content src="two.xhtml"/>\n'
          '      </navPoint>\n'
          '    </navPoint>\n',
        ),
      );
    });

    test('the last nested entry takes its list with it', () {
      final now = edited(book(), (all) => removed(all, at(all, 'The inn')));
      expect(
        textOf(now, 'nav.xhtml'),
        contains(
          '<li><a href="one.xhtml">One</a>\n      </li>\n'
          '      <!-- the storm -->',
        ),
      );
      expect(textOf(now, 'toc.ncx'), contains('"dtb:depth" content="1"'));
    });

    test('one nested where nothing was gets a list', () {
      final now = edited(book(), (all) => indented(all, at(all, 'Three')));
      expect(
        textOf(now, 'nav.xhtml'),
        contains(
          'href="two.xhtml">Two</a>\n'
          '        <ol>\n'
          '          <li><a href="three.xhtml">Three</a></li>\n'
          '        </ol>\n'
          '      </li>\n'
          '    </ol>\n',
        ),
      );
      expect(inNcx(now).map(line), inNav(now).map(line));
    });

    test('the page list keeps its numbers, and the entries go round them', () {
      final files = contentsBook(
        nav: navFile(_nav),
        ncx: ncxFile(
          _ncx
              .replaceFirst('playOrder="4"', 'playOrder="5"')
              .replaceFirst('playOrder="3"', 'playOrder="4"'),
          after: _pages(3),
        ),
      );
      List<String?> orders(BookFiles files) => [
        for (final match in RegExp(
          'playOrder="(.)"',
        ).allMatches(textOf(files, 'toc.ncx')))
          match[1],
      ];
      final now = edited(files, (all) => removed(all, at(all, 'Two')));
      expect(textOf(now, 'toc.ncx'), contains(_pages(3)));
      expect(orders(now), ['1', '2', '5', '3']);
      // The number that is free again is the next new entry's there.
      final again = edited(
        now,
        (all) => inserted(
          all,
          2,
          const ContentsEntry(
            id: 90,
            title: 'Rain',
            level: 0,
            target: (file: 'OEBPS/two.xhtml', fragment: ''),
          ),
        ),
      );
      expect(orders(again), ['1', '2', '4', '5', '3']);
      // With none left between its neighbours it has none.
      final none = edited(
        again,
        (all) => inserted(
          all,
          2,
          const ContentsEntry(
            id: 90,
            title: 'Rain',
            level: 0,
            target: (file: 'OEBPS/two.xhtml', fragment: 'x'),
          ),
        ),
      );
      expect(orders(none), ['1', '2', '4', '5', '3']);
    });

    test('an entry at a page takes the number of the page', () {
      final now = edited(
        book(after: _pages(5)),
        (all) => inserted(
          all,
          2,
          const ContentsEntry(
            id: 90,
            title: 'Night',
            level: 1,
            target: (file: 'OEBPS/one.xhtml', fragment: 'p1'),
          ),
        ),
      );
      expect(
        textOf(now, 'toc.ncx'),
        contains('<navPoint id="navPoint-1" playOrder="5">'),
      );
    });

    test('lists that did not agree say the same once saved', () {
      final files = contentsBook(
        nav: navFile(_nav),
        ncx: ncxFile(
          '\n    <navPoint id="x" playOrder="1"><navLabel><text>Second</text>'
          '</navLabel><content src="two.xhtml"/></navPoint>'
          '\n    <navPoint id="y" playOrder="2"><navLabel><text>One</text>'
          '</navLabel><content src="one.xhtml"/></navPoint>',
        ),
      );
      final now = edited(files, (all) => renamed(all, 0, 'Uno'));
      expect(inNcx(now).map(line), inNav(now).map(line));
      expect(inNcx(now).map((e) => e.title), [
        'Uno',
        'The inn',
        'Two',
        'Three',
      ]);
      expect(
        textOf(now, 'toc.ncx'),
        contains('<navPoint id="x" playOrder="3">'),
      );
    });
  });

  group('one document', () {
    test('an EPUB 3 with the navigation document only gets no NCX', () {
      final files = contentsBook(nav: navFile(_nav));
      final now = edited(files, (all) => moved(all, at(all, 'Three'), 0));
      expect(now.keys, files.keys);
      expect(inNav(now).first.title, 'Three');
    });

    test('an EPUB 2 has its NCX changed, and says nothing of the date', () {
      final files = contentsBook(ncx: ncxFile(_ncx), version: '2.0');
      final now = edited(files, (all) => removed(all, 0));
      expectOnly(files, now, {'toc.ncx'});
      expect(inNcx(now).map(line), [
        'The inn one.xhtml#inn',
        'Two two.xhtml',
        'Three three.xhtml',
      ]);
    });

    const fresh = [
      ContentsEntry(
        id: 1,
        title: 'Salt',
        level: 0,
        target: (file: 'OEBPS/one.xhtml', fragment: ''),
      ),
      ContentsEntry(
        id: 2,
        title: 'Inn',
        level: 1,
        target: (file: 'OEBPS/one.xhtml', fragment: 'inn'),
      ),
    ];

    test('an EPUB 3 with none gets a navigation document', () {
      final now = edited(contentsBook(language: 'it'), (_) => fresh);
      expect(
        textOf(now, 'nav.xhtml'),
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<!DOCTYPE html>\n'
        '<html xmlns="http://www.w3.org/1999/xhtml" '
        'xmlns:epub="http://www.idpf.org/2007/ops" lang="it" xml:lang="it">\n'
        '  <head>\n'
        '    <title>Salt &amp; sand</title>\n'
        '  </head>\n'
        '  <body>\n'
        '    <nav epub:type="toc">\n'
        '      <ol>\n'
        '        <li><a href="one.xhtml">Salt</a>\n'
        '          <ol>\n'
        '            <li><a href="one.xhtml#inn">Inn</a></li>\n'
        '          </ol>\n'
        '        </li>\n'
        '      </ol>\n'
        '    </nav>\n'
        '  </body>\n'
        '</html>\n',
      );
      final opf = textOf(now, 'content.opf');
      expect(
        opf,
        contains(
          '\n    <item id="nav" href="nav.xhtml" '
          'media-type="application/xhtml+xml" properties="nav"/>\n',
        ),
      );
      expect(opf, isNot(contains('idref="nav"')));
      expect(readEpub(path, p.join(dir.path, 'x')).contents, hasLength(2));
    });

    test('an EPUB 2 with none gets an NCX the spine names', () {
      final now = edited(contentsBook(version: '2.0'), (_) => fresh);
      final ncx = textOf(now, 'toc.ncx');
      expect(ncx, contains('<meta name="dtb:uid" content="urn:uuid:1"/>'));
      expect(ncx, contains('<meta name="dtb:depth" content="2"/>'));
      expect(ncx, contains('<text>Salt &amp; sand</text>'));
      expect(
        ncx,
        contains(
          '\n    <navPoint id="navPoint-1" playOrder="1">'
          '<navLabel><text>Salt</text></navLabel>'
          '<content src="one.xhtml"/>'
          '\n      <navPoint id="navPoint-2" playOrder="2">',
        ),
      );
      final opf = textOf(now, 'content.opf');
      expect(opf, contains('<spine toc="ncx">'));
      expect(opf, contains('media-type="application/x-dtbncx+xml"/>'));
    });

    test('a list is put in a navigation document that has none', () {
      for (final body in ['<h1>Hi</h1>', '<nav epub:type="toc"/>']) {
        final now = edited(contentsBook(nav: chapterFile(body)), (_) => fresh);
        expect(inNav(now), hasLength(2), reason: body);
      }
    });
  });

  group('how books write it', () {
    test('a label with no link stays one, and opens at its first entry', () {
      final files = contentsBook(
        nav: navFile(
          '<ol><li><span>Part</span><ol><li><a href="one.xhtml">One</a></li>'
          '<li><a href="two.xhtml">Two</a></li></ol></li></ol>',
        ),
        ncx: ncxFile(
          '<navPoint id="a"><navLabel><text>Part</text></navLabel>'
          '<content src="one.xhtml"/>'
          '<navPoint id="b"><navLabel><text>One</text></navLabel>'
          '<content src="one.xhtml"/></navPoint>'
          '<navPoint id="c"><navLabel><text>Two</text></navLabel>'
          '<content src="two.xhtml"/></navPoint></navPoint>',
        ),
      );
      final now = edited(files, (all) => removed(all, 1));
      expect(textOf(now, 'nav.xhtml'), contains('<li><span>Part</span><ol>'));
      expect(inNcx(now).map(line), ['Part two.xhtml', '  Two two.xhtml']);
      expect(textOf(now, 'toc.ncx'), isNot(contains('playOrder')));
      // With nothing under it, it is a link: no reader lists a bare label.
      final bare = edited(now, (all) => removed(all, 1));
      expect(
        textOf(bare, 'nav.xhtml'),
        contains('<li><a href="two.xhtml">Part</a></li>'),
      );
    });

    test('prefixes, other folders and names that are encoded', () {
      final files = contentsBook(
        chapters: const {
          'text/Capítulo 1.xhtml': '<h1>Uno</h1><p>x</p>',
          'text/b.xhtml': '<h1>Dos</h1><p>y</p>',
        },
        version: '2.0',
        ncxPath: 'toc/book.ncx',
        ncx:
            '<ncx:ncx xmlns:ncx="http://www.daisy.org/z3986/2005/ncx/">'
            '<ncx:navMap><ncx:navPoint id="a" playOrder="1"><ncx:navLabel>'
            '<ncx:text>Dos</ncx:text></ncx:navLabel>'
            '<ncx:content src="../text/b.xhtml"/></ncx:navPoint></ncx:navMap>'
            '</ncx:ncx>',
      );
      final now = edited(
        files,
        (all) => inserted(
          all,
          0,
          const ContentsEntry(
            id: 9,
            title: 'Uno',
            level: 0,
            target: (file: 'OEBPS/text/Capítulo 1.xhtml', fragment: ''),
          ),
        ),
      );
      expect(
        textOf(now, 'toc/book.ncx'),
        contains(
          '<ncx:navPoint id="navPoint-1" playOrder="1"><ncx:navLabel>'
          '<ncx:text>Uno</ncx:text></ncx:navLabel>'
          '<ncx:content src="../text/Cap%C3%ADtulo%201.xhtml"/>'
          '</ncx:navPoint><ncx:navPoint id="a" playOrder="2">',
        ),
      );
      expect(
        inNcx(now, 'toc/book.ncx').first.file,
        'OEBPS/text/Capítulo 1.xhtml',
      );
    });

    test('titles in a CDATA section, with entities, and in pieces', () {
      final files = contentsBook(
        nav: navFile(
          '<ol><li><a href="one.xhtml"><b>1.</b> The&#160;inn</a></li>'
          '<li><a href="two.xhtml"><span class="t"><![CDATA[A & B]]></span></a>'
          '</li></ol>',
        ),
      );
      final now = edited(files, (all) {
        expect(all.map((e) => e.title), ['1. The inn', 'A & B']);
        return renamed(renamed(all, 0, '1. The road'), 1, 'B & A');
      });
      final nav = textOf(now, 'nav.xhtml');
      expect(nav, contains('<b>1.</b> The road</a>'));
      expect(nav, contains('<span class="t">B &amp; A</span>'));
    });

    test('UTF-16 and Windows-1252 files stay so', () {
      Uint8List utf16(String text) => Uint8List.fromList([
        0xFF,
        0xFE,
        for (final unit in text.codeUnits) ...[unit & 0xFF, unit >> 8],
      ]);
      final files = contentsBook(
        nav: utf16(navFile(_nav).replaceFirst('UTF-8', 'UTF-16')),
        ncx: latin1.encode(
          ncxFile(_ncx)
              .replaceFirst('UTF-8', 'windows-1252')
              .replaceFirst('>Three<', '>Perché<'),
        ),
      );
      final now = edited(files, (all) => renamed(all, 0, 'Città'));
      final nav = now['OEBPS/nav.xhtml']!;
      expect(nav.sublist(0, 2), [0xFF, 0xFE]);
      final ncx = latin1.decode(now['OEBPS/toc.ncx']!);
      expect(ncx, contains('>Città<'));
      expect(ncx, contains('windows-1252'));
    });

    test('CRLF files keep their line ends', () {
      final files = contentsBook(
        nav: navFile(_nav).replaceAll('\n', '\r\n'),
        ncx: ncxFile(_ncx).replaceAll('\n', '\r\n'),
      );
      final now = edited(files, (all) => indented(all, at(all, 'Three')));
      for (final name in ['nav.xhtml', 'toc.ncx']) {
        final bare = RegExp(r'(?<!\r)\n').hasMatch(textOf(now, name));
        expect(bare, isFalse, reason: name);
      }
    });

    test('the navigation document read as a page shows the new list', () {
      edited(
        contentsBook(nav: navFile(_nav), navInSpine: true),
        (all) => renamed(all, 0, 'Uno'),
      );
      expect(readEpub(path, p.join(dir.path, 'x')).markdown, contains('Uno'));
    });
  });

  group('places in the text', () {
    /// The place whose words have [words].
    ContentsHere here(String file, String words) {
      for (var line = 0; line < 100; line++) {
        final found = contentsHereNow(path, 'OEBPS/$file', line, null)!;
        if (found.spot.title.contains(words)) return found;
      }
      fail('"$words" is not in $file');
    }

    test('an `id` is used, a missing one is added, and nothing else', () {
      final files = contentsBook(nav: navFile(_nav), ncx: ncxFile(_ncx));
      writeBook(path, files);
      expect(here('one.xhtml', 'It begins').spot.place, isNotNull);
      expect(here('one.xhtml', 'A long night').spot.target, (
        file: 'OEBPS/one.xhtml',
        fragment: 'p1',
      ));
      expect(here('two.xhtml', 'Two').spot.target?.fragment, '');
      final road = here('one.xhtml', 'The road');
      expect((road.spot.rank, road.onlyStart), (2, false));
      final now = edited(
        files,
        (all) => inserted(all, 2, road.spot.entry(50, level: 1)),
      );
      expect(
        textOf(now, 'one.xhtml'),
        textOf(
          files,
          'one.xhtml',
        ).replaceFirst('<h2>The road', '<h2 id="toc-1">The road'),
      );
      expect(inNav(now)[2].fragment, 'toc-1');
      expect(inNcx(now).map(line), inNav(now).map(line));
      expectOnly(files, now, {
        'one.xhtml',
        'nav.xhtml',
        'toc.ncx',
        'content.opf',
      });
    });

    test('text that moved since is told, not marked somewhere else', () {
      final files = contentsBook(nav: navFile(_nav));
      writeBook(path, files);
      final road = here('one.xhtml', 'The road');
      final list = readEpubContentsNow(path);
      files['OEBPS/one.xhtml'] = utf8.encode(
        textOf(files, 'one.xhtml').replaceFirst('<h1>', '<p>New.</p><h1>'),
      );
      writeBook(path, files);
      expect(
        () => planEpubContents(
          path,
          list.digest,
          inserted(list.entries, 2, road.spot.entry(50, level: 1)),
          contentsChangedAt,
        ),
        throwsA(isA<EpubChangedOnDisk>()),
      );
      // Found again, it is where it says what it said.
      final again = contentsRelocatedNow(path, [
        road.spot.entry(50, level: 1),
        road.spot
            .entry(51, level: 1)
            .placed(
              target: null,
              place: (file: 'OEBPS/one.xhtml', line: 4, text: 'Gone.'),
            ),
      ]);
      expect(again.first.place?.line, road.spot.line + 2);
      expect(again.last.place, isNull);
      expect(again.last.target, (file: 'OEBPS/one.xhtml', fragment: ''));
    });

    test('a chapter that cannot be patched offers its start', () {
      final files = contentsBook(nav: navFile(_nav));
      files['OEBPS/two.xhtml'] = utf8.encode(
        chapterFile('<h1>Two</h1><p>Then <br> it rains.</p><h2>Later</h2>'),
      );
      writeBook(path, files);
      final later = here('two.xhtml', 'Later');
      expect(later.onlyStart, isTrue);
      expect(later.spot.target, (file: 'OEBPS/two.xhtml', fragment: ''));
    });

    test('a long paragraph gives its first words', () {
      writeBook(
        path,
        contentsBook(
          nav: navFile(_nav),
          chapters: {
            'one.xhtml':
                '<h1>One</h1><p>So <ruby>it<rt>x</rt></ruby> was<br/>that '
                '${'many words ' * 12}</p>',
          },
        ),
      );
      final title = here('one.xhtml', 'So it was').spot.title;
      expect(title, startsWith('So it was that many words'));
      expect(title, endsWith('…'));
      expect(title.length, lessThanOrEqualTo(61));
    });

    test('the headings no entry opens at, put where they are read', () {
      writeBook(path, contentsBook(nav: navFile(_nav)));
      final list = readEpubContentsNow(path);
      final found = contentsHeadingsNow(path);
      expect(found.map((c) => c.headings.length), [3, 1, 1]);
      final order = ContentsOrder(list.spine, {
        for (final chapter in found) chapter.file: chapter.chapter,
      });
      final all = [for (final chapter in found) ...chapter.headings];
      final spots = order.notIn(list.entries, all);
      expect(spots.map((s) => s.title), ['The road']);
      final now = order.withSpots(list.entries, spots, id: 100);
      expect(now.map((e) => (e.title, e.level, e.fromText)), [
        ('One', 0, false),
        ('The inn', 1, false),
        ('The road', 1, true),
        ('Two', 0, false),
        ('Three', 0, false),
      ]);
      // A book with no list gets all of them, nested as they are.
      expect(
        order.withSpots(const [], all, id: 0).map((e) => (e.title, e.level)),
        [('One', 0), ('The inn', 1), ('The road', 1), ('Two', 0), ('Three', 0)],
      );
    });
  });

  test('a list changed on both sides keeps what was done here', () {
    ContentsEntry entry(int id, String title, String file, {int level = 0}) =>
        ContentsEntry(
          id: id,
          title: title,
          level: level,
          target: (file: file, fragment: ''),
          nav: id,
        );
    EpubContentsList list(String digest, List<ContentsEntry> entries) =>
        EpubContentsList(entries: entries, spine: const [], digest: digest);
    final was = list('1', [
      entry(0, 'A', 'a'),
      entry(1, 'B', 'b'),
      entry(2, 'C', 'c'),
      entry(3, 'D', 'd'),
    ]);
    // Here: D first, B called Bee, C out. There: A is Ay, D is out, E is in.
    var now = moved(was.entries, 3, 0);
    now = renamed(now, 2, 'Bee');
    now = removed(now, 3);
    final fresh = list('2', [
      entry(0, 'Ay', 'a'),
      entry(1, 'E', 'e'),
      entry(2, 'B', 'b'),
      entry(3, 'C', 'c'),
    ]);
    final merged = rebasedContents(was: was, now: now, fresh: fresh, id: 10);
    expect(merged.entries.map((e) => (e.title, e.nav)), [
      ('Ay', 0),
      ('E', 1),
      ('Bee', 2),
    ]);
    // An entry has the number it had, for the next time.
    expect(merged.book.entries.map((e) => e.id), [0, 10, 1, 2]);
    expect((merged.book.digest, merged.next), ('2', 11));
    expect(
      rebasedContents(
        was: merged.book,
        now: merged.entries,
        fresh: fresh,
        id: 11,
      ).entries,
      merged.entries,
    );
  });

  test('whatever is done to a list, both documents say it', () {
    final random = Random(1539);
    final targets = <EpubTarget>[
      (file: 'OEBPS/one.xhtml', fragment: ''),
      (file: 'OEBPS/one.xhtml', fragment: 'inn'),
      (file: 'OEBPS/one.xhtml', fragment: 'p1'),
      (file: 'OEBPS/two.xhtml', fragment: ''),
      (file: 'OEBPS/three.xhtml', fragment: ''),
    ];
    final books = [
      contentsBook(
        nav: navFile(_nav),
        ncx: ncxFile(_ncx, after: _pages(5)),
      ),
      contentsBook(
        nav: navFile(
          '<ol><li><span>Part</span><ol><li><a href="one.xhtml">One</a></li>'
          '</ol></li><li><p><a href="two.xhtml">Two</a></p></li></ol>',
        ),
        ncx: ncxFile(_ncx),
      ),
      contentsBook(nav: navFile(_nav.replaceAll(RegExp(r'\n *'), ''))),
      contentsBook(ncx: ncxFile(_ncx), version: '2.0'),
      contentsBook(),
    ];
    var made = 1000;
    ContentsEntry another() => ContentsEntry(
      id: ++made,
      title: 'N$made',
      level: random.nextInt(3),
      target: targets[random.nextInt(targets.length)],
    );
    List<ContentsEntry> step(List<ContentsEntry> list) {
      if (list.isEmpty) return inserted(list, 0, another());
      final at = random.nextInt(list.length);
      final to = random.nextInt(list.length + 1);
      return switch (random.nextInt(6)) {
        0 => list.length == 1 ? list : removed(list, at),
        1 => renamed(list, at, 'T${++made} & co'),
        2 => indented(list, at),
        3 => outdented(list, at),
        4 => moved(list, at, to),
        _ => inserted(list, to, another()),
      };
    }

    /// What of [name] is not the list: it has to stay as it is.
    String? part(BookFiles files, String name, String from, String to) {
      final bytes = files['OEBPS/$name'];
      if (bytes == null) return null;
      final text = utf8.decode(bytes);
      final start = text.indexOf(from);
      return start < 0 ? null : text.substring(start, text.indexOf(to, start));
    }

    for (var round = 0; round < 60; round++) {
      var files = books[round % books.length];
      for (var save = 0; save < 3; save++) {
        final was = files;
        late List<ContentsEntry> asked;
        files = edited(files, (entries) {
          asked = entries;
          for (var i = random.nextInt(6); i >= 0; i--) {
            asked = step(asked);
            expect(nestsWell(asked), isTrue);
          }
          return asked;
        });
        final reason = 'round $round save $save\n${asked.join('\n')}';
        final read = readEpubContentsNow(path);
        expect(read.differs, isFalse, reason: reason);
        expect(
          read.entries.map((e) => (e.title, e.level)),
          asked.map((e) => (e.title, e.level)),
          reason: reason,
        );
        expect(
          [for (var i = 0; i < asked.length; i++) landingOf(read.entries, i)],
          [for (var i = 0; i < asked.length; i++) landingOf(asked, i)],
          reason: reason,
        );
        expectOnly(was, files, {'nav.xhtml', 'toc.ncx', 'content.opf'});
        if (files['OEBPS/toc.ncx'] != null) {
          _expectOrdered(textOf(files, 'toc.ncx'));
        }
        for (final (name, from, to) in [
          ('nav.xhtml', '<nav epub:type="page-list">', '</html>'),
          ('nav.xhtml', '<nav epub:type="landmarks"', '</h1>'),
          ('toc.ncx', '<pageList>', '</ncx>'),
        ]) {
          final kept = part(was, name, from, to);
          if (kept != null) expect(part(files, name, from, to), kept);
        }
      }
    }
  });
}
