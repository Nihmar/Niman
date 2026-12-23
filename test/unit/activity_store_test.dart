// The activity record (#1576): `.niman/activity.json`, one entry per month
// and device, the days inside, and the merge the sync makes of two of them.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/activity/activity_store.dart';
import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/state_merge.dart';
import 'package:path/path.dart' as p;

ActivityTotals totals({
  int read = 0,
  int study = 0,
  int cards = 0,
  int words = 0,
  int notes = 0,
}) => ActivityTotals({
  ActivityNumber.read: read,
  ActivityNumber.study: study,
  ActivityNumber.cards: cards,
  ActivityNumber.words: words,
  ActivityNumber.notes: notes,
});

final DateTime day = DateTime(2026, 12, 23);

void main() {
  late Directory root;
  late ActivityStore store;

  setUp(() {
    root = Directory.systemTemp.createTempSync('niman-activity-');
    store = ActivityStore(root.path);
  });
  tearDown(() => root.deleteSync(recursive: true));

  File kept() => File(p.join(root.path, ActivityStore.filePath));
  Object? json() => jsonDecode(kept().readAsStringSync());
  void write(Object? json) => kept()
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(jsonEncode(json));

  group('the store', () {
    test('keeps a day under its month and device, as numbers only', () async {
      await store.add('7f3a', {
        day: totals(read: 42, study: 10, cards: 35, words: 610, notes: 2),
      });
      expect(json(), {
        '2026-12/7f3a': {
          '23': {
            'read': 42,
            'study': 10,
            'cards': 35,
            'words': 610,
            'notes': 2,
          },
        },
      });
    });

    test('adds to what the day holds, and touches no other device', () async {
      write({
        '2026-12/7f3a': {
          '22': {'read': 5},
          '23': {'read': 42},
        },
        '2026-12/c91e': {
          '23': {'read': 15},
        },
      });
      await store.add('7f3a', {day: totals(read: 3, words: 20)});
      expect(json(), {
        '2026-12/7f3a': {
          '22': {'read': 5},
          '23': {'read': 45, 'words': 20},
        },
        '2026-12/c91e': {
          '23': {'read': 15},
        },
      });
    });

    test('sums the devices of a day', () async {
      await store.add('7f3a', {day: totals(read: 42, words: 10)});
      await store.add('c91e', {day: totals(read: 15)});
      await store.add('c91e', {DateTime(2027): totals(cards: 4)});
      expect(await store.days(), {
        day: totals(read: 57, words: 10),
        DateTime(2027): totals(cards: 4),
      });
    });

    test('never takes a number below zero', () async {
      await store.add('7f3a', {day: totals(words: 30, notes: 1)});
      await store.add('7f3a', {day: totals(words: -50)});
      expect(await store.days(), {day: totals(notes: 1)});
    });

    test('reads past what is not an entry', () async {
      write({
        'note': 'x',
        '2026-12': {
          '1': {'read': 1},
        },
        '2026-04/a': {
          '31': {'read': 9},
          'x': {'read': 9},
          '30': {'read': 7, 'words': -4, 'cards': 'many'},
        },
      });
      expect(await store.days(), {DateTime(2026, 4, 30): totals(read: 7)});
    });

    test('is empty with no file', () async {
      expect(await store.days(), isEmpty);
    });
  });

  group('the sync', () {
    test('carries the file, and never takes a broken one for newer', () {
      expect(libraryStateFiles, contains(ActivityStore.filePath));
      expect(jsonStateFiles, contains(ActivityStore.filePath));
    });

    String entries(Map<String, Map<String, Map<String, int>>> json) =>
        jsonEncode(json);

    test('two devices recording a day come to the sum, whichever syncs '
        'first', () {
      final phone = entries({
        '2026-12/7f3a': {
          '23': {'read': 42, 'words': 100},
        },
      });
      final desktop = entries({
        '2026-12/c91e': {
          '23': {'read': 15, 'cards': 8},
        },
      });
      for (final base in [null, '{}']) {
        for (final (local, remote) in [(phone, desktop), (desktop, phone)]) {
          write(
            jsonDecode(
              mergeActivityJson(base: base, local: local, remote: remote)!,
            ),
          );
          expect(ActivityStore.daysBlocking(root.path), {
            day: totals(read: 57, words: 100, cards: 8),
          });
        }
      }
    });

    test('the device that went on has its newer totals, up or down', () {
      final agreed = entries({
        '2026-12/7f3a': {
          '23': {'read': 10, 'words': 90},
        },
      });
      final went = entries({
        '2026-12/7f3a': {
          '23': {'read': 25, 'words': 40},
        },
      });
      for (final (local, remote) in [(went, agreed), (agreed, went)]) {
        expect(
          jsonDecode(
            mergeActivityJson(base: agreed, local: local, remote: remote)!,
          ),
          jsonDecode(went),
        );
      }
    });

    test('an entry changed on both sides keeps the larger of each', () {
      final merged = mergeActivityJson(
        base: null,
        local: entries({
          '2026-12/7f3a': {
            '22': {'read': 5},
            '23': {'read': 25, 'words': 40},
          },
        }),
        remote: entries({
          '2026-12/7f3a': {
            '23': {'read': 10, 'words': 90},
            '24': {'cards': 1},
          },
        }),
      );
      expect(jsonDecode(merged!), {
        '2026-12/7f3a': {
          '22': {'read': 5},
          '23': {'read': 25, 'words': 90},
          '24': {'cards': 1},
        },
      });
    });

    test('a side that is no JSON object is not merged', () {
      expect(mergeActivityJson(base: null, local: '{}', remote: '<'), isNull);
      expect(mergeActivityJson(base: null, local: '[]', remote: '{}'), isNull);
    });
  });
}
