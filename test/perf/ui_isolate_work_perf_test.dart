// What the screens still do on the UI isolate, on files larger than anybody
// is expected to have: a list of ten thousand items, a `done.txt` of twenty
// thousand tasks. Work that is on the UI isolate is a frame that waits for it,
// so each case is held to a part of one (the second performance audit,
// docs/records/performance-audit.md).
//
// Every run prints the median of its rounds and asserts a backstop twenty
// times the bar, which only an algorithm gone wrong reaches; the bar itself is
// asserted by a run that asks for it: `NIMAN_PERF=1 flutter test
// test/perf/ui_isolate_work_perf_test.dart`.
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/kinds/audio_chat.dart';
import 'package:niman/src/ui/kinds/list_parser.dart';

final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

/// Runs [work] a few times and holds the median to [barMs].
void _held(String what, int barMs, void Function() work) {
  final rounds = <int>[];
  for (var round = 0; round < 9; round++) {
    final clock = Stopwatch()..start();
    work();
    rounds.add(clock.elapsedMicroseconds);
  }
  rounds.sort();
  final median = rounds[rounds.length ~/ 2] / 1000;
  final held = _referenceHost ? barMs : barMs * 20;
  print('$what: $median ms (held to $held)');
  expect(median, lessThan(held), reason: what);
}

void main() {
  test('a list of ten thousand items is read at every tap on a box', () {
    final list = StringBuffer();
    for (var i = 0; i < 10000; i++) {
      list.write('${'  ' * (i % 3)}- [ ] item number $i to buy\n');
    }
    final text = list.toString();
    expect(parseListItems(text), hasLength(10000));
    _held('list of 10,000 items', 30, () => parseListItems(text));
  });

  test('a note of two thousand recordings is read at every message', () {
    final chat = StringBuffer();
    for (var i = 0; i < 2000; i++) {
      chat.write('![[attachments/recording $i.m4a]]\n\nWhat was said in $i.\n\n');
    }
    final text = chat.toString();
    expect(parseAudioChat(text), hasLength(4000));
    _held('chat of 2,000 recordings', 40, () => parseAudioChat(text));
  });
}
