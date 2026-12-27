// The steps of a run on their real engines (#1548): a library on disk, the
// files each step makes, where they land, what the index is told, and what a
// retry runs again.
//
// HTML is written in pieces, and a space between two would be a word of
// the page: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:archive/archive_io.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/convert/convert_choices.dart';
import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_runner.dart';
import 'package:niman/src/convert/convert_sources.dart';
import 'package:niman/src/convert/convert_spec.dart';
import 'package:niman/src/convert/convert_step.dart';
import 'package:niman/src/convert/convert_steps.dart';
import 'package:niman/src/convert/note_file_builder.dart';
import 'package:niman/src/convert/page_epub_export.dart';
import 'package:niman/src/convert/page_epub_job.dart';
import 'package:niman/src/convert/steps/book_step.dart';
import 'package:niman/src/convert/steps/build_cut_by_pause.dart';
import 'package:niman/src/convert/steps/loose_notes_step.dart';
import 'package:niman/src/convert/steps/one_note_step.dart';
import 'package:niman/src/convert/steps/page_file_step.dart';
import 'package:niman/src/convert/steps/tree_step.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/export/epub_note.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:niman/src/import/html/html_conversion.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart' show XmlDocument;

import '../fakes/epub_builder.dart';
import '../support/no_temp_folder.dart';
import '../support/unreadable_note.dart';

final class _Prints implements PdfPrinter {
  new();

  @override
  Future<bool> get canPrint async => true;

  @override
  Future<PdfOutcome> print(
    String htmlPath,
    String pdfPath, {
    PdfPaper paper = PdfPaper.a4,
  }) async {
    await File(pdfPath).writeAsBytes(<int>[1, 2, 3, 4]);
    return const PdfPrinted();
  }
}

const String _page =
    '<html><head><title>Page</title></head><body><article><h1>Page</h1>'
    '<p>Some text of the page.</p></article></body></html>';

/// A run that was paused while the step was at work, as the system's own
/// save dialog does to an app on Android.
final class _Host implements ConvertStepHost {
  new();

  @override
  int pauses = 0;

  @override
  bool get stopRequested => false;

  @override
  Future<void> whileHeld() async {}

  @override
  void progress(int done, int total, String current, {double? part}) {}
}

void main() {
  group('the bar of a page made a PDF', () {
    test('goes on from where the conversion left it', () {
      expect(
        secondHalfOf(const PdfExportProgress(stage: PdfExportStage.printing)),
        0.5,
      );
      expect(
        secondHalfOf(
          const PdfExportProgress(
            stage: PdfExportStage.drawing,
            done: 5,
            total: 10,
          ),
        ),
        0.75,
      );
      expect(
        secondHalfOf(
          const PdfExportProgress(
            stage: PdfExportStage.drawing,
            done: 10,
            total: 10,
          ),
        ),
        1,
      );
    });
  });

  late Directory tmp;
  late String root;
  late String outside;
  late List<String> told;
  late List<String> saved;
  late bool dismiss;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('niman_steps_');
    root = p.join(tmp.path, 'lib');
    outside = p.join(tmp.path, 'outside');
    await Directory(p.join(root, 'Trips', 'Deep')).create(recursive: true);
    await Directory(outside).create();
    await File(p.join(root, 'a.md')).writeAsString('# A\n');
    await File(p.join(root, 'Trips', 'b.md')).writeAsString('# B\n');
    await File(p.join(root, 'Trips', 'Deep', 'c.md')).writeAsString('# C\n');
    told = [];
    saved = [];
    dismiss = false;
  });

  tearDown(() => tmp.delete(recursive: true));

  ConvertEnv env({
    String? outsideFolder,
    EpubNoteExport epub = exportNoteEpub,
    PageEpubExport? pageEpub,
    ConvertBook? book,
  }) => ConvertEnv(
    root: root,
    libraryName: 'Lib',
    language: 'en',
    words: (chapter: 'Chapter {n}', opening: 'Opening', contents: 'Contents'),
    builder: NoteFileBuilder(
      pdfPrinter: _Prints(),
      epubExport: epub,
      language: 'en',
      paper: PaperSize.a4,
      kanban: false,
      pageEpub: pageEpub,
    ),
    engine: null,
    attachments: 'attachments',
    linkType: LinkType.wikilink,
    readNote: (path) => File(p.join(root, path)).readAsString(),
    readNoteBytes: (path) => File(p.join(root, path)).readAsBytes(),
    wrote: (files) async => told.addAll(files),
    indexMade: ({required made, required note, attachments}) async {
      told.add(made);
    },
    saveFile:
        ({
          required name,
          required bytes,
          required mimeType,
          required dialogTitle,
          initialDirectory,
        }) async {
          if (dismiss) return null;
          final path = p.join(outside, name);
          await File(path).writeAsBytes(bytes);
          saved.add(path);
          return path;
        },
    startFolder: null,
    outsideFolder: outsideFolder,
    book: book,
  );

  Future<ConvertReport> run(
    ConvertChoices choices, {
    String? outsideFolder,
    ConvertEnv? with_,
  }) {
    final specs = ConvertSpecs.of(
      choices,
      root: root,
      libraryName: 'Lib',
      selectionName: 'Selection',
    );
    final runner = ConvertRunner(
      ConvertSteps.of(specs, with_ ?? env(outsideFolder: outsideFolder)),
    );
    return runner.run();
  }

  ConvertChoices choices(ConvertSources sources, {bool pdf = false}) =>
      ConvertChoices.start(sources, pdfAvailable: pdf);

  ConvertSources notes(List<String> paths, {List<String> folders = const []}) =>
      ConvertSources.fromLibrary([
        for (final path in paths) (path: path, isDir: false),
        for (final folder in folders) (path: folder, isDir: true),
      ], root: root);

  group("a project's Manuscript is its book (#1594)", () {
    const text =
        '---\ntitle: The Tides\ntype: manuscript\n---\n'
        '# Part one\n\n## The keeper\n\nShe comes[^1-1].\n\n* * *\n\n'
        'Dark[^2-1].\n\n[^1-1]: one\n\n[^2-1]: two\n\n## The harbour\n\nEnd.\n';

    Future<Uint8List> convert(ConvertNoteFormat format) async {
      final report = await run(
        choices(notes(['a.md']))
            .withNoteFormat(format)
            .withWhere(ConvertWhere.outside),
        with_: env(book: (note: 'a.md', at: 'Tides/Tides.md', text: text)),
      );
      expect(report.failures, isEmpty);
      return File(saved.single).readAsBytesSync();
    }

    test('an EPUB with its parts and chapters, named as the project', () async {
      final zip = ZipDecoder().decodeBytes(
        await convert(ConvertNoteFormat.epub),
      );
      expect(p.basename(saved.single), 'Tides.epub');
      String file(String name) => utf8.decode(
        zip.files.firstWhere((file) => file.name.endsWith(name)).content,
      );
      expect(file('content.opf'), contains('The Tides'));
      final nav = file('nav.xhtml');
      expect(RegExp(r'>([^<>\s][^<>]*)</a>').allMatches(nav).map((m) => m[1]), [
        'Part one',
        'The keeper',
        'The harbour',
      ]);
      // The chapters are in the part's own list.
      expect(
        nav.indexOf('<ol>', nav.indexOf('Part one')),
        lessThan(nav.indexOf('The keeper')),
      );
      final pages = [
        for (final page in zip.files)
          if (page.name.endsWith('.xhtml')) utf8.decode(page.content),
      ];
      for (final page in pages) {
        XmlDocument.parse(page);
        final ids = [
          for (final id in RegExp(r'\sid="([^"]*)"').allMatches(page)) id[1],
        ];
        expect(ids.toSet(), hasLength(ids.length));
      }
      expect(pages.where((page) => page.contains('<hr')), hasLength(1));
    });

    test('Markdown, one text', () async {
      expect(utf8.decode(await convert(ConvertNoteFormat.markdown)), text);
      expect(p.basename(saved.single), 'Tides.md');
    });
  });

  group('several notes, loose', () {
    for (final where in [ConvertWhere.library, ConvertWhere.outside]) {
      final place = where == ConvertWhere.library
          ? 'the library folder picked'
          : 'the folder picked outside the app';
      String picked() =>
          where == ConvertWhere.library ? p.join(root, 'Out') : outside;
      Future<ConvertReport> convertInto(ConvertSources sources) => run(
        choices(sources)
            .withNoteFormat(ConvertNoteFormat.markdown)
            .withWhere(where)
            .withFolder('Out'),
        outsideFolder: outside,
      );
      Map<String, String> filesIn(String folder) => {
        for (final file in Directory(folder).listSync(recursive: true))
          if (file is File)
            p.posix.joinAll(p.split(p.relative(file.path, from: folder))): file
                .readAsStringSync(),
      };

      test('selected, go straight into $place, over nothing there', () async {
        // The folder is the user's, a subfolder of the same name included.
        Directory(p.join(picked(), 'Trips')).createSync(recursive: true);
        File(p.join(picked(), 'A.md')).writeAsStringSync('mine');
        File(p.join(picked(), 'Trips', 'b.md')).writeAsStringSync('mine too');
        final report = await convertInto(notes(['a.md', 'Trips/b.md']));
        expect(report.converted, 2);
        expect(report.failures, isEmpty);
        expect(filesIn(picked()), {
          'A.md': 'mine',
          'a 2.md': '# A\n',
          'Trips/b.md': 'mine too',
          'Trips/b 2.md': '# B\n',
        });
        expect(report.landings.single.path, picked());
        expect(report.landings.single.isFolder, isTrue);
        expect(told.toSet(), {
          p.join(picked(), 'a 2.md'),
          p.join(picked(), 'Trips', 'b 2.md'),
        });
      });

      test('selected, that all fail leave $place as it was', () async {
        Directory(picked()).createSync();
        Directory(p.join(root, 'Work')).createSync();
        await makeUnreadable(p.join(root, 'Work', 'd.md'));
        await makeUnreadable(p.join(root, 'Trips', 'b.md'));
        File(p.join(root, 'Trips', 'Deep', 'c.md')).deleteSync();
        final report = await convertInto(
          notes(const [], folders: ['Trips', 'Work']).withFolderNotes(2),
        );
        expect(report.converted, 0);
        expect(report.failures, hasLength(2));
        // Even empty, it is not the run's to remove; the subfolders are.
        expect(Directory(picked()).existsSync(), isTrue);
        expect(Directory(picked()).listSync(), isEmpty);
      });
    }

    test('beside the originals, each in its own folder', () async {
      final sources = notes(['a.md', 'Trips/b.md']);
      final report = await run(
        choices(sources)
            .withNoteFormat(ConvertNoteFormat.html)
            .withWhere(ConvertWhere.beside),
      );
      expect(report.converted, 2);
      expect(File(p.join(root, 'a.html')).existsSync(), isTrue);
      expect(File(p.join(root, 'Trips', 'b.html')).existsSync(), isTrue);
    });

    test('outside the app, in a new folder at the place picked', () async {
      final report = await run(
        choices(
          notes(const [], folders: ['Trips']),
        ).withSources(notes(const [], folders: ['Trips']).withFolderNotes(2)),
        outsideFolder: outside,
      );
      expect(report.converted, 2);
      expect(File(p.join(outside, 'Trips', 'b.html')).existsSync(), isTrue);
      expect(
        File(p.join(outside, 'Trips', 'Deep', 'c.html')).existsSync(),
        isTrue,
      );
    });

    test(
      'a note that cannot be read fails alone, and a retry is for it',
      () async {
        await makeUnreadable(p.join(root, 'Trips', 'b.md'));
        final sources = notes(const [], folders: ['Trips']).withFolderNotes(2);
        final choice = choices(sources)
            .withNoteFormat(ConvertNoteFormat.html)
            .withWhere(ConvertWhere.library);
        final report = await run(choice);
        expect(report.converted, 1);
        expect(report.failures.single.name, 'Trips/b.md');
        expect(report.failures.single.reason, ConvertReason.file);
        final retries = report.retries;
        expect(retries, hasLength(1));
        // The same folder, the same names: nothing new is made for `c`.
        final again = await ConvertRunner(retries).run();
        expect(again.converted, 0);
        expect(again.failures.single.name, 'Trips/b.md');
        final folders = [
          for (final entry in Directory(root).listSync())
            if (entry is Directory) p.basename(entry.path),
        ];
        expect(folders, contains('Trips 2'));
        expect(folders, isNot(contains('Trips 3')));
      },
    );
  });

  group('several notes, one zip or one book', () {
    test('a zip outside the app, never over another', () async {
      final sources = notes(['a.md', 'Trips/b.md']);
      final zip = choices(sources)
          .withNoteFormat(ConvertNoteFormat.html)
          .withHow(ConvertHow.zip);
      final first = await run(zip, outsideFolder: outside);
      final second = await run(zip, outsideFolder: outside);
      expect(first.converted, 1);
      expect(p.basename(first.landings.single.path), 'Selection.zip');
      expect(p.basename(second.landings.single.path), 'Selection (2).zip');
      final archive = ZipDecoder().decodeBytes(
        File(first.landings.single.path).readAsBytesSync(),
      );
      expect(archive.files.map((f) => f.name), containsAll(['a.html']));
    });

    test('one PDF is made where the system prints (#1457)', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      debugSystemWebViewPrints = true;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channel = MethodChannel(webViewPdfChannel);
      messenger.setMockMethodCallHandler(channel, (call) async {
        final arguments = (call.arguments as Map).cast<String, String>();
        await File(arguments['htmlPath']!).copy(arguments['pdfPath']!);
        return null;
      });
      addTearDown(() {
        debugSystemWebViewPrints = null;
        messenger.setMockMethodCallHandler(channel, null);
      });
      final sources = notes(['a.md', 'Trips/b.md']);
      final report = await run(
        choices(sources, pdf: true)
            .withHow(ConvertHow.book)
            .withWhere(ConvertWhere.library)
            .withFolder('Trips'),
      );
      expect(report.converted, 1);
      final made = report.landings.single.path;
      expect(p.basename(made), 'Selection.pdf');
      expect(
        File(made).readAsStringSync(),
        allOf(contains('<h1 id="n1-a">'), contains('<h1 id="n2-b">')),
      );
    });

    test('a book in the library is published under a free name', () async {
      final sources = notes(['a.md', 'Trips/b.md']);
      final book = choices(sources)
          .withNoteFormat(ConvertNoteFormat.epub)
          .withHow(ConvertHow.book)
          .withWhere(ConvertWhere.library)
          .withFolder('Trips');
      final first = await run(book);
      final second = await run(book);
      expect(p.basename(first.landings.single.path), 'Selection.epub');
      expect(p.basename(second.landings.single.path), isNot('Selection.epub'));
      expect(File(first.landings.single.path).existsSync(), isTrue);
      expect(told, contains(first.landings.single.path));
      // The hidden staging file is gone.
      expect(
        Directory(p.join(root, 'Trips'))
            .listSync()
            .where((e) => p.basename(e.path).startsWith('.')),
        isEmpty,
      );
    });
  });

  group('one note', () {
    test('through the save dialog', () async {
      final report = await run(
        choices(notes(['a.md'])).withNoteFormat(ConvertNoteFormat.html),
      );
      expect(report.isPlainSuccess, isTrue);
      expect(saved.single, p.join(outside, 'a.html'));
      expect(report.drawn, isFalse);
    });

    test('a dismissed dialog is silent', () async {
      dismiss = true;
      final report = await run(
        choices(notes(['a.md'])).withNoteFormat(ConvertNoteFormat.html),
      );
      expect(report.isSilent, isTrue);
    });

    test('into a library folder, under a name no file has', () async {
      final choice = choices(notes(['a.md']))
          .withNoteFormat(ConvertNoteFormat.markdown)
          .withWhere(ConvertWhere.library)
          .withFolder('Trips');
      final first = await run(choice);
      expect(p.basename(first.landings.single.path), isNot('a_1.md'));
      expect(File(first.landings.single.path).existsSync(), isTrue);
      final again = await run(choice);
      expect(p.basename(again.landings.single.path), isNot('a.md'));
      expect(told, hasLength(2));
    });

    test('a PDF the engine printed', () async {
      final report = await run(
        choices(
          notes(['a.md']),
          pdf: true,
        ).withNoteFormat(ConvertNoteFormat.pdf),
      );
      expect(File(saved.single).readAsBytesSync(), [1, 2, 3, 4]);
      expect(report.converted, 1);
    });
  });

  group('books and pages', () {
    test('a book made into notes beside it', () async {
      Directory(p.join(root, 'Books')).createSync();
      writeTestEpub(
        p.join(root, 'Books', 'dune.epub'),
        chapters: [
          (path: 'c1.xhtml', body: '<h1>One</h1><p>First chapter.</p>'),
          (path: 'c2.xhtml', body: '<h1>Two</h1><p>Second chapter.</p>'),
        ],
      );
      final sources = ConvertSources.fromLibrary(const [
        (path: 'Books/dune.epub', isDir: false),
      ], root: root);
      final report = await run(choices(sources).withWhere(ConvertWhere.beside));
      expect(report.converted, 1);
      expect(report.failures, isEmpty);
      expect(
        Directory(p.join(root, 'Books', 'A Test Book')).existsSync(),
        isTrue,
      );
      expect(told, isNotEmpty);
    });

    test('a file that is no book fails alone, and can be retried', () async {
      final bad = p.join(root, 'bad.epub');
      File(bad).writeAsStringSync('not a zip');
      final good = p.join(root, 'good.html');
      File(good).writeAsStringSync(_page);
      final sources = ConvertSources.fromFiles([bad, good], root: root);
      final report = await run(
        choices(sources).withWhere(ConvertWhere.library),
      );
      expect(report.converted, 1);
      expect(report.failures.single.reason, ConvertReason.notABook);
      expect(report.retries, hasLength(1));
    });

    test('a page made a note in the library', () async {
      final page = p.join(outside, 'page.html');
      File(page).writeAsStringSync(_page);
      final sources = ConvertSources.fromFiles([page], root: root);
      final report = await run(choices(sources).withFolder('Trips'));
      expect(report.converted, 1);
      expect(report.failures, isEmpty);
      expect(
        Directory(p.join(root, 'Trips'))
            .listSync()
            .map((e) => p.basename(e.path)),
        contains('Page.md'),
      );
    });

    group('several pages made EPUBs', () {
      ConvertSources pages(List<String> names, {String text = _page}) {
        final from = Directory(p.join(tmp.path, 'from'))..createSync();
        return ConvertSources.fromFiles([
          for (final name in names)
            (File(
              p.join(from.path, '$name.html'),
            )..writeAsStringSync(text)).path,
        ], root: root);
      }

      List<String> namesIn(String folder) => [
        for (final entry in Directory(folder).listSync())
          p.basename(entry.path),
      ]..sort();

      for (final where in [ConvertWhere.library, ConvertWhere.outside]) {
        final place = where == ConvertWhere.library
            ? 'the library folder picked'
            : 'the folder picked outside the app';
        String picked() =>
            where == ConvertWhere.library ? p.join(root, 'Books') : outside;
        ConvertChoices into(ConvertSources sources) =>
            choices(sources)
                .withPageFormat(ConvertPageFormat.epub)
                .withWhere(where)
                .withFolder('Books');

        test('go straight into $place, over nothing there', () async {
          Directory(p.join(root, 'Books')).createSync();
          final first = await run(
            into(pages(['one', 'two'])),
            outsideFolder: outside,
          );
          expect(first.converted, 2);
          // Two pages of one title: two files, and no folder.
          expect(namesIn(picked()), ['Page.epub', 'Page_1.epub']);
          expect(first.landings.map((l) => l.path).toSet(), {
            p.join(picked(), 'Page.epub'),
            p.join(picked(), 'Page_1.epub'),
          });
          expect(first.landings.map((l) => l.isFolder), [false, false]);
          expect(saved, isEmpty);
          expect(told, where == ConvertWhere.library ? hasLength(2) : isEmpty);
          // The user's own file, of a name the next run would take.
          final own = File(p.join(picked(), 'Page.epub'))
            ..writeAsStringSync('mine');
          await run(into(pages(['one', 'two'])), outsideFolder: outside);
          expect(own.readAsStringSync(), 'mine');
          expect(namesIn(picked()), [
            'Page.epub',
            'Page_1.epub',
            'Page_2.epub',
            'Page_3.epub',
          ]);
        });

        test('that fail or are stopped leave $place as it was', () async {
          Directory(p.join(root, 'Books')).createSync();
          File(p.join(picked(), 'mine.txt')).writeAsStringSync('mine');
          final sources = pages(['one', 'two']);
          for (final page in sources.pages) {
            File(page.path).deleteSync();
          }
          final failed = await run(into(sources), outsideFolder: outside);
          expect(failed.converted, 0);
          expect(failed.failures, hasLength(2));
          expect(namesIn(picked()), ['mine.txt']);

          // Retry goes to the same place, with no folder made for it.
          pages(['one', 'two']);
          final again = await ConvertRunner(failed.retries).run();
          expect(again.converted, 2);
          expect(namesIn(picked()), ['Page.epub', 'Page_1.epub', 'mine.txt']);

          // Stopped as the second page starts: the first file stays.
          final runner = ConvertRunner(
            ConvertSteps.of(
              ConvertSpecs.of(
                into(pages(['one', 'two'])),
                root: root,
                libraryName: 'Lib',
                selectionName: 'Selection',
              ),
              env(outsideFolder: outside),
            ),
          );
          runner.progress.addListener(() {
            if (runner.progress.value.done == 1) unawaited(runner.stop());
          });
          final stopped = await runner.run();
          expect(stopped.end, ConvertRunEnd.stopped);
          expect(stopped.converted, 1);
          expect(namesIn(picked()), [
            'Page.epub',
            'Page_1.epub',
            'Page_2.epub',
            'mine.txt',
          ]);
          expect(File(p.join(picked(), 'mine.txt')).readAsStringSync(), 'mine');
        });
      }
    });

    test('several books made notes keep a folder each, by title', () async {
      Directory(p.join(root, 'Books')).createSync();
      for (final name in ['dune', 'emma']) {
        writeTestEpub(
          p.join(outside, '$name.epub'),
          chapters: [
            (path: 'c1.xhtml', body: '<h1>One</h1><p>First chapter.</p>'),
            (path: 'c2.xhtml', body: '<h1>Two</h1><p>Second chapter.</p>'),
          ],
        );
      }
      final report = await run(
        choices(
          ConvertSources.fromFiles([
            p.join(outside, 'dune.epub'),
            p.join(outside, 'emma.epub'),
          ], root: root),
        ).withWhere(ConvertWhere.library).withFolder('Books'),
      );
      expect(report.converted, 2);
      expect(
        Directory(p.join(root, 'Books'))
            .listSync()
            .map((entry) => p.basename(entry.path))
            .toSet(),
        {'A Test Book', 'A Test Book 2'},
      );
    });
  });

  group('a page made an EPUB, in memory', () {
    const png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3];
    const jpg = [0xFF, 0xD8, 0xFF, 0xE0, 4, 5, 6];
    const gif = [0x47, 0x49, 0x46, 0x38, 0x39, 0x61, 7, 8, 9];

    /// Writes [html] and its pictures as a browser saves a page.
    String save(String name, String html) {
      final folder = Directory(p.join(tmp.path, 'saved', 'my files'))
        ..createSync(recursive: true);
      File(p.join(folder.path, 'a b.png')).writeAsBytesSync(png);
      File(p.join(folder.path, 'copy.png')).writeAsBytesSync(png);
      File(p.join(folder.path, 'c.jpg')).writeAsBytesSync(jpg);
      final page = File(p.join(tmp.path, 'saved', name))
        ..writeAsStringSync(html);
      return page.path;
    }

    final pictures =
        '<p><img src="my%20files/a%20b.png" alt="local"> '
        '<img src="my%20files/copy.png" alt="shared"> '
        '<img src="my%20files/a%20b.png" alt="again"> '
        '<img src="data:image/gif;base64,${base64.encode(gif)}" alt="data"> '
        '<img src="my%20files/c.jpg" alt="other"> '
        '<img src="gone.png" alt="gone"></p>';
    String article() => save(
      'article.html',
      '<html><head><title>Citt\u00e0 vista</title>'
          '<link rel="canonical" href="https://example.org/x">'
          '<meta name="author" content="Ada"></head><body><article>'
          '<h1>Citt\u00e0 vista</h1><p>See <a href="#end">the end</a>.</p>'
          '<h2>First</h2>$pictures<h2 id="end">Last</h2><p>Done.</p>'
          '</article></body></html>',
    );
    String novel() {
      final text = '<p>${'lorem ipsum dolor ' * 500}</p>';
      return save(
        'novel.html',
        '<html lang="en"><head><title>The Novel</title>'
            '<meta name="author" content="Ada"></head><body>'
            '<h1>The Novel</h1><ul><li><a href="#c1">Chapter 1</a></li>'
            '<li><a href="#c2">Chapter 2</a></li>'
            '<li><a href="#c3">Chapter 3</a></li></ul>'
            '<h2 id="c1">Chapter 1</h2>$text'
            '<h2 id="c2">Chapter 2</h2>$pictures$text'
            '<h2 id="c3">Chapter 3</h2>$text</body></html>',
      );
    }

    PageFileStep step(String page, {bool asBook = false, ConvertEnv? with_}) =>
        PageFileStep(
          PageFileSpec(
            source: ConvertSources.fromFiles([page], root: root).pages.single,
            format: ConvertNoteFormat.epub,
            where: ConvertWhere.outside,
            folder: '',
            oneOfSeveral: false,
            asBook: asBook,
          ),
          with_ ?? env(),
        );

    /// The container's entries, but for the moment it was made at.
    Map<String, List<int>> entries(List<int> epub) => {
      for (final file in ZipDecoder().decodeBytes(epub).files)
        file.name: file.name.endsWith('.opf')
            ? utf8.encode(
                utf8
                    .decode(file.content)
                    .replaceFirst(RegExp('modified">[^<]*<'), 'modified"><'),
              )
            : file.content,
    };

    /// The book the page made when it was converted into a note on the disk
    /// first, and the note exported.
    Future<Map<String, List<int>>> onDisk(
      String page, {
      required bool asBook,
    }) async {
      final library = Directory(p.join(tmp.path, 'scratch'))..createSync();
      final conversion = await HtmlConversion.start(
        source: page,
        libraryRoot: library.path,
        parent: '',
        attachments: 'attachments',
        linkType: LinkType.wikilink,
        book: asBook ? HtmlBookSplit.oneNote : null,
      );
      final note = (await conversion.done).made;
      final built = await exportNoteEpub(
        text: File(p.join(library.path, note)).readAsStringSync(),
        title: p.basenameWithoutExtension(note),
        path: note,
        root: library.path,
        language: 'en',
      );
      return entries(built.bytes);
    }

    for (final asBook in [false, true]) {
      final kind = asBook ? 'a book' : 'an article';
      test(
        '$kind: no temp file, and the book the note on the disk made',
        () async {
          final page = asBook ? novel() : article();
          final before = await onDisk(page, asBook: asBook);
          final result = await withoutTempFolder(
            () => step(page, asBook: asBook).run(_Host()),
          );
          expect(result.failures.map((failure) => failure.detail), isEmpty);
          expect(result.converted, 1);
          final book = File(saved.single);
          expect(
            p.basename(book.path),
            asBook ? 'The Novel.epub' : 'Citt\u00e0 vista.epub',
          );
          final made = entries(book.readAsBytesSync());
          expect(made.keys, before.keys);
          for (final name in before.keys) {
            expect(made[name], before[name], reason: name);
          }
          // Each picture once, in the page's order; a missing one is left out.
          expect(made['OEBPS/images/img-1.png'], png);
          expect(made['OEBPS/images/img-2.gif'], gif);
          expect(made['OEBPS/images/img-3.jpg'], jpg);
          expect(
            made.keys.where((name) => name.startsWith('OEBPS/images/')),
            hasLength(3),
          );
          final text = [
            for (final name in made.keys)
              if (name.startsWith('OEBPS/text/')) utf8.decode(made[name]!),
          ].join();
          expect('<img '.allMatches(text), hasLength(5));
          expect(text, contains(asBook ? 'lorem ipsum' : 'See '));
          final package = utf8.decode(made['OEBPS/content.opf']!);
          expect(package, contains('Ada'));
          expect(Directory(outside).listSync(), hasLength(1));
        },
      );
    }

    test(
      'the single worker makes the same book as the separate steps',
      () async {
        final page = article();
        final before = await onDisk(page, asBook: false);
        final result = await withoutTempFolder(
          () => step(page, with_: env(pageEpub: exportPageEpub)).run(_Host()),
        );
        expect(result.failures.map((failure) => failure.detail), isEmpty);
        expect(result.converted, 1);
        final book = File(saved.single);
        expect(p.basename(book.path), 'Citt\u00e0 vista.epub');
        final made = entries(book.readAsBytesSync());
        expect(made.keys, before.keys);
        for (final name in before.keys) {
          expect(made[name], before[name], reason: name);
        }
        expect(Directory(outside).listSync(), hasLength(1));
      },
    );

    test('pages of one title made at once are a file each', () async {
      Directory(p.join(root, 'Books')).createSync();
      final sources = ConvertSources.fromFiles([
        for (var i = 0; i < 6; i++)
          save(
            'same $i.html',
            '<html><head><title>Same</title></head><body><article>'
                '<h1>Same</h1><p>Page $i.</p></article></body></html>',
          ),
      ], root: root);
      final report = await ConvertRunner([
        for (final page in sources.pages)
          PageFileStep(
            PageFileSpec(
              source: page,
              format: ConvertNoteFormat.epub,
              where: ConvertWhere.library,
              folder: 'Books',
              oneOfSeveral: true,
              asBook: false,
            ),
            env(pageEpub: exportPageEpub),
          ),
      ], concurrency: 4).run();
      expect(report.failures.map((failure) => failure.detail), isEmpty);
      expect(report.converted, 6);
      final made = [
        for (final entry in Directory(p.join(root, 'Books')).listSync())
          p.basename(entry.path),
      ];
      expect(made, hasLength(6));
      expect(made.every((name) => name.endsWith('.epub')), isTrue);
      expect({
        for (final outcome in report.outcomes)
          outcome.result.landings.single.path,
      }, hasLength(6));
    });

    test('a build cut short by a pause is made again, pictures too', () async {
      final host = _Host();
      var builds = 0;
      final result = await step(
        article(),
        with_: env(
          epub:
              ({
                required text,
                required title,
                required path,
                required root,
                required language,
                linkSource,
                whiteboards,
                isCancelled,
                fences = const {},
                kanban = false,
                held,
              }) {
                if (builds++ == 0) {
                  // The pictures were already handed over.
                  held!.take();
                  host.pauses++;
                  throw StateError('the system took the work away');
                }
                return exportNoteEpub(
                  text: text,
                  title: title,
                  path: path,
                  root: root,
                  language: language,
                  held: held,
                );
              },
        ),
      ).run(host);
      expect(result.failures.map((failure) => failure.detail), isEmpty);
      expect(builds, 2);
      final made = entries(File(saved.single).readAsBytesSync());
      expect(made['OEBPS/images/img-1.png'], png);
      expect(made['OEBPS/images/img-3.jpg'], jpg);
    });

    // The page's own fetch of the picture, then the one the book tries when
    // the page kept its address.
    for (final (fetch, during) in [
      (1, 'the page is read'),
      (2, 'the book is built'),
    ]) {
      test('stopped while $during, leaves nothing', () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        final asked = Completer<void>();
        var asks = 0;
        server.listen((request) async {
          if (++asks == fetch) {
            // Never answered: a download that has to be cut.
            asked.complete();
            return;
          }
          request.response.statusCode = HttpStatus.notFound;
          await request.response.close();
        });
        final page = save(
          'web.html',
          '<title>Web</title><p>Text '
              '<img src="http://127.0.0.1:${server.port}/a.png" alt="w"></p>',
        );
        final running = step(page);
        await withoutTempFolder(() async {
          final result = running.run(_Host());
          await asked.future.timeout(const Duration(seconds: 30));
          await running.stop();
          final stopped = await result;
          expect(stopped.converted, 0);
          expect(stopped.failures, isEmpty);
        });
        expect(saved, isEmpty);
        expect(Directory(outside).listSync(), isEmpty);
      });
    }
  });

  group('a save that fails', () {
    test('is a failure, not asked again because a pause came', () async {
      final host = _Host();
      var asked = 0;
      final base = env();
      final step = OneNoteStep(
        const OneNoteSpec(
          path: 'a.md',
          format: ConvertNoteFormat.html,
          where: ConvertWhere.outside,
          folder: '',
        ),
        ConvertEnv(
          root: base.root,
          libraryName: base.libraryName,
          language: base.language,
          words: base.words,
          builder: base.builder,
          engine: null,
          attachments: base.attachments,
          linkType: base.linkType,
          readNote: base.readNote,
          readNoteBytes: base.readNoteBytes,
          wrote: base.wrote,
          indexMade: base.indexMade,
          startFolder: null,
          saveFile:
              ({
                required name,
                required bytes,
                required mimeType,
                required dialogTitle,
                initialDirectory,
              }) async {
                asked++;
                // The system's dialog sent the app away, and then failed.
                host.pauses++;
                throw const FileSystemException('cannot write');
              },
        ),
      );
      final result = await step.run(host);
      expect(asked, 1);
      expect(result.failures, hasLength(1));
      expect(result.failures.single.reason, ConvertReason.file);
    });
  });

  group('a retry', () {
    const notRun = ConvertStepResult.notRun(['x'], 1);

    test('runs whole what was not reached, in every kind of step', () {
      final specs = ConvertSpecs.of(
        choices(
          ConvertSources.fromLibrary(const [
            (path: 'a.md', isDir: false),
            (path: 'b.md', isDir: false),
            (path: 'Books/c.epub', isDir: false),
            (path: 'Docs/d.html', isDir: false),
          ], root: root),
        ),
        root: root,
        libraryName: 'Lib',
        selectionName: 'Selection',
      );
      final steps = ConvertSteps.of(specs, env());
      expect(steps.map((s) => s.runtimeType), [
        LooseNotesStep,
        BookStep,
        isNot(isNull),
      ]);
      for (final step in steps) {
        expect(step.retry(notRun), isNotNull);
      }
    });

    test('a zip that was made but left notes out is not run again', () {
      final spec = ConvertSpecs.of(
        choices(notes(['a.md', 'Trips/b.md'])).withHow(ConvertHow.zip),
        root: root,
        libraryName: 'Lib',
        selectionName: 'Selection',
      ).single;
      final step = ConvertSteps.of([spec], env()).single as TreeStep;
      expect(
        step.retry(
          const ConvertStepResult(
            converted: 1,
            failures: [ConvertFailure('x', ConvertReason.file)],
          ),
        ),
        isNull,
      );
      expect(step.retry(const ConvertStepResult.notRun(['x'], 1)), isNotNull);
    });
  });
}
