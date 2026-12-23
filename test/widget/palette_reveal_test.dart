// Issue #980: a palette's list is taller than its panel, and the row the
// arrows are on has to stay in view — Enter runs the row, so a row nobody
// can see is a choice nobody made. The quick pick and the command palette
// share the scroll.
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/palette/command_palette.dart';
import 'package:niman/src/ui/palette/heading_palette.dart';
import 'package:niman/src/ui/palette/palette_command.dart';
import 'package:niman/src/ui/palette/palette_row.dart';
import 'package:niman/src/ui/palette/quick_pick.dart';

void main() {
  final names = [for (var i = 0; i < 40; i++) 'Template ${i + 1}'];

  Future<List<int?>> openQuickPick(WidgetTester tester) async {
    final picked = <int?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => picked.add(
              await showQuickPick<int>(
                context,
                hint: 'Pick',
                items: [for (var i = 0; i < 40; i++) (names[i], i)],
                itemKey: (value) => Key('item-$value'),
              ),
            ),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    return picked;
  }

  /// Whether [row] is built and lies inside the visible list.
  bool inView(WidgetTester tester, Finder row) {
    if (row.evaluate().isEmpty) return false;
    final list = tester.getRect(find.byType(ListView));
    final rect = tester.getRect(row);
    return rect.top >= list.top - 0.5 && rect.bottom <= list.bottom + 0.5;
  }

  /// The keys of the selected rows on screen: one, or the arrows lost it.
  List<Key?> selected(WidgetTester tester) => [
    for (final row in tester.widgetList<PaletteRow>(find.byType(PaletteRow)))
      if (row.selected) row.key,
  ];

  double offset(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      )
      .position
      .pixels;

  Future<void> down(WidgetTester tester, int times) async {
    for (var i = 0; i < times; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  group('quick pick', () {
    testWidgets('the arrows walk past the visible rows and keep up', (
      tester,
    ) async {
      final picked = await openQuickPick(tester);
      await down(tester, 25);
      expect(inView(tester, find.byKey(const Key('item-25'))), isTrue);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(picked.single, 25);
    });

    testWidgets('and back up again', (tester) async {
      await openQuickPick(tester);
      await down(tester, 25);
      for (var i = 0; i < 24; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(inView(tester, find.byKey(const Key('item-1'))), isTrue);
    });

    testWidgets('wrapping to the last row, and to the first', (tester) async {
      await openQuickPick(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(inView(tester, find.byKey(const Key('item-39'))), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(inView(tester, find.byKey(const Key('item-0'))), isTrue);
    });

    testWidgets('a new filter starts at the top', (tester) async {
      await openQuickPick(tester);
      await down(tester, 25);
      await tester.enterText(find.byKey(const Key('quick-pick-field')), 'tem');
      await tester.pumpAndSettle();
      expect(inView(tester, find.byKey(const Key('item-0'))), isTrue);
    });
  });

  group('command palette', () {
    Future<void> openPalette(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showCommandPalette(
                context,
                commands: [
                  for (final command in AppCommand.values)
                    PaletteCommand.of(command),
                ],
                searchNotes: (_) async => [
                  for (var i = 0; i < 20; i++) 'Notes/note$i.md',
                ],
              ),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      // The palette lists twelve commands and up to twenty notes: more
      // than the panel shows.
      await tester.enterText(find.byKey(const Key('palette-field')), 'a');
      await tester.pump(const Duration(milliseconds: 200));
    }

    testWidgets('the arrows walk past the visible rows and keep up', (
      tester,
    ) async {
      await openPalette(tester);
      await down(tester, 25);
      expect(inView(tester, find.byKey(const Key('palette-item-25'))), isTrue);
    });

    testWidgets('wrapping up from the first lands on the last, in view', (
      tester,
    ) async {
      await openPalette(tester);
      // The last row is the one set apart, under the list: all the results.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      final showAll = find.byKey(const Key('palette-show-all'));
      expect(showAll, findsOne);
      expect(tester.getRect(showAll).bottom, lessThan(600));

      // One more up is the last row of the list, brought into view.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      // The list is lazy: the rows built are the ones near the end.
      final built = [
        for (var i = 0; i < 300; i++)
          if (find.byKey(Key('palette-item-$i')).evaluate().isNotEmpty) i,
      ];
      final last = built.where((i) => i < built.last).last;
      expect(last, greaterThan(20));
      expect(inView(tester, find.byKey(Key('palette-item-$last'))), isTrue);
    });

    // The list ran under a pointer left lying on it, and the row that came
    // under it took the selection from the arrows.
    testWidgets('a pointer at rest never takes the row from the arrows', (
      tester,
    ) async {
      await openPalette(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(
        location: tester.getCenter(find.byKey(const Key('palette-item-3'))),
      );
      await tester.pumpAndSettle();
      expect(selected(tester), [const Key('palette-item-0')]);
      for (var i = 1; i <= 25; i++) {
        await down(tester, 1);
        expect(selected(tester), [Key('palette-item-$i')]);
      }
      for (var i = 24; i >= 0; i--) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pumpAndSettle();
        expect(selected(tester), [Key('palette-item-$i')]);
      }

      // Moved, it is the hand's again.
      final row = tester.getCenter(find.byKey(const Key('palette-item-2')));
      await mouse.moveTo(row);
      await tester.pumpAndSettle();
      expect(selected(tester), [const Key('palette-item-2')]);
    });

    testWidgets('a row in view is walked to without moving the list', (
      tester,
    ) async {
      await openPalette(tester);
      await down(tester, 4);
      expect(inView(tester, find.byKey(const Key('palette-item-4'))), isTrue);
      expect(offset(tester), 0);
    });
  });

  group('heading palette', () {
    testWidgets('a pointer at rest never takes the row from the arrows', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HeadingPalette(
            caretLine: 0,
            headings: [
              for (var i = 0; i < 40; i++)
                OutlineEntry(level: 1, text: 'Heading $i', line: i),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(
        location: tester.getCenter(find.byKey(const Key('heading-palette-3'))),
      );
      await tester.pumpAndSettle();
      for (var i = 1; i <= 25; i++) {
        await down(tester, 1);
        expect(selected(tester), [Key('heading-palette-$i')]);
      }
    });
  });
}
