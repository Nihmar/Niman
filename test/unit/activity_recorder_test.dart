// The activity recorder (#1576), driven by a fake clock: what counts as time
// spent, which day it belongs to, and when it is written.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/activity/activity_feed.dart';
import 'package:niman/src/activity/activity_recorder.dart';
import 'package:niman/src/activity/activity_rules.dart';
import 'package:niman/src/activity/activity_store.dart';
import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/activity/library_activity.dart';
import 'package:niman/src/core/exit_work.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/library/open_library_settings.dart';
import 'package:path/path.dart' as p;

/// A record in memory: the real one reads and writes in an isolate, which a
/// fake clock cannot wait for.
final class _MemoryStore implements ActivityStore {
  final Map<DateTime, ActivityTotals> held = {};
  final List<String> devices = [];
  bool refuses = false;

  int get writes => devices.length;

  @override
  Future<bool> add(String device, Map<DateTime, ActivityTotals> totals) async {
    if (refuses) return false;
    devices.add(device);
    for (final MapEntry(:key, :value) in totals.entries) {
      held[key] = (held[key] ?? const ActivityTotals()) + value;
    }
    return true;
  }

  @override
  Future<Map<DateTime, ActivityTotals>> days() async => {...held};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A recorder over a memory store, on a clock [spend] moves.
final class _Bench {
  new(this.async, {Set<ActivityKind>? on, int dayStartHour = 0, DateTime? at})
    : start = at ?? DateTime(2026, 3, 10, 9),
      rules = ValueNotifier(
        ActivityRules(
          choice: ActivityChoice(on: on ?? ActivityKind.values.toSet()),
          enabled: true,
          dayStartHour: dayStartHour,
        ),
      ) {
    recorder = ActivityRecorder(
      root: root,
      rules: rules,
      device: () async => 'a1b2c3d4',
      answer: (choice) async => answers.add(choice),
      goals: (_) async {},
      store: store,
      clock: () => start.add(async.elapsed),
    );
  }

  static const String root = '/lib';

  final FakeAsync async;
  final DateTime start;
  final ValueNotifier<ActivityRules> rules;
  final _MemoryStore store = _MemoryStore();
  final List<ActivityChoice> answers = [];
  late final ActivityRecorder recorder;

  void tell(ActivityEvent event) => ActivityFeed.tell(event);

  void spend(Duration time) => async.elapse(time);

  /// Tells [event] every minute for [minutes].
  void every(ActivityEvent event, {required int minutes}) {
    tell(event);
    for (var i = 0; i < minutes; i++) {
      spend(const Duration(minutes: 1));
      tell(event);
    }
  }

  void flush() {
    unawaited(recorder.flush());
    async.flushMicrotasks();
  }

  int total(ActivityNumber number, [DateTime? day]) {
    flush();
    return (store.held[day ?? DateTime(2026, 3, 10)] ??
        const ActivityTotals())[number];
  }

  void close() {
    unawaited(recorder.close());
    async.flushMicrotasks();
  }
}

void main() {
  void bench(
    void Function(_Bench b) body, {
    Set<ActivityKind>? on,
    int dayStartHour = 0,
    DateTime? at,
  }) => fakeAsync((async) {
    final b = _Bench(async, on: on, dayStartHour: dayStartHour, at: at);
    body(b);
    b.close();
    expect(ExitWork.owed.value, isFalse, reason: 'nothing is owed once closed');
  });

  const moved = ReaderMoved(_Bench.root);
  const aloud = ReaderMoved(_Bench.root, aloud: true);
  const left = ReaderLeft(_Bench.root);

  group('reading time', () {
    test('is the time between the movements', () {
      bench((b) {
        b
          ..every(moved, minutes: 5)
          ..tell(left);
        expect(b.total(ActivityNumber.read), 5);
      });
    });

    test('goes on through three still minutes, and no longer', () {
      bench((b) {
        b
          ..tell(moved)
          ..spend(const Duration(minutes: 3))
          ..tell(moved);
        expect(b.total(ActivityNumber.read), 3);
        // Ten minutes on the same page: the count stopped where it was.
        b
          ..spend(const Duration(minutes: 10))
          ..tell(moved)
          ..spend(const Duration(minutes: 1))
          ..tell(left);
        expect(b.total(ActivityNumber.read), 4);
      });
    });

    test('stops with the app out of sight and goes on when it is back', () {
      bench((b) {
        b
          ..tell(moved)
          ..spend(const Duration(minutes: 1));
        unawaited(b.recorder.seen(visible: false));
        b.spend(const Duration(minutes: 2));
        unawaited(b.recorder.seen(visible: true));
        b
          ..spend(const Duration(minutes: 2))
          ..tell(left);
        expect(b.total(ActivityNumber.read), 3);
      });
    });

    test('read aloud counts, with the screen off too', () {
      bench((b) {
        b.every(aloud, minutes: 2);
        unawaited(b.recorder.seen(visible: false));
        b
          ..every(aloud, minutes: 4)
          ..tell(left);
        expect(b.total(ActivityNumber.read), 6);
      });
    });

    test('many short stretches add up to what they were', () {
      bench((b) {
        for (var i = 0; i < 10; i++) {
          b
            ..tell(moved)
            ..spend(const Duration(seconds: 20))
            ..tell(left)
            ..flush();
        }
        // 200 seconds: rounding each to a minute would say none.
        expect(b.total(ActivityNumber.read), 3);
      });
    });

    test('over midnight goes to each day its part', () {
      bench(at: DateTime(2026, 3, 10, 23, 58), (b) {
        b
          ..every(moved, minutes: 5)
          ..tell(left);
        expect(b.total(ActivityNumber.read), 2);
        expect(b.total(ActivityNumber.read, DateTime(2026, 3, 11)), 3);
      });
    });

    test('before the hour a day starts at belongs to the day before', () {
      bench(at: DateTime(2026, 3, 11, 1), dayStartHour: 4, (b) {
        b
          ..every(moved, minutes: 5)
          ..tell(left);
        expect(b.total(ActivityNumber.read), 5);
      });
    });
  });

  test('study time and cards, the undone review taken back', () {
    bench((b) {
      b
        ..every(const StudyMoved(_Bench.root), minutes: 4)
        ..tell(const CardsReviewed(_Bench.root, 3))
        ..tell(const CardsReviewed(_Bench.root, -1))
        ..tell(const StudyLeft(_Bench.root));
      expect(b.total(ActivityNumber.study), 4);
      expect(b.total(ActivityNumber.cards), 2);
      expect(b.total(ActivityNumber.read), 0);
    });
  });

  test('words, taken back when they are undone, and notes', () {
    bench((b) {
      b
        ..tell(const WordsWritten(_Bench.root, 12))
        ..tell(const NoteMade(_Bench.root))
        ..flush()
        ..tell(const WordsWritten(_Bench.root, -5));
      expect(b.total(ActivityNumber.words), 7);
      expect(b.total(ActivityNumber.notes), 1);
    });
  });

  group('what is recorded', () {
    test('nothing before the library was asked, or with the feature off', () {
      bench((b) {
        for (final rules in [
          const ActivityRules(enabled: true),
          ActivityRules(
            choice: ActivityChoice(on: ActivityKind.values.toSet()),
          ),
        ]) {
          b.rules.value = rules;
          b
            ..every(moved, minutes: 5)
            ..tell(const WordsWritten(_Bench.root, 12))
            ..tell(const NoteMade(_Bench.root))
            ..flush();
        }
        expect(b.store.writes, 0);
        expect(ExitWork.owed.value, isFalse);
      });
    });

    test('only the kinds that are on', () {
      bench(on: {ActivityKind.words}, (b) {
        b
          ..every(moved, minutes: 5)
          ..tell(const CardsReviewed(_Bench.root, 3))
          ..tell(const WordsWritten(_Bench.root, 12));
        expect(b.total(ActivityNumber.words), 12);
        expect(b.total(ActivityNumber.read), 0);
        expect(b.total(ActivityNumber.cards), 0);
      });
    });

    test('nothing from before the switch is counted after it', () {
      bench((b) {
        final on = b.rules.value;
        b
          ..tell(moved)
          ..rules.value = const ActivityRules(enabled: true)
          ..spend(const Duration(minutes: 1))
          ..tell(moved)
          ..rules.value = on
          ..spend(const Duration(minutes: 1))
          ..tell(moved)
          ..spend(const Duration(minutes: 1))
          ..tell(moved);
        expect(b.total(ActivityNumber.read), 1);
      });
    });

    test('nothing of another library', () {
      bench((b) {
        b
          ..tell(const NoteMade('/other'))
          ..flush();
        expect(b.store.writes, 0);
      });
    });

    test('the answer keeps since when, by the day that is on', () {
      bench(at: DateTime(2026, 3, 11, 1), dayStartHour: 4, on: {}, (b) {
        unawaited(b.recorder.choose({ActivityKind.study}));
        b.async.flushMicrotasks();
        expect(b.answers.single.on, {ActivityKind.study});
        expect(b.answers.single.since, {
          ActivityKind.study: DateTime(2026, 3, 10),
        });
      });
    });
  });

  group('the file is written', () {
    test('ten minutes after the first thing it does not hold', () {
      bench((b) {
        b.every(moved, minutes: 1);
        for (var i = 0; i < 9; i++) {
          expect(b.store.writes, 0);
          b.every(moved, minutes: 1);
        }
        b.spend(const Duration(minutes: 1));
        expect(b.store.writes, 1);
        // Nothing new: no write.
        b.spend(const Duration(hours: 1));
        expect(b.store.writes, 1);
        expect(b.store.devices, ['a1b2c3d4']);
      });
    });

    test('when the app goes out of sight', () {
      bench((b) {
        b.tell(const NoteMade(_Bench.root));
        expect(ExitWork.owed.value, isTrue);
        unawaited(b.recorder.seen(visible: false));
        b.async.flushMicrotasks();
        expect(b.store.writes, 1);
        expect(ExitWork.owed.value, isFalse);
      });
    });

    test('when the app ends', () {
      bench((b) {
        b.tell(const NoteMade(_Bench.root));
        unawaited(ExitWork.run());
        b.async.flushMicrotasks();
        expect(b.store.writes, 1);
      });
    });

    test('when the day changes', () {
      bench(at: DateTime(2026, 3, 10, 23, 59), (b) {
        b
          ..tell(const NoteMade(_Bench.root))
          ..spend(const Duration(minutes: 2))
          ..tell(const NoteMade(_Bench.root))
          ..async.flushMicrotasks();
        expect(b.store.writes, 1);
        expect(b.store.held.keys, contains(DateTime(2026, 3, 10)));
      });
    });

    test('again later when it could not be opened, losing nothing', () {
      bench((b) {
        b.store.refuses = true;
        b
          ..tell(const WordsWritten(_Bench.root, 5))
          ..flush();
        expect(ExitWork.owed.value, isTrue);
        b.store.refuses = false;
        b
          ..tell(const WordsWritten(_Bench.root, 2))
          ..spend(ActivityRecorder.writeEvery);
        expect(b.store.held[DateTime(2026, 3, 10)]![ActivityNumber.words], 7);
      });
    });
  });

  test('the days hold what is not written yet', () {
    bench((b) {
      b
        ..tell(const WordsWritten(_Bench.root, 5))
        ..flush()
        ..tell(const WordsWritten(_Bench.root, 2));
      Map<DateTime, ActivityTotals>? days;
      unawaited(b.recorder.days().then((d) => days = d));
      b.async.flushMicrotasks();
      expect(days![DateTime(2026, 3, 10)]![ActivityNumber.words], 7);
      expect(b.store.writes, 1);
    });
  });

  test("an open library's: the answer in its settings, the days in its "
      'folder, under an id of its own', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final library = Directory.systemTemp.createTempSync('niman_activity_');
    addTearDown(() => library.deleteSync(recursive: true));
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    Future<String> record(void Function(LibraryActivity activity) check) async {
      final settings = OpenLibrarySettings();
      await settings.attach(library.path, db, opening: true);
      await settings.config;
      final activity = settings.activity!;
      check(activity);
      await activity.choose({ActivityKind.words});
      expect(activity.rules.value.records(ActivityKind.words), isTrue);
      expect(activity.rules.value.records(ActivityKind.study), isFalse);
      ActivityFeed.tell(WordsWritten(library.path, 4));
      await settings.detach();
      expect(settings.activity, isNull);
      return File(p.join(library.path, '.niman', 'activity.json'))
          .readAsStringSync();
    }

    final first = await record((a) => expect(a.rules.value.choice, isNull));
    final again = await record((a) {
      expect(a.rules.value.choice?.on, {ActivityKind.words});
    });
    String device(String json) =>
        RegExp(r'\b[0-9a-f]{8}\b').firstMatch(json)!.group(0)!;
    expect(device(again), device(first), reason: 'kept with the device');
    final days = await ActivityStore(library.path).days();
    expect(days.values.single[ActivityNumber.words], 8);
    expect(
      File(p.join(library.path, '.niman', 'settings.json')).readAsStringSync(),
      isNot(contains(device(first))),
      reason: "the id is not the library's",
    );
  });

  test('nothing is recorded once the library is closed', () {
    bench((b) {
      b
        ..close()
        ..tell(const NoteMade(_Bench.root))
        ..flush();
      expect(b.store.writes, 0);
    });
  });
}
