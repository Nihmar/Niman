// A folder as one PDF (#1457): the page that is printed — its contents, its
// notes in order, their ids and the links between them — and its limits.
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/process_run.dart';
import 'package:niman/src/export/export_tree.dart';
import 'package:niman/src/export/export_tree_pages.dart';
import 'package:niman/src/export/export_tree_pdf.dart';
import 'package:niman/src/export/files/convert_stop.dart';
import 'package:niman/src/export/files/export_failure.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:path/path.dart' as p;

import '../support/unreadable_note.dart';

/// The engine's stand-in: the page itself as the "PDF". Top-level, so the
/// isolate may take it.
Future<ProcessAnswer> _printPage(
  String exe,
  List<String> args, {
  Duration? timeout,
  int? outputLimit,
}) async {
  final pdf = args
      .firstWhere((arg) => arg.startsWith('--print-to-pdf='))
      .substring('--print-to-pdf='.length);
  await File(Uri.parse(args.last).toFilePath()).copy(pdf);
  return (exit: 0, stdout: '');
}

Future<ProcessAnswer> _printNothing(
  String exe,
  List<String> args, {
  Duration? timeout,
  int? outputLimit,
}) async => (exit: 1, stdout: '');

void main() {
  setUp(() => debugSystemWebViewPrints = false);
  tearDown(() => debugSystemWebViewPrints = null);

  late Directory tmp;
  late String notes;
  late String pdf;

  Future<void> note(String path, String text) async {
    final file = File(p.joinAll([notes, ...path.split('/')]));
    await file.parent.create(recursive: true);
    await file.writeAsString(text);
  }

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('niman_one_pdf_');
    notes = p.join(tmp.path, 'Trip & more');
    pdf = p.join(tmp.path, 'out.pdf');
    await Directory(notes).create();
  });
  tearDown(() => tmp.delete(recursive: true));

  Future<TreeExportResult> export({
    ProcessRunner runner = _printPage,
    bool kanban = false,
  }) => TreeExport.run(
    dir: notes,
    zipPath: pdf,
    format: ExportTreeFormat.onePdf,
    language: 'en',
    engine: 'browser',
    runner: runner,
    kanban: kanban,
  );

  test('every note in order, each a section, after the contents', () async {
    await note('b.md', 'No title.\n');
    await note('a.md', '# Alpha\n');
    await note('sub/deep/c.md', '# C <1>\n');
    await note('index.md', '# Home\n');
    final result = await export();
    expect(result.written, 4);
    final page = await File(pdf).readAsString();
    // The folder's own page first, then the tree's order.
    final sections = RegExp(
      '<section class="chapter" id="(n[0-9]+)">\n<h1[^>]*>([^<]*)',
    ).allMatches(page);
    expect(sections.map((m) => m[2]), hasLength(4));
    expect(sections.first[2], 'Home');
    expect(
      sections.map((m) => m[2]),
      containsAll(['Alpha', 'b', 'C &lt;1&gt;']),
    );
    expect(page, contains('break-before: page'));
    // The contents name the document, the folders and each section.
    final contents = page.substring(
      page.indexOf('<nav class="contents">'),
      page.indexOf('</nav>'),
    );
    expect(contents, contains('<h1>Trip &amp; more</h1>'));
    expect(contents, contains('<li>sub\n<ul>\n<li>deep\n<ul>\n'));
    int count(String tag) => tag.allMatches(contents).length;
    expect(count('<ul>'), count('</ul>'));
    // As an EPUB's do: a note by its title, or its file's name.
    for (final (i, name) in ['index', 'a', 'b', 'c'].indexed) {
      expect(sections.elementAt(i)[1], 'n${i + 1}');
      expect(contents, contains('<a href="#n${i + 1}">$name</a>'));
    }
    expect(page.indexOf('</nav>'), lessThan(page.indexOf('<section')));
  });

  test('links lead inside the document, and no two ids are one', () async {
    await note(
      'a.md',
      '# Same\n\n[[b]] [[b#Same|w]] [m](b.md#The%20Storm) [here](#same) '
          '[[b#^spot]] [[Nowhere]] [web](https://example.org/x#y)\n\n'
          'Foot[^1].\n\n[^1]: One.\n',
    );
    await note(
      'b.md',
      '# Same\n\n## The Storm\n\nHere. ^spot\n\nFoot[^1].\n\n[^1]: Two.\n\n'
          '```mermaid\nflowchart LR\n  A --> B\n```\n',
    );
    await export();
    final page = await File(pdf).readAsString();
    final ids = [
      for (final match in RegExp(r'\sid="([^"]*)"').allMatches(page)) match[1],
    ];
    expect(ids.toSet(), hasLength(ids.length));
    final targets = [
      for (final match in RegExp('href="#([^"]*)"').allMatches(page))
        Uri.decodeComponent(match[1]!),
      for (final match in RegExp(r'url\(#([^)]*)\)').allMatches(page))
        match[1]!,
    ];
    expect(targets.where((target) => !ids.contains(target)), isEmpty);
    expect(targets, containsAll(['n2', 'n2-same', 'n2-the-storm', 'n1-same']));
    expect(targets.where((t) => t.contains('spot')), hasLength(1));
    expect(page, contains('href="https://example.org/x#y"'));
    expect(page, isNot(contains('note:')));
  });

  test('a board stands up in the document, and pictures are files', () async {
    await note('board.md', '---\ntype: kanban\n---\n\n## Now\n\n- [ ] One\n');
    await note('a.md', '![p](photo.png)\n');
    await File(p.join(notes, 'photo.png')).writeAsBytes([1, 2, 3]);
    await export(kanban: true);
    final page = await File(pdf).readAsString();
    expect(page, contains('class="kanban-column"'));
    expect(page, contains('grid-template-columns'));
    expect(page, contains('src="file:'));
    // One sheet for them all: nothing lies on its side.
    expect(page, isNot(contains(PdfPaper.a4Landscape.cssSize)));
  });

  test('a note that cannot be read is left out and named', () async {
    await note('a.md', '# A\n');
    await note('b.md', '# B\n');
    await makeUnreadable(p.join(notes, 'b.md'));
    final result = await export();
    expect(result.written, 1);
    expect(result.failures.single.path, 'b.md');
    final page = await File(pdf).readAsString();
    expect(page, isNot(contains('href="#n2"')));
  });

  test('a print that fails leaves no file, nor does an empty folder', () async {
    await expectLater(export(), throwsA(isA<TreeExportNoChapters>()));
    await note('a.md', '# A\n');
    await expectLater(
      export(runner: _printNothing),
      throwsA(
        isA<TreeExportNothingWritten>().having(
          (error) => error.failures.single.kind,
          'kind',
          ExportFailureKind.print,
        ),
      ),
    );
    expect(File(pdf).existsSync(), isFalse);
  });

  test('notes past what one PDF holds are refused', () async {
    await note('a.md', 'word ' * 1000);
    final events = ReceivePort();
    addTearDown(events.close);
    final document = ExportTreePdf(
      tree: ExportTreePages.walk(notes),
      title: 'T',
      language: 'en',
      engine: 'browser',
      runner: _printPage,
      kanban: false,
      paper: PaperSize.a4,
      events: events.sendPort,
      stop: ConvertStop(),
      maxBytes: 1000,
    );
    await expectLater(
      document.write(pdf, (_, _, _) {}),
      throwsA(isA<TreeExportTooLarge>()),
    );
    expect(File(pdf).existsSync(), isFalse);
  });
}
