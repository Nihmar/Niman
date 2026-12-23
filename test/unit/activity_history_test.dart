// What the Statistics page counts (#1576): the numbers of the library's own
// files, read off the UI isolate, put beside the activity record by day, and
// the weeks, months and years they are added up over.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/activity/activity_history.dart';
import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/activity/file_activity.dart';
import 'package:niman/src/activity/statistic.dart';
import 'package:niman/src/activity/statistics_period.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

/// Fails whoever opens or stats a file here: the overrides are this
/// isolate's, and an isolate of its own has none.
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

void main() {
  group('the tasks done', () {
    late Directory root;
    setUp(() => root = Directory.systemTemp.createTempSync('niman_history_'));
    tearDown(() => root.deleteSync(recursive: true));

    void write(String name, String text) =>
        File(p.join(root.path, name)).writeAsStringSync(text);

    test('are the completed lines, by the day they were done on', () async {
      write(
        'done.txt',
        'x 2026-03-02 2026-02-01 Pay the rent +home\r\n'
            'x 2026-03-02 Call Ann\r\n'
            'x No day\r\n'
            '2026-03-02 Not done\r\n'
            '\r\n'
            'x 2025-12-31 2025-12-01 Old due:2025-12-31\r\n',
      );
      write('todo.txt', '(A) Open\nx 2026-03-04 2026-03-01 Still here\n');
      expect(await FileActivity.tasksDone(root.path), {
        DateTime(2026, 3, 2): 2,
        DateTime(2025, 12, 31): 1,
        DateTime(2026, 3, 4): 1,
      });
    });

    test('are none with no file', () async {
      expect(await FileActivity.tasksDone(root.path), isEmpty);
    });

    test(
      'years of them are read with no file opened on this isolate',
      () async {
        final text = StringBuffer();
        for (var i = 0; i < 100000; i++) {
          final day = DateTime(2016, 1, 1 + i ~/ 28);
          text.writeln(
            'x ${day.toIso8601String().substring(0, 10)} 2016-01-01 Task $i +p',
          );
        }
        write('done.txt', '$text');
        final counts = await IOOverrides.runWithIOOverrides(
          () => FileActivity.tasksDone(root.path),
          _NoFiles(),
        );
        expect(counts.values.fold(0, (a, b) => a + b), 100000);
        expect(counts[DateTime(2016)], 28);
      },
    );
  });

  group('the journal and the books', () {
    late FakeLibrarySession session;
    setUp(() async {
      session = FakeLibrarySession();
      await session.open('/lib', create: true);
    });
    tearDown(() => session.dispose());

    Future<void> note(String folder, String name, [String content = '']) async {
      if (folder.isNotEmpty) {
        final _ = await session.ensureFolder(folder);
      }
      await session.createNote(
        parentPath: folder,
        name: name,
        content: content,
      );
    }

    String companion(String file, String finished) =>
        '---\nannotates: "[[$file]]"\nfinished: $finished\n---\n';

    test('count each entry and each file finished once', () async {
      await note('Journal/2026/03', '2026-03-02');
      await note('Journal/2026/03', '2026-03-05');
      await note('Journal', 'Not a day');
      await note('', 'a', companion('One.epub', '2026-03-02'));
      await note('', 'b', companion('Two.pdf', '2026-03-02'));
      // Another note about the first book, and one still being read.
      await note('', 'c', companion('One.epub', '2026-03-09'));
      await note('', 'd', companion('Three.cbz', ''));
      // `finished` in a note that is about no file is the user's own.
      await note('', 'e', '---\nfinished: 2026-03-02\n---\n');

      final files = await FileActivity.read(session, const Features());
      expect(files.journal, {DateTime(2026, 3, 2): 1, DateTime(2026, 3, 5): 1});
      expect(files.books, {DateTime(2026, 3, 2): 2});
    });

    test('leave out a feature that is off', () async {
      await note('Journal/2026/03', '2026-03-02');
      await note('', 'a', companion('One.epub', '2026-03-02'));
      final files = await FileActivity.read(
        session,
        const Features()
            .withSwitch(LibraryFeature.journal, on: false)
            .withSwitch(LibraryFeature.readers, on: false),
      );
      expect(files.journal, isEmpty);
      expect(files.books, isEmpty);
    });
  });

  group('the history', () {
    final day = DateTime(2026, 3, 2);
    final history = ActivityHistory.of(
      FileActivity(tasks: {day: 3, DateTime(2025, 7): 1}, journal: {day: 1}),
      {
        day: const ActivityTotals({
          ActivityNumber.study: 10,
          ActivityNumber.cards: 20,
          ActivityNumber.words: 300,
          ActivityNumber.notes: 1,
        }),
        DateTime(2026, 3, 3): const ActivityTotals({ActivityNumber.read: 40}),
      },
    );
    int total(Statistic statistic, int year) =>
        history.total(statistic, DateTime(year), DateTime(year + 1));

    test('adds each number up over a period', () {
      expect(total(Statistic.tasks, 2026), 3);
      expect(total(Statistic.tasks, 2025), 1);
      expect(total(Statistic.reading, 2026), 40);
      expect(history.on(day, Statistic.cards), 20);
      expect(history.has(Statistic.books), isFalse);
      expect(history.first, DateTime(2025, 7));
    });

    test('a day is as full as the kinds of thing done on it', () {
      // Tasks, the journal, studying with its cards, writing with its notes.
      final all = Statistic.values.toSet();
      expect(history.kindsOn(day, among: all), 4);
      expect(history.kindsOn(DateTime(2026, 3, 3), among: all), 1);
      expect(history.kindsOn(DateTime(2026, 3, 4), among: all), 0);
      expect(history.kindsOn(day, among: {Statistic.tasks}), 1);
    });

    test('the active days are the ones with anything of what is shown', () {
      int active(Set<Statistic> among) =>
          history.activeDays(DateTime(2026), DateTime(2027), among: among);
      expect(active(Statistic.values.toSet()), 2);
      expect(active({Statistic.reading}), 1);
      expect(active(const {}), 0);
    });
  });

  group('a period', () {
    StatisticsPeriod of(StatisticsSpan span, DateTime day, {int first = 1}) =>
        StatisticsPeriod.of(span, day, firstDayIndex: first);

    test('a week starts on the day the library says', () {
      final wednesday = DateTime(2026, 12, 23);
      final week = of(StatisticsSpan.week, wednesday);
      expect(week.start, DateTime(2026, 12, 21));
      expect(week.last, DateTime(2026, 12, 27));
      expect(
        of(StatisticsSpan.week, wednesday, first: 0).start,
        DateTime(2026, 12, 20),
      );
      expect(week.parts, hasLength(7));
      expect(week.next.start, DateTime(2026, 12, 28));
      expect(week.previous.last, DateTime(2026, 12, 20));
    });

    test("a month's parts are its weeks, cut to it", () {
      final month = of(StatisticsSpan.month, DateTime(2026, 12, 23));
      expect(month.parts.first, (
        start: DateTime(2026, 12),
        end: DateTime(2026, 12, 7),
      ));
      expect(month.parts.last, (
        start: DateTime(2026, 12, 28),
        end: DateTime(2027),
      ));
      expect(month.next.start, DateTime(2027));
      expect(month.previous.start, DateTime(2026, 11));
    });

    test('a year has its twelve months, and holds its own days', () {
      final year = of(StatisticsSpan.year, DateTime(2026, 12, 31));
      expect(year.parts, hasLength(12));
      expect(year.holds(DateTime(2026)), isTrue);
      expect(year.holds(DateTime(2026, 12, 31)), isTrue);
      expect(year.holds(DateTime(2027)), isFalse);
      expect(year.previous.previous.start, DateTime(2024));
    });
  });
}
