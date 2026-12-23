// A pointer's menu on the read view's selection: a right click on the text
// selected keeps it and offers Copy, however the selection was made.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:katex_dart/katex_dart.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/read_selection.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/ui/selection_bar/selection_command.dart';

const String _book = r'''
# Casting Shadows

### By: Wakefan

A young mage walks the long road home.

- first of the list
- second of the list
- third of the list

Before $x$ after.
''';

/// What the menu's action was run on.
final List<ReadSelection> _acted = [];

Future<MarkdownReadViewState> _pump(
  WidgetTester tester, {
  String text = _book,
  ScrollController? controller,
}) async {
  tester.view
    ..physicalSize = const Size(900, 600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(visualDensity: VisualDensity.compact),
      home: Scaffold(
        body: MarkdownReadView(
          buffer: SourceBuffer.fromText(text),
          parser: ReadParser(),
          mathCache: MathCache(
            renderer: (tex, {required displayMode}) => renderToBox(
              tex,
              options: KatexOptions(displayMode: displayMode),
            ),
          ),
          controller: controller,
          selectionActions: [
            ReadSelectionAction(
              kind: SelectionCommandKind.annotate,
              label: 'Act',
              onPressed: _acted.add,
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tester.state<MarkdownReadViewState>(find.byType(MarkdownReadView));
}

Finder _paragraph(String text) => find.textContaining(text, findRichText: true);

/// In the first letters of the paragraph saying [text].
Offset _startOf(WidgetTester tester, String text) =>
    tester.getRect(_paragraph(text).last).topLeft + const Offset(2, 10);

/// Between the paragraphs saying [above] and [below].
Offset _between(WidgetTester tester, String above, String below) => Offset(
  tester.getRect(_paragraph(above).last).left + 40,
  (tester.getRect(_paragraph(above).last).bottom +
          tester.getRect(_paragraph(below).last).top) /
      2,
);

Future<void> _drag(WidgetTester tester, Offset from, Offset to) async {
  final mouse = await tester.startGesture(from, kind: PointerDeviceKind.mouse);
  await tester.pump();
  await mouse.moveTo(Offset.lerp(from, to, 0.5)!);
  await tester.pump();
  await mouse.moveTo(to);
  await tester.pump();
  await mouse.up();
  await tester.pumpAndSettle();
}

Future<void> _rightClick(WidgetTester tester, Offset at) async {
  await tester.tapAt(
    at,
    buttons: kSecondaryMouseButton,
    kind: PointerDeviceKind.mouse,
  );
  await tester.pumpAndSettle();
}

/// The texts put on the clipboard, as they come.
List<String?> _clipboard(WidgetTester tester) {
  final copied = <String?>[];
  final messenger = tester.binding.defaultBinaryMessenger
    ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add((call.arguments as Map)['text'] as String?);
      }
      return null;
    });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return copied;
}

void main() {
  setUp(_acted.clear);

  const desktops = TargetPlatformVariant({
    TargetPlatform.windows,
    TargetPlatform.linux,
    TargetPlatform.macOS,
  });

  /// A drag between two places, and where in what it selects to click.
  final drags = <String, (String, String, String)>{
    'a heading and the line under it': ('Casting', 'mage', 'Casting'),
    'two items of a list': ('second of', 'mage', 'first of'),
    'a paragraph with a formula in it': ('after', 'first of', 'third of'),
  };

  group('a right click on the text selected keeps it and offers Copy', () {
    for (final MapEntry(key: name, value: (one, other, on)) in drags.entries) {
      for (final backwards in [false, true]) {
        testWidgets('$name, dragged '
            '${backwards ? 'from the end' : 'from the start'}', (tester) async {
          final copied = _clipboard(tester);
          final view = await _pump(tester);
          final ends = [_startOf(tester, one), _startOf(tester, other)]
            ..sort((a, b) => a.dy.compareTo(b.dy));
          await _drag(
            tester,
            backwards ? ends.last : ends.first,
            backwards ? ends.first : ends.last,
          );
          final selected = view.selection!.text;

          await _rightClick(tester, _startOf(tester, on) + const Offset(20, 0));
          expect(view.selection?.text, selected);
          await tester.tap(find.text('Copy'));
          await tester.pumpAndSettle();
          expect(copied, [selected]);
        }, variant: desktops);
      }
    }

    testWidgets('a word double clicked', (tester) async {
      final view = await _pump(tester);
      final word = _startOf(tester, 'Casting') + const Offset(20, 0);
      await tester.tapAt(word, kind: PointerDeviceKind.mouse);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(word, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(view.selection?.text, 'Casting');
      await _rightClick(tester, word);
      expect(view.selection?.text, 'Casting');
      expect(find.text('Copy'), findsOneWidget);
    }, variant: desktops);

    testWidgets('all of it, by the menu', (tester) async {
      final view = await _pump(tester);
      final word = _startOf(tester, 'mage');
      await _rightClick(tester, word);
      await tester.tap(find.textContaining(RegExp('Select [aA]ll')));
      await tester.pumpAndSettle();
      final all = view.selection!.text;
      expect(all, allOf(contains('Casting'), contains('third of')));
      await _rightClick(tester, word);
      expect(view.selection?.text, all);
      expect(find.text('Copy'), findsOneWidget);
    }, variant: desktops);

    testWidgets('after the page moved under it', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final view = await _pump(
        tester,
        text: [for (var i = 0; i < 80; i++) 'Paragraph number $i.']
            .join('\n\n'),
        controller: controller,
      );
      await _drag(
        tester,
        _startOf(tester, 'number 9.') + const Offset(60, 0),
        _startOf(tester, 'number 5.'),
      );
      final selected = view.selection!.text;
      controller.jumpTo(120);
      await tester.pumpAndSettle();
      await _rightClick(
        tester,
        _startOf(tester, 'number 7.') + const Offset(20, 0),
      );
      expect(view.selection?.text, selected);
      expect(find.text('Copy'), findsOneWidget);
    }, variant: desktops);
  });

  for (final backwards in [false, true]) {
    testWidgets('a right click between two blocks selected is on the '
        'selection, dragged '
        '${backwards ? 'from the end' : 'from the start'}', (tester) async {
      final view = await _pump(tester);
      final from = _startOf(tester, 'Casting');
      final to = _startOf(tester, 'mage') + const Offset(60, 0);
      await _drag(tester, backwards ? to : from, backwards ? from : to);
      final selected = view.selection!.text;
      await _rightClick(tester, _between(tester, 'Casting', 'Wakefan'));
      expect(view.selection?.text, selected);
      expect(find.text('Copy'), findsOneWidget);
    }, variant: desktops);
  }

  testWidgets('a right click away from the selection lets it go', (
    tester,
  ) async {
    final view = await _pump(tester);
    await _drag(
      tester,
      _startOf(tester, 'Wakefan') + const Offset(60, 0),
      _startOf(tester, 'Casting'),
    );
    expect(view.selection, isNotNull);
    await _rightClick(tester, _startOf(tester, 'third of'));
    expect(view.selection, isNull);
    expect(find.text('Copy'), findsNothing);
    expect(find.text('Select all'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('an action runs on the whole of a selection dragged from its '
      'end', (tester) async {
    final view = await _pump(tester);
    await _drag(
      tester,
      _startOf(tester, 'mage') + const Offset(60, 0),
      _startOf(tester, 'Casting'),
    );
    final selected = view.selection!;
    expect(selected.line, 0);
    expect(selected.start, 0);
    await _rightClick(tester, _startOf(tester, 'Wakefan'));
    await tester.tap(find.text('Act'));
    await tester.pumpAndSettle();
    expect(_acted.single.text, selected.text);
    expect(_acted.single.line, 0);
    expect(_acted.single.start, 0);
    expect(_acted.single.end, isNull);
  }, variant: desktops);

  testWidgets('the copy key copies what the menu does', (tester) async {
    final copied = _clipboard(tester);
    final view = await _pump(tester);
    await _drag(
      tester,
      _startOf(tester, 'mage') + const Offset(60, 0),
      _startOf(tester, 'Casting'),
    );
    final selected = view.selection!.text;
    final modifier = defaultTargetPlatform == TargetPlatform.macOS
        ? LogicalKeyboardKey.metaLeft
        : LogicalKeyboardKey.controlLeft;
    await tester.sendKeyDownEvent(modifier);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyUpEvent(modifier);
    await tester.pumpAndSettle();
    await _rightClick(tester, _startOf(tester, 'Casting'));
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(copied, [selected, selected]);
  }, variant: desktops);

  group('what is copied is laid out as it is read', () {
    /// All of [text], as Copy puts it on the clipboard.
    Future<String?> copyAll(WidgetTester tester, String text) async {
      final copied = _clipboard(tester);
      final view = await _pump(tester, text: text);
      final region = tester.state<SelectableRegionState>(
        find.byType(SelectableRegion),
      )..selectAll();
      await tester.pumpAndSettle();
      region.contextMenuButtonItems
          .firstWhere((item) => item.type == ContextMenuButtonType.copy)
          .onPressed!();
      await tester.pumpAndSettle();
      expect(view.selection?.text, copied.single);
      return copied.single;
    }

    for (final (name, text, copied) in [
      (
        'a paragraph under another starts a line',
        '# Casting Shadows\n\n### By: Wakefan\n\nA young mage.\n',
        'Casting Shadows\nBy: Wakefan\nA young mage.',
      ),
      (
        'so does an item, whose number stays beside it',
        '- first\n- second\n\n1. one\n2. two\n',
        'first\nsecond\n1.\tone\n2.\ttwo',
      ),
      ('and a paragraph of a quote', '> one\n>\n> two\n', 'one\ntwo'),
      (
        'the cells of a row have a tab between',
        '| a | b |\n|---|---|\n| c | d |\n',
        'a\tb\nc\td',
      ),
      (
        'a formula in a paragraph breaks no line',
        'Before \$x\$ after.\n\nNext.\n',
        'Before  after.\nNext.',
      ),
    ]) {
      testWidgets(name, (tester) async {
        expect(await copyAll(tester, text), copied);
      }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
    }

    testWidgets('a paragraph with nothing selected in it adds no line', (
      tester,
    ) async {
      final view = await _pump(tester);
      await _drag(
        tester,
        _startOf(tester, 'mage') - const Offset(2, 0),
        _startOf(tester, 'Casting') - const Offset(2, 0),
      );
      expect(view.selection?.text, 'Casting Shadows\nBy: Wakefan');
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
  });

  group('a selection past the edge of the page is whole', () {
    const count = 500;
    String of(int i) => 'Paragraph number $i.';
    final book = [for (var i = 0; i < count; i++) of(i)].join('\n\n');
    String through(int first, int last) =>
        [for (var i = first; i <= last; i++) of(i)].join('\n');

    Offset lineOf(WidgetTester tester, int i) =>
        _startOf(tester, 'number $i.') - const Offset(2, 0);

    /// After the last letter of paragraph [i].
    Offset endOf(WidgetTester tester, int i) =>
        lineOf(tester, i) + const Offset(400, 0);

    void expectWhole(String? text, int first, int last) {
      final lines = (text ?? '').split('\n');
      expect(lines.length, last - first + 1, reason: 'paragraphs copied');
      expect(text, through(first, last));
    }

    testWidgets('dragged past the edge, which scrolls the page', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final view = await _pump(tester, text: book, controller: controller);
      final mouse = await tester.startGesture(
        lineOf(tester, 2),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      // Out of the page: it scrolls for as long as the pointer is there.
      await mouse.moveTo(const Offset(500, 660));
      for (var i = 0; i < 600 && controller.offset < 1500; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(controller.offset, greaterThanOrEqualTo(1500));
      final last = List.generate(count, (i) => i).lastWhere(
        (i) =>
            _paragraph('number $i.').evaluate().isNotEmpty &&
            tester.getRect(_paragraph('number $i.').last).bottom < 560,
      );
      await mouse.moveTo(endOf(tester, last));
      await tester.pump();
      await mouse.up();
      await tester.pumpAndSettle();
      expectWhole(view.selection?.text, 2, last);
      expect(view.selection?.line, 4);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('dragged up past the edge, which scrolls the page', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final view = await _pump(tester, text: book, controller: controller);
      view.jumpToLine(200);
      await tester.pumpAndSettle();
      final from = controller.offset;
      final mouse = await tester.startGesture(
        endOf(tester, 105),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await mouse.moveTo(const Offset(500, -60));
      for (var i = 0; i < 600 && controller.offset > from - 1500; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(controller.offset, lessThanOrEqualTo(from - 1500));
      final first = List.generate(count, (i) => i).firstWhere(
        (i) =>
            _paragraph('number $i.').evaluate().isNotEmpty &&
            tester.getRect(_paragraph('number $i.').last).top > 40,
      );
      await mouse.moveTo(lineOf(tester, first));
      await tester.pump();
      await mouse.up();
      await tester.pumpAndSettle();
      expectWhole(view.selection?.text, first, 105);
      expect(view.selection?.line, first * 2);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('a table scrolled out of sight keeps its rows', (tester) async {
      final view = await _pump(
        tester,
        text: 'Before.\n\n| a | b |\n|---|---|\n| c | d |\n\nAfter.\n\n$book',
      );
      await _drag(
        tester,
        _startOf(tester, 'Before.') - const Offset(2, 0),
        _startOf(tester, 'After.') + const Offset(300, 0),
      );
      const whole = 'Before.\na\tb\nc\td\nAfter.';
      expect(view.selection?.text, whole);
      view.jumpToLine(800);
      await tester.pumpAndSettle();
      final copied = _clipboard(tester);
      tester
          .state<SelectableRegionState>(find.byType(SelectableRegion))
          .contextMenuButtonItems
          .firstWhere((item) => item.type == ContextMenuButtonType.copy)
          .onPressed!();
      await tester.pumpAndSettle();
      expect(copied, [whole]);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('a passage scrolled out of sight', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final view = await _pump(tester, text: book, controller: controller);
      await _drag(tester, lineOf(tester, 2), endOf(tester, 5));
      expectWhole(view.selection?.text, 2, 5);
      view.jumpToLine(800);
      await tester.pumpAndSettle();
      expectWhole(view.selection?.text, 2, 5);
      final copied = _clipboard(tester);
      tester
          .state<SelectableRegionState>(find.byType(SelectableRegion))
          .contextMenuButtonItems
          .firstWhere((item) => item.type == ContextMenuButtonType.copy)
          .onPressed!();
      await tester.pumpAndSettle();
      expectWhole(copied.single, 2, 5);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
  });
}
