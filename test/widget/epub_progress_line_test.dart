// A book's progress line (#1275): the chapter's percentage, the book's and
// the time left, a tap moving to the next view and keeping it; between the
// buttons of the book's one row on a narrow pane, under the book's title and
// across the row on a wide one.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/ui/epub_bar.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_progress_line.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';

void main() {
  late Directory dir;
  late List<EpubProgressView> kept;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_epub_progress_');
    kept = [];
  });
  tearDown(() {
    dir.deleteSync(recursive: true);
    EpubLooks.reset();
  });

  String twoChapters() => writeTestEpub(
    p.join(dir.path, 'novel.epub'),
    chapters: [
      (path: 'one.xhtml', body: '<h1>Chapter one</h1><p>It begins.</p>'),
      (
        path: 'two.xhtml',
        body:
            '<h1>Chapter two</h1>'
            '${List.filled(80, '<p>A long paragraph of the book.</p>').join()}'
            '<p id="end">The end.</p>',
      ),
    ],
    nav:
        '<ol><li><a href="one.xhtml">One</a></li>'
        '<li><a href="two.xhtml#end">The end</a></li></ol>',
  ).path;

  Future<void> pump(WidgetTester tester, String path) async {
    // Real time: the book is read on an isolate, which fake time never
    // lets finish.
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EpubPane(
              path: path,
              cacheDir: () async => p.join(dir.path, 'cache'),
              onProgressView: kept.add,
            ),
          ),
        ),
      );
      final state = tester.state<EpubPaneState>(find.byType(EpubPane));
      for (var i = 0; i < 250 && state.document == null && !state.failed; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pumpAndSettle();
  }

  Finder line() => find.byKey(const Key('epub-progress'));

  /// What the line says now: its label, not the book's title over it.
  String said(WidgetTester tester) => tester
      .widgetList<Text>(
        find.descendant(of: line(), matching: find.byType(Text)),
      )
      .where((text) => text.key != const Key('epub-progress-heading'))
      .map((text) => text.data!)
      .join();

  testWidgets('the line opens on the chapter, at its start', (tester) async {
    await pump(tester, twoChapters());
    expect(line(), findsOneWidget);
    expect(said(tester), 'One · 0%');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a tap moves to the next view, shown at once and kept', (
    tester,
  ) async {
    await pump(tester, twoChapters());
    await tester.tap(line());
    await tester.pumpAndSettle();
    expect(said(tester), startsWith('0% of the book · chapter 1 of 2'));
    expect(kept, [EpubProgressView.book]);
    expect(EpubLooks.look.progress, EpubProgressView.book);
    await tester.tap(line());
    await tester.pumpAndSettle();
    expect(said(tester), startsWith('Chapter ≈ 1 min · Book ≈ 2 min'));
    await tester.tap(line());
    await tester.pumpAndSettle();
    expect(said(tester), 'One · 0%');
    expect(kept, [
      EpubProgressView.book,
      EpubProgressView.time,
      EpubProgressView.chapter,
    ]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a drag along the track goes through the chapter, and no '
      'further than its end', (tester) async {
    await pump(tester, twoChapters());
    final track = find.byKey(const Key('epub-progress-scrubber'));
    expect(track, findsOneWidget);
    final box = tester.getRect(track);
    // From just inside the track, to past its end.
    await tester.dragFrom(
      box.centerLeft + const Offset(1, 0),
      Offset(box.width, 0),
    );
    await tester.pumpAndSettle();
    expect(said(tester), startsWith('One · '), reason: 'the drag began in it');
    expect(said(tester), isNot('One · 0%'));
    expect(kept, isEmpty, reason: 'a drag is not a tap');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("in the book's view the drag goes through the whole book", (
    tester,
  ) async {
    EpubLooks.apply(const EpubLook(progress: EpubProgressView.book));
    await pump(tester, twoChapters());
    final box = tester.getRect(find.byKey(const Key('epub-progress-scrubber')));
    await tester.dragFrom(
      box.centerLeft + const Offset(1, 0),
      Offset(box.width * 0.6, 0),
    );
    await tester.pumpAndSettle();
    expect(said(tester), contains('chapter 2 of 2'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a book opens on the view last kept', (tester) async {
    EpubLooks.apply(const EpubLook(progress: EpubProgressView.book));
    await pump(tester, twoChapters());
    expect(said(tester), startsWith('0% of the book'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a jump moves it at once', (tester) async {
    await pump(tester, twoChapters());
    final state = tester.state<EpubPaneState>(find.byType(EpubPane));
    tester
        .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
        .jumpToLine(state.document!.contents.last.line);
    await tester.pumpAndSettle();
    expect(said(tester), startsWith('The end · '));
    expect(said(tester), isNot('The end · 0%'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('one button, saying what it shows and what a tap shows next', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, twoChapters());
    expect(
      tester.getSemantics(line()),
      isSemantics(
        label: 'One · 0%',
        hint: 'Show progress in the book',
        isButton: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  group('to a screen reader', () {
    /// The node a screen reader adjusts.
    final adjustable = find.semantics.byAction(SemanticsAction.increase);

    /// The percentage the book's view says.
    int percent(WidgetTester tester) =>
        int.parse(RegExp(r'^(\d+)% of').firstMatch(said(tester))!.group(1)!);

    testWidgets('the line is adjustable, and says how far in a percentage '
        '(#1440)', (tester) async {
      final semantics = tester.ensureSemantics();
      EpubLooks.apply(const EpubLook(progress: EpubProgressView.book));
      await pump(tester, twoChapters());
      expect(
        tester.getSemantics(line()),
        isSemantics(
          isButton: true,
          hasTapAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
          value: '0%',
          increasedValue: '10%',
          decreasedValue: '0%',
        ),
      );
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('an increase goes a tenth of the book on, and a decrease '
        'goes back', (tester) async {
      final semantics = tester.ensureSemantics();
      EpubLooks.apply(const EpubLook(progress: EpubProgressView.book));
      await pump(tester, twoChapters());
      expect(percent(tester), 0);

      tester.semantics.increase(adjustable);
      await tester.pumpAndSettle();
      expect(percent(tester), closeTo(10, 3));
      expect(said(tester), contains('chapter 2 of 2'));

      tester.semantics.increase(adjustable);
      await tester.pumpAndSettle();
      expect(percent(tester), closeTo(20, 3));
      expect(
        tester.getSemantics(line()).value,
        matches(RegExp(r'^(1[6-9]|2\d)%$')),
      );

      tester.semantics.decrease(adjustable);
      await tester.pumpAndSettle();
      expect(percent(tester), closeTo(10, 3));
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
    });

    /// A chapter of 80 paragraphs, more than a screen.
    String long(String title) =>
        '<h1>$title</h1>${List.filled(80, '<p>A long paragraph.</p>').join()}';

    testWidgets("in the chapter's view an increase goes through the chapter "
        'and stops at its end, short of the next', (tester) async {
      final semantics = tester.ensureSemantics();
      final path = writeTestEpub(
        p.join(dir.path, 'long.epub'),
        chapters: [
          (path: 'one.xhtml', body: long('Chapter one')),
          (path: 'two.xhtml', body: long('Chapter two')),
        ],
        nav:
            '<ol><li><a href="one.xhtml">One</a></li>'
            '<li><a href="two.xhtml">Two</a></li></ol>',
      ).path;
      await pump(tester, path);
      expect(said(tester), 'One · 0%');

      tester.semantics.increase(adjustable);
      await tester.pumpAndSettle();
      expect(said(tester), startsWith('One · '));
      expect(said(tester), isNot('One · 0%'));
      for (var i = 0; i < 14; i++) {
        tester.semantics.increase(adjustable);
        await tester.pumpAndSettle();
      }
      expect(said(tester), startsWith('One · '), reason: 'not the next one');
      tester.semantics.decrease(adjustable);
      await tester.pumpAndSettle();
      expect(said(tester), isNot('One · 100%'));
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('its place', () {
    Future<void> sized(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pump(tester, twoChapters());
    }

    testWidgets("between the buttons of the book's one row on a narrow pane", (
      tester,
    ) async {
      await sized(tester, const Size(400, 800));
      final rect = tester.getRect(line());
      expect(rect.height, EpubProgressLine.height);
      final contents = tester.getRect(
        find.byKey(const Key('epub-contents-button')),
      );
      final fullScreen = tester.getRect(
        find.byKey(const Key('epub-full-screen-button')),
      );
      expect(rect.left, greaterThanOrEqualTo(contents.right));
      expect(rect.right, lessThanOrEqualTo(fullScreen.left));
      expect(rect.center.dy, closeTo(contents.center.dy, 1));
      expect(find.text('novel.epub'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'the chapter keeps its percentage whole, its title giving way',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final title = ('A chapter named at a length no phone has room for ' * 3)
            .trim();
        final path = writeTestEpub(
          p.join(dir.path, 'long.epub'),
          chapters: [
            (path: 'one.xhtml', body: '<h1>Chapter one</h1><p>It begins.</p>'),
          ],
          nav: '<ol><li><a href="one.xhtml">$title</a></li></ol>',
        ).path;
        await pump(tester, path);
        final percent = find.descendant(
          of: line(),
          matching: find.text(' · 0%'),
        );
        expect(percent, findsOneWidget);
        expect(
          tester.renderObject<RenderParagraph>(percent).didExceedMaxLines,
          isFalse,
        );
        final name = find.descendant(of: line(), matching: find.text(title));
        expect(
          tester.renderObject<RenderParagraph>(name).didExceedMaxLines,
          isTrue,
          reason: 'the title is what gives way',
        );
        expect(
          tester.getRect(percent).right,
          lessThanOrEqualTo(tester.getRect(line()).right),
        );
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets("on a wide one, under the book's title, its track across "
        'the room the buttons leave', (tester) async {
      await sized(tester, const Size(1000, 700));
      final heading = find.descendant(
        of: line(),
        matching: find.byKey(const Key('epub-progress-heading')),
      );
      expect(tester.widget<Text>(heading).data, 'A Test Book');
      expect(find.text('novel.epub'), findsNothing);
      final label = find.descendant(of: line(), matching: find.text(' · 0%'));
      expect(
        tester.getRect(heading).bottom,
        lessThanOrEqualTo(tester.getRect(label).top),
        reason: 'the title over the label',
      );
      final track = tester.getRect(
        find.byKey(const Key('epub-progress-scrubber')),
      );
      final contents = tester.getRect(
        find.byKey(const Key('epub-contents-button')),
      );
      expect(track.left, greaterThan(tester.getRect(heading).left));
      expect(
        track.right,
        lessThan(contents.left - EpubBar.wideGap),
        reason: 'the dots end the line',
      );
      expect(
        track.width,
        greaterThan(
          EpubProgressLine.headingWidthIn(tester.getRect(line()).width - 16),
        ),
        reason: 'the track has the room, not the words',
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('just past the breakpoint the words give way before the '
        'track', (tester) async {
      await sized(tester, const Size(680, 700));
      final inner = tester.getRect(line()).width - 16;
      final heading = find.byKey(const Key('epub-progress-heading'));
      expect(
        tester.getRect(heading).width,
        lessThanOrEqualTo(EpubProgressLine.headingWidthIn(inner) + 0.01),
      );
      expect(
        EpubProgressLine.headingWidthIn(inner),
        lessThan(EpubProgressLine.headingWidth),
      );
      final track = tester.getRect(
        find.byKey(const Key('epub-progress-scrubber')),
      );
      expect(track.width, greaterThan(60));
      await tester.pumpWidget(const SizedBox());
    });
  });
}
