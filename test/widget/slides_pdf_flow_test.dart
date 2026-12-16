// A slides note saved as a PDF (#534, #1548): asked where it goes, built
// behind its progress and written where the user chose — outside the app or
// into the library — with the question a machine with no engine asks, and a
// Stop that writes nothing.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:niman/src/ui/export_seams.dart';
import 'package:niman/src/ui/slides_pdf_flow.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

/// A printer that writes a file and, when told, waits to be let go.
final class _Printer implements PdfPrinter {
  _Printer({required this.can});

  final bool can;
  Completer<void>? hold;
  final started = Completer<void>();

  @override
  Future<bool> get canPrint async => can;

  @override
  Future<PdfOutcome> print(
    String htmlPath,
    String pdfPath, {
    PdfPaper paper = PdfPaper.a4,
  }) async {
    if (!started.isCompleted) started.complete();
    await hold?.future;
    await File(pdfPath).writeAsBytes([0x25, 0x50, 0x44, 0x46]);
    return const PdfPrinted();
  }
}

void main() {
  late FakeLibrarySession session;
  late Directory library;
  late List<String> saved;
  late _Printer printer;
  late SlidesPdfFlow flow;
  late Completer<void> over;

  setUp(() async {
    debugSystemWebViewPrints = false;
    library = Directory.systemTemp.createTempSync('niman-slides-');
    saved = [];
    session = FakeLibrarySession();
    await session.open(library.path, create: false);
    await session.createNote(
      parentPath: '',
      name: 'deck',
      content: '# One\n\n---\n\n# Two\n',
    );
  });

  tearDown(() async {
    debugSystemWebViewPrints = null;
    await session.close();
    await session.dispose();
    library.deleteSync(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester, _Printer using) async {
    printer = using;
    over = Completer<void>();
    tester.view
      ..physicalSize = const Size(1200, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    flow = SlidesPdfFlow(
      session: session,
      seams: ExportSeams(
        pdfPrinter: printer,
        epubExport:
            ({
              required text,
              required title,
              required path,
              required root,
              required language,
              linkSource,
              isCancelled,
              todoBlocks = const {},
              kanban = false,
            }) async => (
              name: 'n.epub',
              bytes: Uint8List(0),
              mimeType: 'application/epub+zip',
            ),
        saveExportFile:
            ({
              required name,
              required bytes,
              required mimeType,
              required dialogTitle,
              initialDirectory,
            }) async {
              saved.add(name);
              return p.join('/outside', name);
            },
        pickExportFolder: ({required dialogTitle, initialDirectory}) async =>
            null,
        wide: () => true,
      ),
      // The end of the flow, which a test waits for instead of a time.
      guard: (action) async {
        await action();
        over.complete();
      },
      saveOpen: () async {},
      linkSource: () => null,
      todoBlocks: null,
      reveal: (_) {},
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('start'),
              onPressed: () => unawaited(flow.run(context, 'deck.md')),
              child: const Text('Start'),
            ),
          ),
        ),
      ),
    );
  }

  Finder key(String name) => find.byKey(Key(name));

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Waits, on the real clock, until [found] holds: the work is I/O.
  Future<void> until(WidgetTester tester, bool Function() found) async {
    final stopwatch = Stopwatch()..start();
    while (!found()) {
      if (stopwatch.elapsed > const Duration(seconds: 120)) {
        fail('it never came');
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
  }

  Future<void> ask(WidgetTester tester, {required bool intoLibrary}) async {
    await tester.tap(key('start'));
    await settle(tester);
    await tester.tap(
      key(
        intoLibrary
            ? 'export-destination-library'
            : 'export-destination-outside',
      ),
    );
    await tester.pump();
    await tester.tap(key('export-destination-start'));
    await settle(tester);
  }

  testWidgets('outside the app, the PDF goes to the save dialog', (
    tester,
  ) async {
    await pumpApp(tester, _Printer(can: true));
    await ask(tester, intoLibrary: false);
    await until(tester, () => over.isCompleted);
    expect(saved, ['deck.pdf']);
    expect(File(p.join(library.path, 'deck.pdf')).existsSync(), isFalse);
  });

  testWidgets('into the library, the PDF is a file there', (tester) async {
    await pumpApp(tester, _Printer(can: true));
    await ask(tester, intoLibrary: true);
    await until(tester, () => over.isCompleted);
    final file = File(p.join(library.path, 'deck.pdf'));
    expect(file.existsSync(), isTrue);
    expect(file.readAsBytesSync(), [0x25, 0x50, 0x44, 0x46]);
    expect(saved, isEmpty);
  });

  testWidgets('a machine with no engine asks, and declined writes nothing', (
    tester,
  ) async {
    await pumpApp(tester, _Printer(can: false));
    await ask(tester, intoLibrary: true);
    await until(tester, () => key('convert-pdf-picture').evaluate().isNotEmpty);
    await tester.tap(key('convert-question-cancel'));
    await until(tester, () => over.isCompleted);
    expect(File(p.join(library.path, 'deck.pdf')).existsSync(), isFalse);
    expect(saved, isEmpty);
    expect(printer.started.isCompleted, isFalse);
  });

  testWidgets('Stop writes nothing, and the dialog goes', (tester) async {
    final slow = _Printer(can: true)..hold = Completer<void>();
    await pumpApp(tester, slow);
    await ask(tester, intoLibrary: true);
    await until(tester, () => slow.started.isCompleted);
    await until(tester, () => key('pdf-export-cancel').evaluate().isNotEmpty);
    await tester.tap(key('pdf-export-cancel'));
    await tester.pump();
    // The engine cannot be stopped; its answer is no longer the user's.
    slow.hold!.complete();
    await until(tester, () => over.isCompleted);
    await settle(tester);
    expect(File(p.join(library.path, 'deck.pdf')).existsSync(), isFalse);
    expect(saved, isEmpty);
    expect(key('pdf-export-progress'), findsNothing);
  });
}
