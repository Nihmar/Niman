// A web page converted into an EPUB or a PDF (#1293): converted in a scratch
// folder outside the library, made into the file as a note's export makes
// it, and delivered where it was asked — into a folder of the library, or
// through the save dialog — with the scratch folder gone however it ended.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/ui/html_convert_flow.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_export_seams.dart';
import '../fakes/fake_library_session.dart';

const String _page =
    '<html lang="en"><head><title>Dune review</title></head> '
    '<body><h1>Dune review</h1> <p>The spice must flow.</p></body></html>';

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
  late Directory tmp;
  late Directory root;
  late String source;
  late FakeLibrarySession session;
  late List<String> revealed;
  late Set<String> scratchBefore;

  ({String name, Uint8List bytes, String mimeType, String dialogTitle})? saved;
  String? savedFrom;

  /// The scratch folders of a conversion there are now in the system's
  /// temporary folder.
  Set<String> scratchFolders() => {
    for (final entry in Directory.systemTemp.listSync())
      if (p.basename(entry.path).startsWith('niman-html-')) entry.path,
  };

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('niman_html_export_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    root = Directory(p.join(tmp.path, 'library'))..createSync();
    Directory(p.join(root.path, 'Archive')).createSync();
    source = (File(
      p.join(tmp.path, 'Dune review.html'),
    )..writeAsStringSync(_page)).path;
    revealed = <String>[];
    saved = null;
    savedFrom = null;
    scratchBefore = scratchFolders();
  });

  Future<void> pumpFlow(
    WidgetTester tester, {
    FakeEpubExport? epub,
    PdfPrinter? printer,
  }) async {
    session = FakeLibrarySession();
    await session.open(root.path, create: true);
    final flow = HtmlConvertFlow(
      session: session,
      reveal: revealed.add,
      open: (_) {},
      preview: (source, words, {name}) async => null,
      exports: fakeExportSeams(
        epub: epub?.call,
        printer: printer,
        save:
            ({
              required name,
              required bytes,
              required mimeType,
              required dialogTitle,
              initialDirectory,
            }) async {
              savedFrom = initialDirectory;
              saved = (
                name: name,
                bytes: bytes,
                mimeType: mimeType,
                dialogTitle: dialogTitle,
              );
              return null;
            },
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => unawaited(flow.run(context, source)),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Gives the real work real time, a turn at a time, until [done].
  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 200 && !done(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 300));
  }

  bool banner() => find.byType(SnackBar).evaluate().isNotEmpty;

  Future<void> choose(
    WidgetTester tester,
    String target, {
    bool library = false,
    String? folder,
  }) async {
    await tester.tap(find.byKey(Key('html-convert-target-$target')));
    await tester.pumpAndSettle();
    if (library) {
      await tester.tap(find.byKey(const Key('export-destination-library')));
      await tester.pumpAndSettle();
    }
    if (folder != null) {
      await tester.tap(find.byKey(const Key('export-destination-folder')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('folder-picker-row-$folder')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('folder-picker-choose')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('html-convert-start')));
    await tester.pump();
  }

  testWidgets('an EPUB into the library lands in the folder picked', (
    tester,
  ) async {
    final epub = FakeEpubExport();
    await pumpFlow(tester, epub: epub);
    await session.createFolder(parentPath: '', name: 'Archive');
    await choose(tester, 'epub', library: true, folder: 'Archive');
    await until(tester, banner);

    // Built from the page's note, in a scratch folder — not the library.
    expect(epub.text, contains('The spice must flow.'));
    expect(p.basename(epub.root!), startsWith('niman-html-'));
    expect(epub.root, isNot(startsWith(root.path)));
    final name = '${epub.title}.epub';
    expect(File(p.join(root.path, 'Archive', name)).readAsBytesSync(), [9, 9]);
    expect(find.text(AppStrings.exportDone('Archive/$name')), findsOne);
    expect(revealed, ['Archive']);
    // No staging file in the folder, nothing of the page in the library,
    // and the scratch folder gone.
    expect(
      Directory(p.join(root.path, 'Archive')).listSync().length,
      1,
      reason: 'only the book',
    );
    expect(root.listSync().whereType<File>(), isEmpty);
    expect(scratchFolders(), scratchBefore);
  });

  testWidgets('a PDF outside the app goes through the save dialog', (
    tester,
  ) async {
    final printer = FakePdfPrinter();
    await pumpFlow(tester, printer: printer);
    await choose(tester, 'pdf');
    await until(tester, () => saved != null);

    expect(saved?.name, 'Dune review.pdf');
    expect(saved?.bytes, [1, 2, 3, 4]);
    expect(saved?.mimeType, 'application/pdf');
    expect(printer.page, contains('The spice must flow.'));
    expect(savedFrom, isNull);
    // The library holds nothing of it, and the scratch folder is gone.
    expect(Directory(p.join(root.path, 'Archive')).listSync(), isEmpty);
    expect(root.listSync().whereType<File>(), isEmpty);
    await until(tester, () => scratchFolders().length == scratchBefore.length);
    expect(scratchFolders(), scratchBefore);
  });

  testWidgets('a PDF with no engine, declined, leaves no scratch folder', (
    tester,
  ) async {
    await pumpFlow(tester, printer: const _NoEngine());
    await choose(tester, 'pdf');
    await until(
      tester,
      () => find
          .byKey(const Key('export-pdf-picture-dialog'))
          .evaluate()
          .isNotEmpty,
    );
    await tester.tap(find.byKey(const Key('export-pdf-picture-cancel')));
    await tester.pump();
    await until(tester, () => scratchFolders().length == scratchBefore.length);

    expect(saved, isNull);
    expect(scratchFolders(), scratchBefore);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('the Markdown note still converts into the library', (
    tester,
  ) async {
    await pumpFlow(tester);
    await tester.tap(find.byKey(const Key('html-convert-start')));
    await tester.pump();
    await until(tester, banner);

    expect(File(p.join(root.path, 'Dune review.md')).existsSync(), isTrue);
    expect(saved, isNull);
    expect(scratchFolders(), scratchBefore);
  });

  testWidgets('a dismissed dialog converts nothing', (tester) async {
    await pumpFlow(tester);
    await tester.tap(find.byKey(const Key('html-convert-cancel')));
    await tester.pumpAndSettle();

    expect(root.listSync().whereType<File>(), isEmpty);
    expect(scratchFolders(), scratchBefore);
  });
}
