// One note's PDF (#63): the engine's file when it prints, an error when
// nothing can.
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/export/export_pdf.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/links/held_pictures.dart';
import 'package:path/path.dart' as p;

final class _Prints implements PdfPrinter {
  new();

  /// The last page handed over, what was beside it, and the sheet it was
  /// printed on.
  String? page;
  List<String>? files;
  PdfPaper? paper;

  @override
  Future<bool> get canPrint async => true;

  @override
  Future<PdfOutcome> print(
    String htmlPath,
    String pdfPath, {
    PdfPaper paper = PdfPaper.a4,
  }) async {
    page = await File(htmlPath).readAsString();
    files = [
      for (final entry in Directory(p.dirname(htmlPath)).listSync())
        p.basename(entry.path),
    ];
    this.paper = paper;
    await File(pdfPath).writeAsBytes(<int>[1, 2, 3, 4]);
    return const PdfPrinted();
  }
}

/// A machine with nothing to print with: its [print] is never reached, and
/// [calls] is how the tests know it.
final class _NoEngine implements PdfPrinter {
  new();

  /// How many times a page was handed over.
  int calls = 0;

  @override
  Future<bool> get canPrint async => false;

  @override
  Future<PdfOutcome> print(
    String htmlPath,
    String pdfPath, {
    PdfPaper paper = PdfPaper.a4,
  }) async {
    calls++;
    return const PdfNoEngine();
  }
}

void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.current.createTemp('niman_export_pdf_');
  });

  tearDown(() async {
    if (root.existsSync()) await root.delete(recursive: true);
  });

  test('a printed file is the payload', () async {
    final result = await exportNotePdf(
      text: '# T\n',
      title: 'A title',
      path: 'Notes/T.md',
      root: root.path,
      language: 'en',
      printer: _Prints(),
    );
    expect(result.selectable, isTrue);
    expect(result.payload.name, 'T.pdf');
    expect(result.payload.mimeType, 'application/pdf');
    expect(result.payload.bytes, Uint8List.fromList(<int>[1, 2, 3, 4]));
  });

  test('no engine and nothing to draw with is an error', () async {
    final printer = _NoEngine();
    await expectLater(
      exportNotePdf(
        text: 'x\n',
        title: 'x',
        path: 'Notes/x.md',
        root: root.path,
        language: 'en',
        printer: printer,
      ),
      throwsA(isA<NoPdfEngine>()),
    );
    // A printer that cannot print is never handed a page: the note's HTML
    // was not built for nothing.
    expect(printer.calls, 0);
  });

  test('a printed note reports the printing stage', () async {
    final stages = <PdfExportStage>[];
    final result = await exportNotePdf(
      text: '# T\n',
      title: 'A title',
      path: 'Notes/T.md',
      root: root.path,
      language: 'en',
      printer: _Prints(),
      onProgress: (report) => stages.add(report.stage),
    );
    expect(result.selectable, isTrue);
    expect(stages, [PdfExportStage.printing]);
  });

  test('a cancel during the print writes nothing', () async {
    await expectLater(
      exportNotePdf(
        text: '# T\n',
        title: 'A title',
        path: 'Notes/T.md',
        root: root.path,
        language: 'en',
        printer: _Prints(),
        isCancelled: () => true,
      ),
      throwsA(isA<PdfExportCancelled>()),
    );
  });

  test('pictures in memory are in the page, the only file there', () async {
    // Longer than a piece the writer encodes at a time, and no multiple of
    // three bytes: the pieces are one base64 text.
    final big = Uint8List.fromList(
      List.generate((3 << 16) + 100001, (at) => at * 7 % 251),
    );
    final small = Uint8List.fromList([1, 2, 3, 4]);
    TransferableTypedData held(Uint8List bytes) =>
        TransferableTypedData.fromList([bytes]);
    final printer = _Prints();
    final result = await exportNotePdf(
      text:
          '# Citt\u00e0 \u20ac\n\n![[assets/big.jpg]]\n\n'
          '![s](my%20files/s.png) and ![[assets/big.jpg]]\n\n'
          '![a](a.avif) ![g](gone.png)\n',
      title: 'T',
      path: 'T.md',
      root: root.path,
      language: 'en',
      printer: printer,
      held: HeldPictures({
        'assets/big.jpg': held(big),
        'my files/s.png': held(small),
        'a.avif': held(small),
      }),
    );
    expect(result.selectable, isTrue);
    expect(printer.files, ['page.html']);
    final page = printer.page!;
    expect(page, contains('Citt\u00e0 \u20ac'));
    final sources = [
      for (final match in RegExp('<img [^>]*src="([^"]*)"').allMatches(page))
        match[1],
    ];
    final jpeg = 'data:image/jpeg;base64,${base64.encode(big)}';
    expect(sources, [
      jpeg,
      'data:image/png;base64,AQIDBA==',
      jpeg,
      'data:image/avif;base64,AQIDBA==',
      'gone.png',
    ]);
    expect(page, isNot(contains('niman-picture')));
  });

  test('slides print one 16:9 section each, the notes left out', () async {
    final printer = _Prints();
    await exportNotePdf(
      text: 'ignored: the slides are what prints',
      title: 'Deck',
      path: 'Deck.md',
      root: root.path,
      language: 'en',
      printer: printer,
      slides: const ['# One', '## Two'],
    );
    expect(printer.paper, PdfPaper.slides);
    final page = printer.page!;
    expect('<section class="slide">'.allMatches(page), hasLength(2));
    expect(page, contains('@page { size: 254.000mm 142.875mm; margin: 0; }'));
    expect(page, isNot(contains('ignored')));
  });

  test('a task item prints as its box, without the bullet (#1186)', () async {
    final printer = _Prints();
    await exportNotePdf(
      text: '- [ ] open\n- [x] done\n',
      title: 'Tasks',
      path: 'Notes/Tasks.md',
      root: root.path,
      language: 'en',
      printer: printer,
    );
    final page = printer.page!;
    // The page's style takes the bullet off a task item by this class. The
    // rule is matched as a rule, so reformatting it is no test failure.
    expect(
      RegExp(r'li\.task-list-item\s*\{[^}]*list-style:\s*none').hasMatch(page),
      isTrue,
      reason: "the page carries no rule taking a task item's bullet off",
    );
    expect(
      page,
      contains(
        '<li class="task-list-item"><input type="checkbox" disabled="" /> '
        'open</li>',
      ),
    );
    expect(
      page,
      contains(
        '<li class="task-list-item"><input type="checkbox" checked="" '
        'disabled="" /> done</li>',
      ),
    );
  });
}
