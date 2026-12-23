// A book's controls and the screen, as the reader moves through them: a tap
// on the text takes the pane over the shell and hides the controls, the full
// screen button takes the whole screen, and in it a tap shows the row over
// the text. The line being read stays where it is on screen throughout.
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/ui/epub_bar.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_progress_line.dart';
import 'package:niman/src/ui/epub_read_aloud.dart';
import 'package:niman/src/ui/full_screen.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/fake_read_aloud_engine.dart';

String _paragraph(int i) => '<p>Paragraph $i of the book.</p>';

void main() {
  late Directory dir;
  late ValueNotifier<BookScreen?> screen;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_epub_controls_');
    screen = ValueNotifier<BookScreen?>(null);
    EpubReadAloud.lastRate = 1;
  });
  tearDown(() {
    screen.dispose();
    dir.deleteSync(recursive: true);
    EpubLooks.reset();
  });

  String book() => writeTestEpub(
    p.join(dir.path, 'novel.epub'),
    chapters: [
      (
        path: 'one.xhtml',
        body:
            '<h1>Chapter one</h1>'
            '${List.generate(150, _paragraph).join()}',
      ),
    ],
  ).path;

  Future<void> pump(
    WidgetTester tester, {
    bool shell = true,
    FakeReadAloudEngine? engine,
  }) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(title: const Text('chrome')),
            body: EpubPane(
              path: book(),
              cacheDir: () async => p.join(dir.path, 'cache'),
              fullScreen: shell ? screen : null,
              readAloud: engine,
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

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
  }

  EpubPaneState state(WidgetTester tester) =>
      tester.state<EpubPaneState>(find.byType(EpubPane));

  final row = find.byType(EpubBar);
  final hairline = find.byWidgetPredicate(
    (widget) =>
        widget is EpubProgressLine &&
        widget.shape == EpubProgressShape.hairline,
  );
  final view = find.byType(MarkdownReadView);
  final fullScreenButton = find.byKey(const Key('epub-full-screen-button'));
  final appBar = find.text('chrome');

  /// A paragraph in the upper middle of the book's view.
  String paragraphText(WidgetTester tester) {
    final area = tester.getRect(view);
    for (var i = 0; i < 150; i++) {
      final text = find.text('Paragraph $i of the book.');
      if (text.evaluate().isEmpty) continue;
      final at = tester.getTopLeft(text).dy;
      if (at > area.top + 100 && at < area.top + 200) {
        return 'Paragraph $i of the book.';
      }
    }
    throw StateError('no paragraph in view');
  }

  Finder paragraph(WidgetTester tester) => find.text(paragraphText(tester));

  /// Taps the text, as a finger does.
  Future<void> tapText(WidgetTester tester) async {
    await tester.tap(paragraph(tester));
    await tester.pumpAndSettle();
  }

  Future<void> tapHairline(WidgetTester tester) async {
    await tester.tap(hairline);
    await tester.pumpAndSettle();
  }

  /// Reads the book some way in, so the line is far from its start.
  Future<void> scrollIn(WidgetTester tester) async {
    await tester.drag(view, const Offset(0, -1500));
    await tester.pumpAndSettle();
  }

  /// Full screen, from the row's button.
  Future<void> fullScreenOn(WidgetTester tester) async {
    await tester.tap(fullScreenButton);
    await tester.pumpAndSettle();
  }

  void expectPane(WidgetTester tester) {
    expect(screen.value, isNull);
    expect(row, findsOneWidget);
    expect(hairline, findsNothing);
    expect(appBar, findsOneWidget);
    expect(tester.getRect(view).top, greaterThan(0), reason: 'under the bar');
    expect(state(tester).controls.shown, isTrue);
  }

  void expectReading(WidgetTester tester) {
    expect(screen.value?.owner, same(state(tester)));
    expect(screen.value?.immersive, isFalse);
    expect(row, findsNothing);
    expect(hairline, findsOneWidget);
    expect(tester.getRect(view).top, 0, reason: 'over the app bar');
  }

  void expectFullScreen(WidgetTester tester) {
    expect(screen.value?.owner, same(state(tester)));
    expect(screen.value?.immersive, isTrue);
    expect(state(tester).fullScreen, isTrue);
    expect(tester.getRect(view).top, 0, reason: 'over the app bar');
  }

  group('reading: a tap on the text', () {
    testWidgets('takes the pane over the shell and hides the row', (
      tester,
    ) async {
      await pump(tester);
      expectPane(tester);
      final read = tester.state<MarkdownReadViewState>(view);
      await tapText(tester);
      expectReading(tester);
      expect(
        tester.state<MarkdownReadViewState>(view),
        same(read),
        reason: 'moved, not read again',
      );
      await close(tester);
    });

    testWidgets('and the next one, or the hairline, give it back', (
      tester,
    ) async {
      await pump(tester);
      await tapText(tester);
      await tapText(tester);
      expectPane(tester);

      await tapText(tester);
      expectReading(tester);
      await tapHairline(tester);
      expectPane(tester);
      await close(tester);
    });

    testWidgets("Back (the shell's word) gives it back, the row shown", (
      tester,
    ) async {
      await pump(tester);
      await tapText(tester);
      screen.value = null;
      await tester.pumpAndSettle();
      expectPane(tester);
      await close(tester);
    });

    testWidgets('Esc gives it back', (tester) async {
      await pump(tester);
      await tapText(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expectPane(tester);
      await close(tester);
    });

    testWidgets('leaves the window as it is: the platform is not asked', (
      tester,
    ) async {
      await pump(tester);
      var taken = 0;
      screen.addListener(() {
        if (screen.value?.immersive ?? false) taken++;
      });
      await tapText(tester);
      await tapText(tester);
      expect(taken, 0);
      await close(tester);
    });
  });

  group('full screen: the button', () {
    testWidgets('takes the whole screen, the controls hidden', (tester) async {
      await pump(tester);
      expect(tester.widget<IconButton>(fullScreenButton).isSelected, isFalse);
      await fullScreenOn(tester);
      expectFullScreen(tester);
      expect(row, findsNothing);
      expect(hairline, findsOneWidget);
      await close(tester);
    });

    testWidgets("the clock and the battery take the status bar's band "
        '(#1414)', (tester) async {
      const band = 32.0;
      // The view's padding is in physical pixels.
      final top = band * tester.view.devicePixelRatio;
      tester.view.padding = FakeViewPadding(top: top);
      tester.view.viewPadding = FakeViewPadding(top: top);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      EpubLooks.apply(const EpubLook(showClock: true));
      await pump(tester);
      await fullScreenOn(tester);
      final line = tester.getRect(find.byKey(const Key('epub-status-line')));
      expect(line.top, greaterThanOrEqualTo(0));
      expect(
        line.bottom,
        lessThanOrEqualTo(band),
        reason: 'in the band the bar left, not under the room it kept',
      );
      final clock = tester.getCenter(
        find.byKey(const Key('epub-status-clock')),
      );
      expect(
        clock.dy,
        closeTo(band / 2, 3),
        reason: "where the bar's icons were",
      );
      expect(
        tester.getRect(view).top,
        moreOrLessEquals(band),
        reason: 'the book starts below the bar, the line taking no row',
      );
      await close(tester);
    });

    testWidgets('Back and Esc give it back, the row shown', (tester) async {
      await pump(tester);
      await fullScreenOn(tester);
      screen.value = null;
      await tester.pumpAndSettle();
      expectPane(tester);

      await fullScreenOn(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expectPane(tester);
      await close(tester);
    });
  });

  group('controls over the text', () {
    testWidgets('a tap on the text shows the row over the book, still', (
      tester,
    ) async {
      await pump(tester);
      await fullScreenOn(tester);
      final height = tester.getSize(view).height;
      await tapText(tester);
      expect(row, findsOneWidget);
      expect(tester.getSize(view).height, height, reason: 'nothing resized');
      expect(
        tester.getRect(row).top,
        lessThan(tester.getRect(view).bottom),
        reason: 'over the book',
      );
      expect(
        tester.getRect(row).bottom,
        // The window's; the book over it has one of its own.
        tester.getRect(find.byType(Scaffold).first).bottom,
      );
      expect(
        tester.widget<IconButton>(fullScreenButton).isSelected,
        isTrue,
        reason: 'full screen is on',
      );
      expectFullScreen(tester);
      await close(tester);
    });

    testWidgets(
      'so does a tap on the hairline, and a tap on the text hides it',
      (tester) async {
        await pump(tester);
        await fullScreenOn(tester);
        final height = tester.getSize(view).height;
        await tapHairline(tester);
        expect(row, findsOneWidget);
        expect(tester.getSize(view).height, height);

        await tapText(tester);
        expect(row, findsNothing);
        expect(hairline, findsOneWidget);
        expectFullScreen(tester);
        await close(tester);
      },
    );

    testWidgets('a drag along the hairline goes through the chapter, the '
        'row left hidden', (tester) async {
      await pump(tester);
      await fullScreenOn(tester);
      expect(hairline, findsOneWidget);
      final line = tester.getRect(hairline);
      final top = tester.state<MarkdownReadViewState>(view).topAnchor!;
      await tester.dragFrom(
        line.centerLeft + const Offset(1, 0),
        Offset(line.width * 0.5, 0),
      );
      await tester.pumpAndSettle();
      final now = tester.state<MarkdownReadViewState>(view).topAnchor;
      expect(now!.line, greaterThan(top.line));
      expect(row, findsNothing, reason: 'a drag is not the tap that shows it');
      expect(hairline, findsOneWidget);
      expectFullScreen(tester);
      await close(tester);
    });

    testWidgets('the clock coming over the book keeps the line read where '
        'it is (#1414)', (tester) async {
      await pump(tester);
      await scrollIn(tester);
      await fullScreenOn(tester);
      final text = paragraphText(tester);
      final at = tester.getTopLeft(find.text(text)).dy;
      EpubLooks.apply(const EpubLook(showClock: true));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('epub-status-line')), findsOneWidget);
      expect(tester.getTopLeft(find.text(text)).dy, moreOrLessEquals(at));
      EpubLooks.apply(const EpubLook());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('epub-status-line')), findsNothing);
      expect(tester.getTopLeft(find.text(text)).dy, moreOrLessEquals(at));
      await close(tester);
    });

    testWidgets('a drag of the page hides it', (tester) async {
      await pump(tester);
      await fullScreenOn(tester);
      await tapHairline(tester);
      expect(row, findsOneWidget);
      await tester.drag(view, const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(row, findsNothing);
      expect(hairline, findsOneWidget);
      expectFullScreen(tester);
      await close(tester);
    });

    testWidgets('its full screen button leaves, the controls shown', (
      tester,
    ) async {
      await pump(tester);
      await fullScreenOn(tester);
      await tapText(tester);
      await tester.tap(fullScreenButton);
      await tester.pumpAndSettle();
      expectPane(tester);
      await close(tester);
    });

    testWidgets('Back and Esc leave from it, the row shown in place', (
      tester,
    ) async {
      await pump(tester);
      await fullScreenOn(tester);
      await tapText(tester);
      screen.value = null;
      await tester.pumpAndSettle();
      expectPane(tester);

      await fullScreenOn(tester);
      await tapText(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expectPane(tester);
      await close(tester);
    });
  });

  group('the line being read does not move', () {
    Future<double> top(WidgetTester tester, Finder text) async =>
        tester.getTopLeft(text).dy;

    testWidgets('across the pane and reading', (tester) async {
      await pump(tester);
      await scrollIn(tester);
      final text = paragraphText(tester);
      final before = await top(tester, find.text(text));
      expect(before, greaterThan(100));

      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
      expectReading(tester);
      expect(await top(tester, find.text(text)), closeTo(before, 1));

      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
      expectPane(tester);
      expect(await top(tester, find.text(text)), closeTo(before, 1));
      await close(tester);
    });

    testWidgets('across the pane and full screen', (tester) async {
      await pump(tester);
      await scrollIn(tester);
      final text = paragraphText(tester);
      final before = tester.getTopLeft(find.text(text)).dy;

      await fullScreenOn(tester);
      expectFullScreen(tester);
      expect(tester.getTopLeft(find.text(text)).dy, closeTo(before, 1));

      await tapHairline(tester);
      await tester.tap(fullScreenButton);
      await tester.pumpAndSettle();
      expectPane(tester);
      expect(tester.getTopLeft(find.text(text)).dy, closeTo(before, 1));
      await close(tester);
    });

    testWidgets('when the system bars go after the pane has moved', (
      tester,
    ) async {
      tester.view.viewPadding = const FakeViewPadding(top: 24);
      tester.view.padding = const FakeViewPadding(top: 24);
      addTearDown(tester.view.resetViewPadding);
      addTearDown(tester.view.resetPadding);
      await pump(tester);
      await scrollIn(tester);
      final text = paragraphText(tester);
      final before = tester.getTopLeft(find.text(text)).dy;

      await fullScreenOn(tester);
      expect(tester.getTopLeft(find.text(text)).dy, closeTo(before, 1));
      // The platform takes the bars away a frame later.
      tester.view.viewPadding = FakeViewPadding.zero;
      tester.view.padding = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text(text)).dy, closeTo(before, 1));
      await close(tester);
    });
  });

  group('read aloud', () {
    testWidgets('keeps its player in reading and in full screen', (
      tester,
    ) async {
      final engine = FakeReadAloudEngine();
      await pump(tester, engine: engine);
      await tester.tap(find.byKey(const Key('read-aloud-button')));
      await tester.pumpAndSettle();
      final player = find.byKey(const Key('read-aloud-play'));
      expect(player, findsOneWidget);
      expect(row, findsNothing);

      await tapText(tester);
      expect(screen.value?.immersive, isFalse);
      expect(tester.getRect(view).top, 0, reason: 'over the app bar');
      expect(player, findsOneWidget, reason: 'in the hairline place');
      expect(hairline, findsNothing);
      expect(row, findsNothing);

      await tapText(tester);
      expect(screen.value, isNull);
      expect(player, findsOneWidget);
      await close(tester);
    });

    testWidgets('keeps it in full screen, whatever a tap shows', (
      tester,
    ) async {
      final engine = FakeReadAloudEngine();
      await pump(tester, engine: engine);
      await fullScreenOn(tester);
      await tapHairline(tester);
      await tester.tap(find.byKey(const Key('read-aloud-button')));
      await tester.pumpAndSettle();
      final player = find.byKey(const Key('read-aloud-play'));
      expect(player, findsOneWidget);
      expect(row, findsNothing);
      expect(hairline, findsNothing);

      await tapText(tester);
      expect(player, findsOneWidget);
      expect(row, findsNothing, reason: 'the player is the bottom control');
      expectFullScreen(tester);
      await close(tester);
    });
  });

  group('a pointer', () {
    testWidgets('a click on the text changes nothing', (tester) async {
      await pump(tester);
      await tester.tap(paragraph(tester), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expectPane(tester);

      await fullScreenOn(tester);
      await tester.tap(paragraph(tester), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expectFullScreen(tester);
      expect(row, findsNothing);
      await close(tester);
    });

    testWidgets('over the bottom band shows the row, leaving it hides it', (
      tester,
    ) async {
      await pump(tester);
      await fullScreenOn(tester);
      expect(row, findsNothing);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(400, 200));
      await tester.pump();
      expect(row, findsNothing, reason: 'in the text');

      await mouse.moveTo(const Offset(400, 590));
      await tester.pump();
      expect(row, findsOneWidget);
      expect(hairline, findsOneWidget);

      await mouse.moveTo(const Offset(400, 570));
      await tester.pump();
      expect(row, findsOneWidget, reason: 'still over the row');

      await mouse.moveTo(const Offset(400, 200));
      await tester.pump();
      expect(row, findsNothing);
      expectFullScreen(tester);
      await close(tester);
    });

    testWidgets('a scrub that drifts off the row keeps it, and it hides on '
        'release (#1437)', (tester) async {
      await pump(tester);
      await fullScreenOn(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(400, 200));
      await mouse.moveTo(const Offset(400, 590));
      await tester.pump();
      expect(row, findsOneWidget);

      final track = find.descendant(
        of: row,
        matching: find.byKey(const Key('epub-progress-scrubber')),
      );
      final box = tester.getRect(track);
      await mouse.moveTo(box.center);
      await mouse.down(box.center);
      await mouse.moveBy(const Offset(10, 0));
      await tester.pump();
      await mouse.moveTo(Offset(box.center.dx + 20, 200));
      await tester.pump();
      expect(row, findsOneWidget, reason: 'the scrub goes on out of the row');
      await mouse.moveTo(Offset(box.center.dx + 30, 120));
      await tester.pump();
      expect(row, findsOneWidget);

      await mouse.up();
      await tester.pump();
      expect(row, findsNothing, reason: 'let go outside the row');
      expectFullScreen(tester);
      await close(tester);
    });

    testWidgets('a scrub let go on the row leaves it shown', (tester) async {
      await pump(tester);
      await fullScreenOn(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(400, 200));
      await mouse.moveTo(const Offset(400, 590));
      await tester.pump();
      final box = tester.getRect(
        find.descendant(
          of: row,
          matching: find.byKey(const Key('epub-progress-scrubber')),
        ),
      );
      await mouse.moveTo(box.center);
      await mouse.down(box.center);
      await mouse.moveBy(const Offset(15, 0));
      await mouse.up();
      await tester.pump();
      expect(row, findsOneWidget);
      await close(tester);
    });

    testWidgets('the band leaves a tap on the hairline its own', (
      tester,
    ) async {
      await pump(tester);
      await fullScreenOn(tester);
      await tapHairline(tester);
      expect(row, findsOneWidget);
      await close(tester);
    });

    testWidgets('the keyboard reaches the hairline, and Enter shows the row', (
      tester,
    ) async {
      await pump(tester);
      await fullScreenOn(tester);
      var focused = false;
      for (var i = 0; i < 40 && !focused; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        final at = FocusManager.instance.primaryFocus?.context;
        focused =
            at?.findAncestorWidgetOfExactType<InkWell>()?.key ==
            const Key('epub-progress');
      }
      expect(focused, isTrue, reason: 'Tab reaches it');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(row, findsOneWidget);
      await close(tester);
    });
  });

  group('without a shell to hold the screen', () {
    testWidgets('a tap toggles the row and the hairline in place', (
      tester,
    ) async {
      await pump(tester, shell: false);
      expect(row, findsOneWidget);
      final top = tester.getRect(view).top;
      await tapText(tester);
      expect(row, findsNothing);
      expect(hairline, findsOneWidget);
      expect(appBar, findsOneWidget);
      expect(tester.getRect(view).top, top, reason: 'in place');

      await tapHairline(tester);
      expect(row, findsOneWidget);
      expect(hairline, findsNothing);

      await tapText(tester);
      await tapText(tester);
      expect(row, findsOneWidget);
      expect(
        tester.widget<IconButton>(fullScreenButton).onPressed,
        isNull,
        reason: 'no full screen to take',
      );
      await close(tester);
    });
  });

  group('the hairline', () {
    testWidgets('is a button, says where the reader is, and what a tap does', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester);
      await tapText(tester);
      final node = tester.getSemantics(hairline);
      expect(
        node,
        isSemantics(
          isButton: true,
          hasTapAction: true,
          hint: AppStrings.epubShowControlsHint,
        ),
      );
      expect(node.label, contains('Chapter 1'));
      expect(node.label, contains('%'));
      expect(AppStrings.epubShowControlsHint, 'Show the controls');
      handle.dispose();
      await close(tester);
    });

    testWidgets('is small: a label over a 2 dp track', (tester) async {
      await pump(tester);
      await tapText(tester);
      expect(tester.getSize(hairline).height, lessThan(32));
      expect(tester.getSize(hairline).width, tester.getSize(view).width);
      await close(tester);
    });
  });
}
