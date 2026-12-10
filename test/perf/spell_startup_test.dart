// What the spell checker costs the frame that opens a note (#453).
//
// The cost is the dictionary, and all of it is inside `Hunspell_create`:
// measured on the reference host (Linux, libhunspell 1.7, a 540 KB `en_US`
// under `~/.local/share/dictionaries`, 2026-09-28) the load is ~16 ms,
// against ~0.4 ms for the ask that used to pay it, and ~0.03 ms a line for
// the words themselves, whatever their count. The frame that first asked a
// note for its ranges used to be the frame that parsed the dictionary: the
// state now starts the load on an isolate of its own where the library
// opens, and an ask that arrives first is answered "nothing yet" and asked
// again when the load notifies (#453).
//
// Same shape as the other benchmarks in this repository: the numbers are
// printed, a **backstop** is asserted on any host, and the design's ceiling
// is asserted only by a run that asks for it —
// `NIMAN_PERF=1 flutter test test/perf/spell_startup_test.dart`.
//
// The every-run bar for an ask is half the *load*, so it reads the same on
// any runner and fails on the shape this fixes: an ask that carries the load
// reads at least the load. The first case also checks that shape with nothing
// timed: the engine is not there yet when its ask returns. The ask is timed
// with its code already compiled ([_compileAsk]): `flutter test` runs on the
// JIT, and a first call times the compiler, which the release build does not
// have (#1444).
// ignore_for_file: avoid_print
import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/spellcheck/hunspell_spell_checker.dart';
import 'package:niman/src/spellcheck/personal_dictionary.dart';
import 'package:niman/src/spellcheck/spell_checker.dart';

/// Whether this run is the one that holds the design's ceilings.
final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

/// Whether the host has hunspell and a dictionary at all: without them there
/// is no load to measure.
final bool _hasHunspell = () {
  final checker = HunspellSpellChecker.open();
  if (checker == null) return false;
  checker.dispose();
  return true;
}();

/// How many lines of a screen the checker is asked about, worst case: a
/// desktop window of a dense note.
const int _screen = 60;

/// How long this machine's dictionary costs to load, as `Hunspell_create`
/// charges it: the bar every assertion here is a fraction of.
final double _loadMs = _best(3, () => HunspellSpellChecker.open()?.dispose());

/// The best of [runs] timings of [body], in milliseconds.
double _best(int runs, void Function() body) {
  var best = double.infinity;
  for (var run = 0; run < runs; run++) {
    final clock = Stopwatch()..start();
    body();
    clock.stop();
    final ms = clock.elapsedMicroseconds / 1000;
    if (ms < best) best = ms;
  }
  return best;
}

/// A note's line, [index] included so no verdict is a cache hit: prose with
/// one typo, a piece of code and a link, as a real note has.
String _line(int index) =>
    'Line $index has a wrold in it, and `code($index)` is not prose.';

/// The every-run bar for an ask, in milliseconds: half the load.
///
/// The shape it fails is an ask that opens the engine itself, and that costs
/// a whole `Hunspell_create` — at least [_loadMs], the best of three. Half of
/// it is a factor of two away from that and from the ask, whatever the
/// runner, since both sides are the same runner's load.
double get _askBackstop => _loadMs / 2;

/// One timing of the editor's ask about a note's first line, nothing to
/// skip, with the answer it got.
({double ms, List<TextRange> ranges}) _timeAsk(EditorSpellCheck check) {
  final clock = Stopwatch()..start();
  final ranges = check.rangesFor(0, _line(0), skip: const <TextRange>[]);
  clock.stop();
  return (ms: clock.elapsedMicroseconds / 1000, ranges: ranges);
}

/// Has the JIT compile [_timeAsk] and the ask under it, on a state whose load
/// never lands (#1444).
///
/// The first call of the ask's code compiles it: on a busy shared runner
/// that read 11.5 ms, against 0.4 ms for a later ask that did more work. It
/// is a fixed cost, not a share of the load, and the app — compiled ahead of
/// time — never pays it. An ask that did the load would still pay the load
/// here: this state's load never ran, so there is no engine to reuse.
void _compileAsk() {
  final pending = EditorSpellCheck(
    loadCheckers: (_) => Completer<List<SpellChecker>>().future,
  );
  _timeAsk(pending);
  pending.dispose();
}

/// How long [check] took to have an engine, waiting on the state rather than
/// on any mechanism: what the app pays for the load, off the frame, noticed
/// only through the notification that follows it.
Future<double> _landed(EditorSpellCheck check) async {
  final clock = Stopwatch()..start();
  for (var round = 0; round < 500 && !check.available; round++) {
    await Future<void>.delayed(const Duration(milliseconds: 2));
  }
  clock.stop();
  return clock.elapsedMicroseconds / 1000;
}

void main() {
  test(
    'the dictionary load, and the frame that first asks for ranges',
    () async {
      // The load itself: what `Hunspell_create` costs over this machine's
      // dictionary, and what the frame used to pay at once.
      final load = _loadMs;

      // The frame the editor first draws a note on: it asks about its first
      // visible line, and must not be the frame that loads. The state's first
      // ask, timed once: the one a load done on the frame would land in.
      _compileAsk();
      final check = EditorSpellCheck();
      addTearDown(check.dispose);
      final ask = _timeAsk(check);
      // Nothing timed: the ask came back before the engine was there, with
      // nothing to underline. An ask that loaded would have the engine now.
      final loadedByAsk = check.available;
      final landed = await _landed(check);

      // The backstop is half the load. The ceiling is the design's — an ask
      // is a field read while the load is in flight.
      final bar = _referenceHost ? 1.0 : _askBackstop;
      print(
        'dictionary: ${load.toStringAsFixed(1)} ms to load, landed '
        '${landed.toStringAsFixed(1)} ms off the frame | first ask: '
        '${ask.ms.toStringAsFixed(3)} ms (held to ${bar.toStringAsFixed(3)} '
        'ms)',
      );
      expect(loadedByAsk, isFalse, reason: 'the ask did not load the engine');
      expect(ask.ranges, isEmpty);
      expect(ask.ms, lessThan(bar));
      // And the load did land, with the typo marked: the ask above is cheap
      // because it waits for this, not because the checker gave up (#453).
      expect(check.available, isTrue);
      expect(_timeAsk(check).ranges, hasLength(1));
    },
    skip: _hasHunspell ? null : 'hunspell or a dictionary is not installed',
  );

  test('a screen of lines, once the dictionary is loaded', () async {
    final check = EditorSpellCheck();
    addTearDown(check.dispose);
    await _landed(check);
    expect(
      check.available,
      isTrue,
      reason: 'the load landed: this measures the checker, not its absence',
    );

    final clock = Stopwatch()..start();
    var found = 0;
    for (var line = 0; line < _screen; line++) {
      found += check
          .rangesFor(line, _line(line), skip: const <TextRange>[])
          .length;
    }
    clock.stop();
    final ms = clock.elapsedMicroseconds / 1000;

    // One typo a line, every one of them found: the number measures a pass
    // that did its work. A line's words are 0.07 ms here against the 16 ms
    // frame, because the pass is bounded by what is visible — the editor
    // asks the lines it lays out and nothing else.
    const ceiling = 12.0;
    const backstop = 90.0;
    final bar = _referenceHost ? ceiling : backstop;
    print(
      'a screen of $_screen lines: ${ms.toStringAsFixed(2)} ms '
      '(${(ms / _screen).toStringAsFixed(3)} ms a line, $found typos) '
      '(held to $bar ms)',
    );
    expect(found, _screen);
    expect(ms, lessThan(bar));
  }, skip: _hasHunspell ? null : 'hunspell or a dictionary is not installed');

  test(
    'a library opening its personal words does not load the engine again',
    () async {
      // A library opens its personal dictionary after the state exists (#60).
      // It used to drop the engines and load another dictionary on the next
      // ask — a stall of the same size, at the same kind of moment (#453).
      final dir = Directory.systemTemp.createTempSync('niman-spell-perf');
      addTearDown(() => dir.deleteSync(recursive: true));
      final words = await PersonalDictionary.open(dir.path);
      final check = EditorSpellCheck();
      addTearDown(check.dispose);
      await _landed(check);
      // The engine's path compiled before it is timed, as the first case's
      // is (#1444): run alone, this ask would be its first call.
      _timeAsk(check);

      final clock = Stopwatch()..start();
      check.setPersonalDictionary(words);
      clock.stop();
      final swap = clock.elapsedMicroseconds / 1000;
      // The ask right after the library opened its words: the one that used
      // to be answered by loading the dictionary again. The swap forgot every
      // verdict, so its words are asked of the engine.
      final ask = _timeAsk(check);

      final bar = _referenceHost ? 1.0 : _askBackstop;
      print(
        'a personal dictionary attached: ${swap.toStringAsFixed(3)} ms, the '
        'ask after it: ${ask.ms.toStringAsFixed(3)} ms (held to '
        '${bar.toStringAsFixed(3)} ms)',
      );
      expect(check.available, isTrue, reason: 'the engine stood');
      expect(ask.ranges, hasLength(1));
      expect(ask.ms, lessThan(bar));
    },
    skip: _hasHunspell ? null : 'hunspell or a dictionary is not installed',
  );
}
