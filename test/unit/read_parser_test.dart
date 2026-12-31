// The read view's reading of a block: its node of the tree, and each
// leaf's inline text read by our own parser (docs/records/block-tree.md,
// phase 5).
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/memory_reclaim.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_node.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/inline/inline_node.dart';
import 'package:niman/src/markdown/read_block.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/table/markdown_table.dart';

/// Every block of [text], read.
List<ReadBlock> _read(String text) {
  final buffer = SourceBuffer.fromText(text);
  final parser = ReadParser();
  return [
    for (final block in BlockScanner(buffer).index.blocks)
      parser.of(block, buffer),
  ];
}

/// The leaves of [block], in order.
List<ReadLeaf> _leaves(ReadBlock block) {
  final out = <ReadLeaf>[];
  void visit(BlockNode node) {
    switch (node) {
      case QuoteNode(:final children) ||
          ItemNode(:final children) ||
          FootnoteNode(:final children) ||
          ColumnNode(:final children):
        children.forEach(visit);
      case ListNode(:final items):
        items.forEach(visit);
      case ColumnsNode(:final columns):
        columns.forEach(visit);
      case LeafNode():
        out.add(block.leaf(node));
    }
  }

  visit(block.node);
  return out;
}

/// The inline text of the first leaf of the first block of [text].
String _inline(String text) => _leaves(_read(text).first).first.inline!.text;

void main() {
  group('a leaf is read without its syntax', () {
    test("a paragraph's lines lose their leading white space", () {
      expect(_inline('  a\n   b  '), 'a\nb');
    });

    test("a heading's marks are off", () {
      expect(_inline('## Title ##'), 'Title');
      expect(_inline('Title\n==='), 'Title');
    });

    test("an item's marker and indent, a quote's marks", () {
      expect(_inline('- a\n  b'), 'a\nb');
      expect(_inline('> a\n> b'), 'a\nb');
    });

    test('the definitions a paragraph starts with', () {
      final blocks = _read('[a]: /u\n\n[x][a]');
      expect(_leaves(blocks.first).first.inline!.isEmpty, isTrue);
      final link = _leaves(blocks.last).first.inline!.nodes.single;
      expect(link, isA<LinkNode>());
      expect((link as LinkNode).destination, '/u');
    });
  });

  group('an item', () {
    test('a task box is read off its text', () {
      final block = _read('- [x] done').single;
      final item = block.node as ItemNode;
      expect(block.taskOf(item), isTrue);
      expect(_leaves(block).single.inline!.text, 'done');
    });

    test('an item with no box is no task', () {
      final block = _read('- [-] maybe').single;
      expect(block.taskOf(block.node as ItemNode), isNull);
      expect(_leaves(block).single.inline!.text, '[-] maybe');
    });
  });

  group('references', () {
    test('a definition over lines resolves a link anywhere in the note', () {
      final blocks = _read('see [x]\n\n[X]:\n/far "t"');
      final link = _leaves(blocks.first).first.inline!.nodes[1] as LinkNode;
      expect(link.destination, '/far');
      expect(link.title, 't');
    });

    test('a footnote is numbered as the section numbers it', () {
      final blocks = _read('a[^b] c[^a]\n\n[^a]: one\n[^b]: two');
      expect(blocks.first.footnoteNumbers, {'B': 1, 'A': 2});
      final nodes = _leaves(blocks.first).first.inline!.nodes;
      expect(nodes.whereType<FootnoteRefNode>().map((n) => n.label), [
        'b',
        'a',
      ]);
    });
  });

  group('a table', () {
    test('its rows are cells read, as many as its head', () {
      final leaf = _leaves(
        _read('| a | *b* |\n|:-|-:|\n| 1 |\n| 2 | 3 | 4 |').single,
      ).single;
      expect(leaf.aligns, [TableAlign.left, TableAlign.right]);
      expect(
        [
          for (final row in leaf.rows) [for (final cell in row) cell.text],
        ],
        [
          ['a', '*b*'],
          ['1', ''],
          ['2', '3'],
        ],
      );
      expect(leaf.rows.first[1].nodes.single, isA<EmphasisNode>());
    });
  });

  group('code', () {
    test("a fence's code, its fences off", () {
      final leaf = _leaves(_read('```js\n  a\nb\n```').single).single;
      expect(leaf.code, ['  a', 'b']);
      expect(leaf.closed, isTrue);
      expect(leaf.continued, isFalse);
    });

    test('a fence an item opened goes on in the block after it', () {
      final blocks = _read('- ```js\n  a\n  ```\n- b');
      final opened = _leaves(blocks.first).single;
      expect(opened.code, isEmpty);
      expect(opened.closed, isFalse);
      final rest = _leaves(blocks[1]).single;
      expect(rest.kind, BlockKind.fencedCode);
      expect(rest.continued, isTrue);
      expect(rest.code, ['a']);
      expect(rest.closed, isTrue);
    });

    test('indented code loses four columns, a tab split', () {
      final leaf = _leaves(_read('para\n\n      a\n\tb').last).single;
      expect(leaf.code, ['  a', 'b']);
    });
  });

  group('containers', () {
    test('a quote holds the list inside it', () {
      final block = _read('> - a\n> - b').single;
      final quote = block.node as QuoteNode;
      expect((quote.children.single as ListNode).items, hasLength(2));
    });

    test("a callout's body is what follows its title", () {
      final block = _read('> [!tip] Mind\n> body').single;
      final quote = block.node as QuoteNode;
      expect(quote.callout?.title, 'Mind');
      expect(_leaves(block).single.inline!.text, 'body');
    });
  });

  test('plain text, as a passage is quoted', () {
    expect(
      _read(r'- [ ] a **b** $x^2$ [[Note|alias]] #tag').single.plainText,
      'a b x^2 alias #tag',
    );
    expect(_read('> q\n>\n> r').single.plainText, 'q r');
  });

  test('a block is read once until the buffer changes', () {
    final buffer = SourceBuffer.fromText('a\n\nb');
    final parser = ReadParser();
    final blocks = BlockScanner(buffer).index.blocks;
    // Held, as the view that draws it holds it: the cache keeps a reading
    // only while something does.
    final first = parser.of(blocks.first, buffer);
    expect(identical(parser.of(blocks.first, buffer), first), isTrue);
    expect(parser.parseCount, 1);
    buffer.replaceRange(0, 1, 'c');
    parser.of(blocks.first, buffer);
    expect(parser.parseCount, 2);
  });

  group('another revision', () {
    /// The blocks of [before] read, held, and those of [after] read next.
    (List<ReadBlock>, List<ReadBlock>) readBoth(String before, String after) {
      final parser = ReadParser();
      List<ReadBlock> read(String text) {
        final buffer = SourceBuffer.fromText(text);
        return [
          for (final block in BlockScanner(buffer).index.blocks)
            parser.of(block, buffer),
        ];
      }

      return (read(before), read(after));
    }

    test('keeps the blocks it left as they were', () {
      final (a, b) = readBoth('one\n\ntwo\n\n- [ ] x', 'one\n\nTWO\n\n- [ ] x');
      expect(b[0], same(a[0]));
      expect(b[2], isNot(same(a[2])));
      expect(b[2].plainText, 'TWO');
      expect(b[4], same(a[4]));
    });

    test('reads a block that moved again: it says where it stands', () {
      final (a, b) = readBoth('one\n\n- [ ] x', 'one\n\n\n- [ ] x');
      expect(b.first, same(a.first));
      expect(b.last, isNot(same(a.last)));
      expect(b.last.block.startLine, 3);
    });

    test('reads what the lines above made of another kind', () {
      final (a, b) = readBoth('one\n\n*x*', '```\n\n*x*');
      expect(a.last.block.kind, BlockKind.paragraph);
      expect(b.last.block.kind, BlockKind.fencedCode);
    });

    test('reads all of it with other definitions', () {
      final (a, b) = readBoth('[x]\n\n[x]: one', '[x]\n\n[x]: two');
      expect(b.first, isNot(same(a.first)));
      final (c, d) = readBoth('a[^1]\n\n[^1]: n', 'a[^1]\n\n[^2]: n');
      expect(d.first, isNot(same(c.first)));
    });

    test('a buffer edited in place keeps nothing', () {
      final buffer = SourceBuffer.fromText('a\n\nb');
      final parser = ReadParser();
      List<ReadBlock> read() => [
        for (final block in BlockScanner(buffer).index.blocks)
          parser.of(block, buffer),
      ];
      final before = read();
      buffer.replaceRange(0, 1, 'c');
      expect(read().first, isNot(same(before.first)));
    });
  });

  // #1198: a reading is kept only while something holds it — the view that
  // draws its block — so reading a long note end to end does not keep one
  // reading per block until the next edit.
  test('a reading nothing holds is let go, a held one kept', () {
    final buffer = SourceBuffer.fromText(
      List<String>.generate(3000, (at) => 'paragraph $at').join('\n\n'),
    );
    final parser = ReadParser();
    final blocks = BlockScanner(buffer).index.blocks.toList();
    final held = parser.of(blocks.first, buffer);
    final gone = WeakReference(parser.of(blocks[2], buffer));
    // Made with the reading and held by nothing: once it is collected, the
    // collector has run over the reading too, and only a holder kept it.
    final control = WeakReference(Object());
    for (final block in blocks.skip(3)) {
      parser.of(block, buffer);
    }
    if (!_collected(control)) {
      markTestSkipped('the collector did not run');
      return;
    }
    expect(gone.target, isNull, reason: 'the cache held the reading');

    final reads = parser.parseCount;
    expect(identical(parser.of(blocks.first, buffer), held), isTrue);
    expect(parser.parseCount, reads);
    parser.of(blocks[2], buffer);
    expect(parser.parseCount, reads + 1);
    // The next growth sweeps the entries whose readings are gone.
    for (final block in blocks.skip(3)) {
      parser.of(block, buffer);
    }
    expect(parser.cachedEntries, lessThan(blocks.length));
  });

  test('reclaim lets go of the blocks and the next ask reads them again', () {
    final buffer = SourceBuffer.fromText('a\n\nb');
    final parser = ReadParser();
    final blocks = BlockScanner(buffer).index.blocks;
    final first = parser.of(blocks.first, buffer);
    expect(parser.of(blocks.first, buffer), same(first));
    expect(parser.parseCount, 1);

    MemoryReclaim.reclaimAll();
    final again = parser.of(blocks.first, buffer);

    expect(parser.parseCount, 2, reason: 'nothing was kept to answer from');
    expect(again, isNot(same(first)));
    expect(parser.of(blocks.first, buffer), same(again));
    expect(parser.parseCount, 2, reason: 'and it caches again');
  });
}

/// Allocates until [reference]'s target is collected, or gives up: there is
/// no call that runs the collector, but filling the young space runs it.
bool _collected(WeakReference<Object> reference) {
  for (var round = 0; round < 400 && reference.target != null; round++) {
    List<List<int>>.generate(256, (_) => List<int>.filled(1024, 0));
  }
  return reference.target == null;
}
