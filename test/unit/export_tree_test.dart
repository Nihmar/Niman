// Exporting a folder (or the library) as one zip (#24): the Markdown zip,
// the HTML zip with its relative links and pictures, and cancellation.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/process_run.dart';
import 'package:niman/src/export/export_tree.dart';
import 'package:niman/src/export/export_tree_pages.dart';
import 'package:niman/src/export/files/convert_messages.dart' show ConvertHold;
import 'package:niman/src/export/pdf_webview.dart';
import 'package:niman/src/export/whiteboard_pictures.dart';
import 'package:path/path.dart' as p;

import '../support/unreadable_note.dart';

/// The engine's stand-in for a folder's PDF run: writes the page itself as
/// the "PDF", so the test can read what the page was. Top-level, so the
/// spawned isolate may take it — a closure cannot cross the boundary.
Future<ProcessAnswer> _printPage(
  String exe,
  List<String> args, {
  Duration? timeout,
  int? outputLimit,
}) async {
  final pdf = args
      .firstWhere((arg) => arg.startsWith('--print-to-pdf='))
      .substring('--print-to-pdf='.length);
  final html = Uri.parse(args.last).toFilePath();
  await File(pdf).writeAsString('PDF\n${await File(html).readAsString()}');
  return (exit: 0, stdout: '');
}

/// The engine's stand-in for a run in which one page does not print: the
/// page that says `FAILME` makes the engine exit with an error.
Future<ProcessAnswer> _printUnlessMarked(
  String exe,
  List<String> args, {
  Duration? timeout,
  int? outputLimit,
}) async {
  final html = Uri.parse(args.last).toFilePath();
  if ((await File(html).readAsString()).contains('FAILME')) {
    return (exit: 1, stdout: 'cannot print');
  }
  return await _printPage(
    exe,
    args,
    timeout: timeout,
    outputLimit: outputLimit,
  );
}

/// The engine's stand-in for a page that never prints: a real process that
/// outlives the test unless it is killed, the way a stuck browser does.
Future<ProcessAnswer> _printHanging(
  String exe,
  List<String> args, {
  Duration? timeout,
  int? outputLimit,
}) async {
  File(_hangStarted).writeAsStringSync('started');
  final answer = await runProcess(
    Platform.isWindows ? 'ping' : 'sleep',
    Platform.isWindows ? ['-n', '300', '127.0.0.1'] : ['300'],
    timeout: timeout,
  );
  File(_hangEnded).writeAsStringSync('${answer.exit}');
  return answer;
}

final String _hangStarted = p.join(
  Directory.systemTemp.path,
  'niman_tree_hang.started',
);
final String _hangEnded = p.join(
  Directory.systemTemp.path,
  'niman_tree_hang.ended',
);

/// The engine's stand-in for a print a pause cuts short: the first attempt at
/// the page that says `PAUSEFAIL` waits for the test's word and then fails;
/// the second prints.
Future<ProcessAnswer> _printPauseFail(
  String exe,
  List<String> args, {
  Duration? timeout,
  int? outputLimit,
}) async {
  final html = Uri.parse(args.last).toFilePath();
  if ((await File(html).readAsString()).contains('PAUSEFAIL')) {
    final attempts = File(_attempts);
    final first = !attempts.existsSync();
    attempts.writeAsStringSync(first ? '1' : '2');
    if (first) {
      File(_hangStarted).writeAsStringSync('started');
      while (!File(_released).existsSync()) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      return (exit: 1, stdout: 'interrupted');
    }
  }
  return await _printPage(
    exe,
    args,
    timeout: timeout,
    outputLimit: outputLimit,
  );
}

final String _attempts = p.join(
  Directory.systemTemp.path,
  'niman_tree_hang.attempts',
);
final String _released = p.join(
  Directory.systemTemp.path,
  'niman_tree_hang.released',
);

/// Why the symlink tests do not run here, when the platform refuses to make
/// a symbolic link — Windows without the privilege, for one.
final String? _symlinkSkip = () {
  final dir = Directory.systemTemp.createTempSync('niman_link_');
  try {
    Link(p.join(dir.path, 'probe')).createSync(dir.path);
    return null;
  } on FileSystemException {
    return 'a symbolic link cannot be created here';
  } finally {
    dir.deleteSync(recursive: true);
  }
}();

/// Why the case test does not run here: a disk that folds case (Windows,
/// macOS by default) holds `a.md` and `a.MD` as one file. Probed where the
/// tests make their library.
final String? _caseFoldSkip = () {
  final dir = Directory.systemTemp.createTempSync('niman_case_');
  try {
    File(p.join(dir.path, 'probe')).createSync();
    return File(p.join(dir.path, 'PROBE')).existsSync()
        ? 'this disk folds case: a.md and a.MD are one file'
        : null;
  } finally {
    dir.deleteSync(recursive: true);
  }
}();

void main() {
  // A desktop that prints with an engine it finds (Linux, Windows): on a
  // Mac host the system WebView would print instead.
  setUp(() => debugSystemWebViewPrints = false);
  tearDown(() => debugSystemWebViewPrints = null);

  late Directory lib;
  late String notes;
  late String zip;

  setUp(() async {
    lib = await Directory.systemTemp.createTemp('niman_tree_');
    notes = p.join(lib.path, 'Notes');
    await Directory(p.join(notes, 'sub')).create(recursive: true);
    await Directory(p.join(lib.path, '.niman')).create(recursive: true);
    await File(p.join(lib.path, '.niman', 'settings.json')).writeAsString('{}');
    // Outside the exported folder: its links become text, not links.
    await File(p.join(lib.path, 'Top.md')).writeAsString('# Top\n');
    await File(p.join(notes, 'a.md')).writeAsString(
      '# A\n\n'
      'See [[b]] and [[sub/c#Part|cee]].\n\n'
      'Out: [[Top]].\n\n'
      '![p](photo.png)\n',
    );
    await File(p.join(notes, 'b.md')).writeAsString('# B\n');
    await File(p.join(notes, 'sub', 'c.md')).writeAsString('# C\n\n## Part\n');
    await File(p.join(notes, 'photo.png')).writeAsBytes(<int>[1, 2, 3]);
    zip = p.join(lib.path, 'out.zip');
  });

  tearDown(() async {
    if (lib.existsSync()) await lib.delete(recursive: true);
  });

  /// The zip's files, by name, their text decoded.
  Future<Map<String, String>> contents() async {
    final archive = ZipDecoder().decodeBytes(await File(zip).readAsBytes());
    return <String, String>{
      for (final file in archive.files)
        if (file.isFile) file.name: utf8.decode(file.content as List<int>),
    };
  }

  test('the Markdown zip mirrors the folder, dot folders out', () async {
    await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.markdown,
      language: 'en',
    );
    final files = await contents();
    expect(files.keys, containsAll(<String>['a.md', 'b.md', 'sub/c.md']));
    expect(files.keys.any((name) => name.contains('.niman')), isFalse);
    expect(files['a.md'], contains('[[b]]'));
  });

  // #1615: the isolate that writes the archive draws nothing, and asks.
  test('a folder carries the whiteboards its notes embed', () async {
    await File(p.join(notes, 'Trip.canvas')).writeAsString('{}');
    await File(p.join(notes, 'd.md')).writeAsString('![[Trip.canvas]]\n');
    final whiteboards = WhiteboardPictures(
      (path) async => Uint8List.fromList([1, 2, 3]),
    );
    addTearDown(whiteboards.dispose);
    await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.html,
      language: 'en',
      whiteboards: whiteboards,
    );
    expect(
      (await contents())['d.html'],
      contains('data:image/png;base64,AQID'),
    );

    final book = p.join(lib.path, 'book.epub');
    await TreeExport.run(
      dir: notes,
      zipPath: book,
      format: ExportTreeFormat.epub,
      language: 'en',
      whiteboards: whiteboards,
    );
    final entries = ZipDecoder().decodeBytes(await File(book).readAsBytes());
    final chapter = entries.files.firstWhere(
      (f) => f.name.endsWith('/d.xhtml'),
    );
    expect(utf8.decode(chapter.content as List<int>), contains('<img'));
    expect(entries.files.where((f) => f.name.endsWith('.png')), isNotEmpty);
  });

  // #1455: the marked rows, notes and folders from several places, in one
  // zip, named by where they are under the folder that holds them all.
  test('a selection of notes and folders is one zip (#1455)', () async {
    await TreeExport.run(
      dir: lib.path,
      zipPath: zip,
      format: ExportTreeFormat.markdown,
      language: 'en',
      paths: ['Notes/sub', 'Notes/a.md', 'Top.md'],
    );
    final files = await contents();
    expect(files.keys.toSet(), {
      'Notes/a.md',
      'Notes/sub/c.md',
      'Top.md',
    }, reason: 'b.md and the picture were not marked');
  });

  test('a selection is named under the folder that holds it all', () async {
    await TreeExport.run(
      dir: lib.path,
      zipPath: zip,
      format: ExportTreeFormat.markdown,
      language: 'en',
      paths: ['Notes/b.md', 'Notes/sub'],
    );
    final files = await contents();
    expect(files.keys.toSet(), {'b.md', 'sub/c.md'});
  });

  test(
    'a selection in HTML links its notes, and leaves the rest as text',
    () async {
      await TreeExport.run(
        dir: lib.path,
        zipPath: zip,
        format: ExportTreeFormat.html,
        language: 'en',
        paths: ['Notes/a.md', 'Notes/b.md'],
      );
      final files = await contents();
      expect(files.keys.toSet(), {'a.html', 'b.html'});
      // [[b]] is in the export, [[sub/c]] is not.
      expect(files['a.html'], contains('href="b.html"'));
      expect(files['a.html'], isNot(contains('c.html')));
    },
  );

  // #1547: the names of a selection are relative to the folder that holds it
  // all, and so is what the pages read: the heading a link lands on, and the
  // picture the engine fetches.
  test('a selection in one folder finds its headings and pictures', () async {
    File(p.join(notes, 'from.md'))
        .writeAsStringSync('[[to#Issue #12]]\n\n![p](shot.png)\n');
    File(p.join(notes, 'to.md')).writeAsStringSync('# Issue #12\n');
    File(p.join(notes, 'shot.png')).writeAsBytesSync([1, 2, 3]);
    final root = ExportTreePages.walkSelection(lib.path, [
      'Notes/from.md',
      'Notes/to.md',
      'Notes/shot.png',
    ]);
    final page = ExportTreePages.built(
      '[[to#Issue #12]]\n\n![p](shot.png)\n',
      'from.md',
      root,
      'en',
      '.pdf',
      embedPictures: true,
    ).html;
    expect(page, contains(Uri.file(p.join(notes, 'shot.png')).toString()));
    expect(page, contains('href="to.pdf#issue-12"'));
  });

  test('what is gone, or hidden, is left out of a selection', () async {
    await TreeExport.run(
      dir: lib.path,
      zipPath: zip,
      format: ExportTreeFormat.markdown,
      language: 'en',
      paths: ['Notes/b.md', 'Gone.md', '.niman'],
    );
    final files = await contents();
    expect(files.keys.toSet(), {'b.md'});
  });

  test('the HTML zip makes a page a note, and copies the rest', () async {
    await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.html,
      language: 'en',
    );
    final files = await contents();
    expect(
      files.keys,
      containsAll(<String>['a.html', 'b.html', 'sub/c.html', 'photo.png']),
    );
    expect(files.keys, isNot(contains('a.md')));
    // A picture stored once, beside the page that shows it.
    expect(files['photo.png'], isNot(contains('<html')));
  });

  test('the pages link relatively, and a link outside is text', () async {
    await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.html,
      language: 'en',
    );
    final a = (await contents())['a.html']!;
    expect(a, contains('href="b.html"'));
    expect(a, contains('href="sub/c.html#part"'));
    expect(a, contains('src="photo.png"'));
    // `[[Top]]` is outside the exported folder: highlighted text, not a
    // link to a page the zip does not hold.
    expect(a, contains('<span class="wikilink">Top</span>'));
    expect(a, isNot(contains('Top.html')));
  });

  test('a link to a file in another folder points at its copy', () async {
    // #1278, #1279: the note sits in one folder, the PDF in another, and
    // both links name the PDF by its file name alone, as Niman writes them.
    await Directory(p.join(notes, 'attachments')).create();
    await File(p.join(notes, 'attachments', 'target.pdf'))
        .writeAsBytes(<int>[37, 80, 68, 70]);
    await File(p.join(lib.path, 'outside.pdf')).writeAsBytes(<int>[1]);
    await File(p.join(notes, 'sub', 'reader.md')).writeAsString(
      'Wiki [[target.pdf]], aliased [[target.pdf#page=3|page 3]].\n\n'
      'Markdown [the pdf](target.pdf) and [p. 3](target.pdf#page=3).\n\n'
      'Gone [[missing.pdf]], outside [[outside.pdf]], '
      'and [away](outside.pdf).\n',
    );
    await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.html,
      language: 'en',
    );
    final files = await contents();
    expect(files.keys, contains('attachments/target.pdf'));
    final page = files['sub/reader.html']!;
    expect(
      page,
      contains('<a class="wikilink" href="../attachments/target.pdf">'),
    );
    expect(
      page,
      contains('href="../attachments/target.pdf#page=3">page 3</a>'),
    );
    expect(page, contains('<a href="../attachments/target.pdf">the pdf</a>'));
    expect(page, contains('<a href="../attachments/target.pdf#page=3">'));
    // A file the zip does not hold keeps what it is today: a wikilink is
    // highlighted text, a Markdown link the href the note wrote.
    expect(page, contains('<span class="wikilink">missing.pdf</span>'));
    expect(page, contains('<span class="wikilink">outside.pdf</span>'));
    expect(page, contains('<a href="outside.pdf">away</a>'));
  });

  test(
    'a link to a heading with a # in its text lands on that heading',
    () async {
      await File(p.join(notes, 'sub', 'c.md')).writeAsString(
        '# C\n\n## Part\n\n### Deep\n\n## Issue #12\n\n## Issue #12\n',
      );
      await File(p.join(notes, 'd.md')).writeAsString(
        '[[sub/c#Issue #12]] [[sub/c#Part#Deep]] [[sub/c#Part]] [[sub/c#Nope #1]]\n',
      );
      await TreeExport.run(
        dir: notes,
        zipPath: zip,
        format: ExportTreeFormat.html,
        language: 'en',
      );
      final d = (await contents())['d.html']!;
      expect(
        d,
        contains('href="sub/c.html#issue-12"'),
        reason: 'whole heading',
      );
      expect(d, contains('href="sub/c.html#deep"'), reason: 'a path');
      expect(d, contains('href="sub/c.html#part"'));
      expect(
        d,
        contains('href="sub/c.html"'),
        reason: 'a heading the page lacks leaves the link on the page',
      );
    },
  );

  test('two notes whose names differ only by case get one page each', () async {
    // `a.md` is in the fixture. On a case-sensitive disk `a.MD` is a
    // second note whose stem is the same file name, and the zip cannot
    // hold one overwriting the other (E7).
    await File(p.join(notes, 'a.MD')).writeAsString('# Upper\n');
    await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.html,
      language: 'en',
    );
    final files = await contents();
    // Path order puts `a.MD` first: it keeps the name, `a.md` is numbered.
    expect(files['a.html'], contains('Upper'));
    expect(files['a-2.html'], contains('>A</h1>'));
  }, skip: _caseFoldSkip);

  test('names that differ only by case are kept apart', () {
    // The naming of the test above, on every disk: the tree is built in
    // memory, so it may hold the pair a case-folding disk cannot.
    final tree = ExportTreePages.index(notes, <ExportTreeEntry>[
      for (final rel in <String>['A.md', 'a.MD', 'a.md', 'b.md'])
        (abs: p.join(notes, rel), rel: rel, isDir: false),
    ]);
    // The first in path order keeps the stem; each later one is numbered
    // rather than take a case variant of a name already given.
    expect(tree.names, <String, String>{
      'A.md': 'A',
      'a.MD': 'a-2',
      'a.md': 'a-3',
      'b.md': 'b',
    });
  });

  test('a picture in the wrong case still resolves when unique', () async {
    await File(p.join(notes, 'Vector.SVG')).writeAsBytes(<int>[1, 2, 3]);
    await File(p.join(notes, 'case.md')).writeAsString('![p](vector.svg)\n');
    await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.html,
      language: 'en',
    );
    // The note lookup is case-insensitive; the picture's is too, when one
    // file answers (E7).
    expect((await contents())['case.html'], contains('src="Vector.SVG"'));
  });

  test('a PDF folder needs an engine', () async {
    await expectLater(
      TreeExport.run(
        dir: notes,
        zipPath: zip,
        format: ExportTreeFormat.pdf,
        language: 'en',
      ),
      throwsA(isA<TreeExportNoEngine>()),
    );
    expect(File(zip).existsSync(), isFalse);
  });

  test('a # or ? in a name is escaped in the page URL', () {
    // The tree is built in memory: Windows refuses a `?` in a file name,
    // and the escaping is the page's, not the disk's.
    final tree = ExportTreePages.index(notes, <ExportTreeEntry>[
      for (final rel in <String>['links.md', 'q?x.md', 'weird#one.png'])
        (abs: p.join(notes, rel), rel: rel, isDir: false),
    ]);
    final page = ExportTreePages.page(
      'See [[q?x]].\n\n![w](weird#one.png)\n',
      'links.md',
      tree,
      'en',
      '.html',
    );
    // `#` and `?` are URI delimiters: left alone they would make the URL a
    // fragment, and the file it names would be dead (#63 review, L3).
    expect(page, contains('href="q%3Fx.html"'));
    expect(page, contains('src="weird%23one.png"'));
  });

  test('a symbolic link adds no entry to an export', () async {
    // A folder and a file living outside the exported tree.
    final outside = Directory(p.join(lib.path, 'outside'))
      ..createSync(recursive: true);
    await File(p.join(outside.path, 'leak.md')).writeAsString('# Leak\n');
    // A link to that folder, wearing a normal name inside the export…
    Link(p.join(notes, 'linked')).createSync(outside.path);
    // …and a link straight to the file.
    Link(p.join(notes, 'leak.md')).createSync(p.join(outside.path, 'leak.md'));

    await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.markdown,
      language: 'en',
    );
    final files = await contents();
    // The link is not walked into, so nothing outside the folder is carried.
    expect(files.keys.any((name) => name.startsWith('linked/')), isFalse);
    expect(files.keys.any((name) => name.contains('leak')), isFalse);
  }, skip: _symlinkSkip);

  test('a link cycle in the export folder does not recurse', () async {
    // A link back at the export root: following it lists the root again,
    // forever.
    Link(p.join(notes, 'loop')).createSync(notes);

    await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.markdown,
      language: 'en',
    );
    // Reaching this line is the walk terminating; the link is not an entry.
    final files = await contents();
    expect(files.keys.any((name) => name.startsWith('loop')), isFalse);
  }, skip: _symlinkSkip);

  test('an empty folder is in every zip', () async {
    await Directory(p.join(notes, 'empty')).create();
    await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.html,
      language: 'en',
    );
    final archive = ZipDecoder().decodeBytes(await File(zip).readAsBytes());
    expect(
      archive.files.any(
        (file) => !file.isFile && file.name.startsWith('empty'),
      ),
      isTrue,
    );
  });

  test('a PDF folder embeds its pictures in the page', () async {
    await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.pdf,
      language: 'en',
      engine: '/usr/bin/chromium',
      runner: _printPage,
    );
    final files = await contents();
    expect(files.keys, containsAll(<String>['a.pdf', 'b.pdf', 'sub/c.pdf']));
    // The page is printed from a scratch directory, where the zip's
    // pictures are not: relative, every one of them would be broken
    // (#63 review, H1). A `file:` URL points at the tree itself.
    expect(files['a.pdf'], contains('src="file:'));
    expect(files['a.pdf'], contains('photo.png'));
    expect(files['a.pdf'], isNot(contains('src="photo.png"')));
    // The links point at the PDFs the zip holds.
    expect(files['a.pdf'], contains('href="b.pdf"'));
  });

  test('a note with a broken byte still exports, decoded leniently', () async {
    // `# Broken`, one byte of it not UTF-8: the app reads such a note, so
    // the export does too, instead of failing the whole folder (E9) — the
    // byte read as its Windows-1252 character, as every path reads it.
    await File(p.join(notes, 'broken.md')).writeAsBytes(<int>[
      0x23,
      0x20,
      0x42,
      0x72,
      0xFF,
      0x6F,
      0x6B,
      0x65,
      0x6E,
      0x0A,
    ]);
    await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.html,
      language: 'en',
    );
    final files = await contents();
    expect(files.keys, contains('broken.html'));
    expect(files['broken.html'], contains('Br\u00FFoken'));
    // The book's chapters take the same read.
    zip = p.join(lib.path, 'book.epub');
    await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.epub,
      language: 'en',
    );
    expect(
      (await contents())['OEBPS/text/broken.xhtml'],
      contains('Br\u00FFoken'),
    );
  });

  /// The unreadable note the failure tests use: listed in the walk, and
  /// failing when it is read — the way a permission error would.
  Future<void> brokenNote() async {
    await makeUnreadable(p.join(notes, 'broken.md'));
  }

  test(
    'a note that cannot be read is left out of the zip, and named',
    () async {
      await brokenNote();
      for (final format in [ExportTreeFormat.markdown, ExportTreeFormat.html]) {
        final result = await TreeExport.run(
          dir: notes,
          zipPath: zip,
          format: format,
          language: 'en',
        );
        expect(result.failures.map((failure) => failure.path), ['broken.md']);
        expect(result.failures.single.reason, isNotEmpty);
        final files = await contents();
        expect(files.keys.any((name) => name.startsWith('broken')), isFalse);
        // The others are in it, and the archive reads whole.
        expect(
          files.keys,
          contains(format == ExportTreeFormat.html ? 'b.html' : 'b.md'),
        );
        expect(result.written, files.length);
      }
    },
  );

  test('a note that does not print is left out of a PDF zip', () async {
    await File(p.join(notes, 'bad.md')).writeAsString('# Bad\n\nFAILME\n');
    final result = await TreeExport.run(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.pdf,
      language: 'en',
      engine: 'engine',
      runner: _printUnlessMarked,
    );
    expect(result.failures.map((failure) => failure.path), ['bad.md']);
    final files = await contents();
    expect(files.keys, containsAll(<String>['a.pdf', 'b.pdf', 'sub/c.pdf']));
    expect(files.keys, isNot(contains('bad.pdf')));
  });

  test('a zip in which nothing could be written is a failure', () async {
    final only = await Directory(p.join(lib.path, 'Only')).create();
    await makeUnreadable(p.join(only.path, 'broken.md'));
    await expectLater(
      TreeExport.run(
        dir: only.path,
        zipPath: zip,
        format: ExportTreeFormat.markdown,
        language: 'en',
      ),
      throwsA(
        isA<TreeExportNothingWritten>().having(
          (error) => error.failures.single.path,
          'path',
          'broken.md',
        ),
      ),
    );
    // What failed is not an export: no archive is left.
    expect(File(zip).existsSync(), isFalse);
  });

  test('a failed EPUB export leaves no archive behind', () async {
    await brokenNote();
    final epub = p.join(lib.path, 'book.epub');
    await expectLater(
      TreeExport.run(
        dir: notes,
        zipPath: epub,
        format: ExportTreeFormat.epub,
        language: 'en',
      ),
      throwsA(predicate<Object>((error) => '$error'.contains('broken.md'))),
    );
    // A book with a chapter missing is not that book: it fails whole, and the
    // failure path used to close it — a whole, readable EPUB holding the
    // chapters written before it — and leave it there.
    expect(File(epub).existsSync(), isFalse);
  });

  test('a cancelled export leaves no zip behind', () async {
    // Enough entries that the isolate is still writing when the cancel
    // lands.
    for (var at = 0; at < 300; at++) {
      await File(p.join(notes, 'n$at.md'))
          .writeAsString('# Note $at\n\n${'parola ' * 200}\n');
    }
    final export = await TreeExport.start(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.markdown,
      language: 'en',
    );
    final started = Completer<void>();
    void listener() {
      if (export.progress.value != null && !started.isCompleted) {
        started.complete();
      }
    }

    export.progress.addListener(listener);
    await started.future.timeout(const Duration(seconds: 30));
    export.progress.removeListener(listener);
    await export.cancel();

    await expectLater(export.done, throwsA(isA<ExportCancelled>()));
    expect(File(zip).existsSync(), isFalse);
  });

  test('a stop in the middle of a print kills the engine at once', () async {
    for (final mark in [_hangStarted, _hangEnded]) {
      if (File(mark).existsSync()) File(mark).deleteSync();
    }
    final export = await TreeExport.start(
      dir: notes,
      zipPath: zip,
      format: ExportTreeFormat.pdf,
      language: 'en',
      engine: 'engine',
      runner: _printHanging,
    );
    final stopwatch = Stopwatch()..start();
    while (!File(_hangStarted).existsSync()) {
      if (stopwatch.elapsed > const Duration(seconds: 60)) fail('no print');
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    await export.cancel();
    await expectLater(export.done, throwsA(isA<ExportCancelled>()));
    // The engine's process was killed — it ended with a killed process's
    // exit code, not its own timeout — and the isolate came back on its own,
    // not killed after the grace a cancel gives it.
    expect(export.killed, isFalse);
    expect(File(_hangEnded).existsSync(), isTrue);
    expect(int.parse(File(_hangEnded).readAsStringSync()), isNot(0));
    expect(File(zip).existsSync(), isFalse);
  });

  group('a pause', () {
    void forget() {
      for (final mark in [_hangStarted, _attempts, _released]) {
        if (File(mark).existsSync()) File(mark).deleteSync();
      }
    }

    setUp(forget);
    tearDown(forget);

    Future<void> reaches(TreeExport export, ConvertHold state) {
      final reached = Completer<void>();
      void listener() {
        if (export.hold.value == state && !reached.isCompleted) {
          reached.complete();
        }
      }

      export.hold.addListener(listener);
      listener();
      return reached.future
          .timeout(const Duration(seconds: 60))
          .whenComplete(() => export.hold.removeListener(listener));
    }

    test('holds the zip between two entries, and resume goes on', () async {
      for (var at = 0; at < 300; at++) {
        await File(p.join(notes, 'n$at.md')).writeAsString('# Note $at\n');
      }
      final export = await TreeExport.start(
        dir: notes,
        zipPath: zip,
        format: ExportTreeFormat.markdown,
        language: 'en',
      );
      export.pause();
      await reaches(export, ConvertHold.waiting);
      expect(export.isPaused, isTrue);
      export.resume();
      final result = await export.done.timeout(const Duration(seconds: 60));
      expect(result.failures, isEmpty);
      final names = {
        for (final file in ZipDecoder().decodeBytes(
          File(zip).readAsBytesSync(),
        ))
          file.name,
      };
      expect(names, contains('n299.md'));
      expect(names, contains('sub/c.md'));
    });

    test('a stop frees a held zip', () async {
      final export = await TreeExport.start(
        dir: notes,
        zipPath: zip,
        format: ExportTreeFormat.markdown,
        language: 'en',
      );
      export.pause();
      await reaches(export, ConvertHold.waiting);
      await export.cancel();
      await expectLater(export.done, throwsA(isA<ExportCancelled>()));
      expect(export.killed, isFalse);
    });

    test('a print the pause cut short is tried again, not left out', () async {
      await File(p.join(notes, 'b.md')).writeAsString('# B\n\nPAUSEFAIL\n');
      final export = await TreeExport.start(
        dir: notes,
        zipPath: zip,
        format: ExportTreeFormat.pdf,
        language: 'en',
        engine: 'engine',
        runner: _printPauseFail,
      );
      while (!File(_hangStarted).existsSync()) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      export.pause();
      // The isolate has heard it while it waits on the engine; only then does
      // the engine fail.
      await reaches(export, ConvertHold.heard);
      File(_released).writeAsStringSync('go');
      await reaches(export, ConvertHold.waiting);
      export.resume();
      final result = await export.done.timeout(const Duration(seconds: 60));
      expect(result.failures, isEmpty);
      expect(File(_attempts).readAsStringSync(), '2');
      final names = {
        for (final file in ZipDecoder().decodeBytes(
          File(zip).readAsBytesSync(),
        ))
          file.name,
      };
      expect(names, containsAll(['a.pdf', 'b.pdf', 'sub/c.pdf']));
    });
  });
}
