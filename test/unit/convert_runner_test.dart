// One run over several steps (#1548): one progress, a stop that keeps what is
// finished, a pause between two files, and the report with what to retry.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_runner.dart';
import 'package:niman/src/convert/convert_step.dart';

/// A step whose work the test finishes when it likes.
final class _Step implements ConvertStepApart {
  new(
    this.name, {
    this.units = 1,
    this.result = const ConvertStepResult(converted: 1),
    this.retried,
    this.reportTotal,
    this.reportPart,
    this.apart = false,
  });

  final String name;
  final ConvertStepResult result;
  final ConvertStep? retried;
  final int? reportTotal;
  final double? reportPart;
  final Completer<void> started = Completer<void>();
  final Completer<void> finish = Completer<void>();
  final List<String> calls = <String>[];
  bool stopped = false;

  @override
  final int units;

  @override
  final bool apart;

  @override
  List<String> get names => [name];

  @override
  Future<ConvertStepResult> run(ConvertStepHost host) async {
    started.complete();
    host.progress(0, reportTotal ?? units, name, part: reportPart);
    await finish.future;
    if (stopped) return ConvertStepResult.notRun(names, units);
    host.progress(units, units, name);
    return result;
  }

  @override
  void pause() => calls.add('pause');

  @override
  void resume() => calls.add('resume');

  @override
  Future<void> stop() async {
    stopped = true;
    calls.add('stop');
    if (!finish.isCompleted) finish.complete();
  }

  @override
  ConvertStep? retry(ConvertStepResult result) => retried;
}

void main() {
  test('runs the steps in order with one progress for all of them', () async {
    final a = _Step(
      'a',
      units: 2,
      result: const ConvertStepResult(converted: 2),
    );
    final b = _Step('b');
    final runner = ConvertRunner([a, b]);
    final seen = <String>[];
    runner.progress.addListener(() {
      final value = runner.progress.value;
      seen.add('${value.done}/${value.total} ${value.current}');
    });
    expect(runner.progress.value.total, 3);
    final report = runner.run();
    await a.started.future;
    expect(b.started.isCompleted, isFalse);
    a.finish.complete();
    await b.started.future;
    b.finish.complete();
    final result = await report;
    expect(seen, ['0/3 a', '2/3 a', '2/3 b', '3/3 b']);
    expect(result.converted, 3);
    expect(result.end, ConvertRunEnd.finished);
    runner.progress.dispose();
  });

  test('a step that knows more files than guessed grows the total', () async {
    final a = _Step('a', reportTotal: 5);
    final b = _Step('b');
    final runner = ConvertRunner([a, b]);
    final report = runner.run();
    await a.started.future;
    expect(runner.progress.value.total, 6);
    a.finish.complete();
    await b.started.future;
    b.finish.complete();
    await report;
  });

  group('the bar', () {
    test('says nothing where one file has nothing to say', () async {
      final a = _Step('a');
      final runner = ConvertRunner([a]);
      final report = runner.run();
      await a.started.future;
      expect(runner.progress.value.fraction, isNull);
      expect(runner.progress.value.several, isFalse);
      a.finish.complete();
      await report;
    });

    test('follows the part of the one file in hand', () async {
      final a = _Step('a', reportPart: 0.25);
      final runner = ConvertRunner([a]);
      final report = runner.run();
      await a.started.future;
      expect(runner.progress.value.fraction, 0.25);
      a.finish.complete();
      await report;
    });

    test('folds the part of a file into the files done', () async {
      final a = _Step('a', units: 4, reportPart: 0.5);
      final runner = ConvertRunner([a]);
      final report = runner.run();
      await a.started.future;
      expect(runner.progress.value.several, isTrue);
      expect(runner.progress.value.fraction, 0.125);
      a.finish.complete();
      await report;
    });
  });

  test(
    'a zip of forty notes counts for forty, so the bar never goes back',
    () async {
      final zip = _Step('zip', reportTotal: 41);
      final next = _Step('next');
      final runner = ConvertRunner([zip, next]);
      final report = runner.run();
      await zip.started.future;
      expect(runner.progress.value.total, 42);
      zip.finish.complete();
      await next.started.future;
      // The one file the zip made, which knew of forty-one entries.
      expect(runner.progress.value.done, 41);
      expect(runner.progress.value.total, 42);
      next.finish.complete();
      await report;
    },
  );

  group('a stop', () {
    test('stops the step in hand and starts none after it', () async {
      final a = _Step('a');
      final b = _Step('b', units: 4);
      final c = _Step('c');
      final runner = ConvertRunner([a, b, c]);
      final report = runner.run();
      await a.started.future;
      a.finish.complete();
      await b.started.future;
      await runner.stop();
      final result = await report;
      expect(b.calls, ['stop']);
      expect(c.started.isCompleted, isFalse);
      expect(result.converted, 1);
      expect(result.end, ConvertRunEnd.stopped);
      expect(result.notReachedCount, 5);
      expect(result.notReached, ['b', 'c']);
      expect(runner.progress.value.stopping, isTrue);
    });

    test('before the first file keeps nothing and says all', () async {
      final a = _Step('a');
      final runner = ConvertRunner([a]);
      await runner.stop();
      final result = await runner.run();
      expect(a.started.isCompleted, isFalse);
      expect(result.converted, 0);
      expect(result.notReachedCount, 1);
    });

    test('frees a run that is held', () async {
      final a = _Step('a');
      final b = _Step('b');
      final runner = ConvertRunner([a, b]);
      final report = runner.run();
      await a.started.future;
      runner.pause();
      a.finish.complete();
      await pumpEventQueue();
      expect(b.started.isCompleted, isFalse);
      await runner.stop();
      final result = await report;
      expect(b.started.isCompleted, isFalse);
      expect(result.end, ConvertRunEnd.stopped);
      expect(result.notReached, ['b']);
    });
  });

  group('steps that may go on together', () {
    List<_Step> steps(int count) => [
      for (var i = 0; i < count; i++) _Step('$i', apart: true, reportPart: 0.5),
    ];

    test('are as many at once as asked, and add up in the bar', () async {
      final all = steps(3);
      final runner = ConvertRunner(all, concurrency: 2);
      final report = runner.run();
      await all[0].started.future;
      await all[1].started.future;
      await pumpEventQueue();
      expect(all[2].started.isCompleted, isFalse);
      final value = runner.progress.value;
      expect((value.done, value.total, value.current), (0, 3, '0'));
      expect(value.fraction, closeTo(1 / 3, 1e-9));

      // The second is over first: the report keeps the order all the same.
      all[1].finish.complete();
      await all[2].started.future;
      expect(runner.progress.value.done, 1);
      all[2].finish.complete();
      all[0].finish.complete();
      final result = await report;
      expect(result.converted, 3);
      expect(result.outcomes.map((outcome) => outcome.step), all);
      expect(runner.progress.value.done, 3);
    });

    test('wait for one that runs alone, and it for them', () async {
      final first = _Step('first', apart: true);
      final alone = _Step('alone');
      final last = _Step('last', apart: true);
      final runner = ConvertRunner([first, alone, last], concurrency: 4);
      final report = runner.run();
      await first.started.future;
      await pumpEventQueue();
      expect(alone.started.isCompleted, isFalse);
      first.finish.complete();
      await alone.started.future;
      await pumpEventQueue();
      expect(last.started.isCompleted, isFalse);
      alone.finish.complete();
      await last.started.future;
      last.finish.complete();
      expect((await report).converted, 3);
    });

    test('are all paused, let go on and stopped', () async {
      final all = steps(4);
      final runner = ConvertRunner(all, concurrency: 2);
      final report = runner.run();
      await all[1].started.future;
      runner
        ..pause()
        ..resume();
      await runner.stop();
      final result = await report;
      expect(all[0].calls, ['pause', 'resume', 'stop']);
      expect(all[1].calls, ['pause', 'resume', 'stop']);
      expect(all[2].started.isCompleted, isFalse);
      expect(result.end, ConvertRunEnd.stopped);
      expect(result.notReached, ['0', '1', '2', '3']);
    });
  });

  test('stop and pause once the run is over touch nothing', () async {
    final a = _Step('a');
    final runner = ConvertRunner([a]);
    final report = runner.run();
    await a.started.future;
    a.finish.complete();
    await report;
    // The card is still closing: its notifier is gone.
    runner.progress.dispose();
    await runner.stop();
    runner
      ..pause()
      ..resume();
    expect(a.calls, isEmpty);
  });

  group('a pause', () {
    test('is told to the step in hand, and holds the next one', () async {
      final a = _Step('a');
      final b = _Step('b');
      final runner = ConvertRunner([a, b]);
      final report = runner.run();
      await a.started.future;
      runner.pause();
      expect(runner.progress.value.paused, isTrue);
      expect(a.calls, ['pause']);
      a.finish.complete();
      await pumpEventQueue();
      // The file in hand was finished; the next does not start.
      expect(b.started.isCompleted, isFalse);
      runner.resume();
      await b.started.future;
      // `a` was over when the run went on, and `b` never was held.
      expect(a.calls, ['pause']);
      expect(b.calls, isEmpty);
      expect(runner.progress.value.paused, isFalse);
      b.finish.complete();
      expect((await report).converted, 2);
    });

    test('lifted while the step is at work is told to it', () async {
      final a = _Step('a');
      final runner = ConvertRunner([a]);
      final report = runner.run();
      await a.started.future;
      runner
        ..pause()
        ..resume();
      expect(a.calls, ['pause', 'resume']);
      expect(runner.progress.value.paused, isFalse);
      a.finish.complete();
      await report;
    });

    test('before a step starts is told to it as it starts', () async {
      final a = _Step('a');
      final runner = ConvertRunner([a])..pause();
      final report = runner.run();
      await pumpEventQueue();
      expect(a.started.isCompleted, isFalse);
      runner.resume();
      await a.started.future;
      a.finish.complete();
      await report;
    });
  });

  group('a step that ends the run', () {
    test('a full disk leaves the steps after it unstarted', () async {
      final a = _Step(
        'a',
        result: const ConvertStepResult(
          converted: 1,
          failures: [ConvertFailure('n', ConvertReason.other)],
          end: ConvertRunEnd.diskFull,
        ),
      );
      final b = _Step('b');
      final runner = ConvertRunner([a, b]);
      final report = runner.run();
      await a.started.future;
      a.finish.complete();
      final result = await report;
      expect(b.started.isCompleted, isFalse);
      expect(result.end, ConvertRunEnd.diskFull);
      expect(result.notReached, ['b']);
      expect(result.failures, hasLength(1));
    });

    test('a step that throws fails alone, the run goes on', () async {
      final a = _Throws();
      final b = _Step('b');
      final runner = ConvertRunner([a, b]);
      final report = runner.run();
      await b.started.future;
      b.finish.complete();
      final result = await report;
      expect(result.failures.single.name, 'boom');
      expect(result.failures.single.reason, ConvertReason.other);
      expect(result.converted, 1);
    });
  });

  group('the report', () {
    test('a plain success is one file, said short', () async {
      final a = _Step(
        'a',
        result: const ConvertStepResult(
          converted: 1,
          landings: [ConvertLanding('/x/a.pdf')],
        ),
      );
      final runner = ConvertRunner([a]);
      final report = runner.run();
      await a.started.future;
      a.finish.complete();
      final result = await report;
      expect(result.isPlainSuccess, isTrue);
      expect(result.isSilent, isFalse);
      expect(result.retries, isEmpty);
    });

    test('several files made in one place are a report, not a message', () {
      final report = ConvertReport([
        (
          step: _Step('a'),
          result: const ConvertStepResult(
            converted: 2,
            landings: [ConvertLanding('/out', isFolder: true)],
          ),
        ),
      ]);
      expect(report.isPlainSuccess, isFalse);
      expect(report.isSilent, isFalse);
    });

    test('a stop before anything was made is silent', () {
      final report = ConvertReport([
        (step: _Step('a'), result: const ConvertStepResult.notRun(['a'], 1)),
      ]);
      expect(report.isSilent, isTrue);
      expect(report.retries, hasLength(0));
    });

    test('a stop with something made is a report', () {
      final report = ConvertReport([
        (step: _Step('a'), result: const ConvertStepResult(converted: 1)),
        (step: _Step('b'), result: const ConvertStepResult.notRun(['b'], 1)),
      ]);
      expect(report.isSilent, isFalse);
    });

    test('nothing made, failed or stopped is silent', () async {
      final a = _Step('a', result: const ConvertStepResult());
      final runner = ConvertRunner([a]);
      final report = runner.run();
      await a.started.future;
      a.finish.complete();
      expect((await report).isSilent, isTrue);
    });

    test('retries only the steps that did less than asked', () async {
      final again = _Step('again');
      final a = _Step('a');
      final b = _Step(
        'b',
        result: const ConvertStepResult(
          failures: [ConvertFailure('b', ConvertReason.file)],
        ),
        retried: again,
      );
      final runner = ConvertRunner([a, b]);
      final report = runner.run();
      await a.started.future;
      a.finish.complete();
      await b.started.future;
      b.finish.complete();
      final result = await report;
      expect(result.isPlainSuccess, isFalse);
      expect(result.retries, [again]);
    });

    test('lists each place once', () {
      final report = ConvertReport([
        (
          step: _Step('a'),
          result: const ConvertStepResult(
            converted: 1,
            landings: [ConvertLanding('/out', isFolder: true)],
          ),
        ),
        (
          step: _Step('b'),
          result: const ConvertStepResult(
            converted: 1,
            landings: [ConvertLanding('/out', isFolder: true)],
          ),
        ),
      ]);
      expect(report.landings, hasLength(1));
      expect(report.converted, 2);
    });
  });
}

final class _Throws implements ConvertStep {
  new();

  @override
  int get units => 1;

  @override
  List<String> get names => ['boom'];

  @override
  Future<ConvertStepResult> run(ConvertStepHost host) async =>
      throw StateError('bang');

  @override
  void pause() {}

  @override
  void resume() {}

  @override
  Future<void> stop() async {}

  @override
  ConvertStep? retry(ConvertStepResult result) => null;
}
