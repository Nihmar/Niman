// The Statistics page (#1576): the question on its first opening, the totals,
// the year's calendar and the bars of each stretch, and the switches of what
// is recorded, on the page and in the settings.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/activity/activity_goals.dart';
import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/activity/file_activity.dart';
import 'package:niman/src/activity/library_activity.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/week_start.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/statistics/settings_statistics.dart';
import 'package:niman/src/ui/statistics/statistics_view.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_activity.dart';
import '../fakes/fake_library_session.dart';

/// Fails whoever opens or stats a file on this isolate.
final class _NoFiles extends IOOverrides {
  @override
  File createFile(String path) => throw StateError('read here: $path');

  @override
  Directory createDirectory(String path) => throw StateError('here: $path');

  @override
  Future<FileStat> stat(String path) => throw StateError('here: $path');

  @override
  FileStat statSync(String path) => throw StateError('here: $path');
}

/// A Wednesday.
final _today = DateTime(2026, 12, 23);

void main() {
  late FakeLibrarySession session;
  late ValueNotifier<ShellTab> tab;

  setUp(() async {
    tab = ValueNotifier(ShellTab.statistics);
    session = FakeLibrarySession();
    await session.open('/lib', create: true);
    // After the opening, which sets the library's own: the system's day is
    // another on another machine.
    AppWeekStart.choice = WeekStart.monday;
  });
  tearDown(() async {
    AppWeekStart.choice = WeekStart.system;
    tab.dispose();
    await session.dispose();
  });

  const wide = Size(1240, 1600);
  const phone = Size(390, 844);

  Future<void> pump(
    WidgetTester tester,
    LibraryActivity activity, {
    FileActivity files = const FileActivity(),
    FileActivityReader? read,
    Size size = wide,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    session.activity = activity;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatisticsView(
            session: session,
            tab: tab,
            isShown: () => tab.value == ShellTab.statistics,
            readFiles: read ?? (_, _) async => files,
            now: () => _today.add(const Duration(hours: 15)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  ActivityChoice everythingSince(DateTime day) =>
      const ActivityChoice().recording(ActivityKind.values.toSet(), day);

  Finder inTotal(String name, String text) => find.descendant(
    of: find.byKey(Key('statistics-total-$name')),
    matching: find.text(text),
  );
  Finder inBars(String name, String text) => find.descendant(
    of: find.byKey(Key('statistics-bars-$name')),
    matching: find.text(text),
  );
  final question = find.byKey(const Key('statistics-ask'));
  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  group('the question', () {
    testWidgets('is asked on the first opening, and Record takes the '
        'switches', (tester) async {
      final activity = FakeLibraryActivity();
      await pump(tester, activity);
      expect(question, findsOneWidget);
      expect(find.text(AppStrings.statisticsAskTitle), findsOneWidget);

      await tapKey(tester, 'statistics-ask-study');
      await tapKey(tester, 'statistics-ask-yes');
      expect(question, findsNothing);
      expect(activity.rules.value.choice!.on, {
        ActivityKind.reading,
        ActivityKind.words,
      });
      // Answered once: coming back does not ask again.
      tab
        ..value = ShellTab.files
        ..value = ShellTab.statistics;
      await tester.pumpAndSettle();
      expect(question, findsNothing);
    });

    testWidgets('Not now is an answer, and leaves what the files say', (
      tester,
    ) async {
      final activity = FakeLibraryActivity();
      await pump(tester, activity, files: FileActivity(tasks: {_today: 3}));
      await tapKey(tester, 'statistics-ask-no');
      expect(activity.rules.value.choice, const ActivityChoice());
      expect(inTotal('tasks', '3'), findsOneWidget);
      expect(find.byKey(const Key('statistics-total-reading')), findsNothing);
      expect(
        find.textContaining(AppStrings.statisticsFromRecord),
        findsNothing,
      );
    });

    testWidgets('put away with no answer, nothing is recorded and it is '
        'asked the next time', (tester) async {
      final activity = FakeLibraryActivity();
      await pump(tester, activity);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(question, findsNothing);
      expect(activity.rules.value.choice, isNull);

      tab
        ..value = ShellTab.files
        ..value = ShellTab.statistics;
      await tester.pumpAndSettle();
      expect(question, findsOneWidget);
    });

    testWidgets('waits for the page to be on screen', (tester) async {
      tab.value = ShellTab.files;
      await pump(tester, FakeLibraryActivity());
      expect(question, findsNothing);
    });

    testWidgets('leaves out what a feature that is off would record', (
      tester,
    ) async {
      await session.setFeatures(
        const Features().withSwitch(LibraryFeature.readers, on: false),
      );
      final activity = FakeLibraryActivity();
      await pump(tester, activity);
      expect(find.byKey(const Key('statistics-ask-reading')), findsNothing);
      await tapKey(tester, 'statistics-ask-yes');
      expect(activity.rules.value.choice!.on, {
        ActivityKind.study,
        ActivityKind.words,
      });
    });

    testWidgets('is a sheet on a phone, and opens again from the page', (
      tester,
    ) async {
      final activity = FakeLibraryActivity(choice: everythingSince(_today));
      await pump(tester, activity, size: phone);
      expect(question, findsNothing);
      await tapKey(tester, 'statistics-recorded');
      expect(question, findsOneWidget);
      expect(find.byType(BottomSheet), findsOneWidget);
      await tapKey(tester, 'statistics-ask-words');
      // Put away, it changes nothing; saved, it does.
      await tapKey(tester, 'statistics-ask-no');
      expect(activity.rules.value.choice!.on, ActivityKind.values.toSet());
      await tapKey(tester, 'statistics-recorded');
      await tapKey(tester, 'statistics-ask-words');
      await tapKey(tester, 'statistics-ask-yes');
      expect(activity.rules.value.choice!.on, {
        ActivityKind.reading,
        ActivityKind.study,
      });
    });
  });

  group('the page', () {
    final files = FileActivity(
      tasks: {
        _today: 3,
        DateTime(2026, 12, 21): 2,
        DateTime(2026, 12, 2): 4,
        DateTime(2026, 7, 5): 10,
        DateTime(2025, 11, 30): 7,
      },
      journal: {_today: 1},
      books: {DateTime(2026, 7, 5): 1},
    );
    final recorded = {
      _today: const ActivityTotals({
        ActivityNumber.read: 80,
        ActivityNumber.words: 2140,
      }),
      DateTime(2026, 12, 2): const ActivityTotals({ActivityNumber.read: 700}),
    };

    Future<FakeLibraryActivity> show(
      WidgetTester tester, {
      Size size = wide,
    }) async {
      final activity = FakeLibraryActivity(
        choice: everythingSince(DateTime(2026, 12)),
        recorded: recorded,
      );
      await pump(tester, activity, files: files, size: size);
      return activity;
    }

    testWidgets('opens on the year: its totals, and since when each '
        'recorded one counts', (tester) async {
      await show(tester);
      expect(find.text('2026'), findsOneWidget);
      expect(inTotal('tasks', '19'), findsOneWidget);
      expect(inTotal('books', '1'), findsOneWidget);
      expect(inTotal('reading', '13 h'), findsOneWidget);
      expect(inTotal('words', '2,140'), findsOneWidget);
      expect(inTotal('reading', 'since Dec 1, 2026'), findsOneWidget);
      expect(find.textContaining('since'), findsNWidgets(5));
      expect(
        find.textContaining(AppStrings.statisticsFromRecord),
        findsOneWidget,
      );
      expect(inBars('tasks', 'Jul'), findsOneWidget);
      expect(inBars('tasks', '10'), findsOneWidget);
      // Nobody counted the reading of November: that is not none.
      expect(inBars('reading', '13 h'), findsOneWidget);
      expect(inBars('reading', '–'), findsNWidgets(11));
      expect(inBars('tasks', '0'), findsNWidgets(10));
      // Nothing studied: no card of empty bars.
      expect(find.byKey(const Key('statistics-bars-study')), findsNothing);
    });

    testWidgets('a week has a bar a day, a month one a week, and neither has '
        'the calendar', (tester) async {
      await show(tester);
      await tester.tap(find.text(AppStrings.statisticsWeek));
      await tester.pumpAndSettle();
      expect(find.text('Dec 21 – Dec 27, 2026'), findsOneWidget);
      expect(find.byKey(const Key('statistics-year')), findsNothing);
      expect(inTotal('tasks', '5'), findsOneWidget);
      expect(inTotal('reading', '1 h 20 min'), findsOneWidget);
      expect(inBars('tasks', 'Mon 21'), findsOneWidget);
      expect(inBars('tasks', 'Wed 23'), findsOneWidget);
      // Tomorrow has no bar yet.
      expect(inBars('tasks', 'Thu 24'), findsNothing);

      await tester.tap(find.text(AppStrings.statisticsMonth));
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsOneWidget);
      expect(inTotal('tasks', '9'), findsOneWidget);
      expect(inBars('tasks', '1–6'), findsOneWidget);
      expect(inBars('tasks', '21–27'), findsOneWidget);
    });

    testWidgets('the arrows go as far as there is something, and no later '
        'than today', (tester) async {
      await show(tester);
      IconButton button(String name) =>
          tester.widget(find.byKey(Key('statistics-$name')));
      expect(button('next').onPressed, isNull);
      await tapKey(tester, 'statistics-previous');
      expect(find.text('2025'), findsOneWidget);
      expect(inTotal('tasks', '7'), findsOneWidget);
      expect(button('next').onPressed, isNotNull);
      expect(button('previous').onPressed, isNull);
      // A year gone by opens on its last month.
      await tester.tap(find.text(AppStrings.statisticsMonth));
      await tester.pumpAndSettle();
      expect(find.text('December 2025'), findsOneWidget);
      await tapKey(tester, 'statistics-previous');
      expect(find.text('November 2025'), findsOneWidget);
      expect(inTotal('tasks', '7'), findsOneWidget);
    });

    testWidgets('a day of the calendar says what it holds', (tester) async {
      await show(tester);
      String said() =>
          tester.widget<Text>(find.byKey(const Key('statistics-day'))).data!;
      expect(said(), AppStrings.statisticsActiveDays(4));

      final calendar = find.byKey(const Key('statistics-year'));
      final size = tester.getSize(calendar);
      // The 53 weeks from Monday 29 December 2025; the last is today's plus
      // one. The rows end at the bottom, seven of them.
      final pitch = size.width / 53;
      final top = size.height + 3 - 7 * pitch;
      Offset cell(int week, int row) =>
          tester.getTopLeft(calendar) +
          Offset((week + 0.4) * pitch, top + (row + 0.4) * pitch);
      await tester.tapAt(cell(51, 2));
      await tester.pumpAndSettle();
      expect(said(), startsWith('Wed, Dec 23'));
      expect(said(), contains('Tasks done: 3'));
      expect(said(), contains('Reading time: 1 h 20 min'));

      await tester.tapAt(cell(51, 1));
      await tester.pumpAndSettle();
      expect(said(), endsWith(AppStrings.statisticsNothing));
      // Tomorrow has nothing to say.
      await tester.tapAt(cell(51, 3));
      await tester.pumpAndSettle();
      expect(said(), AppStrings.statisticsActiveDays(4));
    });

    testWidgets('the calendar is a line a month to a screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await show(tester);
      expect(find.semantics.byLabel('December 2026. Active days: 3'), findsOne);
      expect(find.semantics.byLabel('July 2026. Active days: 1'), findsOne);
      expect(find.semantics.byLabel('March 2026. Active days: 0'), findsOne);
      expect(find.semantics.byLabel('Jul: 10'), findsOne);
      semantics.dispose();
    });

    testWidgets('on a phone the calendar scrolls, and opens on today', (
      tester,
    ) async {
      await show(tester, size: phone);
      expect(tester.takeException(), isNull);
      final calendar = tester.getRect(find.byKey(const Key('statistics-year')));
      expect(calendar.width, greaterThan(phone.width));
      expect(calendar.left, lessThan(0));
      expect(calendar.right, greaterThan(phone.width - 60));
    });

    testWidgets('counts again when it comes back on screen', (tester) async {
      final activity = await show(tester);
      activity.recorded = {
        _today: const ActivityTotals({ActivityNumber.words: 5}),
      };
      await tester.pumpAndSettle();
      expect(inTotal('words', '2,140'), findsOneWidget);
      tab
        ..value = ShellTab.files
        ..value = ShellTab.statistics;
      await tester.pumpAndSettle();
      expect(inTotal('words', '5'), findsOneWidget);
    });

    testWidgets('a file that cannot be read leaves what was counted', (
      tester,
    ) async {
      var reads = 0;
      await pump(
        tester,
        FakeLibraryActivity(choice: const ActivityChoice()),
        read: (_, _) async => ++reads == 2
            ? throw const FileSystemException('held')
            : FileActivity(tasks: {_today: reads}),
      );
      expect(inTotal('tasks', '1'), findsOneWidget);
      for (final (read, shown) in [(2, '1'), (3, '3')]) {
        tab
          ..value = ShellTab.files
          ..value = ShellTab.statistics;
        await tester.pumpAndSettle();
        expect(reads, read);
        expect(tester.takeException(), isNull);
        expect(inTotal('tasks', shown), findsOneWidget);
      }
    });

    testWidgets('fits large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await show(tester, size: phone);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(AppStrings.statisticsWeek));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('years of done tasks are counted with no file opened on this '
        'isolate', (tester) async {
      final root = Directory.systemTemp.createTempSync('niman_statistics_');
      addTearDown(() => root.deleteSync(recursive: true));
      final text = StringBuffer();
      for (var i = 0; i < 100000; i++) {
        text.writeln('x 2026-0${1 + i % 9}-10 2016-01-01 Task $i +project');
      }
      File(p.join(root.path, 'done.txt')).writeAsStringSync('$text');
      await session.close();
      await session.open(root.path, create: false);

      // The page asks; the count itself runs in real time, on its isolate.
      final counted = Completer<FileActivity>();
      await pump(
        tester,
        FakeLibraryActivity(choice: const ActivityChoice()),
        read: (_, _) => counted.future,
      );
      final files = await tester.runAsync(
        () => IOOverrides.runWithIOOverrides(
          () => FileActivity.read(session, const Features()),
          _NoFiles(),
        ),
      );
      counted.complete(files);
      await tester.pumpAndSettle();
      expect(inTotal('tasks', '100,000'), findsOneWidget);
    });
  });

  testWidgets('the settings have the same switches', (tester) async {
    final activity = FakeLibraryActivity();
    session.activity = activity;
    await tester.pumpWidget(
      MaterialApp(home: SettingsStatisticsScreen(controller: session)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SettingsKeys.recorded(ActivityKind.reading)));
    await tester.pumpAndSettle();
    expect(activity.rules.value.choice!.on, {ActivityKind.reading});
    await tester.tap(find.byKey(SettingsKeys.recorded(ActivityKind.reading)));
    await tester.pumpAndSettle();
    // Off is an answer too, and since when is kept.
    expect(activity.rules.value.choice!.on, isEmpty);
    expect(activity.rules.value.choice!.since, {ActivityKind.reading: _today});
  });

  group('goals (#1578)', () {
    final readThisYear = FileActivity(
      books: {DateTime(2026, 2, 3): 13, DateTime(2026, 11, 3): 1},
    );
    FakeLibraryActivity reading(ActivityGoals goals) => FakeLibraryActivity(
      choice: everythingSince(DateTime(2026)),
      goals: goals,
      recorded: {
        _today: const ActivityTotals({ActivityNumber.read: 12}),
      },
    );
    final books = find.byKey(const Key('goal-books'));
    final minutes = find.byKey(const Key('goal-reading'));
    double full(WidgetTester tester, Finder goal) => tester
        .widget<LinearProgressIndicator>(
          find.descendant(
            of: goal,
            matching: find.byType(LinearProgressIndicator),
          ),
        )
        .value!;

    testWidgets('the year has its books and today its minutes', (tester) async {
      await pump(
        tester,
        reading(const ActivityGoals(books: 20, minutes: 30)),
        files: readThisYear,
      );
      expect(find.text('Books in 2026'), findsOneWidget);
      expect(find.text('14 of 20'), findsOneWidget);
      expect(find.text('12 of 30 min'), findsOneWidget);
      expect(full(tester, books), 0.7);
      expect(full(tester, minutes), 0.4);

      // A week has no goal of a year, and one gone by none of today.
      await tester.tap(find.text(AppStrings.statisticsWeek));
      await tester.pumpAndSettle();
      expect(books, findsNothing);
      expect(minutes, findsOneWidget);
      await tapKey(tester, 'statistics-previous');
      expect(minutes, findsNothing);
    });

    testWidgets('are off until set, from the page', (tester) async {
      final activity = reading(const ActivityGoals());
      await pump(tester, activity, files: readThisYear);
      expect(books, findsNothing);
      expect(minutes, findsNothing);

      await tapKey(tester, 'statistics-goals');
      await tester.tap(find.byKey(SettingsKeys.goalBooks));
      await tester.pumpAndSettle();
      await tapKey(tester, 'settings-choice-12');
      expect(activity.rules.value.goals, const ActivityGoals(books: 12));
      await tester.tap(find.text(AppStrings.actionOk));
      await tester.pumpAndSettle();
      // Past the goal the bar is full, and the numbers go on.
      expect(find.text('14 of 12'), findsOneWidget);
      expect(full(tester, books), 1);

      await tapKey(tester, 'statistics-goals');
      await tester.tap(find.byKey(SettingsKeys.goalBooks));
      await tester.pumpAndSettle();
      await tapKey(tester, 'settings-choice-0');
      expect(activity.rules.value.goals, const ActivityGoals());
    });

    testWidgets('one of time not recorded is not drawn, and says why in the '
        'settings', (tester) async {
      final activity = FakeLibraryActivity(
        choice: const ActivityChoice(),
        goals: const ActivityGoals(minutes: 30),
      );
      await pump(tester, activity);
      expect(minutes, findsNothing);

      await tester.pumpWidget(
        MaterialApp(home: SettingsStatisticsScreen(controller: session)),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.statisticsGoalNeedsReading), findsOneWidget);
      await activity.choose({ActivityKind.reading});
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.statisticsGoalNeedsReading), findsNothing);
    });
  });
}
