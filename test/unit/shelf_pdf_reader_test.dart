// What a PDF says about itself, as the Shelf reads it (#1522): its title and
// author through pdfium, on pdfrx's worker. They need pdfium; where it cannot
// start they say so and skip.
// On a Mac: pdfium is another build.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/book_fingerprint.dart';
import 'package:niman/src/shelf/book_read_failure.dart';
import 'package:niman/src/shelf/pdf_book_reader.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../fakes/pdf_builder.dart';

Future<void> _start() => PdfrxEntryFunctions.instance.init();

void main() {
  late Directory dir;
  String? noPdfium;

  setUpAll(() async {
    try {
      await _start();
      await PdfrxEntryFunctions.instance.compute((_) => 1, null);
    } on Object catch (error) {
      noPdfium = 'pdfium does not start here: $error';
    }
  });
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_shelf_pdf_'));
  tearDown(() => dir.deleteSync(recursive: true));

  File write(String name, List<int> bytes) =>
      File(p.join(dir.path, name))..writeAsBytesSync(bytes);

  void pdfiumTest(String name, Future<void> Function() body) {
    test(name, () async {
      if (noPdfium != null) {
        markTestSkipped(noPdfium!);
        return;
      }
      await body();
    });
  }

  pdfiumTest('gives the title, the authors and the fingerprint', () async {
    final file = write(
      'a.pdf',
      testPdf(info: {'Title': 'Il barone rampante', 'Author': 'Italo Calvino'}),
    );
    final details = await readPdfDetails(file.path, start: _start);
    expect(details.title, 'Il barone rampante');
    expect(details.authors.map((a) => a.name), ['Italo Calvino']);
    expect(details.fingerprint, await bookFingerprint(file.path));
  });

  pdfiumTest('reads what is not ASCII', () async {
    final file = write(
      'b.pdf',
      testPdf(
        info: {'Title': 'Città invisibili \u{1F4D6}', 'Author': 'Calvino'},
      ),
    );
    final details = await readPdfDetails(file.path, start: _start);
    expect(details.title, 'Città invisibili \u{1F4D6}');
  });

  pdfiumTest('drops a title that is only what a producer left', () async {
    final file = write(
      'c.pdf',
      testPdf(
        info: {'Title': 'Microsoft Word - report.docx', 'Author': 'admin'},
      ),
    );
    final details = await readPdfDetails(file.path, start: _start);
    expect(details.title, isNull);
    expect(details.authors, isEmpty);
    expect(details.fingerprint, isNotNull);
  });

  pdfiumTest('with no information has only its fingerprint', () async {
    final file = write('d.pdf', testPdf());
    final details = await readPdfDetails(file.path, start: _start);
    expect(details.title, isNull);
    expect(details.authors, isEmpty);
    expect(details.fingerprint, isNotNull);
  });

  pdfiumTest('that wants a password is read, with nothing to give', () async {
    final file = write(
      'e.pdf',
      File(p.join('test', 'fixtures', 'pdf', 'password.pdf')).readAsBytesSync(),
    );
    final details = await readPdfDetails(file.path, start: _start);
    expect(details.title, isNull);
    expect(details.authors, isEmpty);
    expect(details.fingerprint, await bookFingerprint(file.path));
  });

  pdfiumTest('that is no PDF is unreadable for good', () async {
    final file = write('f.pdf', 'this is not a pdf at all'.codeUnits);
    await expectLater(
      readPdfDetails(file.path, start: _start),
      throwsA(isA<BookUnreadable>()),
    );
  });

  pdfiumTest('that is not there is busy, for later', () async {
    await expectLater(
      readPdfDetails(p.join(dir.path, 'gone.pdf'), start: _start),
      throwsA(isA<BookBusy>()),
    );
  });

  test('is busy when pdfium cannot start, whatever the file', () async {
    final file = write('g.pdf', testPdf());
    await expectLater(
      readPdfDetails(
        file.path,
        start: () async => throw StateError('no pdfium here'),
      ),
      throwsA(isA<BookBusy>()),
    );
  });
}
