// Which page a comic read online fetches next (#1526): a few at a time, the
// page being read first, what the reader left behind not fetched. Nothing
// waits for a time: a job runs until the test lets it end.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/pages/page_fetcher.dart';

/// A job on a page that ends when [end] is called, and says when it began.
final class _Held {
  new(this.page);

  final int page;
  final Completer<int> _end = Completer<int>();
  bool begun = false;

  Future<int> job() {
    begun = true;
    return _end.future;
  }

  void end() => _end.complete(page);
}

void main() {
  late PageFetcher fetcher;
  late List<_Held> held;

  setUp(() {
    fetcher = PageFetcher(concurrency: 2);
    held = [];
  });

  /// Asks for [page]; the job holds until it is ended.
  Future<int> ask(int page) {
    final entry = _Held(page);
    held.add(entry);
    return fetcher.run(page, entry.job);
  }

  _Held of(int page) => held.firstWhere((h) => h.page == page);

  List<int> begun() => [
    for (final h in held)
      if (h.begun) h.page,
  ];

  test('runs no more at once than it is told to', () async {
    final done = [for (var i = 0; i < 5; i++) ask(i)];
    expect(fetcher.running, 2);
    expect(fetcher.waiting, 3);
    of(begun().first).end();
    await done.first;
    expect(fetcher.running, 2);
    expect(fetcher.waiting, 2);
  });

  test('with no focus the page asked for last goes first', () async {
    // Two to fill the connections, then three waiting.
    unawaited(ask(0));
    unawaited(ask(1));
    unawaited(ask(2));
    unawaited(ask(3));
    unawaited(ask(4));
    expect(begun(), [0, 1]);
    of(0).end();
    await pumpEventQueue();
    expect(begun(), [0, 1, 4]);
  });

  test(
    'the page being read goes first, the nearest the first of them',
    () async {
      unawaited(ask(0));
      unawaited(ask(1));
      for (final page in [4, 7, 5, 9]) {
        unawaited(ask(page));
      }
      fetcher.focus(5, 6);
      of(0).end();
      await pumpEventQueue();
      expect(begun().last, 5);
      of(1).end();
      await pumpEventQueue();
      // Nothing is left on the pages in view: the newest asked for.
      expect(begun().last, 9);
    },
  );

  test('what was asked for and is now far from the reader waits', () async {
    unawaited(ask(0));
    unawaited(ask(1));
    for (final page in [2, 3, 4]) {
      unawaited(ask(page));
    }
    expect(fetcher.waiting, 3);
    // A jump to page 200: nothing waiting is near it.
    fetcher.focus(200, 200);
    expect(fetcher.waiting, 0);
    expect(fetcher.parked, 3);
    // What began is left to end, and the connections stay free.
    of(0).end();
    of(1).end();
    await pumpEventQueue();
    expect(begun(), [0, 1]);
    expect(fetcher.running, 0);
  });

  test('a page asked for after the jump is fetched, near or not', () async {
    fetcher.focus(200, 200);
    final far = ask(3);
    expect(begun(), [3]);
    of(3).end();
    expect(await far, 3);
  });

  test('a parked page is not given up: it goes back when the reader '
      'comes near it', () async {
    unawaited(ask(0));
    unawaited(ask(1));
    final waiting = ask(30);
    fetcher.focus(200, 200);
    expect(fetcher.parked, 1);
    fetcher.focus(28, 29);
    expect(fetcher.parked, 0);
    expect(fetcher.waiting, 1);
    of(0).end();
    await pumpEventQueue();
    expect(begun().last, 30);
    of(30).end();
    expect(await waiting, 30);
  });

  test('a job that throws leaves its connection free', () async {
    final boom = fetcher.run<int>(0, () async => throw const FormatException());
    final next = ask(1);
    await expectLater(boom, throwsA(isA<FormatException>()));
    of(1).end();
    expect(await next, 1);
    expect(fetcher.running, 0);
  });

  test('closing fails what waits, and asks after it', () async {
    unawaited(ask(0));
    unawaited(ask(1));
    final waiting = ask(2);
    fetcher.focus(200, 200);
    final parked = ask(3);
    fetcher
      ..focus(300, 300)
      ..close();
    await expectLater(waiting, throwsA(isA<StateError>()));
    await expectLater(parked, throwsA(isA<StateError>()));
    await expectLater(ask(9), throwsA(isA<StateError>()));
  });
}
