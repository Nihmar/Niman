// The Manuscript of a long book (#1592): what one move costs before the
// screen is drawn — the note read, the scene moved, the note read again —
// and the list's rows, with a thousand scenes.
//
// Printing the measure is the point of a perf test. Every run asserts a
// backstop; NIMAN_PERF=1 the bar.
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/kanban/card_edits.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_rows.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_scenes.dart';

void main() {
  test('a scene of a thousand moves', () {
    const barMs = 60;
    final text = StringBuffer('---\ntype: manuscript\n---\n');
    for (var chapter = 0; chapter < 100; chapter++) {
      text.write('\n## Chapter $chapter\n\n');
      for (var scene = 0; scene < 10; scene++) {
        text.write('- [[Scene $chapter-$scene]]\n');
      }
    }
    final book = text.toString();
    var best = 1 << 62;
    var rows = 0;
    for (var round = 0; round < 5; round++) {
      final watch = Stopwatch()..start();
      final moved = moveCard(
        book,
        fromColumn: 2,
        fromCard: 3,
        toColumn: 90,
        toIndex: 5,
      );
      final manuscript = Manuscript.of(moved);
      rows = manuscriptRows(
        ManuscriptScenes(
          manuscript: manuscript,
          linked: const {},
          notes: const [],
          fields: const [],
        ),
        bookView,
      ).length;
      watch.stop();
      if (watch.elapsedMicroseconds < best) best = watch.elapsedMicroseconds;
    }
    expect(rows, 1100);
    final held = Platform.environment['NIMAN_PERF'] == '1' ? barMs : barMs * 10;
    print('a move in 1000 scenes: ${best / 1000} ms (held to $held)');
    expect(best / 1000, lessThan(held));
  });
}
