// What the overview ruler's scans read off a long note (#1402): the spelling
// of every line, whatever the note's size, a slice at a time, and a pass an
// edit cancels.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/markdown/render/line_buckets.dart';
import 'package:niman/src/markdown/render/ruler_scans.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/spellcheck/spell_checker.dart';

final class _Checker implements SpellChecker {
  const new();

  @override
  bool get available => true;

  @override
  bool isCorrect(String word) => word != 'wrold';

  @override
  List<String> suggest(String word) => const <String>[];

  @override
  void dispose() {}
}

/// Lines of text, a misspelled word on each of [wrong].
SourceBuffer _note(int lines, Set<int> wrong) => SourceBuffer.fromText(
  [
    for (var i = 0; i < lines; i++)
      if (wrong.contains(i)) 'a wrold' else 'a word',
  ].join('\n'),
);

void main() {
  test('a misspelled word near the end of a long note is marked', () async {
    const lines = 300000;
    final buffer = _note(lines, {lines - 40});
    final spell = EditorSpellCheck(createChecker: (_) => const _Checker());
    addTearDown(spell.dispose);
    final slices = <int>[];
    var reads = 0;
    var last = 0;
    final scans = RulerScans(
      buffer: () => buffer,
      headings: () => const <OutlineEntry>[],
      tokensAt: (_) {
        reads++;
        return const [];
      },
      mounted: () => true,
      pause: Duration.zero,
      handBack: () async {
        slices.add(reads - last);
        last = reads;
        await Future<void>.delayed(Duration.zero);
      },
    );
    addTearDown(scans.dispose);
    scans.watch(spell);
    while (scans.spelling == null) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    final spelling = scans.spelling!;
    expect(reads, lines, reason: 'every line is read, none skipped');
    expect(spelling.lines, lines);
    expect(spelling.any(lines - 40, lines - 39), isTrue);
    expect(spelling.any(lines - 1000, lines - 100), isFalse);
    expect(spelling.any(0, lines - 1000), isFalse);
    // A slice never reads more than its bound: the frame comes back.
    expect(slices.length, greaterThan(lines ~/ RulerScans.sliceLines - 1));
    expect(slices.reduce(math.max), lessThanOrEqualTo(RulerScans.sliceLines));
  });

  test('a note full of errors costs what one does', () async {
    final buffer = _note(20000, {for (var i = 0; i < 20000; i++) i});
    final spell = EditorSpellCheck(createChecker: (_) => const _Checker());
    addTearDown(spell.dispose);
    final scans = RulerScans(
      buffer: () => buffer,
      headings: () => null,
      tokensAt: (_) => const [],
      mounted: () => true,
      pause: Duration.zero,
    );
    addTearDown(scans.dispose);
    scans.watch(spell);
    while (scans.spelling == null) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(scans.spelling!.any(0, 20000), isTrue);
    expect(scans.spelling!.any(19999, 20000), isTrue);
  });

  test('an edit stops the pass, and what it read is not shown', () async {
    final buffer = _note(5000, {10});
    final spell = EditorSpellCheck(createChecker: (_) => const _Checker());
    addTearDown(spell.dispose);
    late RulerScans scans;
    var cut = false;
    scans = RulerScans(
      buffer: () => buffer,
      headings: () => null,
      tokensAt: (_) => const [],
      mounted: () => true,
      pause: const Duration(milliseconds: 30),
      handBack: () async {
        // The first slice is through: the writer types.
        if (!cut) {
          cut = true;
          buffer.insert(0, 'x');
          scans.refresh();
        }
        await Future<void>.delayed(Duration.zero);
      },
    );
    addTearDown(scans.dispose);
    scans.watch(spell);
    while (scans.spelling == null) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(cut, isTrue);
    // The pass that finished is the one of the edited note, from its top.
    expect(scans.spelling!.any(10, 12), isTrue);
  });

  test('line buckets keep a long note to a fixed size', () {
    final exact = LineBuckets(100)..add(7);
    expect(exact.any(7, 8), isTrue);
    expect(exact.any(0, 7), isFalse);
    expect(exact.any(8, 100), isFalse);
    final long = LineBuckets(3000000)..add(2999999);
    expect(long.any(2999999, 3000000), isTrue);
    expect(long.any(0, 2900000), isFalse);
    expect(long.any(-5, 0), isFalse);
    expect(LineBuckets(0).any(0, 10), isFalse);
  });
}
