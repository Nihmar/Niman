// Convert on its real engines, from the dialog to the files (#1548): marked
// notes made loose files, the question a PDF with no engine asks, and the one
// a book with no metadata asks.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/convert/convert_sources.dart';
import 'package:niman/src/export/export_tree_book.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:niman/src/export/printed_fence.dart';
import 'package:niman/src/export/printed_todo_block.dart';
import 'package:niman/src/ui/convert/convert_flow.dart';
import 'package:niman/src/ui/convert/convert_readers.dart';
import 'package:niman/src/ui/export_seams.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

final class _NoEngine implements PdfPrinter {
  const new();

  @override
  Future<bool> get canPrint async => false;

  @override
  Future<PdfOutcome> print(
    String htmlPath,
    String pdfPath, {
    PdfPaper paper = PdfPaper.a4,
  }) async => const PdfNoEngine();
}

void main() {
  late FakeLibrarySession session;
  late Directory library;
  late Directory outside;
  EpubMetadataProblem? problem;
  PrintedFences? handed;
  var asked = <String>[];

  setUp(() async {
    debugSystemWebViewPrints = false;
    problem = null;
    handed = null;
    asked = [];
    library = Directory.systemTemp.createTempSync('niman-convert-flow-');
    outside = Directory.systemTemp.createTempSync('niman-convert-out-');
    Directory(p.join(library.path, 'Trips')).createSync();
    File(p.join(library.path, 'a.md')).writeAsStringSync('# A\n');
    File(p.join(library.path, 'Trips', 'b.md')).writeAsStringSync('# B\n');
    session = FakeLibrarySession();
    await session.open(library.path, create: false);
  });

  tearDown(() async {
    debugSystemWebViewPrints = null;
    await session.close();
    await session.dispose();
    library.deleteSync(recursive: true);
    outside.deleteSync(recursive: true);
  });

  late ConvertFlow current;

  Future<void> pumpApp(WidgetTester tester, List<ConvertPick> picks) async {
    tester.view
      ..physicalSize = const Size(1200, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    current = ConvertFlow(
      session: session,
      seams: ExportSeams(
        pdfPrinter: const _NoEngine(),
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
            }) async {
              handed = fences;
              return (
                name: 'n.epub',
                bytes: Uint8List(0),
                mimeType: 'application/epub+zip',
              );
            },
        saveExportFile: ({
          required name,
          required bytes,
          required mimeType,
          required dialogTitle,
          initialDirectory,
        }) async => null,
        pickExportFolder: ({required dialogTitle, initialDirectory}) async =>
            outside.path,
        wide: () => true,
      ),
      guard: (action) => action(),
      saveOpen: () async {},
      pdfEngineLookup: () async => null,
      epubMetadataProblem: (folder) async => problem,
      linkSource: () => null,
      fences: (sources, note) async {
        asked = sources;
        return {
          for (final source in sources)
            fenceKey(source): const PrintedTodoBlock(
              head: 'Tasks · 1',
              tasks: [(done: false, text: 'Pay the bill +house')],
            ),
        };
      },
      reveal: (_) {},
      open: (_) {},
      readers: ConvertReaders(
        count: (folders) async => 2,
        book: (_) async => throw StateError('no book'),
        page: (_) async => null,
      ),
      pauseOnLeave: false,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(visualDensity: VisualDensity.compact),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('start'),
              onPressed: () => unawaited(current.convertPicks(context, picks)),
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

  /// Waits, on the real clock, until [found] holds: the engines are isolates.
  Future<void> until(WidgetTester tester, bool Function() found) async {
    final stopwatch = Stopwatch()..start();
    while (!found()) {
      if (stopwatch.elapsed > const Duration(seconds: 120)) {
        final texts = [
          for (final text in find.byType(Text).evaluate())
            (text.widget as Text).data,
        ];
        fail('it never came; on screen: $texts');
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
  }

  testWidgets('marked notes become loose Markdown files in the folder picked', (
    tester,
  ) async {
    await pumpApp(tester, const [
      (path: 'a.md', isDir: false),
      (path: 'Trips/b.md', isDir: false),
    ]);
    await tester.tap(key('start'));
    await settle(tester);
    await tester.tap(key('convert-format-note-markdown'));
    await tester.pump();
    await tester.tap(key('convert-start'));
    await until(tester, () => key('convert-report').evaluate().isNotEmpty);
    expect(find.text(AppStrings.convertReportConverted(2)), findsOneWidget);
    expect(File(p.join(outside.path, 'a.md')).existsSync(), isTrue);
    expect(File(p.join(outside.path, 'Trips', 'b.md')).existsSync(), isTrue);
    expect(outside.listSync(), hasLength(2));
    // The originals stay.
    expect(File(p.join(library.path, 'a.md')).existsSync(), isTrue);
    await tester.tap(key('convert-close'));
    await settle(tester);
    expect(current.running, isFalse);
  });

  testWidgets('marked web pages become EPUBs in the very folder picked', (
    tester,
  ) async {
    for (final name in ['p', 'q']) {
      File(p.join(library.path, '$name.html')).writeAsStringSync(
        '<html><head><title>Page</title></head><body><p>Text.</p></body></html>',
      );
    }
    final own = File(p.join(outside.path, 'n.epub'))..writeAsStringSync('mine');
    await pumpApp(tester, const [
      (path: 'p.html', isDir: false),
      (path: 'q.html', isDir: false),
    ]);
    await tester.tap(key('start'));
    await settle(tester);
    await tester.tap(key('convert-format-page-epub'));
    await tester.pump();
    await tester.tap(key('convert-where-outside'));
    await tester.pump();
    await tester.tap(key('convert-start'));
    await until(tester, () => key('convert-report').evaluate().isNotEmpty);
    expect(find.text(AppStrings.convertReportConverted(2)), findsOneWidget);
    expect(
      {for (final entry in outside.listSync()) p.basename(entry.path)},
      {'n.epub', 'n_1.epub', 'n_2.epub'},
    );
    expect(own.readAsStringSync(), 'mine');
    await tester.tap(key('convert-close'));
    await settle(tester);
    expect(current.running, isFalse);
  });

  testWidgets("a note's todo fences reach the builder as lists (#1152)", (
    tester,
  ) async {
    await session.createNote(
      parentPath: '',
      name: 'plan',
      content: '# Plan\n\n```todo\nlink: any\n```\n',
    );
    await pumpApp(tester, const [(path: 'plan.md', isDir: false)]);
    await tester.tap(key('start'));
    await settle(tester);
    await tester.tap(key('convert-format-note-epub'));
    await tester.pump();
    await tester.tap(key('convert-start'));
    await until(tester, () => handed != null);
    expect(asked, ['todo\nlink: any']);
    final block = handed![fenceKey('todo\nlink: any')]! as PrintedTodoBlock;
    expect(block.head, 'Tasks · 1');
    expect(block.tasks, [(done: false, text: 'Pay the bill +house')]);
    await until(tester, () => !current.running);
    await settle(tester);
  });

  testWidgets('a note beside its original, in HTML', (tester) async {
    await pumpApp(tester, const [
      (path: 'a.md', isDir: false),
      (path: 'Trips/b.md', isDir: false),
    ]);
    await tester.tap(key('start'));
    await settle(tester);
    await tester.tap(key('convert-format-note-html'));
    await tester.pump();
    await tester.tap(key('convert-where-beside'));
    await tester.pump();
    await tester.tap(key('convert-start'));
    await until(tester, () => key('convert-report').evaluate().isNotEmpty);
    expect(File(p.join(library.path, 'a.html')).existsSync(), isTrue);
    expect(File(p.join(library.path, 'Trips', 'b.html')).existsSync(), isTrue);
    await tester.tap(key('convert-close'));
    await settle(tester);
  });

  testWidgets('a PDF with no engine asks, and declined writes nothing', (
    tester,
  ) async {
    await pumpApp(tester, const [(path: 'a.md', isDir: false)]);
    await tester.tap(key('start'));
    await settle(tester);
    // PDF is the first choice for a single note; the machine has no engine.
    await tester.tap(key('convert-start'));
    await settle(tester);
    expect(key('convert-pdf-picture'), findsOneWidget);
    await tester.tap(key('convert-question-cancel'));
    await settle(tester);
    expect(current.running, isFalse);
    expect(outside.listSync(), isEmpty);
  });

  testWidgets("a folder's book with no metadata asks first", (tester) async {
    problem = EpubMetadataProblem.missingIndex;
    await pumpApp(tester, const [(path: 'Trips', isDir: true)]);
    await tester.tap(key('start'));
    await until(tester, () => key('convert-how-zip').evaluate().isNotEmpty);
    await tester.tap(key('convert-format-note-epub'));
    await tester.pump();
    await tester.tap(key('convert-how-book'));
    await tester.pump();
    await tester.tap(key('convert-start'));
    await settle(tester);
    expect(key('convert-epub-metadata'), findsOneWidget);
    await tester.tap(key('convert-question-cancel'));
    await settle(tester);
    expect(current.running, isFalse);
    expect(outside.listSync(), isEmpty);
  });

  testWidgets('a conversion with no library open says so', (tester) async {
    await session.close();
    await pumpApp(tester, const [(path: 'a.md', isDir: false)]);
    await tester.tap(key('start'));
    await settle(tester);
    expect(find.text(AppStrings.convertNeedsLibrary), findsOneWidget);
  });
}
