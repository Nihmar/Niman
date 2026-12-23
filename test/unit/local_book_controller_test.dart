// The controller of a library book's page (#1524): the read and its races, the
// stars and the read state shown at once and written after, the failures, and
// the review that outlives the page.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/file_verdict.dart';
import 'package:niman/src/shelf/book/local_book.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/ui/shelf/book/local_book_controller.dart';

import '../fakes/fake_local_book_source.dart';

void main() {
  late ChangeNotifier changed;
  late FakeLocalBookSource source;
  late List<LocalBookController> made;
  late int failures;

  LocalBook sample({
    int? rating,
    DateTime? finished,
    ShelfReadState state = ShelfReadState.unread,
    double? progress,
    String review = '',
  }) => LocalBook(
    fakeShelfBook(),
    state: state,
    progress: progress,
    verdict: FileVerdict(rating: rating, finished: finished, review: review),
    companion: 'Annotations/Dune - Annotation.md',
  );

  LocalBookController make(
    FakeLocalBookSource from, {
    DateTime Function()? now,
  }) {
    final controller = LocalBookController(
      source: from,
      path: 'Books/Dune.epub',
      book: fakeShelfBook(title: 'Known'),
      changed: changed,
      onVerdictFailed: () => failures++,
      now: now ?? () => DateTime(2026, 12, 15, 17, 30),
    );
    made.add(controller);
    return controller;
  }

  setUp(() {
    changed = ChangeNotifier();
    made = [];
    failures = 0;
    source = FakeLocalBookSource(book: sample());
  });

  tearDown(() {
    for (final controller in made) {
      controller.dispose();
    }
    changed.dispose();
  });

  group('reading', () {
    test('shows the known book until the first read lands', () async {
      source.holdReads = true;
      final c = make(source);
      expect(c.isLoading, isTrue);
      expect(c.loaded, isNull);
      expect(c.book.name, 'Known');
      source.pendingReads.single.complete(sample(rating: 4));
      await pumpEventQueue();
      expect(c.isLoading, isFalse);
      expect(c.loaded, isNotNull);
      expect(c.book.name, 'Dune');
      expect(c.stars, 4);
    });

    test('a read that fails is failed, and a retry reads again', () async {
      source.readFails = StateError('no');
      final c = make(source);
      await pumpEventQueue();
      expect(c.hasFailed, isTrue);
      expect(c.isLoading, isFalse);
      source.readFails = null;
      c.retry();
      await pumpEventQueue();
      expect(c.hasFailed, isFalse);
      expect(c.loaded, isNotNull);
      expect(source.reads, 2);
    });

    test('a book the library has not is gone', () async {
      source.book = null;
      final c = make(source);
      await pumpEventQueue();
      expect(c.isGone, isTrue);
      expect(c.isLoading, isFalse);
    });

    test('a book that goes away after it was there is gone', () async {
      final c = make(source);
      await pumpEventQueue();
      expect(c.isGone, isFalse);
      source.book = null;
      changed.notifyListeners();
      await pumpEventQueue();
      expect(c.isGone, isTrue);
    });

    test('a signal reads again', () async {
      final c = make(source);
      await pumpEventQueue();
      source.book = sample(rating: 2);
      changed.notifyListeners();
      await pumpEventQueue();
      expect(c.stars, 2);
      expect(source.reads, 2);
    });

    test('signals during a read cause exactly one more', () async {
      source.holdReads = true;
      final c = make(source);
      changed
        ..notifyListeners()
        ..notifyListeners()
        ..notifyListeners();
      expect(source.pendingReads, hasLength(1));
      source.pendingReads[0].complete(sample(rating: 1));
      await pumpEventQueue();
      expect(source.pendingReads, hasLength(2));
      source.pendingReads[1].complete(sample(rating: 2));
      await pumpEventQueue();
      expect(source.reads, 2);
      expect(c.stars, 2);
    });

    test('a read does not start while another runs', () async {
      source.holdReads = true;
      make(source);
      changed.notifyListeners();
      await pumpEventQueue();
      expect(source.reads, 1);
    });

    test(
      'an answer from before a write never replaces what it wrote',
      () async {
        final c = make(source);
        await pumpEventQueue();
        source.holdReads = true;
        changed.notifyListeners();
        final stale = source.pendingReads.single;
        source.holdReads = false;
        unawaited(c.rate(5));
        await pumpEventQueue();
        await pumpEventQueue();
        expect(c.stars, 5);
        stale.complete(sample());
        await pumpEventQueue();
        expect(c.stars, 5);
      },
    );

    test('stops reading when disposed', () async {
      final c = make(source);
      await pumpEventQueue();
      c.dispose();
      made.remove(c);
      changed.notifyListeners();
      await pumpEventQueue();
      expect(source.reads, 1);
    });
  });

  group('stars', () {
    test('show at once, then are written, then read back', () async {
      final c = make(source);
      await pumpEventQueue();
      source.holdWrites = true;
      unawaited(c.rate(3));
      await pumpEventQueue();
      expect(c.stars, 3);
      expect(source.calls, ['read', 'rate:3']);
      source.pendingWrites.single.done.complete();
      await pumpEventQueue();
      expect(c.stars, 3);
      expect(source.reads, 2);
      expect(failures, 0);
    });

    test('null takes them away', () async {
      source.book = sample(rating: 4);
      final c = make(source);
      await pumpEventQueue();
      await c.rate(null);
      expect(c.stars, isNull);
      expect(source.calls, contains('rate:null'));
    });

    test(
      'a signal while a write is under way does not put them back',
      () async {
        source.book = sample(rating: 4);
        final c = make(source);
        await pumpEventQueue();
        source.holdWrites = true;
        unawaited(c.rate(2));
        await pumpEventQueue();
        changed.notifyListeners();
        await pumpEventQueue();
        expect(c.stars, 2);
        source.pendingWrites.single.done.complete();
        await pumpEventQueue();
        expect(c.stars, 2);
      },
    );

    test('are written in the order they were chosen', () async {
      final c = make(source);
      await pumpEventQueue();
      source.holdWrites = true;
      unawaited(c.rate(3));
      unawaited(c.rate(4));
      await pumpEventQueue();
      expect(c.stars, 4);
      expect(source.pendingWrites.map((w) => w.call), ['rate:3']);
      source.pendingWrites[0].done.complete();
      await pumpEventQueue();
      expect(source.pendingWrites.map((w) => w.call), ['rate:3', 'rate:4']);
      source.pendingWrites[1].done.complete();
      await pumpEventQueue();
      expect(c.stars, 4);
      expect(source.book!.verdict.rating, 4);
    });

    test('are written before the book is deleted, and none is taken until '
        'that ends', () async {
      final c = make(source);
      await pumpEventQueue();
      source.holdWrites = true;
      unawaited(c.rate(3));
      final asked = Completer<void>();
      final answer = Completer<bool>();
      final deleting = c.deleteWith(() {
        asked.complete();
        return answer.future;
      });
      await pumpEventQueue();
      expect(asked.isCompleted, isFalse);
      source.pendingWrites.single.done.complete();
      await asked.future;
      expect(source.book!.verdict.rating, 3);

      source.holdWrites = false;
      await c.rate(5);
      await c.markRead(read: true);
      expect(await c.deleteWith(() async => true), isFalse);
      expect(source.calls.where((call) => call != 'read'), ['rate:3']);

      answer.complete(false);
      expect(await deleting, isFalse);
      await c.rate(5);
      expect(source.book!.verdict.rating, 5);
    });

    test('a write that fails puts back what the note says', () async {
      source.book = sample(rating: 4);
      final c = make(source);
      await pumpEventQueue();
      source.writeFails = StateError('disk');
      await c.rate(1);
      await pumpEventQueue();
      expect(c.stars, 4);
      expect(failures, 1);
    });

    test('writes that fail together are reported once', () async {
      final c = make(source);
      await pumpEventQueue();
      source
        ..writeFails = StateError('disk')
        ..holdWrites = true;
      unawaited(c.rate(1));
      unawaited(c.rate(2));
      await pumpEventQueue();
      source.pendingWrites[0].done.complete();
      await pumpEventQueue();
      source.pendingWrites[1].done.complete();
      await pumpEventQueue();
      expect(failures, 1);
      expect(c.stars, isNull);
    });

    test('are left alone when the library does not annotate', () async {
      final off = FakeLocalBookSource(annotates: false, book: sample());
      final c = make(off);
      await pumpEventQueue();
      await c.rate(3);
      await c.markRead(read: true);
      expect(off.calls, ['read']);
      expect(c.stars, isNull);
    });

    test('wait for the first read', () async {
      source.holdReads = true;
      final c = make(source);
      await c.rate(3);
      expect(source.calls, ['read']);
    });
  });

  group('read state', () {
    test('shows read at once, with today as the day', () async {
      final c = make(source);
      await pumpEventQueue();
      source.holdWrites = true;
      unawaited(c.markRead(read: true));
      await pumpEventQueue();
      expect(c.isRead, isTrue);
      expect(c.state, ShelfReadState.read);
      expect(c.finished, DateTime(2026, 12, 15));
      expect(source.calls.last, 'markRead:true');
      source.pendingWrites.single.done.complete();
      await pumpEventQueue();
      expect(c.state, ShelfReadState.read);
    });

    test('unread goes back to reading when the book has a place', () async {
      source.book = sample(
        finished: DateTime(2026, 12, 2),
        state: ShelfReadState.read,
        progress: 0.4,
      );
      final c = make(source);
      await pumpEventQueue();
      source.holdWrites = true;
      unawaited(c.markRead(read: false));
      await pumpEventQueue();
      expect(c.isRead, isFalse);
      expect(c.state, ShelfReadState.reading);
    });

    test('unread is unread when the book has no place', () async {
      source.book = sample(
        finished: DateTime(2026, 12, 2),
        state: ShelfReadState.read,
      );
      final c = make(source);
      await pumpEventQueue();
      source.holdWrites = true;
      unawaited(c.markRead(read: false));
      await pumpEventQueue();
      expect(c.state, ShelfReadState.unread);
    });

    test('a write that fails puts back the day the note has', () async {
      source.book = sample(
        finished: DateTime(2026, 12, 2),
        state: ShelfReadState.read,
      );
      final c = make(source);
      await pumpEventQueue();
      source.writeFails = StateError('disk');
      await c.markRead(read: false);
      await pumpEventQueue();
      expect(c.isRead, isTrue);
      expect(c.finished, DateTime(2026, 12, 2));
      expect(failures, 1);
    });
  });

  group('review', () {
    test('is written through the source', () async {
      final c = make(source);
      await pumpEventQueue();
      await c.writeReview('Good');
      expect(source.reviews, ['Good']);
    });

    test('is still written after the controller is disposed', () async {
      final c = make(source);
      await pumpEventQueue();
      c.dispose();
      made.remove(c);
      await c.writeReview('Late');
      expect(source.reviews, ['Late']);
      expect(source.reads, 1);
    });

    test(
      'throws when it cannot be written, and the stars are untouched',
      () async {
        source.book = sample(rating: 3);
        final c = make(source);
        await pumpEventQueue();
        source.writeFails = StateError('disk');
        await expectLater(c.writeReview('x'), throwsStateError);
        expect(failures, 0);
        expect(c.stars, 3);
      },
    );
  });

  test('the controller knows the origin, the note and the marks', () async {
    source.book = LocalBook(
      fakeShelfBook(),
      catalogId: 'abc',
      companion: 'N.md',
    );
    final c = make(source);
    await pumpEventQueue();
    expect(c.catalogId, 'abc');
    expect(c.companion, 'N.md');
    expect(c.marks, isEmpty);
    expect(c.hasPlace, isFalse);
  });
}
