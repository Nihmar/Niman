// Opening a hit at the forms of the words its note holds (#1508): the forms
// come from the row's read when it is there or lands in a short while, and an
// open that is still waiting gives way to a later one.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/search_passage_reads.dart';

import '../fakes/fake_search_source.dart';

SearchHit _hit(String path) =>
    SearchHit(noteId: 1, path: path, title: path, snippet: '');

const PassageSet _forms = PassageSet(
  passages: ['le <mark>case</mark>'],
  count: 1,
  atLeast: false,
  forms: ['case', 'Casa'],
);

void main() {
  late FakeSearchSource source;
  late SearchPassageReads reads;
  late List<SearchHit> hits;
  final opened = <String>[];
  const short = Duration(milliseconds: 60);

  void open(List<String> terms, String? place) =>
      opened.add([...terms, ?place].join(','));

  setUp(() {
    source = FakeSearchSource();
    hits = [_hit('a.md'), _hit('b.md')];
    reads = SearchPassageReads(source: () => source)
      ..landed([const PassageNeedle('casa')], fresh: true);
    opened.clear();
  });

  tearDown(() => reads.dispose());

  test('a read that is there gives its forms, once each', () async {
    source.passageSets['a.md'] = _forms;
    await reads.openAt(hits, 'a.md', ['casa'], open, wait: short);
    expect(opened, ['casa,case']);
  });

  test('a whiteboard opens on the card of its best passage (#1614)', () async {
    source.passageSets['a.md'] = const PassageSet(
      passages: ['<mark>casa</mark>'],
      count: 1,
      atLeast: false,
      place: 'card',
    );
    await reads.openAt(hits, 'a.md', ['casa'], open, wait: short);
    expect(opened, ['casa,card']);
  });

  test(
    'a read that is slow does not hold the open: the words as typed',
    () async {
      source.passageSets['a.md'] = _forms;
      final gate = source.passageGates['a.md'] = Completer<void>();
      final clock = Stopwatch()..start();
      await reads.openAt(hits, 'a.md', ['casa'], open, wait: short);
      expect(opened, ['casa']);
      expect(clock.elapsedMilliseconds, lessThan(2000));
      gate.complete();
    },
  );

  test('no words, or a note that is not in the list, opens at once', () async {
    final gate = source.passageGates['a.md'] = Completer<void>();
    await reads.openAt(hits, 'a.md', const [], open, wait: short);
    await reads.openAt(hits, 'gone.md', ['casa'], open, wait: short);
    expect(opened, ['', 'casa']);
    gate.complete();
  });

  test('a later open takes the place of one that is waiting', () async {
    source.passageSets['a.md'] = _forms;
    final gate = source.passageGates['a.md'] = Completer<void>();
    // A waits for its read, B is there at once: only B opens, A, whose wait
    // ends after it, does not.
    final a = reads.openAt(hits, 'a.md', ['casa'], open, wait: short);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await reads.openAt(hits, 'b.md', ['casa'], open, wait: short);
    await a;
    expect(opened, ['casa']);
    gate.complete();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(opened, ['casa'], reason: 'A is not opened when its read lands');
  });
}
