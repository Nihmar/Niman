// The steps of a run on their real engines (#1548): a library on disk, the
// files each step makes, where they land, what the index is told, and what a
// retry runs again.
import 'dart:async';
import 'dart:io';

import 'package:archive/archive_io.dart';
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
import 'package:niman/src/convert/steps/book_step.dart';
import 'package:niman/src/convert/steps/build_cut_by_pause.dart';
import 'package:niman/src/convert/steps/loose_notes_step.dart';
import 'package:niman/src/convert/steps/one_note_step.dart';
import 'package:niman/src/convert/steps/tree_step.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/export/epub_note.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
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

  ConvertEnv env({String? outsideFolder}) => ConvertEnv(
    root: root,
    libraryName: 'Lib',
    language: 'en',
    words: (chapter: 'Chapter {n}', opening: 'Opening', contents: 'Contents'),
    builder: NoteFileBuilder(
      pdfPrinter: _Prints(),
      epubExport: exportNoteEpub,
      language: 'en',
      paper: PaperSize.a4,
      kanban: false,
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
