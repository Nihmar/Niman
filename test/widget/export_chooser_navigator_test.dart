// The format choosers of an export close the route they sit in, whichever
// navigator the caller's context belongs to (#1411): the settings window
// holds one of its own, and an export started from it left its chooser up.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:niman/src/ui/shell_export_flow.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession controller;

  setUp(() async {
    debugSystemWebViewPrints = false;
    controller = FakeLibrarySession();
    await controller.open('/fake/library', create: true);
    await controller.createNote(parentPath: '', name: 'note', content: '# N\n');
  });

  tearDown(() async {
    debugSystemWebViewPrints = null;
    await controller.close();
    await controller.dispose();
  });

  ShellExportFlow flowFor({required bool wide}) => ShellExportFlow(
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
    pickExportFolder: ({required dialogTitle, initialDirectory}) async => null,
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
    shownNote: () => 'note.md',
    reveal: (_) {},
  );

  /// A button that starts [start] from inside a navigator of its own, as the
  /// settings window's screens sit in one.
  Future<void> pump(
    WidgetTester tester, {
    required bool wide,
    required Future<void> Function(ShellExportFlow, BuildContext) start,
  }) async {
    tester.view.physicalSize = wide
        ? const Size(1400, 900)
        : const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final flow = flowFor(wide: wide);
    await tester.pumpWidget(
      MaterialApp(
        home: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (context) => Scaffold(
              body: TextButton(
                key: const Key('start'),
                onPressed: () => start(flow, context),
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

    testWidgets('the tree chooser as $shape goes on to the destination', (
      tester,
    ) async {
      await pump(
        tester,
        wide: wide,
        start: (flow, context) =>
            flow.runFolderExport(context, '', library: true),
      );
      await tester.tap(find.byKey(const Key('export-tree-markdown')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('export-tree-markdown')), findsNothing);
      expect(find.byKey(const Key('export-destination-start')), findsOne);
    });

    testWidgets('the note chooser as $shape goes on to the destination', (
      tester,
    ) async {
      await pump(
        tester,
        wide: wide,
        start: (flow, context) => flow.runNoteExport(context, 'note.md'),
      );
      await tester.tap(find.byKey(const Key('export-format-markdown')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('export-format-markdown')), findsNothing);
      expect(find.byKey(const Key('export-destination-start')), findsOne);
    });
  }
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
