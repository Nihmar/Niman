// Convert from the tree to the report (#1548): the dialog, one run over what
// was chosen with its progress and its Stop, the pause of a phone that loses
// the app, the report with its Retry, a full disk, and the short message of
// one file that worked — on a desktop window and on a phone, at twice the text
// size too.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_sources.dart';
import 'package:niman/src/convert/convert_step.dart';
import 'package:niman/src/core/background_work.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/ui/convert/convert_flow.dart';
import 'package:niman/src/ui/convert/convert_readers.dart';
import 'package:niman/src/ui/export_seams.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

/// A step whose work the test finishes when it likes.
final class _Step implements ConvertStep {
  new(
    this.name, {
    this.units = 1,
    this.result = const ConvertStepResult(converted: 1),
    this.again,
  });

  final String name;
  final ConvertStepResult result;
  final ConvertStep? again;
  final List<String> calls = <String>[];
  Completer<void>? _gate;
  bool _stopped = false;

  @override
  final int units;

  /// Lets the work end.
  void finish() => _gate!.complete();

  bool get started => _gate != null;

  @override
  List<String> get names => [name];

  @override
  Future<ConvertStepResult> run(ConvertStepHost host) async {
    _gate = Completer<void>();
    host.progress(0, units, name);
    await _gate!.future;
    if (_stopped) return ConvertStepResult.notRun(names, units);
    host.progress(units, units, name);
    return result;
  }

  @override
  void pause() => calls.add('pause');

  @override
  void resume() => calls.add('resume');

  @override
  Future<void> stop() async {
    _stopped = true;
    calls.add('stop');
    if (!(_gate?.isCompleted ?? true)) _gate!.complete();
  }

  @override
  ConvertStep? retry(ConvertStepResult result) => again;
}

/// A step that is over before the progress dialog has had a frame to be built
/// in.
final class _Instant implements ConvertStep {
  new();

  @override
  int get units => 1;

  @override
  List<String> get names => ['quick.md'];

  @override
  Future<ConvertStepResult> run(ConvertStepHost host) async =>
      const ConvertStepResult(
        converted: 1,
        landings: [ConvertLanding('/outside/quick.html')],
      );

  @override
  void pause() {}

  @override
  void resume() {}

  @override
  Future<void> stop() async {}

  @override
  ConvertStep? retry(ConvertStepResult result) => null;
}

final class _NoPrinter implements PdfPrinter {
  const new();

  @override
  Future<bool> get canPrint async => true;

  @override
  Future<PdfOutcome> print(
    String htmlPath,
    String pdfPath, {
    PdfPaper paper = PdfPaper.a4,
  }) async => const PdfNoEngine();
}

void main() {
  late FakeLibrarySession session;
  late List<ConvertStep> steps;
  late Future<void> Function() onSave;
  late ValueNotifier<bool> windowOpen;
  late List<String> revealed;
  late List<String> opened;
  ConvertBook? converted;

  setUp(() async {
    session = FakeLibrarySession();
    await session.open('/lib', create: false);
    onSave = () async {};
    windowOpen = ValueNotifier<bool>(true);
    steps = [];
    revealed = [];
    opened = [];
  });

  tearDown(() async {
    await session.close();
    await session.dispose();
  });

  ConvertFlow flow({
    bool wide = true,
    bool? pause,
    BackgroundWork? background,
  }) => ConvertFlow(
    session: session,
    seams: ExportSeams(
      pdfPrinter: const _NoPrinter(),
      epubExport:
          ({
            required text,
            required title,
            required path,
            required root,
            required language,
            linkSource,
            whiteboards,
            isCancelled,
            fences = const {},
            kanban = false,
            held,
          }) async => (
            name: 'n.epub',
            bytes: Uint8List(0),
            mimeType: 'application/epub+zip',
          ),
      saveExportFile: ({
        required name,
        required bytes,
        required mimeType,
        required dialogTitle,
        initialDirectory,
      }) async => null,
      pickExportFolder: ({required dialogTitle, initialDirectory}) async =>
          '/outside',
      wide: () => wide,
    ),
    guard: (action) => action(),
    saveOpen: () => onSave(),
    pdfEngineLookup: () async => 'engine',
    epubMetadataProblem: (folder) async => null,
    linkSource: () => null,
    fences: null,
    reveal: revealed.add,
    open: opened.add,
    readers: ConvertReaders(
      count: (folders) async => 3,
      book: (_) async =>
          (title: 'B', authors: <String>[], notes: 2, folders: 0),
      page: (_) async => null,
    ),
    pauseOnLeave: pause ?? false,
    background: background,
    stepFactory: (specs, env) {
      converted = env.book;
      return steps;
    },
  );

  late ConvertFlow current;

  Future<void> pumpApp(
    WidgetTester tester, {
    bool wide = true,
    double textScale = 1,
    bool? pause,
    BackgroundWork? background,
    List<ConvertPick> picks = const [
      (path: 'a.md', isDir: false),
      (path: 'b.md', isDir: false),
    ],
  }) async {
    tester.view
      ..physicalSize = wide ? const Size(1200, 900) : const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    current = flow(wide: wide, pause: pause, background: background);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          visualDensity: wide ? VisualDensity.compact : VisualDensity.standard,
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        // The button lives in a navigator of its own, as the settings window's
        // does, which a test can take away.
        home: ValueListenableBuilder<bool>(
          valueListenable: windowOpen,
          builder: (context, open, _) => open
              ? Navigator(
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (context) => Scaffold(
                      body: TextButton(
                        key: const Key('start'),
                        onPressed: () =>
                            unawaited(current.convertPicks(context, picks)),
                        child: const Text('Start'),
                      ),
                    ),
                  ),
                )
              : const SizedBox(),
        ),
      ),
    );
  }

  /// Lets what is waiting on a future that is already answered go on.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Finder key(String name) => find.byKey(Key(name));

  Future<void> begin(WidgetTester tester) async {
    await tester.tap(key('start'));
    await settle(tester);
    await tester.tap(key('convert-start'));
    await settle(tester);
    await settle(tester);
  }

  testWidgets('what is not in the book of a project is said before it is made '
      '(#1594)', (tester) async {
    for (final (name, text) in [
      ('Tides', '---\ntype: project\ntitle: The Tides\n---\n'),
      ('Manuscript', '---\ntype: manuscript\n---\n## One\n\n- [[Lost]]\n'),
      ('Loose', '---\ntype: scene\n---\n'),
    ]) {
      await session.createNote(parentPath: '', name: name, content: text);
    }
    final step = _Step('Manuscript.md');
    steps = [step];
    await pumpApp(tester, picks: const [(path: 'Manuscript.md', isDir: false)]);
    await begin(tester);
    expect(key('convert-book-gaps'), findsOneWidget);
    expect(find.textContaining('Loose'), findsOneWidget);
    expect(find.textContaining('[[Lost]]'), findsOneWidget);
    await tester.tap(find.text(AppStrings.actionCancel));
    await settle(tester);
    expect(key('convert-progress'), findsNothing);

    await begin(tester);
    await tester.tap(
      find.descendant(
        of: key('convert-book-gaps'),
        matching: find.byType(FilledButton),
      ),
    );
    // The text is made on an isolate.
    for (var turn = 0; turn < 500 && converted == null; turn++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(converted?.at, 'Tides.md');
    expect(
      converted?.text,
      '---\ntype: manuscript\ntitle: The Tides\n---\n\n## One\n',
    );
    step.finish();
    await settle(tester);
    await settle(tester);
  });

  for (final wide in [true, false]) {
    final where = wide ? 'a desktop window' : 'a phone';

    group('on $where', () {
      testWidgets('one progress for the whole run', (tester) async {
        final a = _Step(
          'Trips/a.md',
          units: 2,
          result: const ConvertStepResult(converted: 2),
        );
        final b = _Step('b.epub');
        steps = [a, b];
        await pumpApp(tester, wide: wide);
        await begin(tester);
        expect(
          key('export-progress-card'),
          wide ? findsOneWidget : findsNothing,
        );
        expect(key('convert-progress'), findsOneWidget);
        expect(find.text(AppStrings.convertProgress(0, 3)), findsOneWidget);
        expect(find.text('a.md'), findsOneWidget);
        a.finish();
        await settle(tester);
        expect(find.text(AppStrings.convertProgress(2, 3)), findsOneWidget);
        expect(find.text('b.epub'), findsOneWidget);
        b.finish();
        await settle(tester);
        await settle(tester);
        // Everything worked, in two places: a report, not a message.
        expect(key('convert-progress'), findsNothing);
        expect(key('convert-report'), findsOneWidget);
        expect(find.text(AppStrings.convertReportConverted(3)), findsOneWidget);
      });

      testWidgets('one file says its name, not "1 of 1"', (tester) async {
        final a = _Step('only.md');
        steps = [a];
        await pumpApp(tester, wide: wide);
        await begin(tester);
        expect(find.text('only.md'), findsOneWidget);
        expect(find.text(AppStrings.convertProgress(0, 1)), findsNothing);
        expect(find.byKey(const Key('convert-count')), findsNothing);
        expect(
          tester.widget<LinearProgressIndicator>(key('convert-bar')).value,
          isNull,
        );
        a.finish();
        await settle(tester);
        await settle(tester);
        await tester.tap(key('convert-close'));
        await settle(tester);
      });

      testWidgets('Stop halfway keeps what is finished and starts no more', (
        tester,
      ) async {
        final a = _Step('a.md');
        final b = _Step('b.md', units: 4);
        final c = _Step('c.md');
        steps = [a, b, c];
        await pumpApp(tester, wide: wide);
        await begin(tester);
        a.finish();
        await settle(tester);
        await tester.tap(key('convert-stop'));
        await settle(tester);
        await settle(tester);
        expect(b.calls, ['stop']);
        expect(c.started, isFalse);
        expect(find.text(AppStrings.convertReportStopped), findsOneWidget);
        expect(find.text(AppStrings.convertReportConverted(1)), findsOneWidget);
        expect(
          find.text(AppStrings.convertReportNotReached(5)),
          findsOneWidget,
        );
        // What was not reached is named, and can be done again.
        expect(find.text('c.md'), findsOneWidget);
      });

      testWidgets('a failed file is named, said plainly, and retried alone', (
        tester,
      ) async {
        final retried = _Step(
          'b.md',
          result: const ConvertStepResult(
            converted: 1,
            landings: [ConvertLanding('/outside/b.html')],
          ),
        );
        final a = _Step(
          'a.md',
          result: const ConvertStepResult(
            converted: 1,
            failures: [ConvertFailure('Trips/b.md', ConvertReason.file)],
          ),
          again: retried,
        );
        steps = [a];
        await pumpApp(tester, wide: wide);
        await begin(tester);
        a.finish();
        await settle(tester);
        await settle(tester);
        expect(find.text(AppStrings.convertReportProblems), findsOneWidget);
        expect(find.text('b.md'), findsOneWidget);
        expect(find.text(AppStrings.convertReasonUnreadable), findsOneWidget);
        await tester.tap(key('convert-retry'));
        await settle(tester);
        await settle(tester);
        // The retry runs the failed one only, behind its own progress.
        expect(retried.started, isTrue);
        expect(a.calls, isEmpty);
        retried.finish();
        await settle(tester);
        await settle(tester);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(key('convert-report'), findsNothing);
      });

      testWidgets('a full disk ends the run and says what was not done', (
        tester,
      ) async {
        final a = _Step(
          'a.md',
          result: const ConvertStepResult(
            converted: 1,
            failures: [
              ConvertFailure('b.md', ConvertReason.other, detail: 'No space'),
            ],
            notReached: ['c.md'],
            notReachedCount: 1,
            end: ConvertRunEnd.diskFull,
          ),
        );
        final b = _Step('later.epub');
        steps = [a, b];
        await pumpApp(tester, wide: wide);
        await begin(tester);
        a.finish();
        await settle(tester);
        await settle(tester);
        expect(b.started, isFalse);
        expect(find.text(AppStrings.convertReportDiskFull), findsOneWidget);
        expect(
          find.text(AppStrings.convertReportNotReached(2)),
          findsOneWidget,
        );
        expect(find.text(AppStrings.convertReasonOther), findsOneWidget);
      });

      testWidgets('one file that worked is a short message, not a report', (
        tester,
      ) async {
        final a = _Step(
          'a.md',
          result: const ConvertStepResult(
            converted: 1,
            landings: [ConvertLanding('/outside/a.html')],
          ),
        );
        steps = [a];
        await pumpApp(tester, wide: wide);
        await begin(tester);
        a.finish();
        await settle(tester);
        await settle(tester);
        expect(key('convert-report'), findsNothing);
        expect(
          find.text(AppStrings.exportDone('/outside/a.html')),
          findsOneWidget,
        );
      });

      testWidgets('nothing made and nothing failed says nothing', (
        tester,
      ) async {
        final a = _Step('a.md', result: const ConvertStepResult());
        steps = [a];
        await pumpApp(tester, wide: wide);
        await begin(tester);
        a.finish();
        await settle(tester);
        await settle(tester);
        expect(key('convert-report'), findsNothing);
        expect(find.byType(SnackBar), findsNothing);
      });

      testWidgets('a second request while one runs says so', (tester) async {
        final a = _Step('a.md');
        steps = [a];
        await pumpApp(tester, wide: wide);
        await begin(tester);
        expect(current.running, isTrue);
        final context = tester.element(key('start'));
        unawaited(
          current.convertPicks(context, const [(path: 'c.md', isDir: false)]),
        );
        await settle(tester);
        expect(find.text(AppStrings.convertBusy), findsOneWidget);
        // The first goes on, undisturbed.
        expect(a.started, isTrue);
        a.finish();
        await settle(tester);
        await settle(tester);
        // The report is the end of it: closed, the flow is free.
        await tester.tap(key('convert-close'));
        await settle(tester);
        expect(current.running, isFalse);
      });

      testWidgets('a long list of failures is a lazy list', (tester) async {
        final a = _Step(
          'a.md',
          result: ConvertStepResult(
            failures: [
              for (var n = 0; n < 5000; n++)
                ConvertFailure('Notes/n$n.md', ConvertReason.file),
            ],
          ),
        );
        steps = [a];
        await pumpApp(tester, wide: wide);
        await begin(tester);
        a.finish();
        await settle(tester);
        await settle(tester);
        expect(key('convert-report'), findsOneWidget);
        expect(find.text(AppStrings.convertReportFailed(5000)), findsOneWidget);
        expect(key('convert-failure').evaluate().length, lessThan(40));
      });

      testWidgets(
        'forty results are one place, and the tree shows one folder',
        (tester) async {
          final a = _Step(
            'a.md',
            result: ConvertStepResult(
              converted: 40,
              landings: [
                for (var n = 0; n < 40; n++)
                  ConvertLanding(
                    p.join(session.root!, 'Books', 'B $n'),
                    isFolder: true,
                  ),
              ],
            ),
          );
          steps = [a];
          await pumpApp(tester, wide: wide);
          await begin(tester);
          a.finish();
          await settle(tester);
          await settle(tester);
          final prefix = AppStrings.convertReportIn('').trim();
          final places = find.byWidgetPredicate(
            (widget) =>
                widget is Text && (widget.data ?? '').startsWith(prefix),
          );
          expect(places, findsOneWidget);
          expect(revealed, ['Books']);
        },
      );

      testWidgets('at twice the text size nothing overflows', (tester) async {
        final a = _Step(
          'a-note-with-a-very-long-name-that-goes-on-and-on.md',
          result: const ConvertStepResult(
            converted: 1,
            failures: [ConvertFailure('b.md', ConvertReason.print)],
            landings: [ConvertLanding('/outside/Selection', isFolder: true)],
          ),
        );
        steps = [a];
        await pumpApp(tester, wide: wide, textScale: 2);
        await begin(tester);
        expect(tester.takeException(), isNull);
        a.finish();
        await settle(tester);
        await settle(tester);
        expect(key('convert-report'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(key('convert-close'));
        await settle(tester);
      });
    });
  }

  for (final wide in [true, false]) {
    testWidgets(
      'the report comes when the window it was asked from was closed mid-run '
      '(${wide ? 'desktop' : 'phone'})',
      (tester) async {
        final a = _Step(
          'a.md',
          result: const ConvertStepResult(
            converted: 1,
            failures: [ConvertFailure('b.md', ConvertReason.file)],
          ),
        );
        steps = [a];
        await pumpApp(tester, wide: wide);
        await begin(tester);
        // The settings window, or the sheet, or the pane, goes away.
        windowOpen.value = false;
        await settle(tester);
        a.finish();
        await settle(tester);
        await settle(tester);
        expect(key('convert-report'), findsOneWidget);
        expect(find.text('b.md'), findsOneWidget);
        await tester.tap(key('convert-close'));
        await settle(tester);
        expect(current.running, isFalse);
      },
    );
  }

  testWidgets("the system Back does not close the phone's progress", (
    tester,
  ) async {
    final a = _Step('a.md');
    steps = [a];
    await pumpApp(tester, wide: false);
    await begin(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    // The run is still there to stop.
    expect(key('convert-progress'), findsOneWidget);
    expect(key('convert-stop'), findsOneWidget);
    a.finish();
    await settle(tester);
    await settle(tester);
    await tester.tap(key('convert-close'));
    await settle(tester);
  });

  testWidgets('a run over before its dialog is built leaves the dialog sound', (
    tester,
  ) async {
    steps = [_Instant()];
    await pumpApp(tester, wide: false);
    await begin(tester);
    // Neither the dialog's bar nor the report listens to anything gone.
    expect(tester.takeException(), isNull);
    expect(key('convert-progress'), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  group('a phone that loses the app', () {
    testWidgets('pauses between two files and goes on when it is back', (
      tester,
    ) async {
      final a = _Step('a.md');
      final b = _Step('b.md');
      steps = [a, b];
      await pumpApp(tester, wide: false, pause: true);
      await begin(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await settle(tester);
      expect(a.calls, ['pause']);
      a.finish();
      await settle(tester);
      // The file in hand was finished; the next does not start while away.
      expect(b.started, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(tester);
      expect(b.started, isTrue);
      expect(find.text(AppStrings.convertPaused), findsNothing);
      b.finish();
      await settle(tester);
      await settle(tester);
      expect(find.text(AppStrings.convertReportConverted(2)), findsOneWidget);
    });

    group('with a service to keep it going', () {
      const channel = MethodChannel('niman/work');
      late List<MethodCall> calls;
      late bool allowed;

      setUp(() {
        calls = [];
        allowed = true;
      });

      Iterable<String> said() => calls.map((call) => call.method);
      Map<Object?, Object?> last(String method) =>
          calls.lastWhere((call) => call.method == method).arguments
              as Map<Object?, Object?>;

      Future<void> pumpKept(WidgetTester tester) async {
        final messenger = tester.binding.defaultBinaryMessenger
          ..setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return call.method == 'start' ? allowed : null;
          });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        await pumpApp(
          tester,
          wide: false,
          pause: true,
          background: const BackgroundWork(),
        );
      }

      Future<void> beginIn(WidgetTester tester, String format) async {
        await tester.tap(key('start'));
        await settle(tester);
        await tester.tap(key('convert-format-note-$format'));
        await settle(tester);
        await tester.tap(key('convert-start'));
        await settle(tester);
        await settle(tester);
      }

      /// The service says [event], as its notification or the system has it.
      Future<void> hears(WidgetTester tester, String event) async {
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          channel.name,
          channel.codec.encodeMethodCall(MethodCall(event)),
          (_) {},
        );
        await settle(tester);
      }

      Future<void> leave(WidgetTester tester, {bool back = false}) async {
        tester.binding.handleAppLifecycleStateChanged(
          back ? AppLifecycleState.resumed : AppLifecycleState.paused,
        );
        await settle(tester);
      }

      testWidgets('it goes on, says how far it is, and how it went', (
        tester,
      ) async {
        final a = _Step('a.md');
        final b = _Step('b.md');
        steps = [a, b];
        await pumpKept(tester);
        await beginIn(tester, 'epub');
        expect(said().first, 'start');
        await leave(tester);
        expect(a.calls, isEmpty);
        a.finish();
        await settle(tester);
        expect(b.started, isTrue);
        await settle(tester);
        final notice = last('update');
        expect(notice['title'], AppStrings.convertProgress(1, 2));
        expect(notice['text'], 'b.md');
        expect([notice['done'], notice['total']], [1, 2]);
        b.finish();
        await settle(tester);
        final result = last('end');
        expect(result['title'], AppStrings.convertReportDone);
        expect(result['text'], AppStrings.convertReportConverted(2));
        await leave(tester, back: true);
        await settle(tester);
        expect(key('convert-report'), findsOneWidget);
      });

      testWidgets('over while it is on screen it leaves no notification', (
        tester,
      ) async {
        final a = _Step('a.md');
        steps = [a];
        await pumpKept(tester);
        await beginIn(tester, 'epub');
        a.finish();
        await settle(tester);
        expect(said().last, 'end');
        expect(last('end'), isEmpty);
      });

      testWidgets('its Stop stops it, and keeps what is finished', (
        tester,
      ) async {
        final a = _Step('a.md');
        final b = _Step('b.md');
        steps = [a, b];
        await pumpKept(tester);
        await beginIn(tester, 'epub');
        await leave(tester);
        a.finish();
        await settle(tester);
        await hears(tester, 'stop');
        expect(b.calls, ['stop']);
        expect(last('end')['title'], AppStrings.convertReportStopped);
        expect(last('end')['text'], AppStrings.convertReportConverted(1));
        await leave(tester, back: true);
      });

      testWidgets('taken away it pauses, and is had again on coming back', (
        tester,
      ) async {
        final a = _Step('a.md');
        final b = _Step('b.md');
        steps = [a, b];
        await pumpKept(tester);
        await beginIn(tester, 'epub');
        await leave(tester);
        await hears(tester, 'lost');
        expect(a.calls, ['pause']);
        a.finish();
        await settle(tester);
        expect(b.started, isFalse);
        await leave(tester, back: true);
        expect(b.started, isTrue);
        expect(said().where((method) => method == 'start'), hasLength(2));
        // Kept again.
        await leave(tester);
        expect(b.calls, isEmpty);
        b.finish();
        await settle(tester);
        await leave(tester, back: true);
      });

      testWidgets('refused, leaving the app pauses it', (tester) async {
        allowed = false;
        final a = _Step('a.md');
        steps = [a];
        await pumpKept(tester);
        await beginIn(tester, 'epub');
        await leave(tester);
        expect(a.calls, ['pause']);
        await leave(tester, back: true);
        a.finish();
        await settle(tester);
      });

      testWidgets('a PDF pauses all the same', (tester) async {
        final a = _Step('a.md');
        steps = [a];
        await pumpKept(tester);
        await beginIn(tester, 'pdf');
        await leave(tester);
        expect(a.calls, ['pause']);
        expect(calls, isEmpty);
        await leave(tester, back: true);
        a.finish();
        await settle(tester);
      });
    });

    testWidgets('a desktop does not pause', (tester) async {
      final a = _Step('a.md');
      steps = [a];
      await pumpApp(tester, pause: false);
      await begin(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await settle(tester);
      expect(a.calls, isEmpty);
      a.finish();
      await settle(tester);
    });
  });

  testWidgets('an error anywhere in the flow is said, not lost', (
    tester,
  ) async {
    onSave = () async => throw StateError('disk gone');
    await pumpApp(tester);
    await tester.tap(key('start'));
    await settle(tester);
    expect(
      find.text(AppStrings.convertFailed(StateError('disk gone'))),
      findsOneWidget,
    );
    expect(current.running, isFalse);
  });

  testWidgets("the open notes' edits are written before anything is read", (
    tester,
  ) async {
    final writing = Completer<void>();
    onSave = () => writing.future;
    final a = _Step('a.md');
    steps = [a];
    await pumpApp(tester);
    await tester.tap(key('start'));
    await settle(tester);
    // The editors' edits are still going to disk: nothing asks, nothing reads.
    expect(key('convert-what'), findsNothing);
    writing.complete();
    await settle(tester);
    expect(key('convert-what'), findsOneWidget);
    await tester.tap(key('convert-cancel'));
    await settle(tester);
  });

  for (final switched in [false, true]) {
    testWidgets(
      'a library ${switched ? 'switched' : 'closed'} during the run: the '
      'report is said, the tree is left alone',
      (tester) async {
        final a = _Step(
          'a.md',
          result: const ConvertStepResult(
            converted: 1,
            failures: [ConvertFailure('b.md', ConvertReason.file)],
            landings: [ConvertLanding('/lib/Out/a.html')],
          ),
        );
        steps = [a];
        await pumpApp(tester);
        await begin(tester);
        await session.close();
        if (switched) await session.open('/other', create: false);
        a.finish();
        await settle(tester);
        await settle(tester);
        expect(tester.takeException(), isNull);
        expect(key('convert-report'), findsOneWidget);
        // What was made is in the old library: the new one shows none of it.
        expect(revealed, isEmpty);
        expect(opened, isEmpty);
        await tester.tap(key('convert-close'));
        await settle(tester);
        expect(current.running, isFalse);
      },
    );
  }

  testWidgets('a dismissed dialog starts nothing', (tester) async {
    final a = _Step('a.md');
    steps = [a];
    await pumpApp(tester);
    await tester.tap(key('start'));
    await settle(tester);
    await tester.tap(key('convert-cancel'));
    await settle(tester);
    expect(a.started, isFalse);
    expect(current.running, isFalse);
  });

  testWidgets('a copy from a share is deleted afterwards, whatever happened', (
    tester,
  ) async {
    final copy = File(
      p.join(Directory.systemTemp.path, 'niman_share_${pid}_copy.epub'),
    )..writeAsStringSync('not a book');
    addTearDown(() {
      if (copy.existsSync()) copy.deleteSync();
    });
    steps = [_Step('a.md')];
    await pumpApp(tester);
    final context = tester.element(key('start'));
    unawaited(current.convertFiles(context, [copy.path], consume: true));
    await settle(tester);
    // The user changes their mind: the copy goes all the same.
    await tester.tap(key('convert-cancel'));
    await settle(tester);
    await tester.runAsync(() async {
      final stopwatch = Stopwatch()..start();
      while (copy.existsSync()) {
        if (stopwatch.elapsed > const Duration(seconds: 60)) break;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    expect(copy.existsSync(), isFalse);
    expect(current.running, isFalse);
  });

  testWidgets('a copy from a share goes even with no library open', (
    tester,
  ) async {
    final copy = File(
      p.join(Directory.systemTemp.path, 'niman_share_${pid}_nolib.epub'),
    )..writeAsStringSync('not a book');
    addTearDown(() {
      if (copy.existsSync()) copy.deleteSync();
    });
    await pumpApp(tester);
    await session.close();
    final context = tester.element(key('start'));
    unawaited(current.convertFiles(context, [copy.path], consume: true));
    await settle(tester);
    expect(find.text(AppStrings.convertNeedsLibrary), findsOneWidget);
    await tester.runAsync(() async {
      final stopwatch = Stopwatch()..start();
      while (copy.existsSync()) {
        if (stopwatch.elapsed > const Duration(seconds: 60)) break;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    expect(copy.existsSync(), isFalse);
  });

  testWidgets('Stop is a button the keyboard reaches', (tester) async {
    final a = _Step('a.md');
    steps = [a];
    await pumpApp(tester);
    await begin(tester);
    for (var step = 0; step < 40; step++) {
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused != null &&
          find
              .descendant(
                of: key('convert-stop'),
                matching: find.byWidget(focused.widget),
              )
              .evaluate()
              .isNotEmpty) {
        break;
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(a.calls, ['stop']);
  });
}
