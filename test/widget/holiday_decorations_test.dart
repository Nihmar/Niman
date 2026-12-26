import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/holidays/holiday_choices.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/ui/holidays/holiday_decorations.dart';
import 'package:niman/src/ui/holidays/holiday_settings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/shell_harness.dart';

void main() {
  const phone = Size(390, 844);
  const desk = Size(1280, 800);
  final frieze = find.byKey(const Key('holiday-frieze'));
  final scene = find.byKey(const Key('holiday-scene'));

  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;
  late DateTime now;

  setUp(() {
    controller = FakeLibrarySession()..holidaysJson = null;
    filePicker = useFakeFilePicker();
    now = DateTime(2026, 12, 24, 10);
    HolidayDecorations.now = () => now;
  });
  tearDown(() {
    HolidayDecorations.now = DateTime.now;
    HolidayDecorations.choices.value = null;
  });

  Future<void> openHome(WidgetTester tester, Size size) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [librarySessionProvider.overrideWithValue(controller)],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    await tester.tap(find.byKey(Key(size == phone ? 'tab-home' : 'rail-home')));
    await settle(tester);
  }

  testWidgets('phone: the frieze in the bar, the scene on the bottom edge', (
    tester,
  ) async {
    await openHome(tester, phone);
    expect(tester.getTopLeft(frieze).dy, 0);
    final home = tester.getRect(find.byKey(const Key('home-screen')));
    await tester.drag(
      find.byKey(const Key('home-screen')),
      const Offset(0, -5000),
    );
    await settle(tester);
    expect(tester.getRect(scene).bottom, home.bottom);
    expect(tester.getSize(scene).width, home.width);
  });

  testWidgets('desktop: from the top edge, clear of the title and the edit', (
    tester,
  ) async {
    await openHome(tester, desk);
    final home = tester.getRect(find.byKey(const Key('home-screen')));
    final hung = tester.getRect(frieze);
    expect(hung.top, home.top);
    expect(
      hung.left,
      greaterThan(tester.getRect(find.byKey(const Key('home-edit'))).right),
    );
    expect(hung.right, lessThanOrEqualTo(home.right));
  });

  testWidgets('editing the Home puts the decorations away', (tester) async {
    await openHome(tester, desk);
    await tester.tap(find.byKey(const Key('home-edit')));
    await settle(tester);
    expect(frieze, findsNothing);
    expect(scene, findsNothing);
  });

  testWidgets('a small day has a frieze alone', (tester) async {
    now = DateTime(2027, 2, 14, 10);
    await openHome(tester, desk);
    expect(frieze, findsOne);
    expect(scene, findsNothing);
  });

  testWidgets('they go at midnight, with the app open', (tester) async {
    now = DateTime(2026, 12, 26, 23, 59);
    await openHome(tester, desk);
    expect(frieze, findsOne);
    now = DateTime(2026, 12, 27);
    await tester.pump(const Duration(minutes: 1));
    await tester.pump();
    expect(frieze, findsNothing);
    expect(scene, findsNothing);
  });

  testWidgets('off, or that day off, there are none', (tester) async {
    await openHome(tester, desk);
    await HolidayDecorations.keep(
      HolidayDecorations.kept.withDay(Holiday.christmas, on: false),
    );
    await tester.pump();
    expect(frieze, findsNothing);
    await HolidayDecorations.keep(const HolidayChoices(shown: false));
    await tester.pump();
    expect(frieze, findsNothing);
    expect(HolidayChoices.fromJson(controller.holidaysJson).shown, isFalse);
  });

  testWidgets('they move once a day, and are not said', (tester) async {
    await openHome(tester, desk);
    expect(HolidayDecorations.moves, isTrue);
    // The drawings are read in an isolate, in real time.
    for (var i = 0; i < 500 && HolidayDecorations.moves; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(HolidayDecorations.kept.played, '2026-12-24');

    // The next day, with the app left open: when the Home shows again.
    now = DateTime(2026, 12, 25, 10);
    await tester.tap(find.byKey(const Key('rail-files')));
    await settle(tester);
    expect(HolidayDecorations.kept.played, '2026-12-24');
    await tester.tap(find.byKey(const Key('rail-home')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(HolidayDecorations.kept.played, '2026-12-25');
  });

  testWidgets('the page of days turns one on and off', (tester) async {
    HolidayDecorations.choices.value = const HolidayChoices();
    await tester.pumpWidget(
      MaterialApp(home: HolidayDaysScreen(controller: controller)),
    );
    await tester.pump();
    final christmas = find.byKey(const Key('holiday-christmas'));
    await tester.scrollUntilVisible(christmas, 100);
    expect(find.text('18 Dec – 26 Dec'), findsOne);
    await tester.tap(christmas);
    await tester.pump();
    expect(HolidayDecorations.kept.days, {Holiday.christmas: false});
  });
}
