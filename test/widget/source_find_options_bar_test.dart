// The find bar's option toggles (#1394): where they sit on a wide bar and on a
// narrow one, the keys that flip them, what their tooltips say, and the state
// of a query that is not a pattern.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/find_bar.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/source_find.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface_controller.dart';

Future<(SourceFindController, MarkdownSurfaceController)> _bar(
  WidgetTester tester,
  String text, {
  double width = 900,
}) async {
  final surface = MarkdownSurfaceController(SourceBuffer.fromText(text));
  final controller = SourceFindController(surface: () => surface);
  addTearDown(controller.dispose);
  tester.view.physicalSize = Size(width, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ListenableBuilder(
          listenable: controller,
          builder: (context, _) =>
              FindBar(controller: controller, keyPrefix: 'source'),
        ),
      ),
    ),
  );
  controller.open(replace: true);
  await tester.pump();
  return (controller, surface);
}

Finder _key(String key) => find.byKey(Key(key));

String? _tooltip(WidgetTester tester, String key) =>
    tester.widget<IconButton>(_key(key)).tooltip;

Future<void> _chord(
  WidgetTester tester,
  LogicalKeyboardKey letter, {
  required bool apple,
}) async {
  final modifiers = <LogicalKeyboardKey>[
    LogicalKeyboardKey.altLeft,
    if (apple) LogicalKeyboardKey.metaLeft,
  ];
  for (final modifier in modifiers) {
    await tester.sendKeyDownEvent(modifier);
  }
  await tester.sendKeyEvent(letter);
  for (final modifier in modifiers.reversed) {
    await tester.sendKeyUpEvent(modifier);
  }
  await tester.pump();
}

void main() {
  testWidgets('a wide bar has the toggles on the query row', (tester) async {
    await _bar(tester, 'note');
    for (final key in <String>[
      'source-find-case',
      'source-find-word',
      'source-find-regex',
      'source-find-selection',
      'source-replace-case',
    ]) {
      expect(_key(key), findsOneWidget, reason: key);
    }
    // The query row's toggles are above the replacement's.
    expect(
      tester.getTopLeft(_key('source-find-regex')).dy,
      lessThan(tester.getTopLeft(_key('source-replace-case')).dy),
    );
  });

  testWidgets('a narrow bar gives them a row of their own', (tester) async {
    await _bar(tester, 'note', width: 360);
    expect(
      tester.getTopLeft(_key('source-find-regex')).dy,
      greaterThan(tester.getBottomLeft(_key('source-find-input')).dy - 1),
    );
    // And the field keeps room to be typed in.
    expect(tester.getSize(_key('source-find-input')).width, greaterThan(120));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the tooltips name the key', (tester) async {
    await _bar(tester, 'note');
    expect(_tooltip(tester, 'source-find-case'), endsWith('(Alt+C)'));
    expect(_tooltip(tester, 'source-find-word'), endsWith('(Alt+W)'));
    expect(_tooltip(tester, 'source-find-regex'), endsWith('(Alt+R)'));
    expect(_tooltip(tester, 'source-find-selection'), endsWith('(Alt+L)'));
    expect(_tooltip(tester, 'source-replace-case'), endsWith('(Alt+P)'));
  });

  testWidgets('on a Mac they name the Mac key', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await _bar(tester, 'note');
    expect(_tooltip(tester, 'source-find-regex'), endsWith('(⌥⌘R)'));
    expect(_tooltip(tester, 'source-replace-case'), endsWith('(⌥⌘P)'));
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a tap flips each toggle, and the bar shows it', (tester) async {
    final (controller, _) = await _bar(tester, 'note');
    bool on(String key) =>
        tester.widget<IconButton>(_key(key)).isSelected ?? false;
    expect(on('source-find-regex'), isFalse);
    await tester.tap(_key('source-find-regex'));
    await tester.tap(_key('source-find-word'));
    await tester.tap(_key('source-find-case'));
    await tester.tap(_key('source-replace-case'));
    await tester.pump();
    expect(controller.regex, isTrue);
    expect(controller.wholeWord, isTrue);
    expect(controller.caseSensitive, isTrue);
    expect(controller.preserveCase, isTrue);
    for (final key in <String>[
      'source-find-regex',
      'source-find-word',
      'source-find-case',
      'source-replace-case',
    ]) {
      expect(on(key), isTrue, reason: key);
    }
    await tester.tap(_key('source-find-regex'));
    await tester.pump();
    expect(on('source-find-regex'), isFalse);
  });

  testWidgets('Alt+C, W, R, L and P flip them from the query', (tester) async {
    final (controller, surface) = await _bar(tester, 'a\nb\nc');
    surface.select(const SelectionModel(anchor: 0, extent: 3));
    await tester.tap(_key('source-find-input'));
    await tester.pump();
    await _chord(tester, LogicalKeyboardKey.keyC, apple: false);
    expect(controller.caseSensitive, isTrue);
    await _chord(tester, LogicalKeyboardKey.keyW, apple: false);
    expect(controller.wholeWord, isTrue);
    await _chord(tester, LogicalKeyboardKey.keyR, apple: false);
    expect(controller.regex, isTrue);
    await _chord(tester, LogicalKeyboardKey.keyL, apple: false);
    expect(controller.inSelection, isTrue);
    await _chord(tester, LogicalKeyboardKey.keyP, apple: false);
    expect(controller.preserveCase, isTrue);
    // Again, they are off.
    await _chord(tester, LogicalKeyboardKey.keyC, apple: false);
    await _chord(tester, LogicalKeyboardKey.keyR, apple: false);
    expect(controller.caseSensitive, isFalse);
    expect(controller.regex, isFalse);
  });

  testWidgets('on a Mac the keys are ⌥⌘, and ⌥ alone is not one', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    final (controller, _) = await _bar(tester, 'note');
    await tester.tap(_key('source-find-input'));
    await tester.pump();
    await _chord(tester, LogicalKeyboardKey.keyR, apple: false);
    expect(controller.regex, isFalse);
    await _chord(tester, LogicalKeyboardKey.keyR, apple: true);
    expect(controller.regex, isTrue);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a query that is not a pattern says so, and is not thrown', (
    tester,
  ) async {
    final (controller, _) = await _bar(tester, 'a(b');
    await tester.tap(_key('source-find-regex'));
    await tester.enterText(_key('source-find-input'), 'a(');
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(controller.queryError, isNotNull);
    expect(find.text('Invalid pattern'), findsOneWidget);
    final field = tester.widget<TextField>(_key('source-find-input'));
    expect(
      field.style?.color,
      Theme.of(tester.element(_key('source-find-input'))).colorScheme.error,
    );
    await tester.enterText(_key('source-find-input'), r'a\(');
    await tester.pump();
    expect(find.text('Invalid pattern'), findsNothing);
    expect(find.text('1/1'), findsOneWidget);
  });
}
