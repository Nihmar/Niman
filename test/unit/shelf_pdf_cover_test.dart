// The cover of a PDF (#1522): its first page, rendered by pdfium at the size
// the cover is kept at, on white, the document closed on every path. Needs
// pdfium; where it cannot start, the cases say so and skip.
// On a Mac: pdfium is another build.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/export/pdf_writer.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/covers/cover_abort.dart';
import 'package:niman/src/shelf/covers/cover_encode.dart';
import 'package:niman/src/shelf/covers/cover_maker.dart';
import 'package:niman/src/shelf/covers/pdf_cover.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../fakes/cover_pictures.dart';

/// A PDF whose pages show a red square near the corner of a white sheet.
Uint8List _pdf({int pages = 1}) => writePdf([
  for (var i = 0; i < pages; i++)
    PdfPageImage(
      width: 4,
      height: 4,
      rgb: Uint8List.fromList([
        for (var pixel = 0; pixel < 16; pixel++) ...[255, 0, 0],
      ]),
    ),
], margin: 200);

/// Counts how often the document it wraps is closed.
final class _Counting {
  int closed = 0;
  int opened = 0;

  Future<PdfDocument> open(String path) async {
    opened++;
    final document = await openPdfCover(path);
    return _Closing(document, () => closed++);
  }
}

final class _Closing extends Fake implements PdfDocument {
  new(this._inner, this._onClose);

  final PdfDocument _inner;
  final void Function() _onClose;

  @override
  List<PdfPage> get pages => _inner.pages;

  @override
  Future<void> dispose() {
    _onClose();
    return _inner.dispose();
  }
}

/// A page that does not render, and the document that holds it.
final class _Page extends Fake implements PdfPage {
  @override
  double get width => 595;

  @override
  double get height => 842;

  @override
  PdfPageRenderCancellationToken createCancellationToken() => _Token();

  @override
  Future<PdfImage?> render({
    int x = 0,
    int y = 0,
    int? width,
    int? height,
    double? fullWidth,
    double? fullHeight,
    int? backgroundColor,
    PdfPageRotation? rotationOverride,
    PdfAnnotationRenderingMode annotationRenderingMode =
        PdfAnnotationRenderingMode.annotationAndForms,
    int flags = PdfPageRenderFlags.none,
    PdfPageRenderCancellationToken? cancellationToken,
    PdfPageRenderPriority? priority,
  }) async => null;
}

final class _Token extends Fake implements PdfPageRenderCancellationToken {
  @override
  void cancel() {}
}

final class _Blank extends Fake implements PdfDocument {
  @override
  final List<PdfPage> pages = [_Page()];

  @override
  Future<void> dispose() async {}
}

void main() {
  late Directory dir;
  var pdfium = false;
  String? why;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    dir = Directory.systemTemp.createTempSync('niman_pdf_cover_');
    // pdfrx asks the platform for a folder to keep its fonts in.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => dir.path,
        );
    try {
      final probe = File(p.join(dir.path, 'probe.pdf'))
        ..writeAsBytesSync(_pdf());
      final document = await openPdfCover(probe.path);
      await document.dispose();
      pdfium = true;
    } on Object catch (error) {
      why = '$error';
    }
  });
  tearDownAll(() => dir.deleteSync(recursive: true));

  String write(String name, Uint8List bytes) {
    final file = File(p.join(dir.path, name))..writeAsBytesSync(bytes);
    return file.path;
  }

  bool skipped() {
    if (!pdfium) markTestSkipped('pdfium is not available here: $why');
    return !pdfium;
  }

  test('page 1 is drawn at the cover size, on white', () async {
    if (skipped()) return;
    final path = write('a.pdf', _pdf(pages: 3));
    final pixels = (await renderPdfCover(path, CoverAbort()))!;
    // A4 fits 480 high, in a box 640 wide.
    expect((pixels.width, pixels.height), (339, 480));
    final jpeg = encodeCoverJpegHere(pixels);
    final (cr, cg, cb) = jpegPixel(jpeg, 170, 170);
    expect(cr, greaterThan(200));
    expect(cg, lessThan(60));
    expect(cb, lessThan(60));
    final (wr, wg, wb) = jpegPixel(jpeg, 3, 3);
    expect([wr, wg, wb], everyElement(greaterThan(250)));
  });

  test('the document is closed', () async {
    if (skipped()) return;
    final counting = _Counting();
    final path = write('b.pdf', _pdf());
    await renderPdfCover(path, CoverAbort(), open: counting.open);
    expect((counting.opened, counting.closed), (1, 1));
  });

  test('the document is closed when the word was raised', () async {
    if (skipped()) return;
    final counting = _Counting();
    final path = write('c.pdf', _pdf());
    final abort = CoverAbort()..raise();
    expect(await renderPdfCover(path, abort, open: counting.open), isNull);
    expect((counting.opened, counting.closed), (1, 1));
  });

  test('a file that is no PDF is none', () async {
    if (skipped()) return;
    final path = write('d.pdf', Uint8List.fromList('not a pdf'.codeUnits));
    expect(await renderPdfCover(path, CoverAbort()), isNull);
  });

  test('a file that is not there is a failure that may pass', () async {
    if (skipped()) return;
    expect(
      renderPdfCover(p.join(dir.path, 'gone.pdf'), CoverAbort()),
      throwsA(isA<FileSystemException>()),
    );
    final outcome = await makeCover(
      CoverTask(
        path: p.join(dir.path, 'gone.pdf'),
        kind: BookKind.pdf,
        abort: CoverAbort(),
      ),
    );
    expect(outcome.didFail, isTrue);
  });

  test('a PDF comes as a JPEG', () async {
    if (skipped()) return;
    final outcome = await makeCover(
      CoverTask(
        path: write('e.pdf', _pdf()),
        kind: BookKind.pdf,
        abort: CoverAbort(),
      ),
    );
    expect(jpegSize(outcome.bytes!), (339, 480));
  });

  group('what pdfium says of the file', () {
    // These need no pdfium: the opener answers.
    Future<PdfDocument> Function(String) refusing(PdfException error) =>
        (_) async => throw error;

    Future<void> expectVerdict(PdfException error, {required bool none}) async {
      final path = p.join(dir.path, 'verdict.pdf');
      File(path).writeAsBytesSync([1, 2, 3]);
      final render = renderPdfCover(path, CoverAbort(), open: refusing(error));
      if (none) {
        expect(await render, isNull);
      } else {
        await expectLater(render, throwsA(same(error)));
      }
    }

    test("a format, a password and a security error are the file's", () async {
      await expectVerdict(const PdfException('format', 3), none: true);
      await expectVerdict(const PdfException('password', 4), none: true);
      await expectVerdict(const PdfException('security', 5), none: true);
      await expectVerdict(const PdfPasswordException('password'), none: true);
    });

    test('any other error, or none, may pass and is not kept', () async {
      await expectVerdict(const PdfException('unknown'), none: false);
      await expectVerdict(const PdfException('file', 2), none: false);
      await expectVerdict(const PdfException('unknown', 1), none: false);
      await expectVerdict(const PdfException('page', 6), none: false);
    });

    test('a page that does not render is a failure that may pass', () async {
      final path = p.join(dir.path, 'blank.pdf');
      File(path).writeAsBytesSync([1, 2, 3]);
      await expectLater(
        renderPdfCover(path, CoverAbort(), open: (_) async => _Blank()),
        throwsA(isA<StateError>()),
      );
    });

    test('a render stopped by the word is not a failure of the file', () async {
      final path = p.join(dir.path, 'stopped.pdf');
      File(path).writeAsBytesSync([1, 2, 3]);
      final abort = CoverAbort();
      final cover = renderPdfCover(
        path,
        abort,
        open: (_) async {
          abort.raise();
          return _Blank();
        },
      );
      expect(await cover, isNull);
    });
  });
}
