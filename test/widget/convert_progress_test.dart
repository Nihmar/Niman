// The Convert progress panel (#1548): one fixed size, on the desktop card and
// on the phone sheet, whatever filename, count or state arrives.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/convert/convert_runner.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/export/export_progress_host.dart';
import 'package:niman/src/ui/convert/convert_run_dialog.dart';
import 'package:niman/src/ui/strings.dart';

void main() {
  Future<(ConvertRunner, Completer<void>)> open(
    WidgetTester tester, {
    required bool dense,
    required bool sheet,
  }) async {
    final done = Completer<void>();
    final runner = ConvertRunner(const []);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          visualDensity: dense ? VisualDensity.compact : VisualDensity.standard,
        ),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showExportProgress(
              context,
              done: done.future,
              sheet: sheet,
              build: (context, {required modal}) => ConvertRunDialog(
                runner: runner,
                done: done.future,
                closeOnDone: modal,
              ),
            ),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    return (runner, done);
  }

  void setProgress(
    ConvertRunner runner, {
    required int done,
    required int total,
    required String current,
    bool paused = false,
    bool stopping = false,
    double? part = 0.25,
  }) {
    runner.progress.value = ConvertProgress(
      done: done,
      total: total,
      current: current,
      part: part,
      paused: paused,
      stopping: stopping,
    );
  }

  Future<void> close(WidgetTester tester, Completer<void> done) async {
    done.complete();
    await tester.pumpAndSettle();
  }

  testWidgets('the desktop card keeps its size through every state', (
    tester,
  ) async {
    final (runner, done) = await open(tester, dense: true, sheet: false);
    final panel = find.byKey(const Key('convert-progress'));
    final before = tester.getSize(panel);

    final states = [
      (
        done: 0,
        total: 5916,
        current: '',
        part: null,
        paused: false,
        stopping: false,
      ),
      (
        done: 1700,
        total: 5916,
        current:
            "FULL EDITZ 1: The Sorcerer's Stone - VarshWrites - Harry P...",
        part: 0.28,
        paused: false,
        stopping: false,
      ),
      (
        done: 3,
        total: 5916,
        current: 'a.md',
        part: 0.1,
        paused: false,
        stopping: false,
      ),
      (
        done: 0,
        total: 1,
        current: 'a.md',
        part: 0.5,
        paused: false,
        stopping: false,
      ),
      (
        done: 1700,
        total: 5916,
        current: 'a.md',
        part: 0.28,
        paused: true,
        stopping: false,
      ),
      (
        done: 1700,
        total: 5916,
        current: 'a.md',
        part: 0.28,
        paused: false,
        stopping: true,
      ),
    ];
    for (final state in states) {
      setProgress(
        runner,
        done: state.done,
        total: state.total,
        current: state.current,
        part: state.part,
        paused: state.paused,
        stopping: state.stopping,
      );
      await tester.pump();
      expect(tester.getSize(panel), before, reason: '$state');
      expect(tester.takeException(), isNull);
    }
    expect(find.text(AppStrings.convertStopping), findsOne);
    expect(find.byKey(const Key('convert-current')), findsOne);
    await close(tester, done);
  });

  testWidgets('Stop has the room for the longer label of the language', (
    tester,
  ) async {
    AppLanguages.choice = AppLanguage.italian;
    addTearDown(() => AppLanguages.choice = AppLanguage.system);
    final (runner, done) = await open(tester, dense: true, sheet: false);
    final button = find.byKey(const Key('convert-stop'));
    final before = tester.getRect(button);
    setProgress(runner, done: 1, total: 9, current: 'a.md', stopping: true);
    await tester.pump();
    final label = find.text(AppStrings.convertStopping);
    expect(
      tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
      isFalse,
    );
    expect(tester.getRect(button), before);
    await close(tester, done);
  });

  testWidgets('the phone sheet keeps its size through every state', (
    tester,
  ) async {
    final (runner, done) = await open(tester, dense: false, sheet: true);
    expect(find.byType(BottomSheet), findsOne);
    final panel = find.byKey(const Key('convert-progress'));
    final before = tester.getSize(panel);

    const longName =
        'a very long file name that is far wider than the phone screen '
        'itself.epub';
    final names = [
      "FULL EDITZ 1: The Sorcerer's Stone - VarshWrites - Harry P...",
      'a.md',
      longName,
    ];
    for (final name in names) {
      setProgress(runner, done: 1700, total: 5916, current: name, part: 0.28);
      await tester.pump();
      expect(tester.getSize(panel), before, reason: name);
    }
    setProgress(runner, done: 0, total: 1, current: names.last, part: null);
    await tester.pump();
    expect(tester.getSize(panel), before, reason: 'single file');
    expect(find.byKey(const Key('convert-count')), findsNothing);
    expect(find.byKey(const Key('convert-current')), findsOne);
    await close(tester, done);
  });
}
