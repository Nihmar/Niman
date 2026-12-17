// A hit of the library search in a PDF (#1510), with the viewer and pdfium
// themselves: the find bar on the word, the first hit from the page the current
// one, and a second hit in the PDF already open followed. Skipped, with the
// reason printed, where pdfium cannot be loaded.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/ui/file_tree_context.dart' show OsLauncher;
import 'package:niman/src/ui/pdf_document_view.dart';
import 'package:path/path.dart' as p;

import '../support/tiny_pdf.dart';

final Finder _status = find.byKey(const Key('reader-find-status'));
final Finder _field = find.byKey(const Key('reader-find-field'));

void main() {
  late Directory dir;
  String? noPdfium;

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('niman_open_pdf_');
    try {
      await startPdfiumForTests(dir);
    } on Object catch (error) {
      noPdfium = 'pdfium cannot be loaded here: $error';
    }
  });
  tearDownAll(() => dir.deleteSync(recursive: true));

  String status(WidgetTester tester) => tester.widget<Text>(_status).data!;
  String field(WidgetTester tester) =>
      tester.widget<TextField>(_field).controller!.text;

  Future<void> until(WidgetTester tester, bool Function() done) async {
    // Waits for the event; the ceiling is only for one that never comes.
    final waited = Stopwatch()..start();
    while (!done() && waited.elapsed < const Duration(minutes: 1)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    final shown = _status.evaluate().isEmpty ? 'no bar' : status(tester);
    expect(done(), isTrue, reason: 'it never came; the bar says $shown');
  }

  testWidgets('the bar opens on the word, from the page of the hit, and a '
      'second hit is followed', (tester) async {
    if (noPdfium case final why?) return markTestSkipped(why);
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final path = p.join(dir.path, 'atlas.pdf');
    File(path).writeAsBytesSync(
      tinyPdf([
        ['the spice road'],
        ['the silk road'],
        ['a spice market'],
        ['spice and silk'],
      ]),
    );
    Future<void> show(String anchor, List<String> words) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PdfDocumentView(
            path: path,
            launcher: const OsLauncher(),
            anchor: anchor,
            find: words,
          ),
        ),
      ),
    );

    final first = ['spice'];
    await show('page=3', first);
    await until(
      tester,
      () => _status.evaluate().isNotEmpty && status(tester) == '2 / 3',
    );
    expect(field(tester), 'spice');

    // Another page for the same word, then another word on that page.
    await show('page=4', ['spice']);
    await until(tester, () => status(tester) == '3 / 3');
    await show('page=4', ['silk']);
    await until(tester, () => status(tester) == '2 / 2');
    expect(field(tester), 'silk');

    // The same hit asked for again, after the reader went on.
    await tester.tap(find.byKey(const Key('reader-find-previous')));
    await until(tester, () => status(tester) == '1 / 2');
    final last = ['silk'];
    await show('page=4', last);
    await until(tester, () => status(tester) == '2 / 2');

    // The bar closed stays closed when the same hit is handed again.
    await tester.tap(find.byKey(const Key('reader-find-close')));
    await tester.pump();
    await show('page=4', last);
    await tester.pump(const Duration(seconds: 1));
    expect(_field, findsNothing);

    // Let go of for a rename and opened again, it stays closed too.
    // Frames go on meanwhile: the PDF was opened in the test's own time, and
    // its closing waits on that.
    Future<void> holding(Future<void> Function() operation) async {
      var done = false;
      unawaited(
        FileHolds.instance
            .around([path], operation)
            .whenComplete(() => done = true),
      );
      await until(tester, () => done);
    }

    await holding(() async {});
    await until(
      tester,
      () =>
          tester
              .widget<IconButton>(find.byKey(const Key('pdf-find-button')))
              .onPressed !=
          null,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(_field, findsNothing);

    // The file is let go of before it goes, as Windows asks.
    await holding(() async => File(path).deleteSync());
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
