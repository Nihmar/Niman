// The windowed read view. The property under test is the one the whole surface
// is built around: opening a long note must not lay it all out, so the number
// of blocks *built* has to stay near the number a viewport can show — and must
// grow when the viewport moves, or the windowing would just be a way of not
// rendering.
import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:katex_dart/katex_dart.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/markdown/background_scan.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/block_view.dart';
import 'package:niman/src/markdown/render/code_piece_view.dart';
import 'package:niman/src/markdown/render/footnote_list.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/read_pieces.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/source_styler.dart';
import 'package:niman/src/preview/math_box_painter.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/preview/math_widget.dart';
import 'package:path/path.dart' as p;

import '../../tool/spec_suite.dart';
import '../fakes/item_mark_finder.dart';
import '../fakes/text_tops.dart';

/// A cache that renders in-line, as the preview's own tests do.
MathCache _syncCache() => MathCache(
  renderer: (tex, {required displayMode}) =>
      renderToBox(tex, options: KatexOptions(displayMode: displayMode)),
);

/// A note of [paragraphs] paragraphs, each two lines of prose.
String _note(int paragraphs) {
  final buffer = StringBuffer();
  for (var at = 0; at < paragraphs; at++) {
    buffer
      ..writeln('Paragraph $at has **bold** and `code` and a [link](u).')
      ..writeln('Its second line continues the paragraph.')
      ..writeln();
  }
  return buffer.toString();
}

/// Pumps the read view over [document] and hands back its state.
Future<MarkdownReadViewState> _pump(
  WidgetTester tester,
  String document, {
  ScrollController? controller,
  NoteColumn column = NoteColumn.off,
}) async {
  final parser = ReadParser();
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MarkdownReadView(
          buffer: SourceBuffer.fromText(document),
          parser: parser,
          mathCache: _syncCache(),
          controller: controller,
          column: column,
        ),
      ),
    ),
  );
  await tester.pump();
  return tester.state<MarkdownReadViewState>(find.byType(MarkdownReadView));
}

void main() {
  testWidgets('an inline comment shows nothing; another tag shows', (
    tester,
  ) async {
    await _pump(
      tester,
      'Recognized words <!-- ocr 0.1 0.1 0.5 0.13 --> and <b>bold</b>\n',
    );
    expect(find.textContaining('Recognized words'), findsOne);
    expect(find.textContaining('<!--'), findsNothing);
    expect(find.textContaining('<b>'), findsOne);
  });

  testWidgets('a block id at the end of a paragraph is not drawn (#844)', (
    tester,
  ) async {
    await _pump(
      tester,
      'A paragraph with an id ^37066d\n\n'
      '- an item ^item-1\n- another\n\n'
      '> a quote\n\n^quote-1\n\n'
      '## A heading ^head-1\n\n'
      'A caret ^ in the middle and ^not-last words\n',
    );

    expect(find.textContaining('A paragraph with an id'), findsOne);
    expect(find.textContaining('^37066d'), findsNothing);
    expect(find.textContaining('an item'), findsOne);
    expect(find.textContaining('^item-1'), findsNothing);
    expect(find.textContaining('^quote-1'), findsNothing);
    expect(find.textContaining('A heading'), findsOne);
    expect(find.textContaining('^head-1'), findsNothing);
    expect(
      find.textContaining('A caret ^ in the middle and ^not-last words'),
      findsOne,
      reason: "only an id that ends the block is the block's name",
    );
  });

  testWidgets('a block id stays in the buffer the read view draws', (
    tester,
  ) async {
    final buffer = SourceBuffer.fromText('A paragraph ^37066d\n');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownReadView(
            buffer: buffer,
            parser: ReadParser(),
            mathCache: _syncCache(),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('^37066d'), findsNothing);
    expect(buffer.text, 'A paragraph ^37066d\n', reason: 'a projection only');
  });

  testWidgets('the keys move the page: arrows, page keys, Home and End', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final state = await _pump(tester, _note(300), controller: controller);
    // A click gives the view the keyboard.
    await tester.tap(find.byType(MarkdownReadView));
    await tester.pump();
    final position = controller.position;
    final row = markdownThemeOf(tester.element(find.byType(MarkdownReadView)))
        .lineHeight;

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(position.pixels, closeTo(row, 0.01));
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pump();
    expect(
      position.pixels,
      closeTo(row + position.viewportDimension - row, 0.01),
      reason: 'a page is the viewport less the row kept for context',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(position.pixels, closeTo(position.viewportDimension - row, 0.01));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump();
    }
    expect(position.pixels, position.maxScrollExtent);
    expect(state.mounted, isTrue);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await tester.pump();
    expect(position.pixels, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
    await tester.pump();
    expect(position.pixels, 0, reason: 'nothing above the top');
  });

  testWidgets('a new text far down the pane does not loop the layout', (
    tester,
  ) async {
    // The footnote list kept the children of the text before, laid out at
    // its end; a new text, at an offset far into its body, had it asking the
    // viewport for corrections that never agreed (a layout loop, found on
    // the geometry note).
    String withFootnotes(String body, String Function(int n) definition) {
      final note = StringBuffer(body);
      for (var n = 1; n <= 60; n++) {
        note.writeln('A citation[^$n].');
      }
      note.writeln();
      for (var n = 1; n <= 60; n++) {
        note.writeln('[^$n]: ${definition(n)}');
      }
      return note.toString();
    }

    final controller = ScrollController();
    addTearDown(controller.dispose);
    await _pump(
      tester,
      withFootnotes(_note(20), (n) => 'short $n'),
      controller: controller,
    );
    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();
    await tester.pump();
    final far = controller.offset;
    await _pump(
      tester,
      withFootnotes(
        _note(3000),
        (n) => List.filled(60, 'a long definition, $n').join(' '),
      ),
      controller: controller,
    );
    expect(tester.takeException(), isNull);
    expect(controller.offset, closeTo(far, 1));
  });

  testWidgets('a definition is not drawn in the body, a formula in it or not', (
    tester,
  ) async {
    // A definition is syntax: the parser files it with the footnotes and
    // gives the block nothing back. With a formula or a wikilink in it, the
    // placeholders standing in for them were something, and the block was
    // drawn in the note's body — ` ￼ is *big*.` after the paragraph.
    await _pump(
      tester,
      'a claim[^1]\n\n[^1]: Where \$x^2\$ is *big*.\n\n'
      '[ref]: https://example.com "[[a note]]"\n',
    );
    final body = [
      for (final widget in tester.widgetList<RichText>(
        find.descendant(
          of: find.byType(BlockView),
          matching: find.byType(RichText),
        ),
      ))
        if (find
            .ancestor(
              of: find.byWidget(widget),
              matching: find.byType(FootnoteRow),
            )
            .evaluate()
            .isEmpty)
          widget.text.toPlainText(),
    ];
    expect(body.any((text) => text.contains('big')), isFalse, reason: '$body');
    expect(body.any((text) => text.contains('example')), isFalse);
  });
  testWidgets(
    "a footnote's body is drawn as prose: its formulas, its emphasis",
    (tester) async {
      // The footnotes were drawn as their source: `$x^2$` and `*big*` as
      // written, where the note's own paragraphs typeset and stress them
      // (device screenshot 2026-09-23).
      tester.view.physicalSize = const Size(600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(tester, 'a claim[^1]\n\n[^1]: Where \$x^2\$ is *big*.\n');
      final texts = [
        for (final widget in tester.widgetList<RichText>(
          find.descendant(
            of: find.byType(FootnoteRow),
            matching: find.byType(RichText),
          ),
        ))
          widget.text.toPlainText(),
      ];
      expect(texts.where((text) => text.contains('big')), isNotEmpty);
      expect(texts.any((text) => text.contains(r'$x^2$')), isFalse);
      expect(texts.any((text) => text.contains('*big*')), isFalse);
    },
  );
  testWidgets('a footnote body runs on to its indented continuation (#361)', (
    tester,
  ) async {
    // A definition was read off its own line only, so the body the note ended
    // with was the first line of the note and the lines indented under it
    // lived in the file alone. The package reads them as one body
    // (`FootnoteDefSyntax`: an indented line continues the definition).
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      'a claim[^1]\n\n[^1]: Where the body starts,\n'
      '    and runs on here.\n',
    );
    final texts = [
      for (final widget in tester.widgetList<RichText>(
        find.descendant(
          of: find.byType(FootnoteRow),
          matching: find.byType(RichText),
        ),
      ))
        widget.text.toPlainText(),
    ];
    expect(texts.any((text) => text.contains('body starts')), isTrue);
    expect(
      texts.any((text) => text.contains('runs on here')),
      isTrue,
      reason: 'the continued line is drawn with the body: $texts',
    );
  });
  testWidgets("a tight list's items touch, and a blank line is live's row", (
    tester,
  ) async {
    // Every block left a spacing under it, and a blank line was a block of
    // its own that drew one and left one: a tight list's items stood apart
    // where `live` draws them one under the other, and two paragraphs a
    // blank line apart were three spacings apart. Then a blank line was
    // 1 em, where `live` draws it as one of its rows, 1.5 em: every block
    // under one stood higher than it did a pane flip before.
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(tester, '- one\n- two\n  - three\n\npara\n\n\nnext\n');
    Rect rowOf(String text) => tester.getRect(
      find.byWidgetPredicate(
        (widget) => widget is RichText && widget.text.toPlainText() == text,
      ),
    );
    final row = markdownThemeOf(tester.element(find.byType(MarkdownReadView)))
        .lineHeight;
    expect(rowOf('two').top, closeTo(rowOf('one').bottom, 0.01));
    expect(rowOf('three').top, closeTo(rowOf('two').bottom, 0.01));
    expect(rowOf('para').top - rowOf('three').bottom, closeTo(row, 0.01));
    expect(
      rowOf('next').top - rowOf('para').bottom,
      closeTo(2 * row, 0.01),
      reason: 'two blank lines are two rows',
    );
  });
  group('a code block too long to lay out whole', () {
    /// A fence of [lines] numbered lines, between two paragraphs.
    String fence(int lines) {
      final out = StringBuffer('before\n\n```dart\n');
      for (var at = 0; at < lines; at++) {
        out.writeln('var line$at = $at;');
      }
      out.write('```\n\nafter\n');
      return out.toString();
    }

    testWidgets(
      'is drawn in pieces, fences out, as the viewport reaches them',
      (tester) async {
        final state = await _pump(tester, fence(5000));
        // Only the pieces on screen are built, not five thousand lines.
        final pieces = tester.widgetList<CodePieceView>(
          find.byType(CodePieceView),
        );
        expect(pieces, isNotEmpty);
        expect(pieces.length, lessThan(5));
        final first = pieces.first;
        expect(first.first, isTrue);
        final text = tester
            .widgetList<RichText>(
              find.descendant(
                of: find.byWidget(first),
                matching: find.byType(RichText),
              ),
            )
            // The code's text; its copy button's icon comes after it.
            .first
            .text
            .toPlainText();
        expect(text, startsWith('var line0 = 0;'), reason: 'the fence is out');
        const lines = MarkdownReadViewState.pieceLines;
        expect(text.split('\n'), hasLength(lines - 1));
        expect(state.mounted, isTrue);
      },
    );

    testWidgets(
      'its last piece ends at the closing fence, and the note goes on',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await _pump(tester, fence(5000), controller: controller);
        final clock = Stopwatch()..start();
        for (var pass = 0; pass < 20; pass++) {
          controller.jumpTo(controller.position.maxScrollExtent);
          await tester.pump();
        }
        clock.stop();
        final last = tester
            .widgetList<CodePieceView>(find.byType(CodePieceView))
            .where((piece) => piece.last)
            .single;
        final text = tester
            .widgetList<RichText>(
              find.descendant(
                of: find.byWidget(last),
                matching: find.byType(RichText),
              ),
            )
            .first
            .text
            .toPlainText();
        expect(text, endsWith('var line4999 = 4999;'), reason: 'fence out');
        expect(find.text('after', findRichText: true), findsOneWidget);
        // Generous for a test host; the whole block laid out took seconds.
        expect(clock.elapsedMilliseconds, lessThan(5000));
      },
    );

    testWidgets('a short block is still one block', (tester) async {
      await _pump(tester, fence(50));
      expect(find.byType(CodePieceView), findsNothing);
    });
  });

  group('a table too long to lay out whole', () {
    String table(int rows, String Function(int row) cells) => [
      '| A head | B | C |',
      '|:--|:-:|--:|',
      for (var at = 0; at < rows; at++) cells(at),
    ].join('\n');

    Future<void> pump(
      WidgetTester tester,
      String note,
      ScrollController scroll, {
      bool whole = false,
      double width = 900,
    }) async {
      tester.view.physicalSize = Size(width, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              key: ValueKey(whole),
              buffer: SourceBuffer.fromText(note),
              parser: ReadParser(),
              mathCache: _syncCache(),
              controller: scroll,
              // A text that can be marked keeps its blocks whole.
              onTapMark: whole ? (_, _, _) {} : null,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    /// What is on screen at each step down the note: every text, and where, and
    /// the page's pixels, the grid's lines with them.
    Future<List<(Map<String, Rect>, Uint8List)>> scrolled(
      WidgetTester tester,
      ScrollController scroll,
    ) async {
      final out = <(Map<String, Rect>, Uint8List)>[];
      for (final to in [0.0, 300.0, 900.0, 1500.0]) {
        scroll.jumpTo(to);
        await tester.pump();
        final pixels = await tester.runAsync(() async {
          final image = await captureImage(
            find.byType(MarkdownReadView).evaluate().single,
          );
          final data = await image.toByteData();
          image.dispose();
          return data!.buffer.asUint8List();
        });
        final texts = {
          for (final text
              in tester.allRenderObjects.whereType<RenderParagraph>())
            if (text.localToGlobal(Offset.zero) & text.size case final at
                when at.bottom > 0 && at.top < 700)
              '${text.text.toPlainText()} ${at.left.round()}': at,
        };
        out.add((texts, pixels!));
      }
      return out;
    }

    final notes = <String, String>{
      'that fits':
          'before\n\n${table(120, (at) => '| $at | **b**$at | c |')}'
          '\n\nafter',
      'wider than the pane': table(
        120,
        (at) =>
            '| row $at ${'long words here ' * (at % 7)} | b$at '
            '| `code` ${'and more ' * (at % 5)}|',
      ),
      'of rows of other lengths': table(
        120,
        (at) => at.isEven ? '| $at | b$at |' : '| $at | b$at | c | d$at |',
      ),
      'in an item': [
        '- item',
        '',
        for (final line in table(
          120,
          (at) => '| $at | b$at | c$at |',
        ).split('\n'))
          '  $line',
      ].join('\n'),
    };
    for (final MapEntry(key: name, value: note) in notes.entries) {
      testWidgets('$name is drawn in pieces as it is whole', (tester) async {
        final scroll = ScrollController();
        addTearDown(scroll.dispose);
        await pump(tester, note, scroll);
        final table = tester.widgetList<Table>(find.byType(Table)).first;
        expect(table.children.length, lessThan(ReadPieces.tableLines));
        final pieces = await scrolled(tester, scroll);
        await pump(tester, note, scroll, whole: true);
        expect(find.byType(Table), findsOneWidget);
        final whole = await scrolled(tester, scroll);
        for (var step = 0; step < whole.length; step++) {
          final (texts, pixels) = whole[step];
          expect(pieces[step].$1.keys, texts.keys, reason: 'step $step');
          for (final MapEntry(key: text, value: at) in texts.entries) {
            expect(
              pieces[step].$1[text],
              rectMoreOrLessEquals(at, epsilon: 0.01),
              reason: '"$text", step $step',
            );
          }
          // But for a shade where a line of the grid is drawn as two.
          final other = pieces[step].$2;
          for (var at = 0; at < pixels.length; at++) {
            if (pixels[at] == other[at]) continue;
            expect(other[at], closeTo(pixels[at], 16), reason: 'step $step');
          }
        }
      });
    }

    testWidgets('it ends where it is over, and the note goes on', (
      tester,
    ) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await pump(tester, notes['that fits']!, scroll);
      for (var pass = 0; pass < 10; pass++) {
        scroll.jumpTo(scroll.position.maxScrollExtent);
        await tester.pump();
      }
      expect(find.text('119', findRichText: true), findsOneWidget);
      expect(find.text('after', findRichText: true), findsOneWidget);
    });

    testWidgets('a short one, and one with a formula, is one block', (
      tester,
    ) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await pump(tester, table(40, (at) => '| $at | b | c |'), scroll);
      expect(find.byType(Table), findsOneWidget);
      await pump(
        tester,
        table(
          120,
          (at) => at == 100 ? r'| $x^2$ | b | c |' : '| $at | b | c |',
        ),
        scroll,
      );
      expect(find.byType(Table), findsOneWidget);
    });
  });

  group("a quote's content is drawn as blocks", () {
    // Drawn as one text, a quote showed a quote inside it as a paragraph
    // with no bar of its own, and a list inside it as its dashes.
    Future<void> pump(
      WidgetTester tester,
      String note, {
      void Function(int line)? onToggleTask,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              buffer: SourceBuffer.fromText(note),
              parser: ReadParser(),
              mathCache: _syncCache(),
              onToggleTask: onToggleTask,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    int bars(WidgetTester tester) =>
        tester.widgetList<Container>(find.byType(Container)).where((box) {
          final decoration = box.decoration;
          return decoration is BoxDecoration &&
              decoration.border is Border &&
              (decoration.border! as Border).left.width > 0;
        }).length;

    testWidgets('a quote inside a quote has a bar of its own', (tester) async {
      await pump(tester, '> outer\n>\n> > inner\n> > > deepest\n');
      expect(bars(tester), 3);
      expect(find.textContaining('deepest', findRichText: true), findsOne);
      expect(find.textContaining('>', findRichText: true), findsNothing);
    });

    testWidgets('a list inside a quote has its bullets and boxes', (
      tester,
    ) async {
      await pump(tester, '> text\n>\n> - item\n> - [ ] task\n');
      expect(findBullet(), findsOne);
      expect(findCheckbox(ticked: false), findsOne);
      expect(find.textContaining('- item', findRichText: true), findsNothing);
    });

    testWidgets("a task inside a quote is ticked on the note's own line", (
      tester,
    ) async {
      final ticked = <int>[];
      await pump(
        tester,
        'before\n\n> text\n>\n> - [ ] task\n',
        onToggleTask: ticked.add,
      );
      await tester.tap(findCheckbox(ticked: false));
      expect(ticked, [4]);
    });
  });

  testWidgets('the note column centres the text, as the preview does', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(tester, 'a paragraph\n', column: const NoteColumn(width: 600));
    final left = tester.getTopLeft(find.textContaining('a paragraph')).dx;
    // (1400 - 600 - 2 * 16) / 2 of side space, then the 16 px inset.
    expect(left, 384 + 16);
  });

  testWidgets('a long note lays out a viewport, not the note', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = await _pump(tester, _note(400));
    expect(state.blockCount, greaterThan(700), reason: 'a long note');
    // A 600-pixel viewport holds a few dozen paragraphs; the rest must not
    // have been built.
    expect(
      state.builtBlocks,
      lessThan(state.blockCount ~/ 4),
      reason: 'built ${state.builtBlocks} of ${state.blockCount}',
    );
    expect(state.totalExtent, greaterThan(0));
  });

  testWidgets('what the viewport shows is on screen', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(
      tester,
      '# First\n\nA paragraph with **bold** text.\n\n## Second',
    );
    expect(find.textContaining('First'), findsOneWidget);
    expect(find.textContaining('bold'), findsWidgets);
    final screen = StringBuffer();
    for (final widget in tester.allWidgets) {
      if (widget is Text) {
        final span = widget.textSpan;
        if (span != null) screen.write(span.toPlainText());
      }
    }
    expect(screen.toString(), isNot(contains('**')));
  });

  testWidgets('a far jump builds a viewport, not what it passes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final controller = ScrollController();
    addTearDown(controller.dispose);
    final state = await _pump(tester, _note(400), controller: controller);
    final atStart = state.builtBlocks;
    expect(atStart, lessThan(120), reason: 'a viewport at the top');

    // Jumping most of the way down the note. `SliverList` built every block it
    // passed — 2 772 ms and 3 156 of 7 530 blocks on the geometry note (#251) —
    // because it cannot place a child it has not laid out. This sliver places
    // them from the height map, so it builds what the viewport shows.
    controller.jumpTo(controller.position.maxScrollExtent * 0.9);
    await tester.pump();
    await tester.pump();
    expect(
      state.builtBlocks - atStart,
      lessThan(120),
      reason: 'built ${state.builtBlocks - atStart} blocks for one jump',
    );

    // And it really is the end of the note down there.
    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Paragraph 399'), findsWidgets);
  });

  testWidgets('a block taller than its estimate is drawn whole', (
    tester,
  ) async {
    // One paragraph, one source line, a dozen visual ones at this width: the
    // shape a source-line estimate gets wrong, and what a device found (#250) —
    // the sliver *forced* each child to the estimate, so this paragraph showed
    // its first line and lost the rest, with a gap where the next block begins.
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final long = List.filled(20, 'wrapping words').join(' ');
    await _pump(tester, '$long\n\nAfter.');

    final blocks = find.byType(BlockView);
    expect(blocks, findsWidgets);
    final first = tester.getSize(blocks.at(0));
    expect(
      first.height,
      greaterThan(150),
      reason: 'the wrapped paragraph is drawn ${first.height} px tall',
    );
    // And the block after it starts below it rather than over it.
    expect(
      tester.getTopLeft(blocks.at(1)).dy,
      greaterThanOrEqualTo(tester.getTopLeft(blocks.at(0)).dy + first.height),
    );
  });

  group('going back over blocks no frame has drawn', () {
    final marks = RegExp(r'B\d+\.');

    /// A note of blocks taller than their estimates (prose of one line that
    /// wraps) and shorter (a formula of one row written on three lines).
    String mixed(int blocks) => [
      for (var at = 0; at < blocks; at++)
        switch (at % 4) {
          0 => '## B$at. A heading',
          1 => 'B$at. ${List.filled(20 + at * 13 % 150, 'prose').join(' ')}',
          2 => '\$\$\nx\n\$\$\n\nB$at. After a formula',
          _ => '- B$at. ${List.filled(at % 50, 'item').join(' ')}',
        },
    ].join('\n\n');

    Future<void> wheel(WidgetTester tester, double by) async {
      tester.binding.handlePointerEvent(
        PointerScrollEvent(
          position: const Offset(400, 300),
          scrollDelta: Offset(0, by),
        ),
      );
      await tester.pump();
    }

    testWidgets('the text moves by the scroll, up to the top of the note', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final note = mixed(240);
      final state = await _pump(tester, note, controller: controller);
      state.jumpToLine('\n'.allMatches(note).length ~/ 2);
      await tester.pumpAndSettle();
      var steps = 0;
      while (controller.offset > 0) {
        final before = textTops(tester, marks);
        await wheel(tester, -120);
        final after = textTops(tester, marks);
        // A note drawn shorter than estimated ends sooner: the last step is
        // what is left of it.
        if (controller.offset == 0) break;
        expectMovedBy(before, after, 120, reason: 'step ${steps++}');
        await tester.pumpAndSettle();
        expectMovedBy(after, textTops(tester, marks), 0, reason: 'at rest');
      }
      expect(steps, greaterThan(50));
      await wheel(tester, -240);
      await tester.pumpAndSettle();
      expect(controller.offset, 0);
      expect(textTops(tester, marks).keys.first, 'B0.');
      expect(
        tester.getTopLeft(find.textContaining('B0.', findRichText: true)).dy,
        lessThan(40),
        reason: 'the top of the note is its top: no room left over it',
      );
    });

    testWidgets('a page at a time, the line at the top goes to the bottom', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final state = await _pump(tester, mixed(240), controller: controller);
      state.jumpToLine(600);
      await tester.pumpAndSettle();
      final page = controller.position.viewportDimension - 40;
      for (var at = 0; at < 8; at++) {
        final before = textTops(tester, marks);
        await wheel(tester, -page);
        final after = textTops(tester, marks);
        final still = before.keys.where(after.containsKey);
        for (final name in still) {
          expect(after[name]! - before[name]!, closeTo(page, 0.5));
        }
      }
    });
  });

  testWidgets('what a frame laid out is remembered', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = await _pump(tester, _note(40));
    expect(state.builtBlocks, greaterThan(0));
    // The measurements are the estimator's only feed: without them, the height
    // of the part of the note no frame has laid out is pure guesswork.
    for (var at = 0; at < 3; at++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(state.measuredBlocks, greaterThan(0));
    expect(state.totalExtent, greaterThan(0));
  });

  testWidgets('an empty note draws nothing rather than failing', (
    tester,
  ) async {
    final state = await _pump(tester, '');
    expect(state.blockCount, lessThanOrEqualTo(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a rescan follows the buffer revision', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final buffer = SourceBuffer.fromText('# One\n\nfirst');
    final parser = ReadParser();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownReadView(
            buffer: buffer,
            parser: parser,
            mathCache: _syncCache(),
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownReadViewState>(
      find.byType(MarkdownReadView),
    );
    final before = state.blockCount;

    // A new buffer, as a tab switch hands one over.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownReadView(
            buffer: SourceBuffer.fromText('# One\n\nfirst\n\nsecond\n\nthird'),
            parser: parser,
            mathCache: _syncCache(),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(state.blockCount, greaterThan(before));
    expect(tester.takeException(), isNull);
  });

  group('another revision of the note', () {
    const kinds = <String>[
      '# A heading',
      'A paragraph with **bold**, `code` and a [link][r].',
      '',
      '',
      '- an item',
      '- [ ] a task',
      '> a quote',
      '> [!note] A callout',
      '```dart',
      'final x = 1;',
      '```',
      '| a | b |',
      '|---|---|',
      'Its citation[^1].',
      '[^1]: a footnote',
      '[r]: target',
      '---',
    ];

    Widget pane(SourceBuffer buffer, ReadParser parser, MathCache math) =>
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              buffer: buffer,
              parser: parser,
              mathCache: math,
              // Another closure each time, as the note's pane gives.
              onTapWikiLink: (_) => parser.parseCount,
              onToggleTask: (_) => parser.parseCount,
            ),
          ),
        );

    /// What each text of the page says, styles and all, and where it is.
    List<(String, Offset, Size)> drawn(WidgetTester tester) => [
      for (final text in tester.allRenderObjects.whereType<RenderParagraph>())
        (text.text.toStringDeep(), text.localToGlobal(Offset.zero), text.size),
    ];

    testWidgets('builds the blocks it changed', (tester) async {
      final parser = ReadParser();
      final math = _syncCache();
      final note = SourceBuffer.fromText('# one\n\ntwo\n\n- three\n\nfour');
      await tester.pumpWidget(pane(note.snapshot(), parser, math));
      await tester.pump();
      note.replaceRange(7, 10, 'TWO');
      final built = <int>[];
      addTearDown(() => debugOnRebuildDirtyWidget = null);
      debugOnRebuildDirtyWidget = (element, _) {
        if (element.widget case BlockView(:final read)) {
          built.add(read.block.startLine);
        }
      };
      await tester.pumpWidget(pane(note.snapshot(), parser, math));
      debugOnRebuildDirtyWidget = null;
      expect(built, [2]);
      expect(find.text('TWO', findRichText: true), findsOneWidget);
    });

    testWidgets('a kept block calls what the pane is given now', (
      tester,
    ) async {
      final parser = ReadParser();
      final math = _syncCache();
      final note = SourceBuffer.fromText('- [ ] do');
      final ticked = <String>[];
      Widget build(String owner) => MaterialApp(
        home: Scaffold(
          body: MarkdownReadView(
            buffer: note,
            parser: parser,
            mathCache: math,
            onToggleTask: (line) => ticked.add('$owner $line'),
          ),
        ),
      );
      await tester.pumpWidget(build('first'));
      await tester.pumpWidget(build('second'));
      await tester.tapAt(
        tester.getTopLeft(find.byType(BlockView)) + const Offset(10, 10),
      );
      expect(ticked, ['second 0']);
    });

    testWidgets('draws what a page opened on it draws', (tester) async {
      final random = Random(7);
      String some(int lines) => List.generate(
        lines,
        (_) => kinds[random.nextInt(kinds.length)],
      ).join('\n');
      final note = SourceBuffer.fromText(some(40));
      final parser = ReadParser();
      final math = _syncCache();
      for (var round = 0; round < 60; round++) {
        final at = random.nextInt(min(note.length, 400) + 1);
        final end = min(note.length, at + random.nextInt(40));
        note.replaceRange(
          at,
          random.nextInt(3) == 0 ? end : at,
          random.nextBool() ? 'x' : '\n${some(random.nextInt(3))}\n',
        );
        final now = note.snapshot();
        await tester.pumpWidget(pane(now, parser, math));
        await tester.pump();
        final kept = drawn(tester);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(pane(now, ReadParser(), math));
        await tester.pump();
        expect(kept, drawn(tester), reason: 'round $round');
        // The page the next round's revision is another of.
        await tester.pumpWidget(pane(now, parser, math));
        await tester.pump();
      }
    });
  });

  test('every field a block is drawn from is compared', () {
    String read(String name) =>
        File(p.join('lib', 'src', 'markdown', 'render', name))
            .readAsStringSync();
    final source = read('block_view.dart');
    final fields = RegExp(r'^  final [^;=]+ (\w+);', multiLine: true)
        .allMatches(source.substring(0, source.indexOf('final class _Drawer')))
        .map((match) => match[1]!)
        .toSet();
    expect(fields, hasLength(greaterThan(10)));
    final compared = read('read_block_views.dart');
    expect(
      fields.where((name) => !compared.contains(RegExp('a\\.$name\\b'))),
      isEmpty,
    );
  });

  group('a long note is scanned in the background', () {
    setUp(() {
      MarkdownReadViewState.backgroundLines = 20;
      // Three paragraphs of `_note`'s: the top drawn while the rest is read.
      MarkdownReadViewState.headLines = 9;
    });
    tearDown(() {
      MarkdownReadViewState.backgroundLines = 50000;
      MarkdownReadViewState.headLines = 5000;
    });

    /// Waits for the isolate, then for the frame that draws its answer.
    Future<void> settle(WidgetTester tester) async {
      for (var round = 0; round < 50; round++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
        final state = tester.state<MarkdownReadViewState>(
          find.byType(MarkdownReadView),
        );
        // The answer can land during the pump, after its build: one more.
        if (!state.scanning) {
          await tester.pump();
          return;
        }
      }
    }

    Widget view(SourceBuffer buffer, ReadParser parser) => MaterialApp(
      home: Scaffold(
        body: MarkdownReadView(
          buffer: buffer,
          parser: parser,
          mathCache: _syncCache(),
        ),
      ),
    );

    // #1199: a long note opened straight in the read view mounts the editor
    // behind it too, and each pane scanned the note: the blocks held twice.
    testWidgets('waits for the scan another reader is making', (tester) async {
      final buffer = SourceBuffer.fromText(_note(20));
      final shared = Completer<DocumentScan?>();
      final scansBefore = backgroundScans;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              buffer: buffer,
              parser: ReadParser(),
              mathCache: _syncCache(),
              sharedScan: (_) => shared.future,
            ),
          ),
        ),
      );
      final state = tester.state<MarkdownReadViewState>(
        find.byType(MarkdownReadView),
      );
      expect(state.scanning, isTrue);
      expect(find.textContaining('Paragraph 0', findRichText: true), findsOne);

      shared.complete(DocumentScan.of(buffer));
      await settle(tester);

      expect(state.scanning, isFalse);
      expect(state.blockCount, greaterThan(20));
      expect(
        backgroundScans,
        scansBefore,
        reason: 'the pane scanned the lines the other reader was scanning',
      );
    });

    testWidgets('scans for itself when the other reader has nothing', (
      tester,
    ) async {
      final buffer = SourceBuffer.fromText(_note(20));
      final scansBefore = backgroundScans;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              buffer: buffer,
              parser: ReadParser(),
              mathCache: _syncCache(),
              sharedScan: (_) async => null,
            ),
          ),
        ),
      );
      await settle(tester);

      final state = tester.state<MarkdownReadViewState>(
        find.byType(MarkdownReadView),
      );
      expect(state.blockCount, greaterThan(20));
      expect(backgroundScans, scansBefore + 1);
    });

    // #1236: the editor's styling failed, and the pane stayed on the top of
    // the note, with the error unhandled.
    testWidgets('scans for itself when the other reader fails', (tester) async {
      final buffer = SourceBuffer.fromText(_note(20));
      final scansBefore = backgroundScans;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              buffer: buffer,
              parser: ReadParser(),
              mathCache: _syncCache(),
              sharedScan: (_) async => throw StateError('styling failed'),
            ),
          ),
        ),
      );
      await settle(tester);

      final state = tester.state<MarkdownReadViewState>(
        find.byType(MarkdownReadView),
      );
      expect(state.scanning, isFalse);
      expect(state.blockCount, greaterThan(20));
      expect(backgroundScans, scansBefore + 1);
    });

    testWidgets('the first look draws the top, then the whole note', (
      tester,
    ) async {
      // The pane stayed empty for the whole scan: 22 s on a phone for the
      // 247 MB note (device log, 2026-09-24).
      final parser = ReadParser();
      await tester.pumpWidget(
        view(SourceBuffer.fromText('${_note(20)}[^1]\n\n[^1]: a note'), parser),
      );
      final state = tester.state<MarkdownReadViewState>(
        find.byType(MarkdownReadView),
      );
      expect(state.scanning, isTrue);
      expect(find.byKey(const Key('read-view-scanning')), findsNothing);
      expect(find.textContaining('Paragraph 0', findRichText: true), findsOne);
      expect(
        find.textContaining('Paragraph 5', findRichText: true),
        findsNothing,
      );
      expect(find.byKey(const Key('read-view-reading-rest')), findsOneWidget);
      expect(state.blocks, isNull, reason: 'the top is not the note to count');
      expect(state.headings, isNull);

      await settle(tester);
      expect(state.blockCount, greaterThan(20));
      expect(find.byKey(const Key('read-view-reading-rest')), findsNothing);
      expect(state.blocks, isNotNull);
      expect(find.textContaining('Paragraph 0', findRichText: true), findsOne);
      // The definitions came back with the blocks, and belong to the note.
      expect(parser.scope?.footnotes.single.body, 'a note');
    });

    testWidgets('the empty page a pane opened on is not a revision to keep', (
      tester,
    ) async {
      // #432: a note view builds its read pane before the note has a buffer,
      // so the pane's first scan is the empty page. Handed the note itself, it
      // kept that page — `_shown` was not null — instead of drawing the top of
      // the note, and the pane stayed blank until the whole scan landed.
      final parser = ReadParser();
      await tester.pumpWidget(view(SourceBuffer.empty(), parser));
      await tester.pump();

      await tester.pumpWidget(view(SourceBuffer.fromText(_note(20)), parser));
      await tester.pump();

      final state = tester.state<MarkdownReadViewState>(
        find.byType(MarkdownReadView),
      );
      expect(
        state.scanning,
        isTrue,
        reason: 'the note is scanned off the frame',
      );
      expect(
        find.textContaining('Paragraph 0', findRichText: true),
        findsOne,
        reason: 'the top of the note takes the empty page at once',
      );
      expect(find.byKey(const Key('read-view-reading-rest')), findsOneWidget);

      await settle(tester);
      expect(state.blockCount, greaterThan(20));
    });

    testWidgets("each revision's definitions are the ones drawn", (
      tester,
    ) async {
      // Each revision comes as its own buffer, which is what the pane is
      // handed while a note is being edited: the live buffer is snapshotted
      // for the page ([SourceBuffer.snapshot]) rather than read in place.
      final parser = ReadParser();
      final first = SourceBuffer.fromText(
        '${_note(20)}[^1]\n\n[^1]: a note\n\n[ref]: https://x.test\n',
      );
      await tester.pumpWidget(view(first, parser));
      await settle(tester);
      expect(parser.scope?.footnotes.single.body, 'a note');
      expect(parser.scope?.references['REF']?.destination, 'https://x.test');

      // An edit somewhere else: one line added at the head.
      final second = SourceBuffer.fromText(
        'one more line to read\n${_note(20)}[^1]\n\n[^1]: a note\n\n'
        '[ref]: https://x.test\n',
      );
      await tester.pumpWidget(view(second, parser));
      await settle(tester);
      expect(
        parser.scope?.footnotes.single.body,
        'a note',
        reason: 'the same definitions, on the buffer that now holds them',
      );
      expect(parser.scope?.references['REF']?.destination, 'https://x.test');
      expect(parser.scope?.revision, second.revision);

      // A definition changed.
      final third = SourceBuffer.fromText(
        '${_note(20)}[^1]\n\n[^1]: another note\n\n[ref]: https://x.test\n',
      );
      await tester.pumpWidget(view(third, parser));
      await settle(tester);
      expect(parser.scope?.footnotes.single.body, 'another note');
    });

    testWidgets('a scan someone already holds is drawn at once', (
      tester,
    ) async {
      // The editor keeps its own reading of the note current: the pane takes
      // it rather than scanning the note in an isolate again.
      final parser = ReadParser();
      final buffer = SourceBuffer.fromText('${_note(20)}[^1]\n\n[^1]: a note');
      final held = DocumentScan.of(buffer);
      var asked = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              buffer: buffer,
              parser: parser,
              mathCache: _syncCache(),
              knownScan: (asking) {
                asked++;
                return identical(asking, buffer) ? held : null;
              },
            ),
          ),
        ),
      );
      final state = tester.state<MarkdownReadViewState>(
        find.byType(MarkdownReadView),
      );
      expect(asked, 1);
      expect(state.scanning, isFalse, reason: 'nothing was sent to scan');
      expect(find.byKey(const Key('read-view-scanning')), findsNothing);
      expect(state.blockCount, held.blocks.length);
      expect(find.textContaining('Paragraph 0', findRichText: true), findsOne);
      expect(parser.scope?.footnotes.single.body, 'a note');
    });

    testWidgets('the heights a frame measured outlive the next hand-over', (
      tester,
    ) async {
      // Estimating every block again forgot them, and on 2 M blocks cost
      // 100–200 ms; the editor's hand-over says which blocks are new.
      final parser = ReadParser();
      final live = SourceBuffer.fromText(_note(40));
      final styler = SourceStyler(live);
      Widget view() {
        final snapshot = live.snapshot();
        return MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              buffer: snapshot,
              parser: parser,
              mathCache: _syncCache(),
              knownScan: (buffer) {
                final scan = styler.handOver()!;
                return DocumentScan(
                  blocks: scan.blocks,
                  scope: scan.scope.on(buffer, buffer.revision),
                  revision: buffer.revision,
                  changes: scan.changes,
                );
              },
            ),
          ),
        );
      }

      await tester.pumpWidget(view());
      await tester.pump();
      MarkdownReadViewState state() =>
          tester.state<MarkdownReadViewState>(find.byType(MarkdownReadView));
      final measured = state().measuredBlocks;
      expect(measured, greaterThan(5), reason: 'a screen of blocks drawn');

      // A paragraph added far below what is on screen.
      final end = live.length;
      styler.edited(live.replaceRange(end, end, '\nA new paragraph.\n'));
      await tester.pumpWidget(view(), phase: EnginePhase.build);
      expect(
        state().measuredBlocks,
        measured,
        reason: 'no block on screen changed, so none lost its height',
      );
      await tester.pump();
      expect(state().blockCount, styler.handOver()!.blocks.length);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a held scan of another revision is not taken', (tester) async {
      final parser = ReadParser();
      final buffer = SourceBuffer.fromText(_note(20));
      final stale = DocumentScan.of(buffer);
      buffer.replaceRange(0, 0, '# Now\n\n');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              buffer: buffer,
              parser: parser,
              mathCache: _syncCache(),
              knownScan: (_) => stale,
            ),
          ),
        ),
      );
      expect(
        tester
            .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
            .scanning,
        isTrue,
        reason: 'its blocks are of lines no longer there',
      );
      await settle(tester);
      expect(find.textContaining('Now', findRichText: true), findsOne);
    });

    testWidgets('a footnote cited mid-sentence is not a reason to reuse', (
      tester,
    ) async {
      // The citations are the footnotes' order and numbering, and the key the
      // reuse is decided by read only the lines that open with `[`: a second
      // footnote cited in prose kept the scope that knew one.
      final parser = ReadParser();
      const definitions = '[^1]: one\n\n[^2]: two\n';
      await tester.pumpWidget(
        view(
          SourceBuffer.fromText('${_note(20)}See[^1].\n\n$definitions'),
          parser,
        ),
      );
      await settle(tester);
      expect(parser.scope?.footnoteLabels, ['1']);
      await tester.pumpWidget(
        view(
          SourceBuffer.fromText('${_note(20)}See[^1] and[^2].\n\n$definitions'),
          parser,
        ),
      );
      await settle(tester);
      expect(parser.scope?.footnoteLabels, ['1', '2']);
    });

    testWidgets('the revision before stays on screen meanwhile', (
      tester,
    ) async {
      final parser = ReadParser();
      await tester.pumpWidget(view(SourceBuffer.fromText(_note(20)), parser));
      await settle(tester);
      await tester.pumpWidget(
        view(SourceBuffer.fromText('# Now\n\n${_note(20)}'), parser),
      );
      expect(find.byKey(const Key('read-view-scanning')), findsNothing);
      expect(find.textContaining('Paragraph 0', findRichText: true), findsOne);
      await settle(tester);
      expect(find.textContaining('Now', findRichText: true), findsOne);
    });

    testWidgets('a jump asked for before the scan lands is taken after', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              buffer: SourceBuffer.fromText(_note(200)),
              parser: ReadParser(),
              mathCache: _syncCache(),
              controller: controller,
            ),
          ),
        ),
      );
      tester
          .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
          .jumpToLine(450);
      await settle(tester);
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0));
    });
  });

  // The preview's own widget tests, ported to the engine that replaces it. What
  // was ported is deliberate: the behaviours belong to the *renderer* — does a
  // note with every construct draw, do task boxes appear, does a formula that
  // fails take the screen down — and what was left behind is the preview's
  // asynchronous machinery (the skeleton before the first parse lands, the
  // line-keyed scroll map), which the read view does not have because it draws
  // its first frame synchronously.
  group("ported from the preview's tests", () {
    testWidgets('a note with every extra renders', (tester) async {
      tester.view.physicalSize = const Size(900, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(
        tester,
        '# Heading\n\n'
        'Paragraph with **bold**, *italic*, `code` and a '
        '[link](https://example.com).\n\n'
        '> A quote to end all quotes.\n\n'
        '- a bullet\n'
        '- [x] a checked box\n'
        '- [ ] an unchecked box\n\n'
        '| a | b |\n|---|---|\n| 1 | 2 |\n\n'
        r'Inline $x^2$ and a display block:'
        '\n\n'
        r'$$\int_0^1 x\,dx$$'
        '\n\n'
        '~~~dart\nfinal x = 1;\n~~~\n',
      );
      expect(tester.takeException(), isNull);
      final screen = StringBuffer();
      for (final widget in tester.allWidgets) {
        if (widget is Text) {
          final data = widget.data;
          if (data != null) screen.write(' $data');
          final span = widget.textSpan;
          if (span != null) screen.write(' ${span.toPlainText()}');
        }
      }
      final text = screen.toString();
      for (final wanted in <String>[
        'Heading',
        'Paragraph with bold',
        'A quote to end all quotes',
        'a bullet',
        'final x = 1;',
      ]) {
        expect(text, contains(wanted), reason: wanted);
      }
      expect(text, isNot(contains('**')));
      expect(text, isNot(contains('```')));
    });

    testWidgets('task boxes are drawn, in a tight and a loose list', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(900, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(tester, '- [x] tight checked\n- [ ] tight unchecked\n');
      expect(findCheckbox(ticked: true), findsOneWidget);
      expect(findCheckbox(ticked: false), findsOneWidget);

      await _pump(tester, '- [x] loose checked\n\n- [ ] loose unchecked\n');
      expect(findCheckbox(ticked: true), findsOneWidget);
      expect(findCheckbox(ticked: false), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('display math renders inside a list', (tester) async {
      tester.view.physicalSize = const Size(900, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(
        tester,
        '- an item\n\n  '
        r'$$x^2 + y^2 = z^2$$'
        '\n',
      );
      expect(tester.takeException(), isNull);
      // Typeset rather than shown: the tex is nowhere on screen.
      final screen = StringBuffer();
      for (final widget in tester.allWidgets) {
        if (widget is Text) {
          final span = widget.textSpan;
          if (span != null) screen.write(' ${span.toPlainText()}');
        }
      }
      expect(screen.toString(), isNot(contains(r'$$')));
      expect(screen.toString(), contains('an item'));
    });

    testWidgets('a display formula sits in the middle of the column', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const tex = 'x^2 + y^2 = z^2';
      final cache = _syncCache();
      final parser = ReadParser();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              buffer: SourceBuffer.fromText('\$\$\n$tex\n\$\$\n'),
              parser: parser,
              mathCache: cache,
            ),
          ),
        ),
      );
      await tester.pump();
      // Typeset rather than still waiting: a placeholder would satisfy the
      // geometry below without a formula ever having been drawn.
      expect(cache.boxFor(tex, displayMode: true), isNotNull);
      final box = tester.getRect(find.byType(BlockMathView));
      // A block is laid out on the sliver's cross axis with a *tight* width,
      // and the katex painter always starts its ink at the canvas origin — so
      // a box as wide as the column is a formula painted at the column's left
      // edge, however wide the formula itself is.
      expect(
        box.width,
        lessThan(200),
        reason: 'the formula, not the column it sits in',
      );
      // 600 minus the 16-pixel page margin on either side.
      expect(box.center.dx, closeTo(300, 0.5));
    });

    testWidgets('a jump to a source line lands on that block', (tester) async {
      // #256: an anchor jump arrives as a source *line*, and turning it into
      // pixels through a uniform fraction of the note's height is wrong by a
      // screen on a note whose paragraphs differ this much in height — one
      // source line each, five or thirty visual ones. The height map knows
      // where every block starts, so the line resolves to a block.
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final state = await _pump(tester, _note(400), controller: controller);

      // Two lines of prose and a blank line per paragraph, so paragraph 5
      // starts at source line 15.
      state.jumpToLine(15);
      await tester.pump();
      final target = find.textContaining('Paragraph 5 has', findRichText: true);
      expect(target, findsOneWidget);
      expect(
        tester.getTopLeft(target).dy,
        lessThan(40),
        reason: 'the target block is at the top, not a screen away',
      );
      // The block above it is not on screen: the jump moved where it said.
      expect(
        find.textContaining('Paragraph 3 has', findRichText: true),
        findsNothing,
      );
      expect(
        find.textContaining('Paragraph 0 has', findRichText: true),
        findsNothing,
      );
    });

    testWidgets('a jump into tall paragraphs is corrected until it lands', (
      tester,
    ) async {
      // The map estimates a paragraph from its *source* lines, and each of
      // these is thirty words: one source line, eight or nine visual ones. So
      // the first pass lands where the estimate says — several screens short —
      // and the frame that lands measures the blocks around it, which pushes
      // the target's own offset down. That is what the correction loop is for.
      tester.view.physicalSize = const Size(600, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final filler = List.filled(30, 'filler words').join(' ');
      final document = StringBuffer();
      for (var at = 0; at < 12; at++) {
        document
          ..writeln(filler)
          ..writeln();
      }
      document
        ..writeln('The target paragraph.')
        ..writeln();
      for (var at = 0; at < 6; at++) {
        document
          ..writeln(filler)
          ..writeln();
      }
      final state = await _pump(
        tester,
        document.toString(),
        controller: controller,
      );
      // Twelve paragraphs of two lines each: the target is at line 24.
      state.jumpToLine(24);
      await tester.pumpAndSettle();
      final target = find.textContaining(
        'The target paragraph',
        findRichText: true,
      );
      expect(target, findsOneWidget);
      expect(
        tester.getTopLeft(target).dy,
        lessThan(40),
        reason: 'the estimate was screens out and the correction closed it',
      );
    });

    testWidgets('a line inside a tall block still lands on its block', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final long = List.filled(40, 'wrapping words').join(' ');
      final state = await _pump(
        tester,
        'a first paragraph\n\n$long\n\nanother\n',
        controller: controller,
      );
      // Line 2 is the first line of the tall paragraph.
      state.jumpToLine(2);
      await tester.pump();
      expect(
        find.textContaining('wrapping words', findRichText: true),
        findsWidgets,
      );
      expect(tester.getTopLeft(find.byType(BlockView).at(1)).dy, lessThan(40));
    });

    testWidgets('a fenced block is coloured by its language', (tester) async {
      // Phase 2's own exit criteria ask for code colouring, and neither surface
      // had it: the preview's `syntaxHighlighter` was never wired (only a test
      // passed one), so a code block was one monospace colour everywhere.
      tester.view.physicalSize = const Size(600, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(tester, '```dart\nfinal x = 1; // a comment\n```\n');
      final paragraph = tester
          .renderObjectList<RenderParagraph>(find.byType(RichText))
          .firstWhere(
            (paragraph) => paragraph.text.toPlainText().contains('final x = 1'),
          );
      // A manual walk, not `visitChildren`: that one skips a span with no text
      // of its own, and the *colours* live on the wrapper spans the token tree
      // puts around each token.
      final colours = <Color>{};
      void walk(InlineSpan span) {
        final colour = span.style?.color;
        if (colour != null) colours.add(colour);
        final children = span is TextSpan ? span.children : null;
        children?.forEach(walk);
      }

      walk(paragraph.text);
      expect(
        colours.length,
        greaterThan(1),
        reason: 'a keyword and a comment are not the same colour: $colours',
      );
      expect(
        paragraph.text.toPlainText(),
        contains('final x = 1; // a comment'),
        reason: 'the code itself is untouched',
      );
    });

    testWidgets('a table cell with inline math lays out', (tester) async {
      // A table's columns are `IntrinsicColumnWidth`, so a cell paragraph is
      // asked for its intrinsic size — and that asks its `WidgetSpan` children
      // for a **dry baseline**. `_RenderInlineMath` implements the laid-out one
      // and not the dry one, which Flutter treats as a broken render object: an
      // assertion in debug, a wrong baseline in release. The engine's own gate
      // found it (§8.4.4's geometry test), not a device.
      tester.view.physicalSize = const Size(600, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(
        tester,
        '| a | b |\n|---|---|\n| '
        r'$x^2$'
        ' | plain |\n',
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('plain', findRichText: true), findsWidgets);
    });

    testWidgets('sibling items share an indent, a sublist steps in', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // The depth used to be the content column of the item *before*, so the
      // second item of a list was drawn 14 px right of the first and the item
      // after a sublist further still (device report, 2026-09-21: "il punto b
      // non dovrebbe essere doppiamente indentato").
      await _pump(tester, '- one\n  - nested\n- two\n');
      final markers = findBullet();
      expect(markers, findsNWidgets(3));
      final xs = <double>[
        for (final marker in markers.evaluate())
          (marker.renderObject! as RenderBox).localToGlobal(Offset.zero).dx,
      ];
      expect(xs[1], greaterThan(xs[0]), reason: 'the sublist steps in');
      expect(xs[2], xs[0], reason: 'a sibling is not pushed past the first');
      expect(
        xs[1],
        tester.getTopLeft(find.text('one', findRichText: true)).dx,
        reason: "a sublist starts where its parent's text does",
      );
    });

    testWidgets('a one-line display is a block, not a span in the prose', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const tex = 'x^2 + y^2 = z^2';
      final cache = _syncCache();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              buffer: SourceBuffer.fromText('\$\$$tex\$\$\n'),
              parser: ReadParser(),
              mathCache: cache,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(cache.boxFor(tex, displayMode: true), isNotNull);
      // A block, not a `WidgetSpan` inside a paragraph: a span leaves the
      // object replacement character in its paragraph's text, and a line the
      // preview draws as a centered block would be a box at the left margin
      // (#252).
      final prose = tester.allWidgets
          .whereType<Text>()
          .map((widget) => widget.textSpan?.toPlainText() ?? '')
          .join();
      expect(prose, isNot(contains('\uFFFC')));
      expect(
        tester.getRect(find.byType(BlockMathView)).center.dx,
        closeTo(300, 0.5),
      );
    });

    testWidgets('two display blocks in a row are two formulas', (tester) async {
      tester.view.physicalSize = const Size(600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cache = _syncCache();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              // The line that closes the first block starts with `$$`, and so
              // does the line that opens the second: the scanner read the run
              // as one block and the view drew one formula holding both texes.
              buffer: SourceBuffer.fromText('\$\$\na\n\$\$\n\$\$\nb\n\$\$\n'),
              parser: ReadParser(),
              mathCache: cache,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(cache.boxFor('a', displayMode: true), isNotNull);
      expect(cache.boxFor('b', displayMode: true), isNotNull);
      expect(
        tester
            .widgetList<BlockMathView>(find.byType(BlockMathView))
            .map((view) => view.tex),
        <String>['a', 'b'],
      );
    });

    testWidgets('a formula wider than the pane is broken, not cut', (
      tester,
    ) async {
      // #257: a third of the geometry note's 824 display formulas are wider
      // than a phone pane, and they were clamped to it and cut — a reader
      // studying from a phone could not see the end of the equation. Full size
      // on two lines beats shrunk onto one.
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const tex =
          '2(x_1 + x_2) - 3(y_1 + y_2) + (z_1 + z_2) = (2x_1 - 3y_1 + z_1) + '
          '(2x_2 - 3y_2 + z_2) = 0;';
      final cache = _syncCache();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              buffer: SourceBuffer.fromText('\$\$\n$tex\n\$\$\n'),
              parser: ReadParser(),
              mathCache: cache,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(cache.boxFor(tex, displayMode: true), isNotNull);
      final painted = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byType(BlockMathView),
              matching: find.byType(CustomPaint),
            ),
          )
          .where((paint) => paint.painter is MathBoxPainter)
          .toList();
      expect(
        painted.length,
        greaterThan(1),
        reason: 'one box means the formula was drawn whole, which is the cut',
      );
      for (final paint in painted) {
        expect(
          paint.size.width,
          lessThanOrEqualTo(400 - 32),
          reason: 'every piece fits the pane',
        );
      }
      // The whole formula is still there: no glyph was dropped by the split.
      final drawn = tester
          .widgetList<BlockMathView>(find.byType(BlockMathView))
          .map((view) => view.tex)
          .join();
      expect(drawn, contains('2(x_1'));
      expect(drawn.trim(), endsWith('0;'));
    });

    testWidgets('a formula that cannot be typeset does not take the screen', (
      tester,
    ) async {
      // The cache's renderer throws, as a malformed expression makes it.
      final cache = MathCache(
        renderer: (tex, {required displayMode}) => throw StateError('bad tex'),
      );
      final parser = ReadParser();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownReadView(
              buffer: SourceBuffer.fromText(r'a $\frac{1}{$ b'),
              parser: parser,
              mathCache: cache,
            ),
          ),
        ),
      );
      await tester.pump();
      // The note's other words survive, which is the property that matters: one
      // bad formula must not cost a reader the paragraph.
      expect(find.textContaining('a', findRichText: true), findsWidgets);
    });

    testWidgets('every CommonMark example builds without an exception', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(900, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final suite = loadSpecSuites().first;
      for (final example in suite.examples) {
        await _pump(tester, example.markdown);
        final failure = tester.takeException();
        expect(
          failure,
          isNull,
          reason:
              '${suite.name}/${example.number} '
              '@${example.section} threw $failure',
        );
      }
    });
  });
}
