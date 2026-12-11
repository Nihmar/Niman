// The block scanner: what each line is, that the blocks tile the document, that
// an incremental re-scan agrees with a fresh one after any edit, and that it
// costs O(change) rather than O(document).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/line_state.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// A document with one of everything the scanner knows.
const String _document = r'''
---
title: A note
tags: [a, b]
---

# Heading

A paragraph
that runs on.

> a quote
> continued

- item one
- item two
  wrapped

1. first
2. second

- [ ] todo
- [x] done

```dart
final x = 1;
```

$$
a = b
$$

    indented code

---

| a | b |
|---|---|
| 1 | 2 |

<div>
html block
</div>

last paragraph
''';

/// Everything a block carries, for comparing an incremental scan with a fresh
/// one: `Block.toString` leaves out the ordinal, the heading level, the fence's
/// language and the entering state, and an oracle that does not see a field
/// cannot catch it going wrong.
List<String> _described(BlockScanner scanner) => <String>[
  for (final block in scanner.index.blocks)
    <Object?>[
      block,
      '#${block.listOrdinal}',
      'h${block.headingLevel}',
      block.fenceInfo,
      block.entering,
    ].join(' '),
];

/// [_described] for one block, or null.
String? _describedBlock(Block? block) => block == null
    ? null
    : <Object?>[
        block,
        '#${block.listOrdinal}',
        'h${block.headingLevel}',
        block.fenceInfo,
        block.entering,
      ].join(' ');

/// The kinds of the blocks over [text], in order.
List<BlockKind> _kinds(String text) {
  final scanner = BlockScanner(SourceBuffer.fromText(text));
  return <BlockKind>[for (final block in scanner.index.blocks) block.kind];
}

/// The list depth of every item block in the scanner, in order.
List<int> _depths(BlockScanner scanner) => <int>[
  for (final block in scanner.index.blocks)
    if (block.kind == BlockKind.listItem) block.listDepth,
];

void main() {
  group('classification', () {
    test('one of everything, in order', () {
      final kinds = _kinds(_document);
      expect(kinds, <BlockKind>[
        BlockKind.frontmatter,
        BlockKind.blank,
        BlockKind.heading,
        BlockKind.blank,
        BlockKind.paragraph,
        BlockKind.blank,
        BlockKind.quote,
        BlockKind.blank,
        BlockKind.listItem,
        BlockKind.listItem,
        BlockKind.blank,
        BlockKind.listItem,
        BlockKind.listItem,
        BlockKind.blank,
        BlockKind.listItem,
        BlockKind.listItem,
        BlockKind.blank,
        BlockKind.fencedCode,
        BlockKind.blank,
        BlockKind.math,
        BlockKind.blank,
        BlockKind.indentedCode,
        BlockKind.blank,
        BlockKind.thematicBreak,
        BlockKind.blank,
        BlockKind.table,
        BlockKind.blank,
        BlockKind.html,
        BlockKind.blank,
        BlockKind.paragraph,
        // The document ends with a terminator, so there is a last empty line.
        BlockKind.blank,
      ]);
    });

    test('a fence swallows everything to its close', () {
      final scanner = BlockScanner(
        SourceBuffer.fromText('```\n# not a heading\n- not a list\n```\n# yes'),
      );
      final blocks = scanner.index.blocks;
      expect(blocks.first.kind, BlockKind.fencedCode);
      expect(blocks.first.endLine, 4);
      expect(blocks.first.fenceInfo, isNull);
      expect(blocks.last.kind, BlockKind.heading);
    });

    test('a fence carries its language', () {
      final scanner = BlockScanner(
        SourceBuffer.fromText('```dart meta\nx\n```'),
      );
      expect(scanner.index.blocks.first.fenceInfo, 'dart');
    });

    test('an unclosed fence runs to the end', () {
      final scanner = BlockScanner(SourceBuffer.fromText('```\nx\ny'));
      expect(scanner.index.blocks, hasLength(1));
      expect(scanner.index.blocks.first.endLine, 3);
    });

    test('a display math block is one block, inline math is not', () {
      final display = _kinds('\$\$\na\n\$\$');
      expect(display, <BlockKind>[BlockKind.math]);

      final inline = _kinds(r'a $x$ b');
      expect(inline, <BlockKind>[BlockKind.paragraph]);
    });

    test('two display blocks in a row are two blocks', () {
      // The line that closes a block starts with `$$` as much as the line that
      // opens one does, and a run of them was read as a single block whose tex
      // was both formulas on two lines (#252).
      final kinds = _kinds('\$\$\na\n\$\$\n\$\$\nb\n\$\$');
      expect(kinds, <BlockKind>[BlockKind.math, BlockKind.math]);
    });

    test('a one-line display is a block, as the preview reads it', () {
      // `math_rule.dart` is the shared definition: a line whose trimmed text
      // is `$$…$$` is single-line *display*, and the preview's MathBlockSyntax
      // parses it as a display block. The scanner alone called it inline.
      expect(_kinds(r'$$x$$'), <BlockKind>[BlockKind.math]);
      expect(_kinds('\$\$x\$\$\n\$\$y\$\$'), <BlockKind>[
        BlockKind.math,
        BlockKind.math,
      ]);
      // A prose line that merely contains one is still a paragraph.
      expect(_kinds(r'a $$x$$ b'), <BlockKind>[BlockKind.paragraph]);
    });

    test('frontmatter is only the leading block', () {
      expect(_kinds('---\na\n---'), <BlockKind>[BlockKind.frontmatter]);
      // A `---` further down is a thematic break, or a setext underline; here
      // it is a break, because a paragraph is not above it.
      expect(_kinds('a\n\n---').last, BlockKind.thematicBreak);
    });

    test('a setext underline heads the line above it (#361)', () {
      // The export re-parses the note with the package's `SetextHeaderWithId`
      // syntax, which writes `<h2>` for `Title\n---`: the scanner read the
      // two as a paragraph and a rule, so the read view drew one thing and
      // the page another.
      final scanner = BlockScanner(SourceBuffer.fromText('Title\n---\nafter'));
      final heading = scanner.index.blocks.first;
      expect(heading.kind, BlockKind.heading);
      expect(heading.lineCount, 2, reason: 'the text line and its underline');
      expect(heading.headingLevel, 2);
      expect(scanner.index.blocks.last.kind, BlockKind.paragraph);
      // `=` is a first-level heading, a longer run is the same heading, and
      // an underline on its own — nothing above it to head — is a rule.
      expect(
        BlockScanner(SourceBuffer.fromText('Title\n==='))
            .index
            .blocks
            .single
            .headingLevel,
        1,
      );
      expect(
        BlockScanner(SourceBuffer.fromText('Title\n-------'))
            .index
            .blocks
            .first
            .lineCount,
        2,
      );
      // An underline with nothing above it to head is a rule — and a `---` on
      // the note's first line is the frontmatter, not one.
      expect(_kinds('\n---').last, BlockKind.thematicBreak);
    });

    test('a setext heading is the whole paragraph above its underline', () {
      // CommonMark, and the export's `SetextHeaderWithIdSyntax`: `one\ntwo`
      // then `---` is one `<h2>` of both lines. The scanner headed the last
      // line alone and left `one` a paragraph above it.
      final blocks = BlockScanner(
        SourceBuffer.fromText('before\n\none\ntwo\nthree\n===\nafter'),
      ).index.blocks;
      expect(blocks.map((block) => block.kind), <BlockKind>[
        BlockKind.paragraph,
        BlockKind.blank,
        BlockKind.heading,
        BlockKind.paragraph,
      ]);
      expect(blocks[2].startLine, 2);
      expect(blocks[2].endLine, 6);
      expect(blocks[2].headingLevel, 1);
    });

    test("a table row is not a setext heading's text", () {
      // A `---` under a table closes it and is a rule: only a paragraph can
      // be turned into a heading, and the scanner read the last row's text
      // alone and made the `---` a one-line heading of its own.
      final blocks = BlockScanner(
        SourceBuffer.fromText('| a | b |\n|---|---|\n| 1 | 2 |\n---'),
      ).index.blocks;
      expect(blocks.map((block) => block.kind), <BlockKind>[
        BlockKind.table,
        BlockKind.thematicBreak,
      ]);
      expect(blocks.first.endLine, 3);
    });

    test('an underline is never a lazy continuation', () {
      // `lazy` goes on with the quote's paragraph; `---` cannot, so it is a
      // rule after the quote rather than the underline of a heading in it.
      final quoted = BlockScanner(SourceBuffer.fromText('> quote\nlazy\n---'))
          .index
          .blocks;
      expect(quoted.map((block) => block.kind), <BlockKind>[
        BlockKind.quote,
        BlockKind.thematicBreak,
      ]);
      expect(quoted.first.endLine, 2);
      // The same in a list item: a paragraph inside it takes an underline
      // indented into the item, and not one at the margin.
      expect(_kinds('- a\n\n  para\n---'), <BlockKind>[
        BlockKind.listItem,
        BlockKind.blank,
        BlockKind.paragraph,
        BlockKind.thematicBreak,
      ]);
      expect(_kinds('- a\n\n  para\n  ---'), <BlockKind>[
        BlockKind.listItem,
        BlockKind.blank,
        BlockKind.heading,
      ]);
      // A sublist's content column is where its underline's indent counts
      // from, and one short of it is outside the sublist.
      expect(_kinds('- a\n  - b\n\n    para\n    ---').last, BlockKind.heading);
      expect(
        _kinds('- a\n  - b\n\n    para\n  ---').last,
        BlockKind.thematicBreak,
      );
      // A paragraph after the list, past a blank line, is the note's own.
      expect(_kinds('- a\n\npara\n---').last, BlockKind.heading);
    });

    test('a quoted task line is one quote, its children in it', () {
      // A list inside a quote is a quote block and not a list item, whatever
      // its items are — which is why the tick cascade reads the quote's own
      // lines with their marks off (#361).
      final scanner = BlockScanner(
        SourceBuffer.fromText('> - [ ] parent\n>   - [ ] child\n\nout'),
      );
      final blocks = scanner.index.blocks;
      expect(blocks.first.kind, BlockKind.quote);
      expect(blocks.first.quoteDepth, 1);
      expect(blocks.first.lineCount, 2, reason: 'the parent and its child');
      expect(blocks.last.kind, BlockKind.paragraph);
      expect(
        _depths(
          BlockScanner(SourceBuffer.fromText('- [ ] parent\n  - [ ] child')),
        ),
        <int>[0, 1],
        reason: 'the marks off, the quote is the list the cascade walks',
      );
    });

    test('a lazy paragraph stays in its quote', () {
      final scanner = BlockScanner(
        SourceBuffer.fromText('> quoted\nlazy line\n\nout'),
      );
      final blocks = scanner.index.blocks;
      expect(blocks.first.kind, BlockKind.quote);
      expect(
        blocks.first.endLine,
        2,
        reason: 'the lazy line belongs to the quote',
      );
      expect(blocks.last.kind, BlockKind.paragraph);
    });

    test('a wrapped list item is one block, a new marker is another', () {
      final scanner = BlockScanner(
        SourceBuffer.fromText('- one\n  wrapped\n- two'),
      );
      final items = scanner.index.blocks
          .where((block) => block.kind == BlockKind.listItem)
          .toList();
      expect(items, hasLength(2));
      expect(items.first.lineCount, 2);
      expect(items.last.lineCount, 1);
    });

    test('an ordered list is items too', () {
      expect(_kinds('1. a\n2. b'), <BlockKind>[
        BlockKind.listItem,
        BlockKind.listItem,
      ]);
    });

    test('sibling items share a depth, a sublist is one deeper', () {
      // The depth used to be the *content column of the item before*, so
      // siblings came out at different indents — the second item of a list was
      // drawn 14 px right of the first, and the item after a sublist further
      // still (device report, 2026-09-21).
      final scanner = BlockScanner(
        SourceBuffer.fromText(
          '- one\n  - nested\n  - nested two\n- two\n\n1. first\n2. second',
        ),
      );
      expect(_depths(scanner), <int>[0, 1, 1, 0, 0, 0]);
    });

    test('a list goes as deep as it is written', () {
      // A marker may stand three spaces past its parent's content, not past
      // the margin: counted from the margin, `    - c` was the text of the
      // item above it, and every list stopped at two levels.
      for (final (note, depths) in <(String, List<int>)>[
        ('- a\n  - b\n    - c\n      - d\n- e', [0, 1, 2, 3, 0]),
        ('- [ ] a\n  - [ ] b\n    - [x] c\n- [x] d', [0, 1, 2, 0]),
        ('1. a\n   1. b\n      1. c\n2. d', [0, 1, 2, 0]),
        ('1. a\n   - b\n     - [ ] c', [0, 1, 2]),
      ]) {
        final scanner = BlockScanner(SourceBuffer.fromText(note));
        expect(scanner.index.blocks.map((block) => block.kind).toSet(), {
          BlockKind.listItem,
        }, reason: note);
        expect(_depths(scanner), depths, reason: note);
      }
    });

    test('a marker at the parent column is a child, not a sibling', () {
      final scanner = BlockScanner(
        SourceBuffer.fromText('- one\n  - child\n- two'),
      );
      expect(_depths(scanner), <int>[0, 1, 0]);
    });

    test('an item goes on with paragraph text only', () {
      // A line that opens a block of its own ends the item's text: the
      // item took any line without a marker, `# Heading` under a list
      // included, and drew it as the item's words.
      for (final (line, kind, depth) in [
        ('# Heading', BlockKind.heading, -1),
        ('> quoted', BlockKind.quote, -1),
        ('```', BlockKind.fencedCode, -1),
        ('---', BlockKind.thematicBreak, -1),
        ('  > quoted in the item', BlockKind.quote, 0),
        ('  ```', BlockKind.fencedCode, 0),
      ]) {
        final scanner = BlockScanner(SourceBuffer.fromText('- item\n$line\n'));
        expect(scanner.blockAt(0)!.endLine, 1, reason: line);
        final after = scanner.blockAt(1)!;
        expect((after.kind, after.listDepth), (kind, depth), reason: line);
      }
      // Paragraph text goes on, indented into the item or lazily.
      for (final line in ['  wrapped', 'lazy']) {
        final scanner = BlockScanner(SourceBuffer.fromText('- item\n$line\n'));
        expect(scanner.blockAt(1)!.startLine, 0, reason: line);
      }
      // After a rule, the list is over.
      final scanner = BlockScanner(SourceBuffer.fromText('- a\n---\nafter\n'));
      expect(scanner.blockAt(2)!.listDepth, -1);
    });

    test("a line back at an item's content column is that item again", () {
      // After a blank line, `  back in A` is indented past A's content column
      // but not B's: it closes B and is A's second paragraph, not a line
      // outside the list.
      final scanner = BlockScanner(
        SourceBuffer.fromText('- A\n  - B\n\n  back in A\n- C\n'),
      );
      final back = scanner.blockAt(3)!;
      expect(back.kind, BlockKind.paragraph);
      expect(back.listDepth, 0);
      expect(scanner.blockAt(4)!.listDepth, 0);
    });

    test('a lazy line keeps every item open', () {
      // Paragraph text written short of the item's column goes on with the
      // paragraph, so the item it is in stays open: the marker after it is
      // still that item's child.
      final scanner = BlockScanner(
        SourceBuffer.fromText('- A\n  - B\n  lazy\n    - C\n'),
      );
      expect(scanner.blockAt(3)!.kind, BlockKind.listItem);
      expect(scanner.blockAt(3)!.listDepth, 2);
    });

    test("a fence in an item opens at the item's content column", () {
      // B's content starts at column 4: its fence stands four spaces in,
      // which outside a list would be too many for a fence.
      final scanner = BlockScanner(
        SourceBuffer.fromText(
          '- A\n\n  more about A\n  - B\n\n    ```\n    code of B\n    ```\n',
        ),
      );
      final fence = scanner.blockAt(5)!;
      expect(fence.kind, BlockKind.fencedCode);
      expect(fence.startLine, 5);
      expect(fence.endLine, 8);
      expect(fence.listDepth, 1);
      expect(scanner.blockAt(8)!.kind, BlockKind.blank);
    });

    test('a fence in an item leaves the item open after it', () {
      final scanner = BlockScanner(
        SourceBuffer.fromText('- A\n\n  ```\n  code of A\n  ```\n  - B\n'),
      );
      final fence = scanner.blockAt(2)!;
      expect(fence.kind, BlockKind.fencedCode);
      expect(fence.listDepth, 0);
      final b = scanner.blockAt(5)!;
      expect(b.kind, BlockKind.listItem);
      expect(b.listDepth, 1);
    });

    test('a display formula in an item leaves the item open after it', () {
      final scanner = BlockScanner(
        SourceBuffer.fromText('- A\n\n  \$\$\n  x\n  \$\$\n  - B\n'),
      );
      expect(scanner.blockAt(2)!.kind, BlockKind.math);
      expect(scanner.blockAt(2)!.listDepth, 0);
      expect(scanner.blockAt(5)!.listDepth, 1);
    });

    test('a marker line is not a lazy line of the quote above it', () {
      final scanner = BlockScanner(
        SourceBuffer.fromText('- A\n  > quote\n- B\n'),
      );
      expect(scanner.stateEntering(2).quoteDepth, 1);
      final b = scanner.blockAt(2)!;
      expect(b.kind, BlockKind.listItem);
      expect(b.quoteDepth, 0);
      expect(b.listDepth, 0);
      expect(scanner.stateEntering(3).quoteDepth, 0);
    });

    test('a growing ordered marker stays one level', () {
      // `9. ` and `10. ` start at the same column: same list, same depth,
      // however much their content columns differ.
      final scanner = BlockScanner(SourceBuffer.fromText('9. a\n10. b\n11. c'));
      expect(_depths(scanner), <int>[0, 0, 0]);
      final ordinals = <int>[
        for (final block in scanner.index.blocks)
          if (block.kind == BlockKind.listItem) block.listOrdinal,
      ];
      expect(ordinals, <int>[9, 10, 11]);
    });

    test("an ordered list goes on counting past an item's own content", () {
      List<int> numbers(String text) => <int>[
        for (final block in BlockScanner(
          SourceBuffer.fromText(text),
        ).index.blocks)
          if (block.kind == BlockKind.listItem && block.listDepth == 0)
            block.listOrdinal,
      ];
      // A paragraph after a blank line, a sublist, code: none ends the list.
      expect(numbers('1. a\n\n   para\n1. b\n   - n\n1. c\n'), [1, 2, 3]);
      expect(numbers('1. a\n   - n\n   - m\n\n   para\n1. b\n'), [1, 2]);
      expect(numbers('1. a\n\n   ```\n   x\n   ```\n\n1. b\n'), [1, 2]);
      // A sublist counts on its own, and a new list starts over.
      expect(
        numbers('3. a\n   1. x\n\n      p\n   1. y\n3. b\n\ntext\n\n5. c\n'),
        [3, 4, 5],
      );
      expect(numbers('1. a\n\ntext\n\n1. b\n'), [1, 1]);
    });

    test('a sublist after a continuation paragraph counts on too', () {
      final scanner = BlockScanner(
        SourceBuffer.fromText('1. a\n   1. x\n\n      p\n   1. y\n'),
      );
      final nested = <int>[
        for (final block in scanner.index.blocks)
          if (block.kind == BlockKind.listItem && block.listDepth == 1)
            block.listOrdinal,
      ];
      expect(nested, [1, 2]);
    });

    test('an HTML block ends at its own rule', () {
      // A raw-text block ends at its closing tag, not at a blank line.
      final scanner = BlockScanner(
        SourceBuffer.fromText('<pre>\na\n\nstill inside\n</pre>\nafter'),
      );
      final html = scanner.index.blocks.first;
      expect(html.kind, BlockKind.html);
      expect(html.endLine, 5);
    });

    test('an HTML comment that closes on its own line is that line', () {
      // CommonMark ends a comment — and a raw-text tag, a processing
      // instruction, a declaration, a CDATA section — on the line with its
      // end marker, which can be the line it opens on. Left open, one
      // `<!-- note -->` made the rest of the note HTML.
      for (final opener in <String>[
        '<!-- a note -->',
        '<script>x()</script>',
        '<?php echo 1; ?>',
        '<!DOCTYPE html>',
        '<![CDATA[ x ]]>',
      ]) {
        expect(_kinds('$opener\n# Heading\n\ntext [[Note]]'), <BlockKind>[
          BlockKind.html,
          BlockKind.heading,
          BlockKind.blank,
          BlockKind.paragraph,
        ], reason: opener);
      }
      expect(_kinds('<!-- opens\n# still inside\n-->\ntext'), <BlockKind>[
        BlockKind.html,
        BlockKind.paragraph,
      ], reason: 'one that does not close on its line runs to its marker');
    });

    test('a block-tag HTML block ends at a blank line', () {
      final scanner = BlockScanner(
        SourceBuffer.fromText('<div>\na\n</div>\n\nafter'),
      );
      expect(scanner.index.blocks.first.endLine, 3);
      expect(scanner.index.blocks.last.kind, BlockKind.paragraph);
    });

    test('an indented code block needs a blank line before it', () {
      expect(_kinds('para\n    not code'), <BlockKind>[BlockKind.paragraph]);
      expect(_kinds('para\n\n    code'), <BlockKind>[
        BlockKind.paragraph,
        BlockKind.blank,
        BlockKind.indentedCode,
      ]);
    });

    test('a line less than four spaces in ends an indented code block', () {
      // The entering state said the block went on, and a line was code for
      // it whatever its indent: `end`, after the code and a blank line — or
      // right under the code — was drawn in a code block's box.
      expect(_kinds('para\n\n    code\n\nend'), <BlockKind>[
        BlockKind.paragraph,
        BlockKind.blank,
        BlockKind.indentedCode,
        BlockKind.blank,
        BlockKind.paragraph,
      ]);
      expect(_kinds('para\n\n    code\nend'), <BlockKind>[
        BlockKind.paragraph,
        BlockKind.blank,
        BlockKind.indentedCode,
        BlockKind.paragraph,
      ]);
    });

    test(r'an indented `$$` line is code, not a formula', () {
      // The preview's parser runs its indented-code syntax before its math
      // one, so a `$$` line four spaces in never opens a formula — either
      // form of it.
      expect(_kinds('para\n\n    code\n    \$\$\n    x\n    \$\$'), <BlockKind>[
        BlockKind.paragraph,
        BlockKind.blank,
        BlockKind.indentedCode,
      ]);
      expect(_kinds('para\n\n    code\n    \$\$x\$\$'), <BlockKind>[
        BlockKind.paragraph,
        BlockKind.blank,
        BlockKind.indentedCode,
      ]);
    });

    test('a table is one block', () {
      final scanner = BlockScanner(
        SourceBuffer.fromText('| a | b |\n|---|---|\n| 1 | 2 |\n\nafter'),
      );
      expect(scanner.index.blocks.first.kind, BlockKind.table);
      expect(scanner.index.blocks.first.endLine, 3);
    });

    test('a pipe line without a delimiter row is prose', () {
      expect(_kinds('a | b'), <BlockKind>[BlockKind.paragraph]);
    });
  });

  group('the state a line enters', () {
    // A plain line leaves the scan where it found it, so the state it enters
    // is the one a document starts in — and a million-line note of prose held
    // a million objects equal to it, 68 MB of the shell that runs the
    // million-line fixture (#346). Every reader compares states by value, so
    // the shared one is the same answer.
    test('a plain line enters the shared state', () {
      final scanner = BlockScanner(
        SourceBuffer.fromText(
          List<String>.generate(
            2000,
            (line) => 'prose line $line with a few words on it',
          ).join('\n'),
        ),
      );
      expect(scanner.index.blocks.length, 1);
      for (var line = 1; line < scanner.buffer.lineCount; line++) {
        // A plain line of prose is the second shared state, [LineState.
        // paragraphOpen]: nothing is open but the paragraph it goes on
        // with, so no state is a copy per line (#346).
        expect(
          identical(scanner.stateEntering(line), LineState.paragraphOpen),
          isTrue,
          reason: 'the state entering line $line is the shared plain one',
        );
      }
    });

    test('a line inside a construct enters its own state', () {
      final scanner = BlockScanner(
        SourceBuffer.fromText('> a quote\n> continued\n'),
      );
      expect(scanner.index.blocks.first.kind, BlockKind.quote);
      expect(scanner.stateEntering(1).quoteDepth, 1);
      expect(identical(scanner.stateEntering(1), LineState.initial), isFalse);
    });
  });

  group('the blocks tile the document', () {
    test('every line is in exactly one block', () {
      for (final text in <String>[
        _document,
        '',
        '\n',
        'a',
        '# h',
        '- a\n- b',
      ]) {
        final buffer = SourceBuffer.fromText(text);
        final scanner = BlockScanner(buffer);
        var expected = 0;
        for (final block in scanner.index.blocks) {
          expect(block.startLine, expected, reason: text);
          expect(block.endLine, greaterThan(block.startLine));
          expected = block.endLine;
        }
        expect(expected, buffer.lineCount, reason: text);
      }
    });

    test('blockAt finds the block a line is in', () {
      final buffer = SourceBuffer.fromText(_document);
      final scanner = BlockScanner(buffer);
      for (var line = 0; line < buffer.lineCount; line++) {
        final block = scanner.index.blockAt(line);
        expect(block, isNotNull);
        expect(block!.contains(line), isTrue, reason: 'line $line in $block');
      }
    });
  });

  group('incremental rescanning', () {
    test('an item that loses its underline is an item again', () {
      // `- item` / `  ---` is an item whose text is a setext heading. An
      // edit that takes the underline away reopens the heading cut short of
      // it — and what it was before the underline reached it is the item,
      // not a paragraph: the rescan answered `paragraph` where a fresh scan
      // answers `listItem`. Its underline back, the rescan stops on the old
      // heading and must take it as the item's.
      for (final (text, line, replacement) in <(String, int, String)>[
        ('- item\n  ---', 1, ''),
        ('1. item\n   ===\n2. next', 1, 'more'),
        ('- item\n  more', 1, '  ---'),
        ('- a\n\n- item\n  ---\n\n- b', 3, ''),
      ]) {
        final buffer = SourceBuffer.fromText(text);
        final scanner = BlockScanner(buffer);
        final at = buffer.offsetOfLine(line);
        scanner.edited(
          buffer.replaceRange(at, at + buffer.lineAt(line).length, replacement),
        );
        final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
        expect(
          _described(scanner),
          _described(fresh),
          reason:
              'line $line of ${text.replaceAll('\n', r'\n')} made '
              '"$replacement"',
        );
      }
    });

    test('what the line before a line was is in the state it enters', () {
      // Lazy text after an item's heading stays in the item; after a blank
      // line it does not. The two lines leave the same items open, so if
      // the difference is not in the state, a rescan that turns the blank
      // into the heading stops on the line after it and keeps its old block.
      for (final (text, line, replacement) in <(String, int, String)>[
        ('- a\n\n w', 1, '  # h'),
        ('- a\n  # h\n w', 1, ''),
        ('- a\n  ```\n  x\n\n w\n  ```', 3, '  y'),
        ('- a\n  ```\n  x\n  y\n w\n  ```', 3, ''),
      ]) {
        final buffer = SourceBuffer.fromText(text);
        final scanner = BlockScanner(buffer);
        final at = buffer.offsetOfLine(line);
        scanner.edited(
          buffer.replaceRange(at, at + buffer.lineAt(line).length, replacement),
        );
        final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
        expect(
          _described(scanner),
          _described(fresh),
          reason:
              'line $line of ${text.replaceAll('\n', r'\n')} made '
              '"$replacement"',
        );
      }
    });

    test(
      'an edit at the top, the middle and the end agrees with a fresh scan',
      () {
        final edits = <(int, int, String)>[
          (0, 0, '# added\n'),
          (10, 12, 'replaced\n'),
          (40, 40, '\nnew paragraph\n'),
          (60, 200, ''),
        ];
        for (final (start, end, inserted) in edits) {
          final buffer = SourceBuffer.fromText(_document);
          final scanner = BlockScanner(buffer);
          final edit = buffer.replaceRange(start, end, inserted);
          scanner.edited(edit);

          final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
          expect(
            _described(scanner),
            _described(fresh),
            reason: 'edit $start..$end',
          );
        }
      },
    );

    test('random edits agree with a fresh scan', () {
      final random = Random(20260921);
      const alphabet = <String>[
        'a',
        'b',
        ' ',
        '\n',
        '#',
        '-',
        '>',
        '`',
        r'$',
        '|',
        // An ordered marker, so the count an item carries is edited too.
        '1. ',
      ];
      for (var round = 0; round < 60; round++) {
        var text = _randomDocument(random, alphabet);
        final buffer = SourceBuffer.fromText(text);
        final scanner = BlockScanner(buffer);
        for (var step = 0; step < 6; step++) {
          final start = text.isEmpty ? 0 : random.nextInt(text.length + 1);
          final end = text.isEmpty
              ? 0
              : start + random.nextInt(text.length - start + 1);
          final inserted = random.nextInt(3) == 0
              ? ''
              : _randomDocument(random, alphabet);
          if (start == end && inserted.isEmpty) continue;

          text = text.replaceRange(start, end, inserted);
          final edit = buffer.replaceRange(start, end, inserted);
          scanner.edited(edit);

          final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
          expect(
            _described(scanner),
            _described(fresh),
            reason: 'round $round step $step on ${buffer.text}',
          );
        }
      }
    });

    test('line-shaped notes: random edits agree with a fresh scan', () {
      // The documents above are a few dozen characters, too short for a
      // rebuild to stop anywhere but at the note's end. These are notes of
      // up to two hundred lines made of real constructs, so a rebuild that
      // starts at the edit and stops inside a block — the two ends a
      // keystroke's cost is bounded by — is exercised on every shape.
      const pieces = <String>[
        '',
        '',
        'prose',
        'more prose',
        r'$$',
        'x = 1',
        r'$$x$$',
        '```',
        '```py',
        '~~~',
        '# h',
        '## h2',
        '- item',
        '1. one',
        '  - sub',
        '   cont',
        '> quote',
        '> > deep',
        'lazy',
        '    code',
        '| a | b |',
        '|---|---|',
        '---',
        '===',
        '  ---',
        '<div>',
        '</div>',
        '2. two',
        '- [ ] t',
        // Blocks at an item's content column, a level in and back out.
        '    - deeper',
        '  back',
        '  ```',
        '    ```',
        r'  $$',
        '  > q',
      ];
      final random = Random(20260923);
      String piece() => pieces[random.nextInt(pieces.length)];
      for (var round = 0; round < 200; round++) {
        final buffer = SourceBuffer.fromText(
          List<String>.generate(
            20 + random.nextInt(180),
            (_) => piece(),
          ).join('\n'),
        );
        final scanner = BlockScanner(buffer);
        for (var step = 0; step < 12; step++) {
          final line = random.nextInt(buffer.lineCount);
          final at = buffer.offsetOfLine(line);
          final end = at + buffer.lineAt(line).length;
          final edit = switch (random.nextInt(6)) {
            0 => buffer.replaceRange(at, at, '${piece()}\n'),
            1 when line > 0 => buffer.replaceRange(at - 1, at, ''),
            2 => buffer.replaceRange(at, end, piece()),
            3 => buffer.replaceRange(at, at, 'x'),
            4 when end > at => buffer.replaceRange(at, at + 1, ''),
            _ => buffer.replaceRange(end, end, '\n${piece()}'),
          };
          scanner.edited(edit);
          final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
          expect(
            _described(scanner),
            _described(fresh),
            reason: 'round $round step $step on ${buffer.text}',
          );
        }
      }
    });

    test('a keystroke inside a block the size of the note re-scans a line '
        'or two', () {
      // A paragraph with no blank line and a formula that never closes are
      // each one block, and a rebuild that began at the block's first line
      // re-scanned the note for every character (`docs/records/huge-notes.md`
      // item 3).
      for (final (label, text) in <(String, String)>[
        (
          'paragraph',
          List<String>.generate(50000, (at) => 'prose $at').join('\n'),
        ),
        (
          'formula',
          [r'$$', for (var at = 0; at < 50000; at++) 'x_$at', r'$$'].join('\n'),
        ),
        // A setext heading is its whole paragraph, underline and all.
        (
          'setext heading',
          [for (var at = 0; at < 50000; at++) 'prose $at', '---'].join('\n'),
        ),
      ]) {
        final buffer = SourceBuffer.fromText(text);
        final scanner = BlockScanner(buffer);
        for (final (start, end, inserted) in <(int, int, String)>[
          (buffer.offsetOfLine(25000), buffer.offsetOfLine(25000), 'x'),
          (buffer.offsetOfLine(30000), buffer.offsetOfLine(30000), 'new\n'),
          (buffer.offsetOfLine(40000) - 1, buffer.offsetOfLine(40000), ''),
        ]) {
          final before = scanner.scannedLineTotal;
          scanner.edited(buffer.replaceRange(start, end, inserted));
          expect(
            scanner.scannedLineTotal - before,
            lessThan(5),
            reason: '$label, edit at $start',
          );
        }
        final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
        expect(_described(scanner), _described(fresh), reason: label);
      }
    });

    test('a rescan that stops short answers every line as a fresh scan '
        'would', () {
      // A budget of three lines, so nearly every edit leaves a frontier, and
      // the next edit lands above it, on it or on the lines past it that are
      // still hints. Nothing is settled between the steps except by the
      // reads themselves: `blockAt` catches up as far as it needs to, and
      // `advance` carries the scan on a few lines at a time — which is what
      // the editor does between keystrokes.
      const pieces = <String>[
        '',
        '',
        'prose',
        r'$$',
        'x = 1',
        '```',
        '~~~',
        '# h',
        '- item',
        '1. one',
        '   cont',
        '> quote',
        'lazy',
        '    code',
        '| a | b |',
        '|---|---|',
        '---',
        '===',
        '  ---',
        '<div>',
        '</div>',
      ];
      final random = Random(20260924);
      String piece() => pieces[random.nextInt(pieces.length)];
      for (var round = 0; round < 1000; round++) {
        final buffer = SourceBuffer.fromText(
          List<String>.generate(
            20 + random.nextInt(120),
            (_) => piece(),
          ).join('\n'),
        );
        final scanner = BlockScanner(buffer, budget: 3);
        for (var step = 0; step < 16; step++) {
          final line = random.nextInt(buffer.lineCount);
          final at = buffer.offsetOfLine(line);
          final end = at + buffer.lineAt(line).length;
          final edit = switch (random.nextInt(5)) {
            0 => buffer.replaceRange(at, at, '${piece()}\n'),
            1 when line > 0 => buffer.replaceRange(at - 1, at, ''),
            2 => buffer.replaceRange(at, end, piece()),
            3 => buffer.replaceRange(
              at,
              at,
              r'$$'
              '\n',
            ),
            _ => buffer.replaceRange(end, end, '\n${piece()}'),
          };
          scanner.edited(edit);
          if (random.nextBool()) scanner.advance(random.nextInt(6));
          final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
          for (var probe = 0; probe < 3; probe++) {
            final line = random.nextInt(buffer.lineCount);
            expect(
              _describedBlock(scanner.blockAt(line)),
              _describedBlock(fresh.blockAt(line)),
              reason: 'round $round step $step line $line on ${buffer.text}',
            );
          }
          if (step % 5 == 4) {
            expect(
              _described(scanner),
              _described(fresh),
              reason: 'round $round step $step on ${buffer.text}',
            );
            expect(scanner.settled, isTrue, reason: 'index settles');
          }
        }
      }
    });

    test('an edit that changes the rest of the note costs its budget', () {
      // Two hundred formulas: opening one more at the top turns every one
      // after it inside out, which a fresh scan agrees with. The keystroke
      // pays for its budget, and the rest is carried on by `advance`.
      final text = [
        for (var at = 0; at < 200; at++) ...[
          r'$$',
          'x_$at',
          r'$$',
          'prose',
          '',
        ],
      ].join('\n');
      final buffer = SourceBuffer.fromText(text);
      final scanner = BlockScanner(buffer, budget: 50);
      final before = scanner.scannedLineTotal;
      scanner.edited(
        buffer.replaceRange(
          0,
          0,
          r'$$'
          '\n',
        ),
      );
      expect(scanner.scannedLineTotal - before, lessThan(60));
      expect(scanner.settled, isFalse);
      expect(scanner.frontier, isNotNull);
      var slices = 0;
      while (!scanner.settled) {
        scanner.advance();
        slices++;
      }
      expect(slices, greaterThan(10), reason: 'carried on in slices');
      final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
      expect(_described(scanner), _described(fresh));
    });

    test('an item typed in keeps its place in the count', () {
      // CommonMark numbers a list from its first item, so `1. 1. 1.` reads 1,
      // 2, 3; a rebuild that starts on an item's own line has to count on
      // from the item before it, tight or loose.
      for (final (text, line) in <(String, int)>[
        ('1. a\n1. b\n1. c\n', 2),
        ('1. a\n\n1. b\n', 2),
        ('1. a\n1. b\n1. c\n1. d\n', 3),
      ]) {
        final buffer = SourceBuffer.fromText(text);
        final scanner = BlockScanner(buffer);
        final at = buffer.offsetOfLine(line) + 3;
        scanner.edited(buffer.replaceRange(at, at, 'x'));
        final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
        expect(_described(scanner), _described(fresh), reason: text);
      }
    });

    test('an edit a link definition read reads the definition again', () {
      // `[r]:` takes its destination from the next line, and a line heads a
      // table by the one under it: what the first line is depends on lines
      // below it, and an edit there has to read it again.
      for (final (text, line, inserted) in <(String, int, String)>[
        ('[r]:\n\$\$\n  |---|---|\n', 2, '\n'),
        ('[r]:\nx\n', 1, '\n'),
        ('[r]: /u\n"t\n', 1, '"'),
      ]) {
        final buffer = SourceBuffer.fromText(text);
        final scanner = BlockScanner(buffer);
        final at = buffer.offsetOfLine(line);
        scanner.edited(buffer.replaceRange(at, at, inserted));
        final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
        expect(_described(scanner), _described(fresh), reason: text);
      }
    });

    test('lines added and removed here and there, read without settling', () {
      // `index` pays every owed shift, so the test above never sees one
      // owed; `blockAt` reads through them. Edits that add and remove lines
      // at points above and below each other are what owes a shift on top of
      // a shift, in both directions.
      final random = Random(20260922);
      for (var round = 0; round < 40; round++) {
        final lines = <String>[
          for (var at = 0; at < 80; at++)
            switch (random.nextInt(6)) {
              0 => '',
              1 => '# h$at',
              2 => '- item',
              3 => '> quote',
              _ => 'text $at',
            },
        ];
        final buffer = SourceBuffer.fromText(lines.join('\n'));
        final scanner = BlockScanner(buffer);
        for (var step = 0; step < 12; step++) {
          final line = random.nextInt(buffer.lineCount);
          final at = buffer.offsetOfLine(line);
          final edit = switch (random.nextInt(3)) {
            0 => buffer.replaceRange(at, at, '\n\n'),
            1 when line > 0 => buffer.replaceRange(at - 1, at, ''),
            _ => buffer.replaceRange(at, at, 'x\n'),
          };
          scanner.edited(edit);
          final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
          for (var probe = 0; probe < buffer.lineCount; probe++) {
            expect(
              scanner.blockAt(probe).toString(),
              fresh.blockAt(probe).toString(),
              reason: 'round $round step $step line $probe',
            );
          }
        }
      }
    });

    test('a keystroke in a 10 000-line note re-scans a handful of lines', () {
      // Geometria's size and shape: 2 500 paragraphs of three lines, each
      // followed by a blank, which is the app's worst real note in miniature.
      final document = <String>[
        for (var i = 0; i < 2500; i++)
          'paragraph $i\nwith a second line\nand a third\n',
      ].join('\n');
      final buffer = SourceBuffer.fromText(document);
      final scanner = BlockScanner(buffer);
      expect(buffer.lineCount, greaterThan(9000));
      expect(scanner.index.blocks.length, greaterThan(4000));

      final before = scanner.scannedLineTotal;
      final edit = buffer.insert(buffer.offsetOfLine(5000), 'x');
      scanner.edited(edit);
      final cost = scanner.scannedLineTotal - before;
      expect(cost, lessThan(20), reason: 're-scanned $cost lines');

      final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
      expect(
        scanner.index.blocks.length,
        fresh.index.blocks.length,
        reason: 'the incremental scan and a fresh one must agree',
      );
    });

    test(
      'a keystroke in the middle of a long note re-scans a handful of lines',
      () {
        // 400 paragraphs, so a scan of the whole document would be thousands of
        // lines and the difference is not noise.
        final document = <String>[
          for (var i = 0; i < 400; i++)
            'paragraph $i line one\nand its second line\n',
        ].join('\n');
        final buffer = SourceBuffer.fromText(document);
        final scanner = BlockScanner(buffer);
        final before = scanner.scannedLineTotal;

        final target = buffer.offsetOfLine(600);
        final edit = buffer.insert(target, 'x');
        scanner.edited(edit);

        final cost = scanner.scannedLineTotal - before;
        expect(cost, lessThan(10), reason: 're-scanned $cost lines');
        expect(scanner.index.blocks.length, greaterThan(300));
        expect(scanner.index.blockAt(600), isNotNull);
      },
    );
  });

  // #1132: the first scan of a long note reads the lines its first frame
  // draws, and leaves the rest owed as an edit's rescan does.
  group('a first scan cut short', () {
    const pieces = <String>[
      '',
      '',
      'prose',
      r'$$',
      'x = 1',
      '```',
      '~~~',
      '# h',
      '- item',
      '1. one',
      '   cont',
      '> quote',
      'lazy',
      '    code',
      '| a | b |',
      '|---|---|',
      '---',
      '===',
      '  ---',
      '<div>',
      '</div>',
      ':::',
      '::: columns',
    ];

    test('answers every line as a whole scan, read in any order', () {
      final random = Random(20261021);
      String piece() => pieces[random.nextInt(pieces.length)];
      for (var round = 0; round < 1000; round++) {
        final text = [
          if (random.nextBool()) '---\ntitle: t\n---',
          ...List<String>.generate(10 + random.nextInt(150), (_) => piece()),
        ].join('\n');
        final fresh = BlockScanner(SourceBuffer.fromText(text));
        final scanner = BlockScanner(
          SourceBuffer.fromText(text),
          firstLines: random.nextInt(12),
          budget: 1 + random.nextInt(8),
        );
        final lines = scanner.buffer.lineCount;
        for (var probe = 0; probe < 4; probe++) {
          if (random.nextBool()) scanner.advance(random.nextInt(9));
          final line = random.nextInt(lines);
          expect(
            _describedBlock(scanner.blockAt(line)),
            _describedBlock(fresh.blockAt(line)),
            reason: 'round $round line $line on $text',
          );
        }
        expect(_described(scanner), _described(fresh), reason: text);
        expect(scanner.settled, isTrue);
      }
    });

    test('takes edits before it is done as a whole scan would', () {
      final random = Random(1132);
      String piece() => pieces[random.nextInt(pieces.length)];
      for (var round = 0; round < 500; round++) {
        final buffer = SourceBuffer.fromText(
          List<String>.generate(
            20 + random.nextInt(120),
            (_) => piece(),
          ).join('\n'),
        );
        final scanner = BlockScanner(
          buffer,
          firstLines: random.nextInt(20),
          budget: 3,
        );
        for (var step = 0; step < 8; step++) {
          final line = random.nextInt(buffer.lineCount);
          final at = buffer.offsetOfLine(line);
          final end = at + buffer.lineAt(line).length;
          final edit = random.nextBool()
              ? buffer.replaceRange(at, at, '${piece()}\n')
              : buffer.replaceRange(at, end, piece());
          scanner.edited(edit);
          if (random.nextBool()) scanner.advance(random.nextInt(6));
          final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
          final probe = random.nextInt(buffer.lineCount);
          expect(
            _describedBlock(scanner.blockAt(probe)),
            _describedBlock(fresh.blockAt(probe)),
            reason: 'round $round step $step line $probe on ${buffer.text}',
          );
        }
        final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
        expect(_described(scanner), _described(fresh), reason: buffer.text);
      }
    });

    test('reads its first lines and no more', () {
      // Paragraphs, so the block holding a line ends near it: a reader
      // catches the scan up to the end of the block it asks for.
      final text = List<String>.generate(10000, (i) => 'line $i').join('\n\n');
      final scanner = BlockScanner(
        SourceBuffer.fromText(text),
        firstLines: 100,
      );
      expect(scanner.scannedLineTotal, 100);
      expect(scanner.settled, isFalse);
      expect(scanner.blockAt(10), isNotNull);
      expect(scanner.scannedLineTotal, 100, reason: 'line 10 was read');
    });
  });
}

/// A short random document from [alphabet].
String _randomDocument(Random random, List<String> alphabet) {
  final length = random.nextInt(40);
  final buffer = StringBuffer();
  for (var i = 0; i < length; i++) {
    buffer.write(alphabet[random.nextInt(alphabet.length)]);
  }
  return buffer.toString();
}
