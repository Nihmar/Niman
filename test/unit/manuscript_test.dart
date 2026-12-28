// #1592: the Manuscript — what its Markdown reads as, and that a move writes
// back the same lines in another order; two devices moving different scenes
// merge without a question.
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart' show Note;
import 'package:niman/src/diff/three_way.dart';
import 'package:niman/src/kanban/card_edits.dart';
import 'package:niman/src/kanban/column_edits.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/projects/book_text.dart';
import 'package:niman/src/projects/chapter_edits.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/manuscript_whiteboard.dart';
import 'package:niman/src/projects/project_book.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_list_rows.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';
import 'package:path/path.dart' as p;

const _book = '''
---
type: manuscript
---

What the book is about.

# Part one

The light goes out.

## The keeper

Slow, all fog.

- [[Arrival]]
- [ ] check the tide tables
- [[Scenes/The lamp|The lamp]]

## The harbour

- [[Port Cinder]]

# Part two

## The storm

- [[Wreck]]
''';

List<String> _names(Manuscript book) => [
  for (final chapter in book.chapters) chapter.name,
];

void main() {
  group('the book (#1594)', () {
    String inBook(String text, {int under = 2}) => sceneInBook(
      text,
      number: 3,
      under: under,
      rebase: (href) => href == 'lamp.png' ? '../lamp.png' : null,
    );

    test('a scene keeps nothing that clashes in one text', () {
      expect(
        inBook(
          '# Title\n\nA word[^1], ![lamp](lamp.png "Lamp") and [x](https://x.y).'
          '\n\nUnderlined\n---\n\n- item\n---\n\n[^1]: a note\n\n'
          '```\n# not a title [^1]\n',
        ),
        '### Title\n\nA word[^3-1], ![lamp](../lamp.png "Lamp") and '
        '[x](https://x.y).\n\n#### Underlined\n\n- item\n---\n\n'
        '[^3-1]: a note\n\n```\n# not a title [^1]\n```',
      );
      expect(inBook('###### Deep', under: 3), '###### Deep');
    });

    test('a reference link leads where its own scene says', () {
      expect(
        inBook(
          'See [it][1], ![a *map*][Old  map], [1], [old map][] and '
          '[x](1[1].md "[1]").\n- [x] a [[1]] and `[1]` [none] [it][none]\n\n'
          '[1]: https://a.example\n[old map]: lamp.png "Map"\n',
        ),
        'See [it][3-1], ![a *map*][3-Old  map], [1][3-1], [old map][3-old map] '
        'and [x](1[1].md "[1]").\n- [x] a [[1]] and `[1]` [none] [it][none]\n\n'
        '[3-1]: https://a.example\n[3-old map]: ../lamp.png "Map"',
      );
    });

    test('code in a scene is written as it was', () {
      const code =
          'Not `[^a-z]` nor ``a ` [^b]`` nor \\[^c].\n\n    [^d-f] = x\n\n';
      expect(
        inBook('${code}But `x`[^1] is.\n\n- one\n\n    two[^1]\n\n[^1]: a `y`'),
        '${code}But `x`[^3-1] is.\n\n- one\n\n    two[^3-1]\n\n[^3-1]: a `y`',
      );
    });

    late Directory root;
    setUp(() => root = Directory.systemTemp.createTempSync('niman_book_'));
    tearDown(() => root.deleteSync(recursive: true));

    void write(String path, String text) =>
        File(p.joinAll([root.path, ...path.split('/')]))
          ..createSync(recursive: true)
          ..writeAsStringSync(text);

    String book({bool titles = false}) => bookTextOf((
      root: root.path,
      at: 'Tides/Tides.md',
      front: '',
      titles: titles,
      pieces: [
        (heading: '# Part', scene: null, title: ''),
        (heading: '## One', scene: null, title: ''),
        (heading: null, scene: 'Tides/Scenes/a.md', title: 'a'),
        (heading: null, scene: 'Tides/Scenes/gone.md', title: 'gone'),
        (heading: null, scene: 'Tides/Scenes/b.md', title: 'b'),
        (heading: '## Two', scene: null, title: ''),
        (heading: null, scene: 'Tides/Scenes/b.md', title: 'b'),
      ],
    ));

    test('its scenes follow one another, set apart in a chapter', () {
      write('Tides/Scenes/a.md', '---\ntype: scene\n---\nFirst.\n');
      write('Tides/Scenes/b.md', 'See ![](pic.png), ![](other.png).\n');
      write('Tides/Scenes/pic.png', 'x');
      const b = 'See ![](Scenes/pic.png), ![](other.png).';
      expect(
        book(),
        '# Part\n\n## One\n\nFirst.\n\n* * *\n\n$b\n\n## Two\n\n$b\n',
      );
      expect(book(titles: true), contains('## One\n\n### a\n\nFirst.\n'));
    });

    test('its file has what the project note says of it', () {
      expect(
        bookFront('---\ntitle: The Tides\ntype: project\n---\nText\n'),
        '---\ntitle: The Tides\ntype: manuscript\n---\n',
      );
      expect(bookFront('Text'), '---\ntype: manuscript\n---\n');
    });
  });

  group('laid out on a whiteboard (#1619)', () {
    ResolvedNote note(String path) => ResolvedNote(
      note: Note(
        id: 0,
        path: path,
        parent: 0,
        name: path,
        nameKey: path,
        isDir: false,
        size: 0,
        modified: DateTime(2026),
        created: DateTime(2026),
        pinned: false,
      ),
    );

    test('chapters are groups in their parts, and a lost scene keeps its '
        'link', () {
      final book = Manuscript.of(_book);
      final doc = WhiteboardDocument.parse(
        whiteboardOfManuscript(book, {
          for (final scene in book.scenes)
            scene: scene.text == '[[Wreck]]'
                ? null
                : note('${scene.number}.md'),
        }),
      );
      final outline = WhiteboardOutline.of(doc.nodes);
      expect(
        [
          for (final node in doc.nodes)
            if (!node.isGroup)
              [
                ...outline.groupsAround(node.id).map((group) => group.label),
                node.file ?? node.text,
              ].join(' > '),
        ],
        [
          'Part one > The keeper > 1.md',
          'Part one > The keeper > 2.md',
          'Part one > The harbour > 3.md',
          'Part two > The storm > [[Wreck]]',
        ],
      );
    });

    test('a novel of a hundred scenes has no card over another', () {
      final book = Manuscript.of(
        [
          '## Before',
          '- [[Prologue]]',
          for (var part = 0; part < 3; part++) ...[
            '# Part $part',
            for (var chapter = 0; chapter < 8; chapter++) ...[
              '## Chapter $part.$chapter',
              for (var scene = 0; scene < chapter; scene++)
                '- [[Scene $part.$chapter.$scene]]',
            ],
          ],
          '## Last',
          for (var scene = 0; scene < 15; scene++) '- [[End $scene]]',
        ].join('\n'),
      );
      expect(book.scenes, hasLength(100));
      final doc = WhiteboardDocument.parse(
        whiteboardOfManuscript(book, const {}),
      );
      final outline = WhiteboardOutline.of(doc.nodes);
      Rect box(WhiteboardNode node) =>
          Rect.fromLTWH(node.x, node.y, node.width, node.height);
      final cards = [
        for (final node in doc.nodes)
          if (!node.isGroup) node,
      ];
      final groups = [
        for (final node in doc.nodes)
          if (node.isGroup) node,
      ];
      expect(cards, hasLength(100));
      for (final some in [cards, groups]) {
        for (final (at, one) in some.indexed) {
          for (final other in some.skip(at + 1)) {
            if (outline.groupOf(one.id) == other ||
                outline.groupOf(other.id) == one) {
              continue;
            }
            expect(
              box(one).overlaps(box(other)),
              isFalse,
              reason: '${one.label ?? one.text} ${other.label ?? other.text}',
            );
          }
        }
      }
      // Whole inside its chapter, and read in the order of the book.
      for (final card in cards) {
        final chapter = box(outline.groupOf(card.id)!);
        expect(chapter.expandToInclude(box(card)), chapter);
      }
      expect(
        [
          for (final row in whiteboardListRows(doc))
            if (row is WhiteboardListCard) row.node.text,
        ],
        [for (final scene in book.scenes) scene.text],
      );
    });
  });

  test('chapters, parts and scenes are read, and nothing is dropped', () {
    final book = Manuscript.of(_book);
    expect(book.asides, ['What the book is about.']);
    expect(
      [for (final part in book.parts) part.name],
      ['Part one', 'Part two'],
    );
    expect(book.parts.first.asides, ['The light goes out.']);
    expect(_names(book), ['The keeper', 'The harbour', 'The storm']);
    expect([for (final chapter in book.chapters) chapter.part], [0, 0, 1]);
    expect(book.chapters.first.asides, ['Slow, all fog.']);
    expect(
      [for (final line in book.chapters.first.lines) (line.text, line.number)],
      [
        ('[[Arrival]]', 1),
        ('check the tide tables', 0),
        ('[[Scenes/The lamp|The lamp]]', 2),
      ],
    );
    expect([for (final scene in book.scenes) scene.number], [1, 2, 3, 4]);
  });

  test('a scene added to the last chapter of a part stays in the part', () {
    final next = addCard(_book, 1, '[[Fog]]', box: false);
    expect(
      next,
      _book.replaceFirst(
        '- [[Port Cinder]]\n',
        '- [[Port Cinder]]\n- [[Fog]]\n',
      ),
    );
    expect(Manuscript.of(next).chapters[1].part, 0);
  });

  test('a scene moves and comes back, and the bytes are the same', () {
    for (final text in [_book, _book.replaceAll('\n', '\r\n')]) {
      final moved = moveCard(
        text,
        fromColumn: 0,
        fromCard: 2,
        toColumn: 2,
        toIndex: 0,
      );
      final storm = Manuscript.of(moved).chapters[2];
      expect(storm.lines.first.text, '[[Scenes/The lamp|The lamp]]');
      expect(
        moveCard(moved, fromColumn: 2, fromCard: 0, toColumn: 0, toIndex: 2),
        text,
      );
    }
  });

  group('a chapter moves', () {
    test('with all that is under it, and the same lines are there', () {
      final next = moveChapter(_book, 0, 1, after: true);
      final book = Manuscript.of(next);
      expect(_names(book), ['The harbour', 'The keeper', 'The storm']);
      expect(book.chapters[1].asides, ['Slow, all fog.']);
      expect(book.chapters[1].part, 0);
      expect(next.split('\n')..sort(), _book.split('\n')..sort());
      expect(moveChapter(next, 1, 0), _book);
    });

    test('into another part, and out of the last place of the file', () {
      final into = Manuscript.of(moveChapter(_book, 1, 2));
      expect(_names(into), ['The keeper', 'The harbour', 'The storm']);
      expect([for (final chapter in into.chapters) chapter.part], [0, 1, 1]);
      final first = moveChapter(_book, 2, 0);
      expect(_names(Manuscript.of(first)), [
        'The storm',
        'The keeper',
        'The harbour',
      ]);
      expect(first.split('\n')..sort(), _book.split('\n')..sort());
    });

    test('nowhere when it is there already', () {
      expect(moveChapter(_book, 0, 0), _book);
      expect(moveChapter(_book, 0, 1), _book);
      expect(moveChapter(_book, 1, 0, after: true), _book);
    });

    test('in a file with no last line end, which stays without', () {
      final text = _book.trimRight();
      final next = moveChapter(text, 2, 1);
      expect(next.endsWith('\n'), isFalse);
      expect(
        moveChapter(next, 1, 2, after: true).split('\n')..sort(),
        [...text.split('\n')]..sort(),
      );
    });
  });

  test('a chapter deleted takes its title and its items, not the words', () {
    final next = deleteColumn(_book, 0);
    expect(next, contains('Slow, all fog.'));
    expect(next, contains('# Part one'));
    expect(_names(Manuscript.of(next)), ['The harbour', 'The storm']);
  });

  test('scenes moved on two devices merge with no question', () {
    final here = moveCard(
      _book,
      fromColumn: 0,
      fromCard: 0,
      toColumn: 0,
      toIndex: 1,
    );
    final there = addCard(_book, 2, '[[After]]', box: false);
    final merged = mergeThreeWay(_book, here, there);
    expect(merged.clean, isTrue);
    expect(
      [for (final scene in Manuscript.of(merged.text()).scenes) scene.text],
      [
        '[[Arrival]]',
        '[[Scenes/The lamp|The lamp]]',
        '[[Port Cinder]]',
        '[[Wreck]]',
        '[[After]]',
      ],
    );
  });
}
