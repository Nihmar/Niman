// The picker of authors and series (#1523): asked again as the user types,
// the late answers dropped, built as it scrolls, usable from the keyboard.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/grid/shelf_name.dart';
import 'package:niman/src/ui/shelf/filters/shelf_choice_row.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_name_picker.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/shelf_filters_host.dart';

Finder _key(String key) => find.byKey(Key(key));

const _pause = Duration(milliseconds: 200);

final class _Loader {
  final List<String> asked = [];
  final List<Completer<List<ShelfName>>> answers = [];

  Future<List<ShelfName>> call(String matching) {
    asked.add(matching);
    final answer = Completer<List<ShelfName>>();
    answers.add(answer);
    return answer.future;
  }
}

Future<List<ShelfName?>> _picker(
  WidgetTester tester,
  ShelfNameLoader load, {
  Size size = const Size(1000, 800),
  ShelfName? current,
  double textScale = 1,
}) async {
  final picked = <ShelfName?>[];
  await pumpShelfFilters(
    tester,
    ShelfNamePicker(
      title: AppStrings.shelfAuthor,
      anyLabel: AppStrings.shelfAuthorAny,
      current: current,
      load: load,
      onPicked: picked.add,
    ),
    size: size,
    textScale: textScale,
  );
  return picked;
}

ShelfName _name(int i) => ShelfName('Name $i', 'k$i', books: i + 1);

void main() {
  group('the names', () {
    testWidgets('are listed with their books and the any row first', (
      tester,
    ) async {
      final loader = _Loader();
      final picked = await _picker(tester, loader.call, current: _name(1));
      expect(loader.asked, ['']);
      await tester.pump();
      loader.answers.single.complete([_name(0), _name(1)]);
      await tester.pump();
      expect(find.text(AppStrings.shelfAuthorAny), findsOneWidget);
      expect(find.text('Name 1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(
        tester
            .widget<ListTile>(
              find.descendant(
                of: _key('shelf-name-k1'),
                matching: find.byType(ListTile),
              ),
            )
            .selected,
        isTrue,
      );
      await tester.tap(_key('shelf-name-k0'));
      await tester.tap(_key('shelf-name-any'));
      expect(picked, [_name(0), null]);
    }, variant: shelfPointer);

    testWidgets('an empty answer is quiet', (tester) async {
      await _picker(tester, (_) async => const []);
      await tester.pumpAndSettle();
      expect(find.byType(ShelfChoiceRow), findsOneWidget);
      expect(find.text(AppStrings.shelfLoadFailed), findsNothing);
      expect(_key('shelf-name-retry'), findsNothing);
    }, variant: shelfPointer);

    testWidgets('are asked again when the typing pauses', (tester) async {
      final loader = _Loader();
      await _picker(tester, loader.call);
      await tester.enterText(_key('shelf-name-find'), 'sv');
      await tester.pump(const Duration(milliseconds: 199));
      expect(loader.asked, ['']);
      await tester.pump(const Duration(milliseconds: 1));
      expect(loader.asked, ['', 'sv']);
      await tester.enterText(_key('shelf-name-find'), 'sve');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(loader.asked, ['', 'sv', 'sve']);
      await tester.pump(_pause * 2);
      expect(loader.asked, hasLength(3));
    }, variant: shelfPointer);

    testWidgets('drop an answer that comes after a later question', (
      tester,
    ) async {
      final loader = _Loader();
      await _picker(tester, loader.call);
      await tester.enterText(_key('shelf-name-find'), 'a');
      await tester.pump(_pause);
      loader.answers[1].complete([_name(2)]);
      await tester.pump();
      loader.answers[0].complete([_name(9)]);
      await tester.pump();
      expect(find.text('Name 2'), findsOneWidget);
      expect(find.text('Name 9'), findsNothing);
    }, variant: shelfPointer);

    testWidgets('show at most 200, and build only the rows in view', (
      tester,
    ) async {
      await _picker(
        tester,
        (_) async => [for (var i = 0; i < 500; i++) _name(i)],
      );
      await tester.pumpAndSettle();
      expect(find.byType(ShelfChoiceRow).evaluate().length, lessThan(30));
      await tester.scrollUntilVisible(
        _key('shelf-name-k199'),
        200,
        scrollable: find.descendant(
          of: _key('shelf-name-list'),
          matching: find.byType(Scrollable),
        ),
      );
      expect(_key('shelf-name-k199'), findsOneWidget);
      await tester.drag(_key('shelf-name-list'), const Offset(0, -3000));
      await tester.pump();
      expect(_key('shelf-name-k200'), findsNothing);
    }, variant: shelfPointer);
  });

  group('a failure', () {
    testWidgets('says so and can be retried', (tester) async {
      var fail = true;
      await _picker(tester, (_) async {
        if (fail) throw StateError('down');
        return [_name(0)];
      });
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.shelfLoadFailed), findsOneWidget);
      expect(find.text(AppStrings.actionRetry), findsOneWidget);
      expect(find.text('Name 0'), findsNothing);
      fail = false;
      await tester.tap(_key('shelf-name-retry'));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.shelfLoadFailed), findsNothing);
      expect(find.text('Name 0'), findsOneWidget);
    }, variant: shelfPointer);

    testWidgets('a late failure of an older question is dropped', (
      tester,
    ) async {
      final loader = _Loader();
      await _picker(tester, loader.call);
      await tester.enterText(_key('shelf-name-find'), 'a');
      await tester.pump(_pause);
      loader.answers[1].complete([_name(2)]);
      loader.answers[0].completeError(StateError('late'));
      await tester.pump();
      expect(find.text(AppStrings.shelfLoadFailed), findsNothing);
      expect(find.text('Name 2'), findsOneWidget);
    }, variant: shelfPointer);
  });

  group('the keyboard', () {
    testWidgets(
      'a mouse has the find field focused, and Down leads to the rows',
      (tester) async {
        final picked = await _picker(tester, (_) async => [_name(0), _name(1)]);
        await tester.pumpAndSettle();
        expect(
          tester.widget<TextField>(_key('shelf-name-find')).focusNode!.hasFocus,
          isTrue,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(picked, [_name(0)]);
      },
      variant: shelfPointer,
    );

    testWidgets('a thumb is not given the keyboard unasked', (tester) async {
      await _picker(
        tester,
        (_) async => [_name(0)],
        size: const Size(360, 740),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(_key('shelf-name-find')).focusNode!.hasFocus,
        isFalse,
      );
    }, variant: shelfThumb);
  });

  group('shown', () {
    Future<List<ShelfName?>> open(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final picked = <ShelfName?>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showShelfNamePicker(
                  context,
                  title: AppStrings.shelfSeries,
                  anyLabel: AppStrings.shelfSeriesAny,
                  current: null,
                  load: (_) async => [_name(0)],
                  onPicked: picked.add,
                ),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      return picked;
    }

    testWidgets('as a dialog on a wide window', (tester) async {
      final picked = await open(tester, const Size(1000, 800));
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(_key('shelf-name-k0'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(picked, [_name(0)]);
    }, variant: shelfPointer);

    testWidgets('as a sheet on a phone, and closing it picks nothing', (
      tester,
    ) async {
      final picked = await open(tester, const Size(360, 740));
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      await tester.tapAt(const Offset(180, 20));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(picked, isEmpty);
    }, variant: shelfThumb);

    testWidgets('at twice the text size without overflow', (tester) async {
      await _picker(
        tester,
        (_) async => [_name(0)],
        size: const Size(360, 740),
        textScale: 2,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }, variant: shelfThumb);
  });
}
