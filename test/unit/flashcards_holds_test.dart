// Suspended and buried cards, and leeches (#1484): the state's fields, the
// grade that makes a leech, the counts and the session's queue.
// The session reads as a script, a call a line.
// ignore_for_file: cascade_invocations
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/flashcards/deck_catalog.dart';
import 'package:niman/src/flashcards/deck_meta.dart';
import 'package:niman/src/flashcards/deck_summary.dart';
import 'package:niman/src/flashcards/flash_card.dart';
import 'package:niman/src/flashcards/grade.dart';
import 'package:niman/src/flashcards/review_state.dart';
import 'package:niman/src/flashcards/session_deck.dart';
import 'package:niman/src/flashcards/sm2.dart';
import 'package:niman/src/flashcards/study_session.dart';
import 'package:niman/src/flashcards/study_stats.dart';

final DateTime today = DateTime(2026, 10, 14);
final DateTime tomorrow = DateTime(2026, 10, 15);
final DateTime now = DateTime.utc(2026, 10, 14, 9);

FlashCard card(String key) => FlashCard(
  kind: CardKind.line,
  question: key,
  answer: 'answer of $key',
  key: key,
  source: const CardSource(
    firstLine: 0,
    lastLine: 0,
    content: (start: 0, end: 0),
    lines: (start: 0, end: 0),
  ),
);

ReviewState due({
  int reps = 2,
  int lapses = 0,
  bool leech = false,
  bool suspended = false,
  DateTime? buried,
}) => ReviewState(
  ef: 2.5,
  interval: 6,
  reps: reps,
  due: today,
  at: DateTime.utc(2026, 10),
  lapses: lapses,
  leech: leech,
  suspended: suspended,
  buried: buried,
  held: suspended || buried != null ? now : null,
);

StudySession start(
  Map<String, ReviewState> states,
  List<String> keys, {
  bool suspendLeeches = false,
}) => StudySession.start(
  decks: [
    SessionDeck(
      path: 'a.md',
      cards: [for (final key in keys) card(key)],
      states: states,
    ),
  ],
  today: today,
  newPerDay: 20,
  clock: () => now,
  suspendLeeches: suspendLeeches,
);

void main() {
  group('the state', () {
    test('a state without holds writes the same bytes as before', () {
      final json = due().toJson();
      expect(json.keys, containsAll(['ef', 'interval', 'reps', 'due', 'at']));
      expect(json.length, 5);
    });

    test('holds, lapses and the leech mark round-trip', () {
      final held = due(
        lapses: 3,
        leech: true,
        suspended: true,
        buried: tomorrow,
      );
      expect(ReviewState.fromJson(held.toJson()), held);
    });

    test('garbage in a hold field reads as no hold', () {
      final read = ReviewState.fromJson({
        ...due().toJson(),
        'suspended': 'yes',
        'buried': '2026-02-30',
        'lapses': -4,
        'leech': 1,
        'held': 'when',
      });
      expect(read, isNotNull);
      expect(read!.suspended, isFalse);
      expect(read.buried, isNull);
      expect(read.lapses, 0);
      expect(read.leech, isFalse);
      expect(read.held, isNull);
    });

    test('buried is out through that day only', () {
      final buried = due(buried: today);
      expect(buried.isOut(today), isTrue);
      expect(buried.isOut(tomorrow), isFalse);
      expect(due(suspended: true).isOut(DateTime(2030)), isTrue);
    });

    test('a resume lifts the burial too', () {
      final back = due(
        suspended: true,
        buried: today,
      ).withSuspended(on: false, now: now);
      expect(back.suspended, isFalse);
      expect(back.buried, isNull);
      expect(back.held, now);
    });
  });

  group('leeches', () {
    ReviewState fail(ReviewState? state, {bool suspend = false}) =>
        gradeCard(state, Grade.again, today, now: now, suspendLeeches: suspend);

    test('an Again after correct reviews is a lapse; another Again is not', () {
      final first = fail(due());
      expect(first.lapses, 1);
      expect(fail(first).lapses, 1);
      expect(fail(null).lapses, 0);
    });

    test('the eighth lapse marks a leech, suspended only by the option', () {
      var state = due(lapses: ReviewState.leechLapses - 1);
      final marked = fail(state);
      expect(marked.leech, isTrue);
      expect(marked.suspended, isFalse);
      final suspended = fail(state, suspend: true);
      expect(suspended.leech, isTrue);
      expect(suspended.suspended, isTrue);
      expect(suspended.held, now);
      // A card already marked is not suspended again by a later lapse.
      state = due(
        lapses: ReviewState.leechLapses,
        leech: true,
      ).withSuspended(on: false, now: now);
      expect(fail(state, suspend: true).suspended, isFalse);
    });

    test('a grade keeps the hold the card has', () {
      final held = due(buried: today);
      final graded = gradeCard(held, Grade.good, today, now: now);
      expect(graded.buried, today);
      expect(graded.held, now);
    });

    test('grading a held new card starts it as a new card', () {
      final held = ReviewState.unreviewed(
        today: today,
        now: now,
        suspended: true,
      );
      final graded = gradeCard(held, Grade.good, today, now: now);
      expect(graded.ungraded, isFalse);
      expect(graded.first, today);
      expect(graded.reps, 1);
      expect(graded.interval, 1);
    });
  });

  group('the counts', () {
    DeckInfo deck(List<String> keys) => DeckInfo(
      path: 'a.md',
      modified: DateTime(2026),
      meta: const DeckMeta(),
      keys: keys,
    );

    test('held cards are neither due nor new; a resumed new card is new', () {
      final summary = deck(['due', 'sus', 'bur', 'newsus', 'newres', 'new'])
          .summary(
            {
              'due': due(),
              'sus': due(suspended: true),
              'bur': due(buried: today),
              'newsus': ReviewState.unreviewed(
                today: today,
                now: now,
                suspended: true,
              ),
              'newres': ReviewState.unreviewed(
                today: today,
                now: now,
                suspended: true,
              ).withSuspended(on: false, now: now),
            },
            today,
            20,
          );
      expect(summary.due, 1);
      expect(summary.fresh, 2);
      expect(summary.newAvailable, 2);
    });

    test('a buried card is back the next day', () {
      final states = {'bur': due(buried: today)};
      expect(deck(['bur']).summary(states, today, 20).due, 0);
      expect(deck(['bur']).summary(states, tomorrow, 20).due, 1);
    });

    test(
      'suspended cards are not in the forecast, held new cards no review',
      () {
        final stats = StudyStats.of(
          DeckSnapshot(
            decks: [
              deck(['a', 'b', 'c']),
            ],
            states: {
              'a.md': {
                'a': due(),
                'b': due(suspended: true),
                'c': ReviewState.unreviewed(today: today, now: now),
              },
            },
          ),
          today,
          0,
        );
        expect(stats.forecast[0], 1);
        expect(stats.graded, 2);
      },
    );
  });

  group('the session', () {
    test('a suspended or buried card is not in the queue', () {
      final session = start(
        {
          'a': due(),
          'b': due(suspended: true),
          'c': due(buried: today),
          'd': ReviewState.unreviewed(today: today, now: now, suspended: true),
        },
        ['a', 'b', 'c', 'd', 'e'],
      );
      expect(session.remaining, 2);
      expect(session.remainingDue, 1);
      expect(session.remainingNew, 1);
    });

    test('suspend takes the card out and writes it; undo brings it back', () {
      final session = start({'a': due(), 'b': due()}, ['a', 'b']);
      final writes = session.suspendCurrent();
      expect(session.current!.card.key, 'b');
      expect(writes.single.key, 'a');
      expect(writes.single.state!.suspended, isTrue);
      expect(writes.single.state!.held, now);
      expect(session.undoable, 1);
      final undone = session.undo();
      expect(undone.single.state, due());
      expect(session.current!.card.key, 'a');
      expect(session.remaining, 2);
    });

    test('burying a new card writes a held, ungraded state', () {
      final session = start({}, ['a']);
      final state = session.buryCurrent().single.state!;
      expect(state.ungraded, isTrue);
      expect(state.buried, today);
      expect(state.suspended, isFalse);
      expect(session.isDone, isTrue);
      // Undo takes the card back to never having a state.
      expect(session.undo().single.state, isNull);
      expect(session.remainingNew, 1);
    });

    test('suspending an Again card takes its copy out of the queue', () {
      final session = start({'a': due(), 'b': due()}, ['a', 'b']);
      session.show();
      session.grade(Grade.again);
      session.grade(Grade.good);
      expect(session.current!.card.key, 'a');
      session.suspendCurrent();
      expect(session.isDone, isTrue);
      session.undo();
      expect(session.remaining, 1);
      expect(session.currentKind!.name, 'again');
    });

    test('a hold is no review in the summary', () {
      final session = start({'a': due(), 'b': due()}, ['a', 'b']);
      session.suspendCurrent();
      session.grade(Grade.good);
      expect(session.summary.reviewed, 1);
      expect(session.summary.graded, 1);
    });

    test('a grade that makes a leech suspends it and does not requeue', () {
      final session = start(
        {'a': due(lapses: ReviewState.leechLapses - 1)},
        ['a'],
        suspendLeeches: true,
      );
      final write = session.grade(Grade.again).single;
      expect(write.state!.leech, isTrue);
      expect(write.state!.suspended, isTrue);
      expect(session.isDone, isTrue);
      session.undo();
      expect(session.remaining, 1);
    });

    test('without the option a leech is marked and comes back as Again', () {
      final session = start(
        {'a': due(lapses: ReviewState.leechLapses - 1)},
        ['a'],
      );
      final write = session.grade(Grade.again).single;
      expect(write.state!.leech, isTrue);
      expect(write.state!.suspended, isFalse);
      expect(session.remaining, 1);
    });
  });
}
