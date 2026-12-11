// Issue #131: the trash rejoins the family — flat rows like every
// other list, Empty in the app bar instead of a FAB in the create
// corner, and the auto-empty setting reachable from the screen it
// governs.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/trash.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession controller;

  setUp(() async {
    controller = FakeLibrarySession();
    await controller.open('/fake/library', create: true);
  });

  tearDown(() async {
    await controller.close();
    await controller.dispose();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: TrashScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('flat rows, empty in the app bar, no FAB', (tester) async {
    await controller.createNote(parentPath: '', name: 'Gone');
    await controller.ops!.delete('Gone.md');
    await pump(tester);

    // No cards, no floating action button: rows and an app bar action.
    expect(find.byType(Card), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byKey(const Key('empty-trash-action')), findsOneWidget);
    // The app bar names the count and the library it counts for.
    expect(find.text('1 item · Library library'), findsOne);
    // A top-level note was in the library root, not "at" nothing.
    expect(find.textContaining(AppStrings.trashOriginalRoot), findsOneWidget);
  });

  testWidgets('empty keeps its place when there is nothing to empty', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text(AppStrings.trashEmpty), findsOne);
    // Disabled, not gone: nothing moves under the thumb between states.
    final button = tester.widget<TextButton>(
      find.byKey(const Key('empty-trash-action')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('the auto-empty footer opens its setting', (tester) async {
    await pump(tester);
    final row = find.byKey(const Key('trash-auto-empty-row'));
    expect(
      find.descendant(
        of: row,
        matching: find.text(AppStrings.trashAutoEmptyValue(0)),
      ),
      findsOne,
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('trash-auto-empty-setting')), findsOneWidget);
  });

  // #1456: several rows marked, restored or deleted together; a filter.
  Future<void> trashed(List<String> names) async {
    for (final name in names) {
      await controller.createNote(parentPath: '', name: name);
      await controller.ops!.delete('$name.md');
    }
  }

  Finder row(String name) => find.byKey(Key('trash-row-$name'));

  testWidgets('a long press marks a row, a tap marks the next, the bar acts '
      'on them (#1456)', (tester) async {
    await trashed(['alpha', 'bravo', 'charlie']);
    await pump(tester);
    expect(find.byKey(const Key('trash-marked-bar')), findsNothing);

    await tester.longPress(row('alpha.md'));
    await tester.pumpAndSettle();
    expect(find.text('Selected: 1'), findsOne);
    await tester.tap(row('charlie.md'));
    await tester.pumpAndSettle();
    expect(find.text('Selected: 2'), findsOne);
    // A tap on a marked row lets it go again.
    await tester.tap(row('charlie.md'));
    await tester.pumpAndSettle();
    expect(find.text('Selected: 1'), findsOne);
    await tester.tap(row('bravo.md'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('trash-marked-restore')));
    await tester.pumpAndSettle();

    expect(await controller.find('alpha.md'), isNotNull);
    expect(await controller.find('bravo.md'), isNotNull);
    expect(await controller.find('charlie.md'), isNull);
    expect(row('charlie.md'), findsOne, reason: 'still in the trash');
    expect(row('alpha.md'), findsNothing);
    expect(find.byKey(const Key('trash-marked-bar')), findsNothing);
  });

  testWidgets('nothing moves when the first row is marked (#1456)', (
    tester,
  ) async {
    await trashed(['alpha', 'bravo']);
    await pump(tester);
    Offset at(String name) => tester.getTopLeft(find.text(name));
    final before = {
      for (final name in ['alpha.md', 'bravo.md']) name: at(name),
    };
    final rowsBefore = tester.getTopLeft(row('alpha.md'));
    final restoreBefore = tester.getTopLeft(find.byIcon(Icons.restore).first);

    await tester.longPress(row('alpha.md'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('trash-marked-bar')), findsOne);
    for (final name in before.keys) {
      expect(at(name), before[name], reason: '$name stays where it was');
    }
    expect(tester.getTopLeft(row('alpha.md')), rowsBefore);
    // The bar is over the filter, not between it and the list.
    expect(
      tester.getRect(find.byKey(const Key('trash-marked-bar'))).bottom,
      lessThanOrEqualTo(tester.getTopLeft(row('alpha.md')).dy),
    );
    expect(restoreBefore.dx, greaterThan(0));
  });

  testWidgets('Ctrl toggles a row and Shift marks the rows in between '
      '(#1456)', (tester) async {
    await trashed(['alpha', 'bravo', 'charlie', 'delta']);
    await pump(tester);
    final names = [
      for (final item in await controller.ops!.trashItems()) item.name,
    ];
    expect(names, hasLength(4));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(row(names.first));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.text('Selected: 1'), findsOne);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(row(names[2]));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(find.text('Selected: 3'), findsOne);
  });

  testWidgets('Delete on the marked rows asks once, then deletes them for '
      'good (#1456)', (tester) async {
    await trashed(['alpha', 'bravo', 'charlie']);
    await pump(tester);
    await tester.longPress(row('alpha.md'));
    await tester.pumpAndSettle();
    await tester.tap(row('bravo.md'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('trash-marked-delete')));
    await tester.pumpAndSettle();
    expect(find.text('Selected: 2'), findsWidgets);
    await tester.tap(find.byKey(const Key('trash-marked-delete-confirm')));
    await tester.pumpAndSettle();

    expect(
      [for (final item in await controller.ops!.trashItems()) item.name],
      ['charlie.md'],
    );
    expect(row('alpha.md'), findsNothing);
    expect(row('charlie.md'), findsOne);
  });

  testWidgets('cancelling the delete keeps the marked rows (#1456)', (
    tester,
  ) async {
    await trashed(['alpha', 'bravo']);
    await pump(tester);
    await tester.longPress(row('alpha.md'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('trash-marked-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(await controller.ops!.trashItems(), hasLength(2));
    expect(find.text('Selected: 1'), findsOne);
    await tester.tap(find.byKey(const Key('trash-marked-clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('trash-marked-bar')), findsNothing);
  });

  testWidgets('the filter keeps the rows with what is typed, and lets go of '
      'the marked ones it hides (#1456)', (tester) async {
    await trashed(['alpha', 'bravo', 'albatross']);
    await pump(tester);
    expect(find.byKey(const Key('trash-filter')), findsOne);

    await tester.longPress(row('bravo.md'));
    await tester.pumpAndSettle();
    expect(find.text('Selected: 1'), findsOne);

    await tester.enterText(find.byKey(const Key('trash-filter')), 'AL');
    await tester.pumpAndSettle();
    expect(row('alpha.md'), findsOne);
    expect(row('albatross.md'), findsOne);
    expect(row('bravo.md'), findsNothing);
    expect(find.byKey(const Key('trash-marked-bar')), findsNothing);

    await tester.enterText(find.byKey(const Key('trash-filter')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.trashNoMatches), findsOne);

    await tester.tap(find.byKey(const Key('trash-filter-clear')));
    await tester.pumpAndSettle();
    expect(row('bravo.md'), findsOne);
  });

  testWidgets('an empty trash has no filter to type in (#1456)', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byKey(const Key('trash-filter')), findsNothing);
  });
}
