// A PDF's contents beside its pages, over a PDF pdfium lays out: the entry
// of the page read marked, followed as the pages move, and the page kept as
// the panel comes and goes.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/pdf_book_reader.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/pdf_document_view.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../fakes/pdf_builder.dart';

void main() {
  late Directory dir;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_pdf_contents_');
    ReaderContents.forget();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Finder button() => find.byKey(const Key('pdf-contents-button'));
  Finder panel() => find.byKey(const Key('reader-contents'));
  Finder row(int index) => find.byKey(Key('reader-contents-$index'));

  bool marked(WidgetTester tester, int index) =>
      tester
          .widget<Material>(
            find.descendant(of: row(index), matching: find.byType(Material)),
          )
          .color !=
      Colors.transparent;

  /// Lets the isolate that lays the PDF out work, a frame at a time, until
  /// [done].
  Future<void> until(WidgetTester tester, bool Function() done) async {
    final waited = Stopwatch()..start();
    while (!done()) {
      if (waited.elapsed > const Duration(seconds: 60)) fail('it never came');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('marks the page read, goes to a pick, and keeps the page', (
    tester,
  ) async {
    // The folder pdfrx would ask the platform for.
    Pdfrx.cacheDirectoryPath = dir.path;
    Object? none;
    await tester.runAsync(() async {
      try {
        await startPdfium();
        await PdfrxEntryFunctions.instance.compute((_) => 1, null);
      } on Object catch (error) {
        none = error;
      }
    });
    if (none != null) {
      markTestSkipped('pdfium does not start here: $none');
      return;
    }
    tester.view
      ..physicalSize = const Size(1200, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final path = p.join(dir.path, 'a.pdf');
    File(path).writeAsBytesSync(
      testOutlinedPdf(
        pages: 12,
        outline: const [('Start', 1), ('Middle', 5), ('End', 10)],
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: ThemeData(visualDensity: VisualDensity.compact),
          home: Scaffold(
            body: PdfDocumentView(path: path, launcher: const OsLauncher()),
          ),
        ),
      ),
    );
    await until(
      tester,
      () =>
          button().evaluate().isNotEmpty &&
          tester.widget<IconButton>(button()).onPressed != null,
    );
    await tester.tap(button());
    await tester.pump();
    expect(panel(), findsOneWidget);
    expect(tester.widget<IconButton>(button()).isSelected, isTrue);
    expect(marked(tester, 0), isTrue);
    expect(
      find.descendant(of: row(1), matching: find.text('5')),
      findsOneWidget,
    );

    await tester.tap(row(1));
    await until(tester, () => marked(tester, 1));

    final controller = tester
        .widget<PdfViewer>(find.byType(PdfViewer))
        .controller!;
    final page = controller.layout.pageLayouts[4];
    double into() => (controller.visibleRect.top - page.top) / page.height;
    await until(tester, () => into().abs() < 0.05);
    final wide = tester.getSize(find.byType(PdfViewer)).width;
    await tester.tap(button());
    await until(
      tester,
      () => tester.getSize(find.byType(PdfViewer)).width > wide,
    );
    await tester.pumpAndSettle();
    expect(panel(), findsNothing);
    expect(into(), closeTo(0, 0.05), reason: 'the page read stays');
    await tester.pumpWidget(const SizedBox());
    // The PDF is let go of once its view has gone, and not at once.
    await until(tester, () {
      try {
        File(path).deleteSync();
        return true;
      } on FileSystemException {
        return false;
      }
    });
  });
}
