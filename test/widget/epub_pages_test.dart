// A book turned a page at a time: what each page holds, how it is turned, and
// the place kept.
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/epub/epub_spacing.dart';
import 'package:niman/src/markdown/render/block_view.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/read_pages.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/fake_read_aloud_engine.dart';

/// Chapters of numbered words, `1.` `2.` …, so that a page says which of them
/// it holds: [chapters] of [paragraphs], of 9 to 89 words each.
List<TestChapter> _book(int chapters, int paragraphs) {
  var word = 0;
  return [
    for (var c = 0; c < chapters; c++)
      (
        path: 'c$c.xhtml',
        body: [
          '<h1>Chapter $c</h1>',
          for (var i = 0; i < paragraphs; i++) ...[
            if (i % 7 == 6) '<h2>Part $i</h2>',
            '<p>${[for (var w = 0; w < 9 + (i * 37) % 81; w++) '${++word}.'].join(' ')}</p>',
          ],
        ].join(),
      ),
  ];
}

void main() {
  late Directory dir;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_pages_');
    EpubLooks.apply(
      EpubLook(
        spacing: const EpubSpacing().withToggle(EpubToggle.pages, on: true),
      ),
    );
  });
  tearDown(() {
    dir.deleteSync(recursive: true);
    EpubLooks.reset();
  });

  Future<void> pump(
    WidgetTester tester, {
    List<TestChapter>? chapters,
    FakeReadAloudEngine? voice,
    Size size = const Size(400, 700),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final path = writeTestEpub(
      p.join(dir.path, 'novel.epub'),
      chapters: chapters ?? _book(3, 20),
    ).path;
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EpubPane(
              path: path,
              cacheDir: () async => p.join(dir.path, 'cache'),
              column: const NoteColumn(),
              readAloud: voice,
            ),
          ),
        ),
      );
    });
    final state = tester.state<EpubPaneState>(find.byType(EpubPane));
    while (state.document == null && !state.failed) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  MarkdownReadViewState view(WidgetTester tester) =>
      tester.state(find.byType(MarkdownReadView).first);

  ReadPages pages(WidgetTester tester) => tester
      .widget<MarkdownReadView>(find.byType(MarkdownReadView).first)
      .pages!;

  /// The page on screen, on the screen.
  Rect page(WidgetTester tester, Finder view) {
    final at = tester.getRect(
      find.descendant(of: view, matching: find.byType(CustomScrollView)),
    );
    final pages = tester.widget<MarkdownReadView>(view).pages!;
    final start = pages.start!;
    final height = pages.endOf(start) - start;
    expect(height, lessThanOrEqualTo(at.height + 0.01));
    return at.topLeft & Size(at.width, height);
  }

  /// The words, and the titles, wholly on the page; none is cut by its foot or
  /// its head.
  List<String> words(WidgetTester tester, {Finder? view}) {
    final of = view ?? find.byType(MarkdownReadView);
    final shown = page(tester, of);
    final found = <({double top, double left, String word})>[];
    for (final element
        in find
            .descendant(
              of: find.descendant(
                of: of,
                matching: find.byType(BlockView, skipOffstage: false),
                skipOffstage: false,
              ),
              matching: find.byType(RichText, skipOffstage: false),
              skipOffstage: false,
            )
            .evaluate()) {
      final paragraph = element.renderObject! as RenderParagraph;
      final text = paragraph.text.toPlainText();
      for (final match in RegExp(r'\S+').allMatches(text)) {
        final box = paragraph
            .getBoxesForSelection(
              TextSelection(baseOffset: match.start, extentOffset: match.end),
            )
            .first
            .toRect()
            .shift(paragraph.localToGlobal(Offset.zero));
        if (box.bottom <= shown.top + 0.6 || box.top >= shown.bottom - 0.6) {
          continue;
        }
        expect(box.top, greaterThan(shown.top - 0.6), reason: match[0]);
        expect(box.bottom, lessThan(shown.bottom + 0.6), reason: match[0]);
        found.add((top: box.top, left: box.left, word: match[0]!));
      }
    }
    found.sort((a, b) {
      final down = a.top.compareTo(b.top);
      return down != 0 ? down : a.left.compareTo(b.left);
    });
    return [for (final word in found) word.word];
  }

  Future<bool> turn(WidgetTester tester, {bool forward = true}) async {
    final turned = view(tester).turn(forward: forward);
    await tester.pumpAndSettle();
    return turned;
  }

  testWidgets('every word is on one page, whole, and back again', (
    tester,
  ) async {
    await pump(tester);
    final forth = [words(tester)];
    while (await turn(tester)) {
      forth.add(words(tester));
    }
    expect(pages(tester).atEnd, isTrue);
    final read = [
      for (final page in forth)
        for (final word in page)
          if (word.endsWith('.')) word,
    ];
    expect(read, [for (var i = 1; i <= read.length; i++) '$i.']);
    expect(read.length, greaterThan(2000));

    for (final page in forth) {
      if (page.contains('Chapter')) {
        expect(page.first, 'Chapter', reason: 'a chapter opens a page');
      }
      expect(
        page[page.length - 2],
        isNot(anyOf('Part', 'Chapter')),
        reason: 'no title alone at the foot',
      );
    }

    final back = [words(tester)];
    while (await turn(tester, forward: false)) {
      back.add(words(tester));
    }
    expect(back.reversed, forth);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('back from a place gone to, no word is left out', (tester) async {
    await pump(tester);
    final document = tester
        .state<EpubPaneState>(find.byType(EpubPane))
        .document!;
    view(tester)
        .showAnchor((line: document.chapters[1].line + 30, fraction: 0.4));
    await tester.pumpAndSettle();
    int number(String word) => int.parse(word.replaceAll('.', ''));
    Iterable<int> numbers() =>
        words(tester).where((w) => w.endsWith('.')).map(number);
    var first = numbers().first;
    expect(first, greaterThan(700));
    while (await turn(tester, forward: false)) {
      final now = numbers().toList();
      expect(now.first, lessThan(first));
      expect(now.last, greaterThanOrEqualTo(first - 1));
      first = now.first;
    }
    expect(first, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the keys, the wheel, the sides and a finger turn the page', (
    tester,
  ) async {
    await pump(tester);
    final one = words(tester);
    view(tester).focus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();
    final two = words(tester);
    expect(two, isNot(one));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(words(tester), one);

    final center = tester.getCenter(find.byType(CustomScrollView));
    final mouse = TestPointer(1, PointerDeviceKind.mouse)..hover(center);
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 100)));
    // One flick of a free wheel is one page.
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 100)));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(words(tester), two);

    await tester.tapAt(Offset(40, center.dy));
    await tester.pumpAndSettle();
    expect(words(tester), one);
    await tester.tapAt(Offset(360, center.dy));
    await tester.pumpAndSettle();
    expect(words(tester), two);

    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(200, 0),
      800,
    );
    await tester.pumpAndSettle();
    expect(words(tester), one);

    // Let go of before it is far enough, the page stays.
    final finger = await tester.startGesture(center);
    await finger.moveBy(const Offset(-30, 0));
    await finger.moveBy(const Offset(-20, 0));
    await tester.pump();
    expect(find.byType(RawImage), findsOneWidget, reason: 'the page follows');
    await tester.pump(const Duration(seconds: 1));
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.byType(RawImage), findsNothing);
    expect(words(tester), one);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the ends are the ends', (tester) async {
    await pump(tester);
    view(tester).focus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    final last = words(tester);
    expect(last, isNotEmpty);
    expect(await turn(tester), isFalse);
    expect(words(tester), last);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(words(tester).first, 'Chapter');
    expect(await turn(tester, forward: false), isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the first word of the page stays on it as the look changes', (
    tester,
  ) async {
    await pump(tester);
    for (var i = 0; i < 9; i++) {
      await turn(tester);
    }
    final word = words(tester).first;
    for (final look in [
      EpubLooks.look.copyWith(textScale: 1.3),
      EpubLooks.look.copyWith(
        textScale: 1.3,
        spacing: EpubLooks.look.spacing
            .withMeasure(EpubMeasure.lines, 2)
            .withMeasure(EpubMeasure.margin, 40),
      ),
    ]) {
      EpubLooks.apply(look);
      await tester.pumpAndSettle();
      expect(words(tester).take(12), contains(word));
    }
    // Scrolled, it is still there.
    EpubLooks.apply(
      EpubLooks.look.copyWith(
        spacing: EpubLooks.look.spacing.withToggle(EpubToggle.pages, on: false),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<MarkdownReadView>(find.byType(MarkdownReadView)).pages,
      isNull,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a word found is on the page, which is turned and not moved', (
    tester,
  ) async {
    await pump(tester);
    final forth = [words(tester)];
    while (await turn(tester)) {
      forth.add(words(tester));
    }
    view(tester).showAnchor((line: 0, fraction: 0));
    await tester.pumpAndSettle();
    // The word in the middle of the third page, and the last of the second:
    // its paragraph may well start on the page before.
    for (final word in [
      forth[1][forth[1].length - 1],
      forth[2][forth[2].length ~/ 2],
    ]) {
      final line = tester
          .state<EpubPaneState>(find.byType(EpubPane))
          .document!
          .markdown
          .split('\n')
          .indexWhere((line) => line.split(' ').contains(word));
      final text = tester
          .state<EpubPaneState>(find.byType(EpubPane))
          .document!
          .markdown
          .split('\n')[line];
      view(tester).reveal(line, at: ' $text'.indexOf(' $word'));
      await tester.pumpAndSettle();
      expect(words(tester), forth.firstWhere((page) => page.contains(word)));
    }
    // Far away, its paragraph starts the page, or the word is on a later one.
    final far = forth[forth.length - 4][5];
    final lines = tester
        .state<EpubPaneState>(find.byType(EpubPane))
        .document!
        .markdown
        .split('\n');
    final line = lines.indexWhere((line) => line.split(' ').contains(far));
    view(tester).reveal(line, at: ' ${lines[line]}'.indexOf(' $far'));
    await tester.pumpAndSettle();
    expect(words(tester), contains(far));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the voice turns the page in the middle of a paragraph', (
    tester,
  ) async {
    final voice = FakeReadAloudEngine();
    const sentence = 'The keeper of the light went up the stairs again';
    await pump(
      tester,
      voice: voice,
      size: const Size(700, 360),
      chapters: [
        (
          path: 'one.xhtml',
          body:
              '<p>${[for (var i = 0; i < 90; i++) '$sentence n$i.'].join(' ')}'
              '</p>',
        ),
      ],
    );
    await tester.tap(find.byKey(const Key('read-aloud-button')));
    await tester.pumpAndSettle();
    var turns = 0;
    var page = words(tester);
    for (var i = 0; i < 60; i++) {
      final id = voice.spoken[i].id;
      voice.start(id);
      await tester.pumpAndSettle();
      final now = words(tester);
      if (now.join() != page.join()) turns++;
      page = now;
      // Its first word: the rest may go on over the page.
      final before = page.indexOf('n${i - 1}.');
      expect(
        page.contains('n$i.') || before != -1 && before < page.length - 1,
        isTrue,
        reason: 'sentence $i',
      );
      voice.done(id);
      await tester.pumpAndSettle();
    }
    expect(turns, greaterThan(1));
    expect(page, contains('n59.'));
    await tester.pumpWidget(const SizedBox());
  });

  /// The words of the page [side] of two, 0 the left, on the screen.
  List<String> side(WidgetTester tester, int side) {
    final view = find.byType(MarkdownReadView).at(side);
    final pages = tester.widget<MarkdownReadView>(view).pages!;
    return pages.filled.value ? words(tester, view: view) : const [];
  }

  testWidgets('where there is room, two pages are side by side', (
    tester,
  ) async {
    await pump(tester, size: const Size(1000, 600));
    expect(find.byType(MarkdownReadView), findsNWidgets(2));
    final forth = <String>[];
    void read() =>
        forth.add([...side(tester, 0), '|', ...side(tester, 1)].join(' '));
    read();
    while (await turn(tester)) {
      read();
    }
    final numbers = [
      for (final word in forth.join(' ').split(' '))
        if (word.endsWith('.')) word,
    ];
    expect(numbers.length, greaterThan(2000));
    expect(numbers, [for (var i = 1; i <= numbers.length; i++) '$i.']);
    expect(pages(tester).atEnd, isTrue);

    final last = forth.length;
    read();
    while (await turn(tester, forward: false)) {
      read();
    }
    expect(forth.sublist(last).reversed, forth.sublist(0, last));

    // The keys of the page on the right turn both.
    await tester.tapAt(const Offset(700, 300), kind: PointerDeviceKind.mouse);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();
    forth.clear();
    read();
    expect(side(tester, 0).first, isNot('Chapter'));
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(side(tester, 0).first, 'Chapter');

    // Asked for one, or with no room for two, there is one.
    tester.view.physicalSize = const Size(800, 600);
    await tester.pumpAndSettle();
    expect(find.byType(MarkdownReadView), findsOneWidget);
    tester.view.physicalSize = const Size(1000, 600);
    EpubLooks.apply(
      EpubLooks.look.copyWith(
        spacing: EpubLooks.look.spacing.withToggle(
          EpubToggle.twoPages,
          on: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MarkdownReadView), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
