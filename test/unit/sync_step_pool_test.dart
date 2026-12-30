import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/sync/sync_step_pool.dart';
import 'package:niman/src/sync/sync_walk.dart';

/// A step of a test run: a name, whether it may overlap, and the key of
/// what it works on.
typedef _Step = ({String name, bool parallel, String key});

_Step _parallel(String name, {String? key}) =>
    (name: name, parallel: true, key: key ?? name);

_Step _barrier(String name) => (name: name, parallel: false, key: name);

SyncStepPool<_Step> _pool(
  int concurrency, {
  Object Function(_Step step)? laneOf,
  void Function(Object error)? onFatal,
}) => SyncStepPool<_Step>(
  concurrency: concurrency,
  isParallel: (s) => s.parallel,
  keyOf: (s) => s.key,
  laneOf: laneOf,
  onFatal: onFatal,
);

const _tick = Duration(milliseconds: 20);

void main() {
  test('at most the pool width are in flight, and it fills up', () async {
    final pool = _pool(4);
    var active = 0;
    var peak = 0;

    await pool.run([for (var i = 0; i < 12; i++) _parallel('t$i')], (s) async {
      active++;
      if (active > peak) peak = active;
      await Future<void>.delayed(_tick);
      active--;
    });

    expect(peak, 4);
    expect(pool.peak, 4);
    expect(active, 0);
  });

  test('a pool of one runs the steps in plan order', () async {
    final pool = _pool(1);
    final started = <String>[];
    final finished = <String>[];

    await pool.run(
      [_parallel('a'), _barrier('b'), _parallel('c'), _parallel('d')],
      (s) async {
        started.add(s.name);
        await Future<void>.delayed(_tick);
        finished.add(s.name);
      },
    );

    expect(started, ['a', 'b', 'c', 'd']);
    expect(finished, ['a', 'b', 'c', 'd']);
  });

  test('a barrier waits for what is in flight and runs alone', () async {
    final pool = _pool(4);
    final events = <String>[];

    await pool.run(
      [
        _parallel('u1'),
        _parallel('u2'),
        _parallel('u3'),
        _barrier('delete'),
        _parallel('u4'),
        _parallel('u5'),
      ],
      (s) async {
        events.add('start ${s.name}');
        await Future<void>.delayed(s.name == 'u2' ? _tick * 3 : _tick);
        events.add('end ${s.name}');
      },
    );

    final delete = events.indexOf('start delete');
    expect(
      events.sublist(0, delete),
      containsAll(['end u1', 'end u2', 'end u3']),
      reason: '$events',
    );
    expect(events[delete + 1], 'end delete', reason: 'it runs alone');
    expect(
      events.sublist(delete + 2).first,
      startsWith('start u'),
      reason: 'nothing after it started before it ended',
    );
  });

  test('two steps on one key never overlap', () async {
    final pool = _pool(4);
    var onShared = 0;
    var overlapped = false;

    await pool.run(
      [
        _parallel('x1', key: 'shared'),
        _parallel('x2', key: 'shared'),
        _parallel('y'),
      ],
      (s) async {
        if (s.key == 'shared') {
          onShared++;
          if (onShared > 1) overlapped = true;
        }
        await Future<void>.delayed(_tick);
        if (s.key == 'shared') onShared--;
      },
    );

    expect(overlapped, isFalse);
  });

  test('steps of two lanes never overlap, those of one do', () async {
    final pool = _pool(4, laneOf: (s) => s.name[0]);
    final gates = {
      for (final name in ['a1', 'a2', 'b1', 'b2']) name: Completer<void>(),
    };
    final started = <String>[];

    final run = pool.run([for (final name in gates.keys) _parallel(name)], (s) {
      started.add(s.name);
      return gates[s.name]!.future;
    });

    await pumpEventQueue();
    expect(started, ['a1', 'a2']);
    gates['a2']!.complete();
    await pumpEventQueue();
    expect(started, ['a1', 'a2'], reason: 'a1 is still at work');
    gates['a1']!.complete();
    await pumpEventQueue();
    expect(started, ['a1', 'a2', 'b1', 'b2']);
    gates['b1']!.complete();
    gates['b2']!.complete();
    await run;
  });

  test('a fatal step stops the starts, is reported once and winds the '
      'others up before it is thrown', () async {
    final heard = <Object>[];
    final pool = _pool(4, onFatal: heard.add);
    final started = <String>[];
    final finished = <String>[];

    final run = pool.run([for (var i = 0; i < 10; i++) _parallel('t$i')], (
      s,
    ) async {
      started.add(s.name);
      if (s.name == 't1') {
        await Future<void>.delayed(_tick);
        throw const FormatException('first');
      }
      if (s.name == 't2') {
        await Future<void>.delayed(_tick * 2);
        throw StateError('second');
      }
      await Future<void>.delayed(_tick * 4);
      finished.add(s.name);
    });

    await expectLater(run, throwsA(isA<FormatException>()));
    expect(heard, hasLength(1));
    expect(heard.single, isA<FormatException>());
    expect(started, hasLength(4), reason: 'only the first four ever started');
    expect(
      finished,
      unorderedEquals(['t0', 't3']),
      reason: 'the others were waited for, not abandoned',
    );
    expect(pool.aborted, isTrue);
  });

  test('a fatal barrier stops what follows', () async {
    final pool = _pool(2);
    final started = <String>[];

    final run = pool.run([_parallel('a'), _barrier('b'), _parallel('c')], (
      s,
    ) async {
      started.add(s.name);
      if (s.name == 'b') throw StateError('b');
    });

    await expectLater(run, throwsStateError);
    expect(started, ['a', 'b']);
  });

  test('a run that fails nowhere throws nothing and is not aborted', () async {
    final pool = _pool(3);

    await pool.run([_parallel('a'), _barrier('b')], (s) async {});

    expect(pool.aborted, isFalse);
  });

  group('a walk', () {
    test('overlaps up to its limit and reaches everything', () async {
      const under = {
        '': ['a', 'b', 'c', 'd', 'e'],
        'a': ['a/1', 'a/2'],
        'a/2': ['a/2/x'],
      };
      final waiting = <String, Completer<void>>{};
      final visited = <String>{};
      var peak = 0;
      final walk = walkOverlapping([''], (step) async {
        final gate = waiting[step] = Completer<void>();
        if (waiting.length > peak) peak = waiting.length;
        await gate.future;
        waiting.remove(step);
        expect(visited.add(step), isTrue, reason: '$step twice');
        return under[step] ?? const [];
      }, limit: 3);
      while (visited.length < 9) {
        await pumpEventQueue();
        expect(waiting, isNotEmpty);
        waiting.values.last.complete();
        await pumpEventQueue();
      }
      await walk;
      expect(peak, 3);
      expect(visited, {'', 'a', 'b', 'c', 'd', 'e', 'a/1', 'a/2', 'a/2/x'});
    });

    test(
      'that fails starts nothing more, and waits for what is going',
      () async {
        final slow = Completer<void>();
        final started = <int>[];
        Object? error;
        final walk = walkOverlapping([3, 2, 1], (step) async {
          started.add(step);
          if (step == 1) throw StateError('no answer');
          await slow.future;
          return [4];
        }, limit: 2).catchError((Object e) => error = e);
        await pumpEventQueue();
        expect(error, isNull, reason: 'one is still going');
        slow.complete();
        await walk;
        expect(error, isA<StateError>());
        expect(started, [1, 2]);
      },
    );
  });
}
