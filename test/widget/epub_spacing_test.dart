// How a book's text is spaced and set, as its look asks: the room between its
// lines, paragraphs, letters and words, its margins, its column and its
// justified lines — and the notes' own setting while it asks for nothing.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/epub/epub_book_choice.dart';
import 'package:niman/src/epub/epub_book_looks.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/epub/epub_spacing.dart';
import 'package:niman/src/markdown/hyphenation/hyphenator.dart';
import 'package:niman/src/markdown/render/line_hyphens.dart';
import 'package:niman/src/markdown/render/prose_setting.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_theme.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';

const String _long =
    'The first paragraph is long enough to wrap over more than one line of '
    'the page it is read on, whatever the width of that page may be, since '
    'it goes on for quite some time before it comes to its end at last.';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_spacing_'));
  tearDown(() {
    dir.deleteSync(recursive: true);
    EpubLooks.reset();
  });

  Future<void> pump(
    WidgetTester tester, {
    double width = 1000,
    String? language,
    EpubBookLooks looks = const EpubBookLooks.device(),
    ReadingPositions? positions,
  }) async {
    tester.view.physicalSize = Size(width, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final path = writeTestEpub(
      p.join(dir.path, 'novel.epub'),
      chapters: [
        (path: 'one.xhtml', body: '<h1>One</h1><p>$_long</p><p>Second.</p>'),
      ],
      metadata: language == null ? '' : '<dc:language>$language</dc:language>',
    ).path;
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EpubPane(
              path: path,
              cacheDir: () async => p.join(dir.path, 'cache'),
              column: const NoteColumn(),
              looks: looks,
              positions: positions,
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

  RenderParagraph text(WidgetTester tester, String words) =>
      tester.renderObject(find.textContaining(words, findRichText: true).first);

  Future<void> set(WidgetTester tester, EpubSpacing spacing) async {
    EpubLooks.apply(EpubLook(spacing: spacing));
    await tester.pumpAndSettle();
  }

  double under(WidgetTester tester) =>
      text(tester, 'Second.').localToGlobal(Offset.zero).dy -
      text(tester, 'The first').localToGlobal(Offset.zero).dy -
      text(tester, 'The first').size.height;

  int linesOf(RenderParagraph paragraph) => {
    for (final box in paragraph.getBoxesForSelection(
      TextSelection(
        baseOffset: 0,
        extentOffset: paragraph.text.toPlainText().length,
      ),
    ))
      box.top.round(),
  }.length;

  testWidgets('asked for nothing, a book is set as the notes are', (
    tester,
  ) async {
    await pump(tester);
    final pane = tester.element(find.textContaining('Second.').first);
    expect(Theme.of(pane).extension<ProseSetting>(), isNull);
    expect(epubSideInset(EpubLooks.look), 0);
    expect(epubColumn(EpubLooks.look, const NoteColumn(width: 560)).width, 560);
    expect(under(tester), closeTo(21, 0.1), reason: 'a line of 14 at 1.5');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the lines and the paragraphs move apart', (tester) async {
    await pump(tester);
    final first = text(tester, 'The first');
    final lines = linesOf(first);
    final height = first.size.height;
    expect(lines, greaterThan(1));
    await set(tester, const EpubSpacing().withMeasure(EpubMeasure.lines, 2));
    expect(first.size.height, closeTo(height * 2 / 1.5, 0.5));
    expect(under(tester), closeTo(28, 0.1), reason: 'the blank is a line');
    await set(
      tester,
      const EpubSpacing()
          .withMeasure(EpubMeasure.lines, 2)
          .withMeasure(EpubMeasure.paragraphs, 0.5),
    );
    expect(under(tester), closeTo(14, 0.1));
    await set(
      tester,
      const EpubSpacing().withMeasure(EpubMeasure.paragraphs, 0),
    );
    expect(under(tester), closeTo(0, 0.1));
    // A title keeps its line, however close the paragraphs are.
    final title = text(tester, 'One');
    expect(
      text(tester, 'The first').localToGlobal(Offset.zero).dy -
          title.localToGlobal(Offset.zero).dy -
          title.size.height,
      closeTo(21, 0.1),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a paragraph going on from another starts in from the margin', (
    tester,
  ) async {
    await pump(tester);
    double startOf(String words) {
      final paragraph = text(tester, words);
      final at = paragraph.text.toPlainText().indexOf(words);
      return paragraph
          .localToGlobal(
            paragraph
                .getBoxesForSelection(
                  TextSelection(baseOffset: at, extentOffset: at + 1),
                )
                .first
                .toRect()
                .topLeft,
          )
          .dx;
    }

    final margin = startOf('The first');
    expect(startOf('Second.'), margin);
    await set(tester, const EpubSpacing().withMeasure(EpubMeasure.indent, 2));
    expect(startOf('The first'), margin, reason: 'it follows the title');
    expect(startOf('Second.'), closeTo(margin + 28, 0.1));
    // The room is the text's: it grows with it.
    EpubLooks.apply(EpubLooks.look.copyWith(textScale: 2));
    await tester.pumpAndSettle();
    expect(startOf('Second.'), closeTo(margin + 56, 0.1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the margins and the column set the width of the text', (
    tester,
  ) async {
    await pump(tester);
    double width() => text(tester, 'The first').constraints.maxWidth;
    expect(width(), closeTo(defaultWidth, 1));
    await set(tester, const EpubSpacing().withMeasure(EpubMeasure.margin, 56));
    expect(width(), closeTo(defaultWidth - 80, 1));
    await set(tester, const EpubSpacing().withMeasure(EpubMeasure.column, 840));
    expect(width(), closeTo(840, 1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the margins are kept on a phone, whose column is the screen', (
    tester,
  ) async {
    await pump(tester, width: 390);
    double left() => text(tester, 'The first').localToGlobal(Offset.zero).dx;
    expect(left(), 16);
    await set(tester, const EpubSpacing().withMeasure(EpubMeasure.margin, 48));
    expect(left(), 48);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('letters and words move apart by the size they are read at', (
    tester,
  ) async {
    await pump(tester);
    TextStyle style() {
      TextStyle? found;
      text(tester, 'Second.').text.visitChildren((span) {
        if (span is TextSpan && span.style?.letterSpacing != null) {
          found = span.style;
        }
        return true;
      });
      return found!;
    }

    final letters = style().letterSpacing ?? 0;
    EpubLooks.apply(
      EpubLook(
        textScale: 2,
        spacing: const EpubSpacing()
            .withMeasure(EpubMeasure.letters, 0.05)
            .withMeasure(EpubMeasure.words, 0.2),
      ),
    );
    await tester.pumpAndSettle();
    expect(style().letterSpacing, closeTo(letters + 28 * 0.05, 1e-6));
    expect(style().wordSpacing, closeTo(28 * 0.2, 1e-6));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the text is as heavy as asked, and a bold word heavier', (
    tester,
  ) async {
    await pump(tester);
    FontWeight? weightOf(String words) {
      FontWeight? found;
      text(tester, words).text.visitChildren((span) {
        if (span is TextSpan && (span.text ?? '').contains(words)) {
          found = span.style?.fontWeight ?? found;
        } else if (span is TextSpan) {
          found ??= span.style?.fontWeight;
        }
        return true;
      });
      return found;
    }

    const heavy = 550.0;
    for (final (font, weight) in [
      (EpubFont.literata, const FontWeight(550)),
      (EpubFont.serif, FontWeight.w400),
    ]) {
      EpubLooks.apply(
        EpubLook(
          font: font,
          spacing: const EpubSpacing().withMeasure(EpubMeasure.weight, heavy),
        ),
      );
      await tester.pumpAndSettle();
      expect(weightOf('Second.'), weight, reason: '$font');
    }
    for (final weight in [300, 400, 550, 700]) {
      final setting = ProseSetting(weight: weight);
      for (final own in [FontWeight.w600, FontWeight.w700]) {
        expect(setting.heavier(own).value, greaterThan(weight));
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'words are divided by the rules of the book, with a hyphen each',
    (tester) async {
      await pump(tester, width: 320, language: 'en-US');
      Iterable<RenderLineHyphens> hyphens() => tester.renderObjectList(
        find.byType(LineHyphens, skipOffstage: false),
      );
      expect(hyphens(), isEmpty);
      EpubLooks.apply(
        EpubLook(
          spacing: const EpubSpacing().withToggle(
            EpubToggle.hyphenate,
            on: true,
          ),
        ),
      );
      await tester.pump();
      // The patterns are read on an isolate the first time.
      while (hyphens().isEmpty) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      final first = text(tester, 'The f');
      final laid = first.text.toPlainText();
      final divided = [
        for (var at = 1; at < laid.length - 1; at++)
          if (laid[at] == softHyphen &&
              first
                      .getOffsetForCaret(
                        TextPosition(offset: at + 1),
                        Rect.zero,
                      )
                      .dy >
                  first
                      .getOffsetForCaret(
                        TextPosition(offset: at - 1),
                        Rect.zero,
                      )
                      .dy)
            at,
      ];
      expect(divided, isNotEmpty);
      expect(hyphens().first.count, divided.length);
      expect(text(tester, 'One').text.toPlainText(), 'One', reason: 'a title');
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('a book in a language with no rules keeps its words whole', (
    tester,
  ) async {
    await pump(tester, width: 320, language: 'ja');
    await set(
      tester,
      const EpubSpacing().withToggle(EpubToggle.hyphenate, on: true),
    );
    expect(find.byType(LineHyphens), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a book opens with the look of its own', (tester) async {
    final looks = EpubBookLooks(() async => dir.path);
    final choice = const EpubBookChoice().changed(
      const EpubLook(),
      EpubLook(
        textScale: 1.5,
        spacing: const EpubSpacing().withMeasure(EpubMeasure.margin, 64),
      ),
    );
    await tester.runAsync(
      () => looks.write(EpubBookLooks.keyOf(dir.path, 'novel.epub'), choice),
    );
    await pump(
      tester,
      width: 600,
      looks: looks,
      positions: ReadingPositions(dir.path),
    );
    expect(EpubLooks.look, const EpubLook());
    final first = text(tester, 'The first');
    expect(first.localToGlobal(Offset.zero).dx, closeTo(64, 0.1));
    expect(first.textScaler.scale(10), closeTo(15, 0.1));
    // What it did not choose follows the others.
    final before = first.size.height;
    await set(tester, const EpubSpacing().withMeasure(EpubMeasure.lines, 2));
    expect(text(tester, 'The first').size.height, closeTo(before * 2 / 1.5, 1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a justified paragraph ends its lines together, a heading not', (
    tester,
  ) async {
    await pump(tester);
    expect(text(tester, 'The first').textAlign, TextAlign.start);
    await set(
      tester,
      const EpubSpacing().withToggle(EpubToggle.justify, on: true),
    );
    expect(text(tester, 'The first').textAlign, TextAlign.justify);
    expect(text(tester, 'One').textAlign, TextAlign.start);
    await tester.pumpWidget(const SizedBox());
  });
}

/// How wide a book's text is by itself: the notes' column.
const double defaultWidth = 700;
