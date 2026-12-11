// #1455: the marked rows of the tree exported as one zip — the chooser
// without a book, and the notes and folders written where they are.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:niman/src/ui/shell_export_flow.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession controller;
  late Directory library;
  late Directory outside;

  setUp(() async {
    debugSystemWebViewPrints = false;
    library = Directory.systemTemp.createTempSync('niman-selection-');
    outside = Directory.systemTemp.createTempSync('niman-selection-out-');
    Directory(p.join(library.path, 'Docs')).createSync();
    File(p.join(library.path, 'Docs', 'a.md')).writeAsStringSync('# A\n');
    File(p.join(library.path, 'solo.md')).writeAsStringSync('# Solo\n');
    File(p.join(library.path, 'other.md')).writeAsStringSync('# Other\n');
    controller = FakeLibrarySession();
    await controller.open(library.path, create: false);
  });

  tearDown(() async {
    debugSystemWebViewPrints = null;
    await controller.close();
    await controller.dispose();
    library.deleteSync(recursive: true);
    outside.deleteSync(recursive: true);
  });

  ShellExportFlow flow({required bool wide}) => ShellExportFlow(
    controller: controller,
    guard: (action) => action(),
    saveOpen: () async {},
    saveExportFile: ({
      required name,
      required bytes,
      required mimeType,
      required dialogTitle,
      initialDirectory,
    }) async => null,
    pickExportFolder: ({required dialogTitle, initialDirectory}) async =>
        outside.path,
    pdfPrinter: const _NoPrinter(),
    pdfEngineLookup: () async => null,
    epubMetadataProblem: (folder) async => null,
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
          name: 'note.epub',
          bytes: Uint8List(0),
          mimeType: 'application/epub+zip',
        ),
    linkSource: () => null,
    todoBlocks: (path, text) async => const {},
    wide: () => wide,
    shownNote: () => null,
    reveal: (_) {},
  );

  Future<void> pump(
    WidgetTester tester, {
    required bool wide,
    List<String> paths = const ['Docs', 'solo.md'],
  }) async {
    tester.view.physicalSize = wide
        ? const Size(1400, 900)
        : const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final export = flow(wide: wide);
    await tester.pumpWidget(
      MaterialApp(
        home: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (context) => Scaffold(
              body: TextButton(
                key: const Key('start'),
                onPressed: () =>
                    unawaited(export.runSelectionExport(context, paths)),
                child: const Text('Start'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('start')));
    await tester.pumpAndSettle();
  }

  for (final wide in [true, false]) {
    final shape = wide ? 'a dialog' : 'a sheet';

    testWidgets('the chooser as $shape has no book, and goes on', (
      tester,
    ) async {
      await pump(tester, wide: wide);

      expect(find.byKey(const Key('export-tree-markdown')), findsOne);
      expect(find.byKey(const Key('export-tree-html')), findsOne);
      expect(find.byKey(const Key('export-tree-epub')), findsNothing);
      await tester.tap(find.byKey(const Key('export-tree-markdown')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('export-destination-start')), findsOne);
    });
  }

  testWidgets('the zip holds the marked notes and folders, nothing else', (
    tester,
  ) async {
    await pump(tester, wide: true);
    await tester.tap(find.byKey(const Key('export-tree-markdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export-destination-start')));
    await tester.pump();
    // The isolate and the files are real: the fake clock never delivers them.
    final zip = File(p.join(outside.path, 'Selection.zip'));
    for (var i = 0; i < 200 && !zip.existsSync(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    // Let the export finish and its card go.
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    final entries = [
      for (final file in ZipDecoder().decodeBytes(zip.readAsBytesSync()))
        if (file.isFile) file.name,
    ];
    expect(entries, unorderedEquals(['Docs/a.md', 'solo.md']));
  });
}

/// A machine with nothing to print a page with.
final class _NoPrinter implements PdfPrinter {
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
