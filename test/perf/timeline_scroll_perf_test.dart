// The timeline of a long book (#1596): two thousand scenes, and what a step of
// the scroll costs with only the cards about the screen built.
//
// Printing the measure is the point of a perf test. Every run asserts a
// backstop; NIMAN_PERF=1 the bar.
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/projects/timeline/timeline_body.dart';
import 'package:niman/src/ui/projects/timeline/timeline_card.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/shell_harness.dart';

void main() {
  testWidgets('two thousand scenes scroll', (tester) async {
    const barMs = 16;
    final session = FakeLibrarySession();
    await session.open('/library', create: true);
    await ensureProjectType(session, AppStrings.novelType);
    final book = StringBuffer('---\ntype: manuscript\n---\n');
    await session.createNote(
      parentPath: '',
      name: 'Tides',
      content: '---\ntype: project\nproject: ${AppStrings.novelType}\n---\n',
    );
    for (var at = 0; at < 2000; at++) {
      if (at % 20 == 0) book.write('\n## Chapter ${at ~/ 20}\n\n');
      book.write('- [[Scene $at]]\n');
      await session.createNote(
        parentPath: '',
        name: 'Scene $at',
        content:
            '---\ntype: scene\nwhen: ${100 + at % 90}-0${1 + at % 9}-1'
            '${at % 7}\n---\n',
      );
    }
    await session.createNote(parentPath: '', name: 'Book', content: '$book');
    final state = ProjectsState(session);
    await state.refresh();
    setSurfaceSize(tester, const Size(1500, 900));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TimelineBody(
            path: 'Tides.md',
            sheets: ProjectSheets(
              state: state,
              pickLink: (_, _, _) async => null,
              make: (_, _, _, _) async => null,
              linkTo: (_) async => '',
              openNote: (_) {},
            ),
          ),
        ),
      ),
    );
    // The book is long enough to be read in an isolate, which only real time
    // lets finish.
    for (var turn = 0; turn < 1000; turn++) {
      await tester.pumpAndSettle();
      if (find.byType(TimelineCard).evaluate().isNotEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    final across = Scrollable.of(
      tester.element(find.byType(TimelineCard).first),
      axis: Axis.horizontal,
    ).position;
    var worst = 0;
    var total = 0;
    var built = 0;
    const steps = 200;
    for (var step = 0; step < steps; step++) {
      final watch = Stopwatch()..start();
      across.jumpTo(across.pixels + 120);
      await tester.pump(const Duration(milliseconds: 16));
      watch.stop();
      total += watch.elapsedMicroseconds;
      if (watch.elapsedMicroseconds > worst) worst = watch.elapsedMicroseconds;
      final cards = find.byType(TimelineCard).evaluate().length;
      if (cards > built) built = cards;
    }
    expect(across.pixels, 120.0 * steps);
    final mean = total / steps / 1000;
    final held = Platform.environment['NIMAN_PERF'] == '1' ? barMs : barMs * 20;
    print(
      'a step of 2000 scenes: ${mean.toStringAsFixed(1)} ms on average '
      '(held to $held), ${worst / 1000} ms the worst, $built cards built',
    );
    expect(mean, lessThan(held));
    // What is not about to be seen is not built.
    expect(built, lessThan(400));
    await tester.pumpWidget(const SizedBox());
    state.dispose();
    await session.close();
    await session.dispose();
  });
}
