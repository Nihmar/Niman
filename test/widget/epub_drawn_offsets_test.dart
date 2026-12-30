// The characters a book's marks name (#283) are counted in the text a block
// is drawn as. #1536 moves them with the text of an edited chapter, so the
// text it counts in has to be the one a selection of the read view reports:
// not the Markdown, and not `plainText`.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:katex_dart/katex_dart.dart';
import 'package:niman/src/epub/edit/epub_moves_blocks.dart';
import 'package:niman/src/markdown/drawn_text.dart';
import 'package:niman/src/markdown/hyphenation/hyphenator.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/prose_setting.dart';
import 'package:niman/src/markdown/render/prose_span.dart';
import 'package:niman/src/markdown/render/read_selection.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:path/path.dart' as p;

MathCache _syncCache() => MathCache(
  renderer: (tex, {required displayMode}) =>
      renderToBox(tex, options: KatexOptions(displayMode: displayMode)),
);

/// A chapter as the converter writes one: escapes, emphasis, a note's
/// reference with two digits, a picture, a list, a quote of two paragraphs, a
/// table and some code.
const String _chapter = r'''
# The *Alpha* chapter

First paragraph with \*stars\* and **bold words** then a note[^1] and then a
![a tiny picture](p.png) before zebra.

Second  has  double spaces and a formula $x+1$ before walrus.

- Item with _emphasis_ and the word quokka
- Another item

> First quoted paragraph with yak.
>
> Second quoted paragraph with ibex.

| Head | Other |
| --- | --- |
| cell lemur | cell newt |

```
code line with okapi
```

[^1]: The note's own words.
''';

/// A one-pixel PNG, so the picture of the chapter is one the view can draw.
final List<int> _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGP4z8DwHwAFAAH/'
  'iZk9HQAAAABJRU5ErkJggg==',
);

Future<MarkdownReadViewState> _pump(
  WidgetTester tester,
  String picture, {
  ProseSetting setting = const ProseSetting(),
}) async {
  tester.view.physicalSize = const Size(900, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(extensions: [setting]),
      home: Scaffold(
        body: MarkdownReadView(
          buffer: SourceBuffer.fromText(_chapter),
          parser: ReadParser(),
          mathCache: _syncCache(),
          selectionActions: const [],
          embedResolver: (target) async => picture,
        ),
      ),
    ),
  );
  await tester.pump();
  return tester.state<MarkdownReadViewState>(find.byType(MarkdownReadView));
}

/// The paragraphs a block of the view lays out, in order.
List<RenderParagraph> _paragraphsOf(WidgetTester tester, int line) {
  final block = find.byWidgetPredicate(
    (widget) => widget is SelectableBlock && widget.line == line,
  );
  return [
    for (final paragraph in tester.renderObjectList<RenderParagraph>(
      find.descendant(of: block, matching: find.byType(RichText)),
    ))
      if (!_insideAnother(paragraph) && !_isIcon(paragraph)) paragraph,
  ];
}

/// Whether [paragraph] is drawn inside a placeholder of another one: a
/// formula's own text is not the block's.
bool _insideAnother(RenderParagraph paragraph) {
  for (var up = paragraph.parent; up != null; up = up.parent) {
    if (up is RenderParagraph) return true;
  }
  return false;
}

/// An icon is a glyph, not text a selection takes.
bool _isIcon(RenderParagraph paragraph) =>
    paragraph.text.style?.fontFamily == 'MaterialIcons';

/// Selects words all over the chapter drawn in [setting], and looks where the
/// view says they are.
Future<void> wordsSelected(
  WidgetTester tester,
  String picture,
  ProseSetting setting,
) async {
  final view = await _pump(tester, picture, setting: setting);
  final blocks = drawnBlocksOf(_chapter);
  for (final (line, word) in [
    (0, 'chapter'),
    (2, 'zebra'),
    (5, 'double'),
    (5, 'walrus'),
    (7, 'quokka'),
    (10, 'yak'),
    (10, 'ibex'),
    (16, 'lemur'),
    (16, 'newt'),
    (18, 'okapi'),
  ]) {
    final block = blocks.firstWhere(
      (b) => b.startLine <= line && line < b.endLine,
    );
    final paragraphs = _paragraphsOf(tester, block.startLine);
    var base = 0;
    Offset? at;
    for (final paragraph in paragraphs) {
      final prose = DrawnProse(paragraph);
      final laid = paragraph.text.toPlainText();
      final text = prose.laidOut(0, prose.length).textInside(laid);
      final found = text.replaceAll(softHyphen, '').indexOf(word);
      if (found != -1) {
        final box = paragraph
            .getBoxesForSelection(prose.laidOut(found, found + word.length))
            .first;
        at = paragraph.localToGlobal(box.toRect().center);
        break;
      }
      base += text.length;
    }
    expect(at, isNotNull, reason: word);
    await tester.longPressAt(at!);
    await tester.pumpAndSettle();
    final selection = view.selection;
    expect(selection, isNotNull, reason: word);
    final start = block.text.indexOf(word);
    expect(
      (selection!.line, selection.start, selection.end),
      (block.startLine, start, start + word.length),
      reason: '"$word" of the block at line ${block.startLine} ($base)',
    );
    expect(selection.text, word);
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
  }
  await tester.pumpWidget(const SizedBox());
}

void main() {
  late Directory dir;
  late String picture;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_drawn_');
    picture = p.join(dir.path, '0.png');
    File(picture).writeAsBytesSync(_png);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  testWidgets('a block is drawn as the text the moves count in', (
    tester,
  ) async {
    await _pump(tester, picture);
    final blocks = drawnBlocksOf(_chapter);
    var checked = 0;
    for (final block in blocks) {
      final paragraphs = _paragraphsOf(tester, block.startLine);
      // The footnote's definition is drawn with the footnotes, not here.
      if (paragraphs.isEmpty) continue;
      // A placeholder is no text: what is in it, a picture or a formula,
      // is not the block's words.
      String words(String text) => text.replaceAll(drawnPlaceholder, '');
      final drawn = paragraphs.map((p) => p.text.toPlainText()).join();
      expect(
        words(drawn),
        words(block.text),
        reason: 'block at line ${block.startLine}',
      );
      checked++;
    }
    // The heading, two paragraphs, two items, the quote, the table, the code.
    expect(checked, greaterThanOrEqualTo(8));
    await tester.pumpWidget(const SizedBox());
  });

  final english = Hyphenator.parse(
    File(p.join('assets', 'hyphenation', 'hyph-en-us.tex')).readAsStringSync(),
  );

  // A book's indent and the divisions of its words are laid out with them, and
  // are none of them.
  for (final (name, setting) in [
    ('', const ProseSetting()),
    (', indented', const ProseSetting(indent: 2)),
    (', divided', ProseSetting(hyphenator: english)),
    (', indented and divided', ProseSetting(indent: 2, hyphenator: english)),
  ]) {
    testWidgets('a word selected is where the moves count it$name', (
      tester,
    ) async {
      await wordsSelected(tester, picture, setting);
    });
  }

  testWidgets('a mark is on its words where a paragraph is indented', (
    tester,
  ) async {
    await _pump(tester, picture, setting: const ProseSetting(indent: 2));
    final text = drawnBlocksOf(_chapter)
        .firstWhere((block) => block.startLine == 5)
        .text;
    final prose = DrawnProse(_paragraphsOf(tester, 5).first);
    expect(prose.hasExtras, isTrue);
    expect(
      prose.length,
      _paragraphsOf(tester, 5).first.text.toPlainText().length - 1,
    );
    final start = text.indexOf('double');
    final laid = prose.laidOut(start, start + 6);
    expect(laid.textInside(prose.paragraph.text.toPlainText()), 'double');
    // The first paragraph after the heading starts where its lines do.
    expect(DrawnProse(_paragraphsOf(tester, 2).first).hasExtras, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a mark and a copy have the words as they are read', (
    tester,
  ) async {
    final view = await _pump(
      tester,
      picture,
      setting: ProseSetting(indent: 2, hyphenator: english),
    );
    final block = drawnBlocksOf(_chapter)
        .firstWhere((block) => block.startLine == 2);
    final prose = DrawnProse(_paragraphsOf(tester, 2).first);
    final laid = prose.paragraph.text.toPlainText();
    expect(laid, contains(softHyphen));
    expect(prose.length, block.text.length);
    for (final word in ['First', 'paragraph', 'picture', 'before', 'zebra']) {
      final start = block.text.indexOf(word);
      if (start == -1) continue;
      expect(
        prose
            .laidOut(start, start + word.length)
            .textInside(laid)
            .replaceAll(softHyphen, ''),
        word,
      );
    }
    final boxes = prose.paragraph.getBoxesForSelection(
      prose.laidOut(0, block.text.indexOf('then')),
    );
    final gesture = await tester.startGesture(
      prose.paragraph.localToGlobal(boxes.first.toRect().centerLeft) +
          const Offset(1, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    await gesture.moveTo(
      prose.paragraph.localToGlobal(boxes.last.toRect().centerRight),
    );
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    final selection = view.selection!;
    expect((selection.start, selection.end), (0, block.text.indexOf('then')));
    expect(
      selection.text,
      block.text.substring(selection.start, selection.end),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a passage over a note and a picture is quoted in its words', (
    tester,
  ) async {
    final view = await _pump(tester, picture);
    final block = drawnBlocksOf(_chapter).firstWhere((b) => b.startLine == 2);
    final paragraph = _paragraphsOf(tester, 2).single;
    Offset at(int offset) => paragraph.localToGlobal(
      paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: offset, extentOffset: offset + 1),
          )
          .first
          .toRect()
          .center,
    );
    final from = block.text.indexOf('old words');
    final to = block.text.indexOf('zebra') + 3;
    final gesture = await tester.startGesture(
      at(from),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    await gesture.moveTo(at(to));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    final selection = view.selection!;
    expect(selection.line, 2);
    // Its words are the drawn ones: the note's number and the line break
    // in, the picture's placeholder out. (The end a selection reports over a
    // picture is one short of the text it holds, which is why a mark's
    // quote is the proof that its characters are right: see
    // `epub_mark_places.dart`.)
    final words = block.text.replaceAll(drawnPlaceholder, '');
    expect(words, contains(selection.text));
    expect(selection.text, isNot(contains(drawnPlaceholder)));
    expect(selection.text, contains('note1'));
    await tester.pumpWidget(const SizedBox());
  });
}
