// Source mode's colours from the read view's engine: the block a line is in
// gives its structure, the block's parse its inline runs, and each run's
// markers come out as tokens of their own. Checked as `kind[text]` strings,
// with a `*` on a marker, so a failure reads as the line it is about.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/memory_reclaim.dart';
import 'package:niman/src/editor/highlighting.dart';
import 'package:niman/src/markdown/background_scan.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_parser.dart';
import 'package:niman/src/markdown/line_tokens.dart';
import 'package:niman/src/markdown/live_inlines.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/source_edit.dart';
import 'package:niman/src/markdown/source_styler.dart';

/// Line [line]'s tokens as `kind[text]`, a marker starred.
List<String> _describe(SourceStyler styler, int line) {
  final text = styler.buffer.lineAt(line);
  return <String>[
    for (final token in styler.tokensOf(line)) _token(text, token),
  ];
}

String _token(String text, Token token) {
  final mark = token.marker ? '*' : '';
  return '${token.kind.name}$mark[${text.substring(token.start, token.end)}]';
}

List<String> _line(String document, [int line = 0]) =>
    _describe(SourceStyler(SourceBuffer.fromText(document)), line);

void main() {
  group('inline runs, their markers apart', () {
    test('strong, emphasis and strikethrough', () {
      expect(_line('a **b** c'), ['bold*[**]', 'bold[b]', 'bold*[**]']);
      expect(_line('a _b_ c'), ['italic*[_]', 'italic[b]', 'italic*[_]']);
      expect(_line('a ~~b~~'), ['strike*[~~]', 'strike[b]', 'strike*[~~]']);
    });

    test('nesting takes the innermost construct', () {
      expect(_line('**a *b* c**'), [
        'bold*[**]',
        'bold[a ]',
        'italic*[*]',
        'italic[b]',
        'italic*[*]',
        'bold[ c]',
        'bold*[**]',
      ]);
    });

    test('a link and an image', () {
      expect(_line('see [t](u) now'), ['link*[[]', 'link[t]', 'link*[](u)]']);
      expect(_line('![a](p.png)'), [
        'image*[![]',
        'image[a]',
        'image*[](p.png)]',
      ]);
    });

    test("the engine's own constructs: code, maths, wikilinks, tags", () {
      expect(_line('a `c` b'), [
        'codeInline*[`]',
        'codeInline[c]',
        'codeInline*[`]',
      ]);
      expect(_line(r'a $x$ b'), [
        r'mathInline*[$]',
        'mathInline[x]',
        r'mathInline*[$]',
      ]);
      expect(_line('a [[N]] c'), [
        'wikilink*[[[]',
        'wikilink[N]',
        'wikilink*[]]]',
      ]);
      // An alias is the text, its target syntax: `live` shows the alias.
      expect(_line('a [[N|b]] c'), [
        'wikilink*[[[N|]',
        'wikilink[b]',
        'wikilink*[]]]',
      ]);
      expect(_line('a [[N|]] c'), [
        'wikilink*[[[]',
        'wikilink[N|]',
        'wikilink*[]]]',
      ]);
      expect(_line('a #tag b'), ['tag[#tag]']);
    });

    test('an escaped pipe is the alias separator, backslash hidden with it '
        '(#932)', () {
      // The separator is markup: the alias starts past `\|`, so the
      // backslash is never part of what `live` shows.
      expect(_line(r'a [[N\|b]] c'), [
        r'wikilink*[[[N\|]',
        'wikilink[b]',
        'wikilink*[]]]',
      ]);
      expect(_line(r'a [[N\|]] c'), [
        'wikilink*[[[]',
        r'wikilink[N\|]',
        'wikilink*[]]]',
      ]);
      expect(_line(r'a ![[img.png\|200]]'), [
        'wikilink*[![[]',
        r'wikilink[img.png\|200]',
        'wikilink*[]]]',
      ]);
    });

    test('an embed with an escaped pipe pictures its file, sized or not, '
        'in a table row or out of it (#932)', () {
      for (final (line, row) in [
        (r'see ![[img.png\|200]] now', 0),
        (r'| ![[img.png\|200]] | x |', 2),
      ]) {
        final note = row == 0 ? line : '| a | b |\n| - | - |\n$line';
        final pictures = SourceStyler(SourceBuffer.fromText(note))
            .picturesOf(row);
        expect(pictures, hasLength(1), reason: line);
        expect(pictures.single.target, 'img.png', reason: line);
        expect(pictures.single.display, '200', reason: line);
        final at = line.indexOf('![[');
        expect(pictures.single.start, at, reason: line);
        expect(pictures.single.end, line.indexOf(']]', at) + 2, reason: line);
      }
    });

    test('a construct inside another keeps the ones around it', () {
      // The tokens are disjoint, so a stretch is the innermost construct's;
      // the ones around it ride along, or `<u>**x**</u>` was bold and not
      // underlined.
      List<String> outer(String line) {
        final styler = SourceStyler(SourceBuffer.fromText(line));
        String describe(Token token) =>
            '${token.kind.name}[${line.substring(token.start, token.end)}]'
            ' in ${token.outer.map((kind) => kind.name).join(',')}';
        return <String>[
          for (final token in styler.tokensOf(0))
            if (!token.marker && token.outer.isNotEmpty) describe(token),
        ];
      }

      expect(outer('<u>**x**</u>'), ['bold[x] in underline']);
      expect(outer('**a ~~b~~ c**'), ['strike[b] in bold']);
      expect(outer('<u>~~z~~</u>'), ['strike[z] in underline']);
      expect(outer('**see [[Note]] now**'), ['wikilink[Note] in bold']);
      expect(outer('_**both**_'), ['bold[both] in italic']);
      expect(outer('**plain**'), isEmpty, reason: 'nothing around it');
    });

    test('code inside strong stays code', () {
      expect(_line('**a `c`**'), [
        'bold*[**]',
        'bold[a ]',
        'codeInline*[`]',
        'codeInline[c]',
        'codeInline*[`]',
        'bold*[**]',
      ]);
    });

    test('a construct over two lines is coloured on both', () {
      // What a line-at-a-time tokenizer could not see.
      const note = '**one\ntwo**';
      final styler = SourceStyler(SourceBuffer.fromText(note));
      expect(_describe(styler, 0), ['bold*[**]', 'bold[one]']);
      expect(_describe(styler, 1), ['bold[two]', 'bold*[**]']);
    });
  });

  group("our parser's nodes, each where the note has it (phase 6)", () {
    test("an escape's backslash is syntax, what it escapes the text", () {
      expect(_line(r'costs \$5 or \*so\*'), [
        r'plain*[\]',
        r'plain*[\]',
        r'plain*[\]',
      ]);
    });

    test("a footnote's citation: its label raised, its brackets syntax", () {
      expect(_line('a claim[^src]\n\n[^src]: proof'), [
        'link*[[^]',
        'link[src]',
        'link*[]]',
      ]);
    });

    test('a reference link and an autolink have their syntax', () {
      expect(_line('[t][r] <https://a.b>\n\n[r]: /u'), [
        'link*[[]',
        'link[t]',
        'link*[][r]]',
        'link*[<]',
        'link[https://a.b]',
        'link*[>]',
      ]);
    });

    test('an underline has its tags', () {
      expect(_line('<u>x</u>'), [
        'underline*[<u>]',
        'underline[x]',
        'underline*[</u>]',
      ]);
    });

    test("strong in emphasis: the outer one's marker outermost", () {
      expect(_line('***x***'), [
        'italic*[*]',
        'bold*[**]',
        'bold[x]',
        'bold*[**]',
        'italic*[*]',
      ]);
    });

    test("a cell's escaped pipe in code is code's, its backslash syntax", () {
      expect(_line('| `a\\|b` |\n|---|'), [
        'codeInline*[`]',
        'codeInline[a]',
        r'plain*[\]',
        'codeInline[|b]',
        'codeInline*[`]',
      ]);
    });

    test("a callout's written title is inline text", () {
      expect(_line('> [!tip] Mind **this**'), [
        'blockquote[>]',
        'bold*[**]',
        'bold[this]',
        'bold*[**]',
      ]);
    });

    test('a line of a paragraph in a quoted item, past its marks', () {
      final styler = SourceBuffer.fromText('> - a\n>   *b*');
      expect(_describe(SourceStyler(styler), 1), [
        'blockquote[>]',
        'italic*[*]',
        'italic[b]',
        'italic*[*]',
      ]);
    });
  });

  group('structure from the block', () {
    test('a heading', () {
      expect(_line('## A **b**'), [
        'headingMarker[##]',
        'bold*[**]',
        'bold[b]',
        'bold*[**]',
      ]);
    });

    test('an indented heading marks its `#`s, not the spaces before', () {
      // Up to three spaces from the margin, or past an item's content: the
      // marker is where the `#`s stand. Taking the level for an offset from
      // the line's start marked `  ` and left `##` as text.
      expect(_line('  ## A *b*'), [
        'headingMarker[##]',
        'italic*[*]',
        'italic[b]',
        'italic*[*]',
      ]);
      expect(_line('> ## q'), ['blockquote[>]', 'headingMarker[##]']);
    });

    test('a list item, with its task box', () {
      expect(_line('- [ ] do *it*'), [
        'listMarker[-]',
        'taskBox[[ ]]',
        'italic*[*]',
        'italic[it]',
        'italic*[*]',
      ]);
      expect(_line('12. item'), ['listMarker[12.]']);
    });

    test('a quote that goes a level deeper marks both of its `>`', () {
      // One block, opened at the first level; the second line's second `>`
      // is syntax as much as its first, and `live` drew it as text.
      const note = '> a\n> > b *c*';
      final styler = SourceStyler(SourceBuffer.fromText(note));
      expect(_describe(styler, 1), [
        'blockquote[>]',
        'blockquote[>]',
        'italic*[*]',
        'italic[c]',
        'italic*[*]',
      ]);
    });

    test('a quote, a list inside it, and its continuation', () {
      const note = '> - a **b**\n> more';
      final styler = SourceStyler(SourceBuffer.fromText(note));
      expect(_describe(styler, 0), [
        'blockquote[>]',
        'listMarker[-]',
        'bold*[**]',
        'bold[b]',
        'bold*[**]',
      ]);
      expect(_describe(styler, 1), ['blockquote[>]']);
    });

    test('a nested quote marks each level', () {
      expect(_line('> > deep'), ['blockquote[>]', 'blockquote[>]']);
    });

    test(
      'a fence: its fences, the opening one with its language, and code',
      () {
        // The content is code, not fence: `live` hides a fence, and hid the
        // code with it.
        const note = '```dart\nvar a = **b**;\n```';
        final styler = SourceStyler(SourceBuffer.fromText(note));
        expect(_describe(styler, 0), ['codeFence[```]', 'codeLanguage[dart]']);
        expect(_describe(styler, 1), ['codeBlock[var a = **b**;]']);
        expect(_describe(styler, 2), ['codeFence[```]']);
        final open = SourceStyler(SourceBuffer.fromText('```\nstill code'));
        expect(_describe(open, 1), [
          'codeBlock[still code]',
        ], reason: 'a block the note did not close ends on its code');
      },
    );

    test('display maths, the frontmatter, a rule and a blank line', () {
      const note = '---\ntitle: x\n---\n\n\$\$\na\n\$\$\n\n***';
      final styler = SourceStyler(SourceBuffer.fromText(note));
      expect(_describe(styler, 1), ['frontmatter[title: x]']);
      expect(_describe(styler, 3), isEmpty);
      expect(_describe(styler, 5), ['mathBlock[a]']);
      expect(_describe(styler, 8), ['horizontalRule[***]']);
    });

    test('a reference link is a link once its definition is there', () {
      const note = 'see [t][r]\n\n[r]: https://x';
      final styler = SourceStyler(SourceBuffer.fromText(note));
      expect(_describe(styler, 0), contains('link[t]'));
    });
  });

  group('edits', () {
    /// A line of a note with the constructs the styler reads.
    String line(Random random) => switch (random.nextInt(14)) {
      0 => '```',
      1 => r'$$',
      2 => '# Heading **b**',
      3 => '- item *it* and `code`',
      4 => '> quoted **bold',
      5 => 'text** closes',
      6 => '',
      7 => '[r]: https://x',
      8 => 'see [t][r] and [[Note]]',
      9 => '    indented',
      10 => '| a | b |',
      11 => '|---|---|',
      _ => 'plain words ${random.nextInt(9)}',
    };

    test('follow the note as a fresh styler would read it', () {
      final random = Random(7);
      for (var round = 0; round < 40; round++) {
        final lines = [for (var at = 0; at < 30; at++) line(random)];
        final buffer = SourceBuffer.fromText(lines.join('\n'));
        final styler = SourceStyler(buffer);
        for (var edit = 0; edit < 10; edit++) {
          // Some lines drawn before the edit, as a screen would have.
          for (var ask = 0; ask < 6; ask++) {
            styler.tokensOf(random.nextInt(buffer.lineCount));
          }
          final length = buffer.length;
          final start = random.nextInt(length + 1);
          final end = min(length, start + random.nextInt(12));
          final inserted = random.nextBool()
              ? '\n${line(random)}'
              : ['*', '`', '\n', 'x', '**', '> ', '- '][random.nextInt(7)];
          styler.edited(buffer.replaceRange(start, end, inserted));
          final fresh = SourceStyler(buffer);
          for (var at = 0; at < buffer.lineCount; at++) {
            expect(
              _describe(styler, at),
              _describe(fresh, at),
              reason:
                  'round $round edit $edit line $at: '
                  '"${buffer.lineAt(at)}"',
            );
          }
        }
      }
    });

    test('hand over the whole note as a fresh scan would read it', () {
      // The read pane takes these instead of scanning the note: they have to
      // be that scan, the definitions and the footnotes' order included — a
      // `[^b]` cited mid-sentence renumbers them.
      String block(Block block) =>
          '${block.kind.name} ${block.startLine}-${block.endLine} '
          'q${block.quoteDepth} l${block.listDepth} ${block.fenceInfo}';
      String blocks(List<Block> blocks) => blocks.map(block).join('\n');
      String scope(DocumentScope scope) => [
        for (final entry in scope.references.entries)
          '${entry.key}=${entry.value.destination}',
        '${scope.footnoteCounts}',
        '${scope.footnoteLabels}',
        for (final note in scope.footnotes) '${note.label}:${note.body}',
      ].join('\n');
      String note(Random random) => switch (random.nextInt(6)) {
        0 => 'see [^a] and [^b]',
        1 => '[^a]: first',
        2 => '[^b]: second',
        3 => '[r]: https://x',
        4 => '',
        _ => 'plain ${random.nextInt(9)}',
      };
      // A block's shape without where it is: what the changes replayed over
      // the last hand-over keep is the blocks it had, moved along.
      String shape(Block block) =>
          '${block.kind.name} ${block.lineCount} '
          'q${block.quoteDepth} l${block.listDepth} ${block.fenceInfo}';
      final random = Random(11);
      for (var round = 0; round < 40; round++) {
        String any() => random.nextBool() ? line(random) : note(random);
        final lines = [for (var at = 0; at < 30; at++) any()];
        final buffer = SourceBuffer.fromText(lines.join('\n'));
        final styler = SourceStyler(buffer);
        DocumentScan? previous;
        for (var edit = 0; edit < 10; edit++) {
          // Several edits between two hand-overs, as a writer makes before
          // opening the read pane.
          for (var step = random.nextInt(3); step >= 0; step--) {
            final length = buffer.length;
            final start = random.nextInt(length + 1);
            final end = min(length, start + random.nextInt(12));
            final inserted = random.nextBool()
                ? '\n${random.nextBool() ? line(random) : note(random)}'
                : ['[^b]', '[^a]', '[', '^', '\n', 'x', '`'][random.nextInt(7)];
            styler.edited(buffer.replaceRange(start, end, inserted));
          }
          final fresh = DocumentScan.of(buffer);
          final kept = styler.handOver();
          final changes = kept?.changes;
          if (kept != null && previous != null && changes != null) {
            expect(changes.since, same(previous.changes!.token));
            final replayed = List<Block>.of(previous.blocks);
            for (final stretch in changes.stretches!) {
              replayed.replaceRange(
                stretch.start,
                stretch.start + stretch.removed,
                kept.blocks.sublist(
                  stretch.start,
                  stretch.start + stretch.inserted,
                ),
              );
            }
            expect(
              replayed.map(shape).toList(),
              kept.blocks.map(shape).toList(),
              reason: 'round $round edit $edit: the changes replayed',
            );
          }
          if (kept != null) previous = kept;
          if (kept == null) {
            expect(
              styler.settled,
              isFalse,
              reason: 'only an owed scan is kept',
            );
            continue;
          }
          final reason = 'round $round edit $edit:\n${buffer.text}';
          expect(kept.revision, buffer.revision);
          expect(blocks(kept.blocks), blocks(fresh.blocks), reason: reason);
          expect(scope(kept.scope), scope(fresh.scope), reason: reason);
        }
      }
    });

    test('hand over nothing while an edit left the scan owed', () {
      // Finishing it for the reader would put the rest of the note on its
      // frame: it scans for itself instead.
      final buffer = SourceBuffer.fromText(
        [for (var at = 0; at < 3 * 4096; at++) 'line $at\n'].join('\n'),
      );
      final styler = SourceStyler(buffer);
      expect(styler.handOver(), isNotNull);
      styler.edited(buffer.replaceRange(0, 0, '\$\$\n'));
      expect(styler.settled, isFalse);
      expect(styler.handOver(), isNull);
    });

    test('a keystroke parses the block it landed in, not the screen', () {
      final lines = [
        for (var at = 0; at < 200; at++) 'Paragraph $at with **bold**.\n',
      ];
      final buffer = SourceBuffer.fromText(lines.join('\n'));
      final styler = SourceStyler(buffer);
      for (var at = 0; at < 60; at++) {
        styler.tokensOf(at);
      }
      final before = styler.parses;
      // A line added at the top moves every block on screen down by one.
      styler.edited(buffer.replaceRange(0, 0, 'new\n'));
      for (var at = 0; at < 61; at++) {
        styler.tokensOf(at);
      }
      expect(styler.parses - before, lessThanOrEqualTo(2));
    });

    test('reclaim lets go of the parses, a block is read again (#1195)', () {
      final lines = [
        for (var at = 0; at < 200; at++) 'Paragraph $at with **bold**.\n',
      ];
      final buffer = SourceBuffer.fromText(lines.join('\n'));
      final styler = SourceStyler(buffer);
      for (var at = 0; at < 60; at++) {
        styler.tokensOf(at);
      }
      final first = styler.parses;
      // Moved down by a line, the blocks on screen are found by their text.
      styler.edited(buffer.replaceRange(0, 0, 'new\n'));
      for (var at = 0; at < 61; at++) {
        styler.tokensOf(at);
      }
      expect(styler.parses - first, lessThanOrEqualTo(2), reason: 'kept');

      MemoryReclaim.reclaimAll();
      final second = styler.parses;
      styler.edited(buffer.replaceRange(0, 0, 'more\n'));
      for (var at = 0; at < 62; at++) {
        styler.tokensOf(at);
      }

      expect(styler.parses - second, greaterThan(25), reason: 'read again');
    });

    test('the frame after an Enter re-joins no block it read (#362)', () {
      // Below an edit that changes the line count, the blocks are read back
      // moved (`BlockList`, one shift per chunk): the object a parse was
      // made of is not the one the next frame reads, so the cache looked it
      // up by identity and every line below the Enter re-joined its whole
      // block and hashed it (#316, on the path a keystroke draws). A chunk
      // holds `BlockList.chunkSize` blocks, so the note is long enough for
      // the lines on screen to be past the chunk the Enter landed in.
      final lines = [
        for (var at = 0; at < 1200; at++) 'Paragraph $at with **bold**.\n\n',
      ];
      final buffer = SourceBuffer.fromText(lines.join('\n'));
      final styler = SourceStyler(buffer);
      const from = 2000;
      const to = 2060;
      for (var at = from; at < to; at++) {
        styler.tokensOf(at);
      }
      // An Enter at the top of the note, as a writer makes one.
      styler.edited(buffer.replaceRange(0, 0, 'new\n'));
      for (var at = from; at < to; at++) {
        styler.tokensOf(at);
      }
      final reads = styler.blockTextReads;
      expect(reads, greaterThan(0), reason: 'the edit moved every block');

      for (var at = from; at < to; at++) {
        styler.tokensOf(at);
      }

      expect(
        styler.blockTextReads - reads,
        0,
        reason:
            'the lines below the Enter, and their blocks, are what they '
            'were',
      );
    });

    test('a keystroke in indented code rescans no definition (#496)', () {
      // A note that is mostly indented lines — code, verse, a nested list —
      // which used to be definition candidates for being indented: an edit
      // to any of them read every one of them again. One real footnote
      // stays among them and is still held.
      final lines = <String>[
        'see [^a] here',
        '[^a]: the one definition',
        '    its body',
        'a plain break',
        for (var at = 0; at < 2000; at++) '    code line $at',
      ];
      final buffer = SourceBuffer.fromText(lines.join('\n'));
      final styler = SourceStyler(buffer);
      expect(styler.footnotes, hasLength(1), reason: 'the footnote is held');
      final before = styler.definitionLinesRescanned;
      for (var at = 0; at < 20; at++) {
        final offset = buffer.offsetOfLine(100 + at);
        final edit = at.isEven
            ? buffer.insert(offset, 'x')
            : buffer.insert(offset, '\n    more code');
        styler.edited(edit);
      }
      expect(
        styler.definitionLinesRescanned - before,
        0,
        reason: 'a keystroke in indented code touches no definition',
      );
    });

    test('an edit to a footnote body still updates the footnote (#496)', () {
      final buffer = SourceBuffer.fromText(
        'see [^a]\n[^a]: first\n    body here\n',
      );
      final styler = SourceStyler(buffer);
      expect(styler.footnotes.single.body, 'first\nbody here');
      final at = buffer.offsetOfLine(2) + 4;
      styler.edited(buffer.replaceRange(at, at + 4, 'BODY'));
      expect(styler.footnotes.single.body, 'first\nBODY here');
    });
  });

  group('the footnotes an edit leaves are the ones a fresh scan finds', () {
    // The incremental state (which lines hold a definition, a citation or a
    // footnote's body) has to be the scan's, whatever the edit did to the
    // footnote a run of indented lines ran on from: a definition created,
    // removed, its body extended, its body ended (#496).
    String scopeOf(DocumentScope scope) => [
      for (final entry in scope.references.entries)
        '${entry.key}=${entry.value.destination}',
      '${scope.footnoteCounts}',
      '${scope.footnoteLabels}',
      for (final note in scope.footnotes) '${note.label}:${note.body}',
    ].join('\n');

    void expectFresh(SourceStyler styler, String reason) {
      final buffer = styler.buffer;
      expect(
        scopeOf(styler.scope),
        scopeOf(DocumentScope.scan(buffer, buffer.revision)),
        reason: '$reason:\n${buffer.text}',
      );
    }

    SourceEdit setLine(SourceBuffer buffer, int line, String text) {
      final start = buffer.offsetOfLine(line);
      return buffer.replaceRange(
        start,
        start + buffer.lineLengthAt(line),
        text,
      );
    }

    SourceEdit addLine(SourceBuffer buffer, int line, String text) =>
        buffer.insert(buffer.offsetOfLine(line), '$text\n');

    SourceEdit dropLine(SourceBuffer buffer, int line) => buffer.replaceRange(
      buffer.offsetOfLine(line),
      buffer.offsetOfLine(line + 1),
      '',
    );

    test('ending a footnote body keeps the citation its line still makes', () {
      // Line 2 is a footnote's body while line 1 defines one, and a
      // citation on its own account: once line 1 is not a definition it is
      // only the citation, and `z` is still numbered.
      final buffer = SourceBuffer.fromText(
        'see [^a] and [^z]\n[^a]: def\n    code [^z]\n[^z]: zed\n',
      );
      final styler = SourceStyler(buffer)
        ..edited(setLine(buffer, 1, 'not a definition'));
      expectFresh(styler, 'the definition ended');

      final alone = SourceBuffer.fromText(
        '[^a]: def\n    code [^z]\n[^z]: zed',
      );
      final other = SourceStyler(alone);
      expect(other.footnotes.map((note) => note.label), ['z']);
      other.edited(setLine(alone, 0, 'plain'));
      expectFresh(other, 'the only citation of z is the indented line');
      expect(other.footnotes.map((note) => note.label), ['z']);
    });

    test('a definition created, removed, extended and ended', () {
      final buffer = SourceBuffer.fromText(
        'plain\n    code [^z]\n    more\nlast [^a]\n[^z]: zed\n[^a]: ay',
      );
      final styler = SourceStyler(buffer);
      expectFresh(styler, 'as loaded');
      styler.edited(setLine(buffer, 0, '[^q]: now a definition'));
      expectFresh(styler, 'a definition created above an indented run');
      styler.edited(addLine(buffer, 3, '    another body line [^a]'));
      expectFresh(styler, 'its body extended');
      styler.edited(setLine(buffer, 0, 'plain again'));
      expectFresh(styler, 'the definition removed');
      styler
        ..edited(setLine(buffer, 0, '[^q]: back'))
        ..edited(setLine(buffer, 2, 'a plain line ends the body'));
      expectFresh(styler, 'the body ended from inside');
      styler.edited(dropLine(buffer, 0));
      expectFresh(styler, 'the definition line deleted');
    });

    test('every edit of a note of footnotes leaves the fresh scan', () {
      const alphabet = <String>[
        '',
        'plain text',
        'cites [^a] and [^z]',
        '[^a]: first',
        '[^z]: last',
        '[r]: https://x',
        '    body [^z]',
        '    body [^a] too',
        '    plain body',
        '   [^a]: three spaces',
      ];
      final random = Random(496);
      for (var round = 0; round < 120; round++) {
        final lines = [
          for (var at = 0; at < 12; at++)
            alphabet[random.nextInt(alphabet.length)],
        ];
        final buffer = SourceBuffer.fromText(lines.join('\n'));
        final styler = SourceStyler(buffer);
        expectFresh(styler, 'round $round as loaded');
        for (var step = 0; step < 25; step++) {
          final text = alphabet[random.nextInt(alphabet.length)];
          final line = random.nextInt(buffer.lineCount);
          final edit = switch (random.nextInt(4)) {
            0 => addLine(buffer, line, text),
            1 when buffer.lineCount > 2 => dropLine(buffer, line),
            2 => buffer.insert(
              buffer.offsetOfLine(line) + buffer.lineLengthAt(line),
              random.nextBool() ? ' [^z]' : '  ',
            ),
            _ => setLine(buffer, line, text),
          };
          styler.edited(edit);
          expectFresh(styler, 'round $round step $step');
        }
      }
    });
  });

  test('a long note read in the background reads as one read here', () async {
    final note = [
      for (var at = 0; at < 300; at++) '- item $at with *it*\n\n> q **b**',
    ].join('\n');
    final buffer = SourceBuffer.fromText(note);
    final background = await SourceStyler.inBackground(buffer);
    final here = SourceStyler(buffer);
    expect(background.revision, buffer.revision);
    for (var at = 0; at < buffer.lineCount; at += 7) {
      expect(_describe(background, at), _describe(here, at));
    }
  });

  test('the blocks are there whenever the scan is of the buffer as it is', () {
    // A styler read here, and one that has followed an edit, have scanned the
    // current revision: the shell's tools ask for its blocks to know whether
    // the note has a list, and a null sent them to a pane that had none.
    final buffer = SourceBuffer.fromText('- uno\n- due\n');
    final styler = SourceStyler(buffer);
    expect(styler.blocks?.map((b) => b.kind), contains(BlockKind.listItem));
    styler.edited(buffer.replaceRange(0, 0, 'testo\n\n'));
    expect(styler.blocks?.map((b) => b.kind), contains(BlockKind.listItem));
  });

  test('the blocks wait for the scan, as the outline and the hand-over do', () {
    // A tap on a task box reads them to decide whether ticking the box
    // carries down its branch (#387), and settling there would put the rest
    // of the note — the work the edit that opened it was spared — on the
    // tap's frame.
    final buffer = SourceBuffer.fromText(
      [for (var at = 0; at < 3 * 4096; at++) 'line $at\n'].join('\n'),
    );
    final styler = SourceStyler(buffer);
    expect(styler.blocks, isNotNull);

    styler.edited(
      buffer.replaceRange(
        0,
        0,
        r'$$'
        '\n',
      ),
    );
    expect(styler.settled, isFalse);
    expect(styler.blocks, isNull, reason: 'the tap must not finish the scan');

    // Once the scan has caught up they are there again: the cascade waits
    // for it, it is not refused.
    while (!styler.settled) {
      styler.advance();
    }
    expect(styler.blocks, isNotNull);
  });

  test(
    'a background scan the buffer has moved on from has no blocks',
    () async {
      final buffer = SourceBuffer.fromText('- uno\n');
      final pending = SourceStyler.inBackground(buffer);
      buffer.replaceRange(0, 0, 'x');
      final stale = await pending;
      expect(
        stale.blocks,
        isNull,
        reason: 'they are of a text no longer there',
      );
    },
  );

  // A long paragraph is one line of thousands of pieces: they are walked once,
  // and come to what looking all of them over at each stretch comes to.
  test('the pieces of a line are flattened as looking at each says', () {
    final random = Random(7);
    for (var round = 0; round < 400; round++) {
      final pieces = <InlinePiece>[
        for (var at = random.nextInt(14); at > 0; at--)
          () {
            final start = random.nextInt(20);
            return InlinePiece(
              TokenKind.values[random.nextInt(TokenKind.values.length)],
              start,
              start + random.nextInt(9),
              random.nextInt(6) == 0
                  ? LineTokens.structural
                  : random.nextInt(4),
              marker: random.nextInt(3) == 0,
            );
          }(),
      ];
      final marksEnd = random.nextInt(6);
      final flat = LineTokens.flatten(pieces, marksEnd);
      final cuts = {
        for (final piece in pieces) ...[piece.start, piece.end],
      }.toList()..sort();
      for (var at = 0; at + 1 < cuts.length; at++) {
        final (from, to) = (cuts[at], cuts[at + 1]);
        final over = [
          for (final piece in pieces)
            if (piece.start <= from && piece.end >= to)
              if (piece.depth == LineTokens.structural || from >= marksEnd)
                piece,
        ];
        // The deepest, the last given of two as deep.
        final best = over.fold<InlinePiece?>(
          null,
          (best, piece) =>
              best == null || piece.depth >= best.depth ? piece : best,
        );
        final around = <TokenKind>{
          if (best != null && best.depth < LineTokens.structural)
            for (var depth = 0; depth < best.depth; depth++)
              for (final piece in over)
                if (piece.depth == depth && !piece.marker) piece.kind,
        }..remove(best?.kind);
        final token = flat
            .where((token) => token.start <= from && token.end >= to)
            .singleOrNull;
        expect(
          (token?.kind, token?.marker, token?.outer.join(' ') ?? ''),
          (best?.kind, best?.marker, around.join(' ')),
          reason: 'round $round, $from to $to',
        );
      }
    }
  });
}
