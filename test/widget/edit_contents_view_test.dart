// The editor of a book's contents list (#1539): its rows by the pointer, the
// keys and a screen reader, the entries it takes from the text, and what it
// says of saving and leaving. The book is a real one, read here.
//
// XML is written in pieces, and a space between two would be text of the
// book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/contents_find.dart';
import 'package:niman/src/epub/contents/epub_contents_save.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_desk.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_title_field.dart';
import 'package:niman/src/ui/epub_edit/contents/edit_contents_view.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_contents_book.dart';

const String _nav =
    '<ol><li><a href="one.xhtml">One</a><ol>'
    '<li><a href="one.xhtml#inn">The inn</a></li></ol></li>\n'
    '<li><a href="two.xhtml">Two</a></li>\n'
    '<li><a href="three.xhtml">Three</a></li></ol>';

void main() {
  late Directory dir;
  late String path;
  late List<EpubContentsChange> applied;
  late List<EpubRewriteResult> answers;
  late ({String file, int line}) reading;
  EpubNotRewritten? refused;
  EpubRewritten? done;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_contents_');
    path = p.join(dir.path, 'book.epub');
    applied = [];
    answers = [];
    reading = (file: 'OEBPS/two.xhtml', line: 0);
    refused = done = null;
  });
  tearDown(() => dir.deleteSync(recursive: true));

  void book({String nav = _nav, Object? ncx}) =>
      writeBook(path, contentsBook(nav: navFile(nav), ncx: ncx));

  /// The book's own functions, called here instead of on an isolate.
  ContentsDesk desk() => ContentsDesk(
    load: () async => refused != null
        ? (contents: null, failed: refused)
        : (contents: readEpubContentsNow(path), failed: null),
    apply: (change) async {
      applied.add(change);
      return answers.isEmpty
          ? const EpubRewritten(trashed: true)
          : answers.removeAt(0);
    },
    here: (navigation) async =>
        contentsHereNow(path, reading.file, reading.line, navigation),
    headings: () async => contentsHeadingsNow(path),
    relocated: (entries) async => contentsRelocatedNow(path, entries),
    titleOf: p.url.basename,
  );

  Finder key(String name) => find.byKey(Key(name));
  final field = key('contents-title-field');

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(1000, 800),
    double textScale = 1,
    bool page = false,
    bool trash = true,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          visualDensity: page ? VisualDensity.standard : VisualDensity.compact,
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => done = await showEditContents(
                context,
                desk: desk(),
                trash: trash,
                page: page,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  /// The rows on screen, each moved in by its level.
  List<String> rows(WidgetTester tester) {
    final titles = find.byWidgetPredicate(
      (widget) => switch (widget.key) {
        Key(toString: final name) => name().contains("'contents-title-"),
        _ => false,
      },
    );
    final all = [
      for (final element in titles.evaluate())
        (
          rect: tester.getRect(find.byWidget(element.widget)),
          text: tester
              .widget<Text>(
                find
                    .descendant(
                      of: find.byWidget(element.widget),
                      matching: find.byType(Text),
                    )
                    .first,
              )
              .data!,
        ),
    ]..sort((a, b) => a.rect.top.compareTo(b.rect.top));
    if (all.isEmpty) return const [];
    final edge = all
        .map((row) => row.rect.left)
        .reduce((a, b) => a < b ? a : b);
    return [
      for (final row in all)
        '${'-' * ((row.rect.left - edge) / 20).round()}${row.text}',
    ];
  }

  List<String> list(List<ContentsEntry> entries) => [
    for (final entry in entries) '${'-' * entry.level}${entry.title}',
  ];

  Future<void> tap(WidgetTester tester, String name) async {
    await tester.tap(key(name));
    await tester.pumpAndSettle();
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey pressed, {
    LogicalKeyboardKey? held,
  }) async {
    if (held != null) await tester.sendKeyDownEvent(held);
    await tester.sendKeyEvent(pressed);
    if (held != null) await tester.sendKeyUpEvent(held);
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String name) =>
      tester.widget<ButtonStyleButton>(key(name)).enabled;
  bool can(WidgetTester tester, String name) =>
      tester.widget<IconButton>(key(name)).onPressed != null;

  group('the rows', () {
    testWidgets('are the list, and nothing is to be saved yet', (tester) async {
      book();
      await open(tester);
      expect(rows(tester), ['One', '-The inn', 'Two', 'Three']);
      expect(enabled(tester, 'contents-save'), isFalse);
      expect(enabled(tester, 'contents-undo'), isFalse);
      expect(
        tester.widget<Text>(key('contents-note')).data,
        '${AppStrings.epubContentsNote}\n${AppStrings.epubReviewTrash}',
      );
      await tap(tester, 'contents-cancel');
      expect(key('edit-contents-dialog'), findsNothing);
      expect(done, isNull);
    });

    testWidgets('a tap on a title changes it, Enter keeps it', (tester) async {
      book();
      await open(tester);
      await tap(tester, 'contents-title-2');
      await tester.enterText(field, '  Part\u0001 two ');
      await tester.pump();
      expect(enabled(tester, 'contents-save'), isTrue);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(field, findsNothing);
      expect(rows(tester), ['One', '-The inn', 'Part two', 'Three']);
      // The keys are the list's again.
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.delete);
      expect(rows(tester), ['One', '-The inn', 'Part two']);
      await tap(tester, 'contents-save');
      expect(list(applied.single.now), ['One', '-The inn', 'Part two']);
      expect(done?.trashed, isTrue);
      expect(key('edit-contents-dialog'), findsNothing);
    });

    testWidgets('Esc takes the title back, and an empty one is not kept', (
      tester,
    ) async {
      book();
      await open(tester);
      await tap(tester, 'contents-title-0');
      await tester.enterText(field, 'Other');
      await press(tester, LogicalKeyboardKey.escape);
      expect(rows(tester).first, 'One');
      expect(key('edit-contents-dialog'), findsOneWidget);
      await tap(tester, 'contents-title-0');
      await tester.enterText(field, '   ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(rows(tester).first, 'One');
      expect(enabled(tester, 'contents-save'), isFalse);
    });

    testWidgets('a title being typed is saved as it is', (tester) async {
      book();
      await open(tester);
      await tap(tester, 'contents-title-3');
      await tester.enterText(field, 'Last');
      await tester.pump();
      await tap(tester, 'contents-save');
      expect(applied.single.now.last.title, 'Last');
    });

    testWidgets('one removed leaves what it held, and comes back', (
      tester,
    ) async {
      book();
      await open(tester);
      await tap(tester, 'contents-remove-0');
      expect(rows(tester), ['The inn', 'Two', 'Three']);
      await tap(tester, 'contents-undo');
      expect(rows(tester), ['One', '-The inn', 'Two', 'Three']);
      expect(enabled(tester, 'contents-save'), isFalse);
    });

    testWidgets('go in and out where they can', (tester) async {
      book();
      await open(tester);
      expect(can(tester, 'contents-indent-0'), isFalse);
      expect(can(tester, 'contents-outdent-0'), isFalse);
      expect(can(tester, 'contents-indent-1'), isFalse);
      await tap(tester, 'contents-indent-2');
      await tap(tester, 'contents-indent-2');
      expect(rows(tester), ['One', '-The inn', '--Two', 'Three']);
      expect(can(tester, 'contents-indent-2'), isFalse);
      await tap(tester, 'contents-outdent-1');
      expect(rows(tester), ['One', 'The inn', '-Two', 'Three']);
    });

    testWidgets('a drag takes along what an entry holds', (tester) async {
      book();
      await open(tester);
      final height = tester.getSize(key('contents-handle-0')).height;
      final drag = await tester.startGesture(
        tester.getCenter(key('contents-handle-0')),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 10; i++) {
        await drag.moveBy(Offset(0, height * 0.21));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await drag.up();
      await tester.pumpAndSettle();
      expect(rows(tester), ['Two', 'One', '-The inn', 'Three']);
      await tap(tester, 'contents-undo');
      expect(rows(tester), ['One', '-The inn', 'Two', 'Three']);
    });
  });

  testWidgets('the keys do all of it', (tester) async {
    book();
    await open(tester);
    const alt = LogicalKeyboardKey.altLeft;
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowUp, held: alt);
    expect(rows(tester), ['Two', 'One', '-The inn', 'Three']);
    await press(tester, LogicalKeyboardKey.arrowDown, held: alt);
    expect(rows(tester), ['One', '-The inn', 'Two', 'Three']);
    await press(tester, LogicalKeyboardKey.arrowRight, held: alt);
    expect(rows(tester), ['One', '-The inn', '-Two', 'Three']);
    await press(tester, LogicalKeyboardKey.arrowLeft, held: alt);
    await press(tester, LogicalKeyboardKey.end);
    await press(tester, LogicalKeyboardKey.delete);
    expect(rows(tester), ['One', '-The inn', 'Two']);
    await press(tester, LogicalKeyboardKey.home);
    await press(tester, LogicalKeyboardKey.f2);
    await tester.enterText(field, 'Uno');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(rows(tester), ['Uno', '-The inn', 'Two']);
    await press(
      tester,
      LogicalKeyboardKey.keyZ,
      held: LogicalKeyboardKey.control,
    );
    await press(
      tester,
      LogicalKeyboardKey.keyZ,
      held: LogicalKeyboardKey.control,
    );
    expect(rows(tester), ['One', '-The inn', 'Two', 'Three']);
  });

  testWidgets('a screen reader has the level, and every action', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    book();
    await open(tester);
    final words = AppStrings.epubContentsLevel(2);
    final node = find.semantics.byLabel(RegExp('^The inn')).evaluate().single;
    expect(node.value, words);
    final actions = {
      for (final id in node.getSemanticsData().customSemanticsActionIds!)
        CustomSemanticsAction.getAction(id)!.label!: id,
    };
    expect(
      actions.keys,
      containsAll([
        AppStrings.toolbarOutdent,
        AppStrings.diagramBuilderRemove,
        AppStrings.homeMoveUp,
        AppStrings.homeMoveDown,
      ]),
    );
    expect(actions.keys, isNot(contains(AppStrings.toolbarIndent)));
    // Moving down goes past what follows, not into the middle of a branch.
    final one = find.semantics.byLabel(RegExp('^One')).evaluate().single;
    final down = {
      for (final id in one.getSemanticsData().customSemanticsActionIds!)
        CustomSemanticsAction.getAction(id)!.label!: id,
    }[AppStrings.homeMoveDown];
    tester.semantics.customAction(
      find.semantics.byLabel(RegExp('^One')),
      CustomSemanticsAction.getAction(down!)!,
    );
    await tester.pumpAndSettle();
    expect(rows(tester), ['Two', 'One', '-The inn', 'Three']);
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  });

  group('from the text', () {
    testWidgets('an entry where the book is read, to be named', (tester) async {
      book();
      reading = (
        file: 'OEBPS/one.xhtml',
        line: contentsHeadingsNow(path).first.headings.last.line,
      );
      await open(tester);
      await tap(tester, 'contents-add-here');
      expect(tester.widget<ContentsTitleField>(field).title, 'The road');
      await tester.enterText(field, 'On the road');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(rows(tester), ['One', '-The inn', '-On the road', 'Two', 'Three']);
      expect(find.text(AppStrings.epubContentsFromText), findsOneWidget);
      await tap(tester, 'contents-save');
      expect(applied.single.now[2].place?.file, 'OEBPS/one.xhtml');
    });

    testWidgets('the headings no entry opens at, the ones picked', (
      tester,
    ) async {
      book(nav: '<ol><li><a href="one.xhtml">One</a></li></ol>');
      await open(tester);
      await tap(tester, 'contents-find');
      // One is in the list already.
      final dialog = key('contents-headings-dialog');
      Finder heading(String title) => find.descendant(
        of: dialog,
        matching: find.widgetWithText(CheckboxListTile, title),
      );
      expect(heading('One'), findsNothing);
      expect(heading(AppStrings.lintRulesValue(4, 4)), findsOneWidget);
      await tap(tester, 'contents-headings-all');
      expect(enabled(tester, 'contents-headings-add'), isFalse);
      await tester.tap(heading('The road'));
      await tester.tap(heading('Three'));
      await tester.pump();
      expect(heading(AppStrings.lintRulesValue(2, 4)), findsOneWidget);
      await tap(tester, 'contents-headings-add');
      expect(rows(tester), ['One', '-The road', 'Three']);
      await tap(tester, 'contents-undo');
      expect(rows(tester), ['One']);
    });

    testWidgets('no heading left is said', (tester) async {
      book(
        nav:
            '<ol><li><a href="one.xhtml">1</a></li>'
            '<li><a href="one.xhtml#inn">2</a></li>'
            '<li><a href="two.xhtml">4</a></li>'
            '<li><a href="three.xhtml">5</a></li></ol>',
      );
      await open(tester);
      await tap(tester, 'contents-find');
      await tap(tester, 'contents-headings-add');
      await tap(tester, 'contents-find');
      expect(find.text(AppStrings.epubContentsNoHeadings), findsOneWidget);
    });
  });

  group('saving and leaving', () {
    testWidgets('leaving asks when something changed', (tester) async {
      book();
      await open(tester);
      await tap(tester, 'contents-remove-2');
      await tap(tester, 'contents-cancel');
      expect(find.text(AppStrings.epubEditDiscardTitle), findsOneWidget);
      await tap(tester, 'contents-keep');
      expect(rows(tester), ['One', '-The inn', 'Three']);
      await tap(tester, 'contents-cancel');
      await tap(tester, 'contents-discard');
      expect(key('edit-contents-dialog'), findsNothing);
      expect(applied, isEmpty);
    });

    testWidgets('a list with nothing in it is not saved', (tester) async {
      book(nav: '<ol><li><a href="one.xhtml">One</a></li></ol>');
      await open(tester);
      await tap(tester, 'contents-remove-0');
      expect(enabled(tester, 'contents-save'), isFalse);
      expect(find.text(AppStrings.epubContentsEmpty), findsOneWidget);
    });

    testWidgets('a book that changed meanwhile keeps what was done', (
      tester,
    ) async {
      book();
      await open(tester);
      await tap(tester, 'contents-remove-2');
      book(nav: _nav.replaceFirst('Three', 'The third'));
      answers = [const EpubNotRewritten(EpubRewriteProblem.changedOnDisk)];
      await tap(tester, 'contents-save');
      expect(find.text(AppStrings.epubRewriteChangedOnDisk), findsOneWidget);
      expect(rows(tester), ['One', '-The inn', 'The third']);
      await tap(tester, 'contents-save');
      final (:was, :now) = applied.last;
      expect(list(was.entries), ['One', '-The inn', 'Two', 'The third']);
      expect(was.digest, isNot(applied.first.was.digest));
      expect(list(now), ['One', '-The inn', 'The third']);
      expect(done, isNotNull);
    });

    testWidgets('a book that cannot be edited says why', (tester) async {
      book();
      refused = const EpubNotRewritten(EpubRewriteProblem.contentsDamaged);
      await open(tester);
      expect(find.text(AppStrings.epubContentsDamaged), findsOneWidget);
      expect(enabled(tester, 'contents-save'), isFalse);
      await tap(tester, 'contents-cancel');
      expect(key('edit-contents-dialog'), findsNothing);
    });

    testWidgets('what readers do not list is marked, two lists that differ '
        'are said, and so is no trash', (tester) async {
      book(
        nav: '<ol><li><a href="gone.xhtml">Lost</a></li></ol>',
        ncx: ncxFile(
          '<navPoint id="a" playOrder="1"><navLabel><text>One</text>'
          '</navLabel><content src="one.xhtml"/></navPoint>',
        ),
      );
      await open(tester, trash: false);
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
      expect(
        tester.widget<Text>(key('contents-note')).data,
        '${AppStrings.epubContentsDiffers}\n${AppStrings.epubContentsNote}\n'
        '${AppStrings.epubReviewNoTrash}',
      );
    });

    testWidgets('two lists that differ can be saved as they are', (
      tester,
    ) async {
      book(
        ncx: ncxFile(
          '<navPoint id="a" playOrder="1"><navLabel><text>Only</text>'
          '</navLabel><content src="one.xhtml"/></navPoint>',
        ),
      );
      await open(tester);
      expect(enabled(tester, 'contents-save'), isTrue);
      await tap(tester, 'contents-save');
      final (:was, :now) = applied.single;
      expect(now, was.entries);
      expect(done, isNotNull);
    });
  });

  testWidgets('thousands of entries are built as they are seen', (
    tester,
  ) async {
    final items = [
      for (var i = 0; i < 3000; i++) '<li><a href="one.xhtml">E$i</a></li>',
    ];
    book(nav: '<ol>${items.join()}</ol>');
    await open(tester);
    expect(rows(tester).length, lessThan(60));
    await press(tester, LogicalKeyboardKey.end);
    expect(rows(tester).last, 'E2999');
    await press(tester, LogicalKeyboardKey.home);
    expect(rows(tester).first, 'E0');
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('on a phone, with the text at $scale, a menu has it all', (
      tester,
    ) async {
      book();
      await open(
        tester,
        size: const Size(360, 640),
        textScale: scale,
        page: true,
      );
      expect(key('edit-contents-page'), findsOneWidget);
      expect(key('contents-indent-2'), findsNothing);
      await tap(tester, 'contents-menu-2');
      await tap(tester, 'contents-menu-moveUp');
      expect(rows(tester).take(2), ['Two', 'One']);
      await tap(tester, 'contents-menu-2');
      expect(
        tester
            .widget<PopupMenuItem<Object?>>(key('contents-menu-moveUp'))
            .enabled,
        isFalse,
      );
      await tap(tester, 'contents-menu-rename');
      // The keyboard comes up over half of it.
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      await tester.enterText(field, 'A title too long to be held by one line');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      await tester.ensureVisible(key('contents-find'));
      await tap(tester, 'contents-find');
      expect(key('contents-headings-page'), findsOneWidget);
      await tap(tester, 'contents-headings-add');
      await tap(tester, 'contents-save');
      expect(applied.single.now.first.title, startsWith('A title too long'));
      expect(applied.single.now, hasLength(5));
    });
  }
}
