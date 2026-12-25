// Several notes converted into one file each, loose (#1547): a folder and a
// selection, in every format, with the links between the notes, the failure
// that belongs to its note, the retry, and the stop.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/process_run.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/export_tree.dart';
import 'package:niman/src/export/files/convert_export.dart';
import 'package:niman/src/export/files/convert_messages.dart';
import 'package:niman/src/export/files/convert_request.dart';
import 'package:niman/src/export/files/convert_resolver.dart';
import 'package:niman/src/export/files/convert_result.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:niman/src/export/printed_fence.dart';
import 'package:niman/src/export/printed_todo_block.dart';
import 'package:path/path.dart' as p;

import '../support/unreadable_note.dart';

/// The engine's stand-in: writes the page itself as the "PDF", so the test
/// can read what the page was. Top-level, so the spawned isolate may take it.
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
  final page = await File(html).readAsString();
  if (page.contains('FAILME')) return (exit: 1, stdout: 'cannot print');
  if (page.contains('PAUSEFAIL')) {
    // The first attempt is the one a pause cuts short: it waits for the
    // test's word and then fails; the second prints.
    final attempts = File(_attempts);
    final first = !attempts.existsSync();
    attempts.writeAsStringSync('${first ? 1 : 2}');
    if (first) {
      File(_hangStarted).writeAsStringSync('started');
      while (!File(_released).existsSync()) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      return (exit: 1, stdout: 'interrupted');
    }
  }
  if (page.contains('HANG')) {
    // A real process that does not end on its own, the way a stuck browser
    // does. The marks say when it started and how it ended: a kill comes back
    // at once, with the exit code of a killed process.
    File(_hangStarted).writeAsStringSync('started');
    final answer = await runProcess(
      Platform.isWindows ? 'ping' : 'sleep',
      Platform.isWindows ? ['-n', '300', '127.0.0.1'] : ['300'],
      timeout: timeout,
    );
    File(_hangEnded).writeAsStringSync('${answer.exit}');
    return answer;
  }
  await File(pdf).writeAsString('PDF\n$page');
  return (exit: 0, stdout: '');
}

final String _hangStarted = p.join(
  Directory.systemTemp.path,
  'niman_hang.started',
);
final String _hangEnded = p.join(Directory.systemTemp.path, 'niman_hang.ended');
final String _attempts = p.join(
  Directory.systemTemp.path,
  'niman_hang.attempts',
);
final String _released = p.join(
  Directory.systemTemp.path,
  'niman_hang.released',
);

/// The text of every file under [dir], by path relative to it.
Map<String, String> _tree(Directory dir) => {
  for (final file in dir.listSync(recursive: true))
    if (file is File)
      p.posix.joinAll(p.split(p.relative(file.path, from: dir.path))): utf8
          .decode(file.readAsBytesSync(), allowMalformed: true),
};

/// The names of the files and folders under [dir] that are hidden: a temp
/// file a run left behind.
List<String> _hidden(Directory dir) => [
  for (final entry in dir.listSync(recursive: true))
    if (p.basename(entry.path).startsWith('.')) entry.path,
];

Future<void> _waitFor(bool Function() ready) async {
  final stopwatch = Stopwatch()..start();
  while (!ready()) {
    if (stopwatch.elapsed > const Duration(seconds: 60)) {
      fail('waited too long');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  setUp(() => debugSystemWebViewPrints = false);
  tearDown(() => debugSystemWebViewPrints = null);

  late Directory lib;
  late String notes;
  late String out;

  setUp(() async {
    lib = await Directory.systemTemp.createTemp('niman_convert_');
    notes = p.join(lib.path, 'Notes');
    await Directory(p.join(notes, 'sub')).create(recursive: true);
    await Directory(p.join(lib.path, 'attachments')).create();
    await Directory(p.join(lib.path, '.niman')).create();
    out = p.join(lib.path, 'Out');
    await Directory(out).create();
    await File(p.join(lib.path, 'Top.md')).writeAsString('# Top\n');
    await File(p.join(lib.path, 'attachments', 'pic.png'))
        .writeAsBytes(<int>[137, 80, 78, 71, 1, 2, 3]);
    await File(p.join(notes, 'a.md')).writeAsString(
      '# A\n\nSee [[b]] and [[sub/c#Part|cee]].\n\nOut: [[Top]].\n\n'
      '![[attachments/pic.png]]\n',
    );
    await File(p.join(notes, 'b.md')).writeAsString('# B\n\nBack: [[a]].\n');
    await File(p.join(notes, 'sub', 'c.md'))
        .writeAsString('# C\n\n## Part\n\nBack: [[a]].\n');
  });

  tearDown(() async {
    if (lib.existsSync()) await lib.delete(recursive: true);
  });

  ConvertRequest request(
    ExportFormat format, {
    ConvertDestination? to,
    String? dir,
    List<String>? paths,
  }) => ConvertRequest(
    root: lib.path,
    dir: dir ?? notes,
    paths: paths,
    format: format,
    language: 'en',
    destination: to ?? ConvertNewFolder(parent: out, name: 'Converted'),
    engine: format == ExportFormat.pdf ? 'engine' : null,
    runner: format == ExportFormat.pdf ? _printPage : null,
  );

  ConvertResolver resolver({Map<String, String>? todo}) => convertResolver(
    root: lib.path,
    fences: todo == null
        ? null
        : (sources, note) async => {
            for (final source in sources)
              fenceKey(source): PrintedTodoBlock(
                head: 'Tasks',
                tasks: [(done: false, text: todo.values.first)],
              ),
          },
  );

  Future<ConvertResult> convert(
    ConvertRequest request, {
    ConvertResolver? resolve,
    ConvertWritten? onWritten,
  }) async {
    final export = await ConvertExport.start(
      request,
      resolve: resolve ?? resolver(),
      onWritten: onWritten,
    );
    return await export.done;
  }

  String relative(String path) =>
      p.posix.joinAll(p.split(p.relative(path, from: out)));

  group('a folder, in every format', () {
    test('Markdown: the bytes as they are, the subfolders kept', () async {
      // A byte that is not UTF-8, and a BOM: the file, not the note read.
      await File(p.join(notes, 'b.md'))
          .writeAsBytes(<int>[0xEF, 0xBB, 0xBF, 0x23, 0x20, 0xFF, 0x0A]);
      final result = await convert(request(ExportFormat.markdown));
      final folder = p.join(out, 'Converted');
      expect(result.plan.folder, folder);
      expect(result.end, ConvertEnd.finished);
      expect(result.failures, isEmpty);
      expect(
        {for (final path in result.written) relative(path)},
        {'Converted/a.md', 'Converted/b.md', 'Converted/sub/c.md'},
      );
      expect(File(p.join(folder, 'b.md')).readAsBytesSync(), <int>[
        0xEF,
        0xBB,
        0xBF,
        0x23,
        0x20,
        0xFF,
        0x0A,
      ]);
      expect(_hidden(lib).where((path) => !path.contains('.niman')), isEmpty);
    });

    test('HTML: one self-contained page a note', () async {
      final result = await convert(request(ExportFormat.html));
      final files = _tree(Directory(p.join(out, 'Converted')));
      expect(files.keys.toSet(), {'a.html', 'b.html', 'sub/c.html'});
      expect(result.written, hasLength(3));
      // The picture is in the page, from the attachments folder that is
      // not in the folder converted.
      expect(files['a.html'], contains('data:image/png;base64,'));
      expect(files['a.html'], contains('<h1'));
    });

    test('PDF: a page printed a note, with the picture by its file', () async {
      await convert(request(ExportFormat.pdf));
      final files = _tree(Directory(p.join(out, 'Converted')));
      expect(files.keys.toSet(), {'a.pdf', 'b.pdf', 'sub/c.pdf'});
      expect(files['a.pdf'], startsWith('PDF\n'));
      expect(files['a.pdf'], contains('file:///'));
      expect(files['a.pdf'], contains('pic.png'));
    });

    test('EPUB: a book a note, with its own chapters and picture', () async {
      await convert(request(ExportFormat.epub));
      final folder = p.join(out, 'Converted');
      expect(_tree(Directory(folder)).keys.toSet(), {
        'a.epub',
        'b.epub',
        'sub/c.epub',
      });
      final book = ZipDecoder().decodeBytes(
        File(p.join(folder, 'a.epub')).readAsBytesSync(),
      );
      final names = [for (final file in book.files) file.name];
      expect(names.first, 'mimetype');
      expect(names.any((name) => name.endsWith('.xhtml')), isTrue);
      expect(
        names.any((name) => name.startsWith('OEBPS/images/')),
        isTrue,
        reason: '$names',
      );
      // A link to another note stays text in a book.
      final chapter = utf8.decode(
        book.files.firstWhere((file) => file.name.endsWith('.xhtml')).content
            as List<int>,
      );
      expect(chapter, isNot(contains('b.epub')));
    });
  });

  group('a selection', () {
    test(
      'is named under the folder that holds it all, in each format',
      () async {
        for (final (format, extension) in [
          (ExportFormat.markdown, 'md'),
          (ExportFormat.html, 'html'),
          (ExportFormat.pdf, 'pdf'),
          (ExportFormat.epub, 'epub'),
        ]) {
          final to = ConvertNewFolder(parent: out, name: extension);
          final result = await convert(
            request(
              format,
              to: to,
              dir: lib.path,
              paths: ['Notes/sub', 'Notes/a.md'],
            ),
          );
          expect(_tree(Directory(p.join(out, extension))).keys.toSet(), {
            'a.$extension',
            'sub/c.$extension',
          }, reason: format.name);
          expect(result.failures, isEmpty);
        }
      },
    );

    test('shows a picture the selection does not hold', () async {
      // `attachments/` is not marked, and the page still carries the picture,
      // as a single note's export does.
      await convert(
        request(ExportFormat.html, dir: lib.path, paths: ['Notes/a.md']),
      );
      final page = File(p.join(out, 'Converted', 'a.html')).readAsStringSync();
      expect(page, contains('data:image/png;base64,'));
    });

    test('with nothing to convert, says so and makes nothing', () async {
      await expectLater(
        convert(request(ExportFormat.html, dir: lib.path, paths: ['Top.png'])),
        throwsA(isA<ConvertNoNotes>()),
      );
      expect(Directory(p.join(out, 'Converted')).existsSync(), isFalse);
    });
  });

  group('links between the notes', () {
    test('point at the files they became, in a new folder', () async {
      await convert(request(ExportFormat.html));
      final files = _tree(Directory(p.join(out, 'Converted')));
      expect(files['a.html'], contains('href="b.html"'));
      expect(files['a.html'], contains('href="sub/c.html#part"'));
      expect(files['sub/c.html'], contains('href="../a.html"'));
      // Outside the set: text, as on a single note's export.
      expect(files['a.html'], contains('<span class="wikilink">Top</span>'));
    });

    test('point at the files they became, beside the originals', () async {
      // `a.html` is taken beside `a.md`: the page of `a` is `a 2.html`, and
      // the links to it say so.
      await File(p.join(notes, 'a.html')).writeAsString('mine');
      await convert(request(ExportFormat.html, to: const ConvertBeside()));
      expect(File(p.join(notes, 'a.html')).readAsStringSync(), 'mine');
      final b = File(p.join(notes, 'b.html')).readAsStringSync();
      expect(b, contains('href="a%202.html"'));
      final a = File(p.join(notes, 'a 2.html')).readAsStringSync();
      expect(a, contains('href="b.html"'));
      expect(a, contains('href="sub/c.html#part"'));
      expect(
        File(p.join(notes, 'sub', 'c.html')).readAsStringSync(),
        contains('href="../a%202.html"'),
      );
    });

    test('a PDF links the PDFs', () async {
      await convert(request(ExportFormat.pdf));
      final files = _tree(Directory(p.join(out, 'Converted')));
      expect(files['a.pdf'], contains('href="b.pdf"'));
      expect(files['sub/c.pdf'], contains('href="../a.pdf"'));
    });
  });

  group('names', () {
    test('a taken folder name gets the next free one', () async {
      await Directory(p.join(out, 'Converted')).create();
      await File(p.join(out, 'Converted', 'mine.txt')).writeAsString('mine');
      final result = await convert(request(ExportFormat.html));
      expect(result.plan.folder, p.join(out, 'Converted 2'));
      expect(File(p.join(out, 'Converted', 'mine.txt')).existsSync(), isTrue);
      expect(File(p.join(out, 'Converted 2', 'a.html')).existsSync(), isTrue);
    });

    test(
      'a name taken between the plan and the file is not overwritten',
      () async {
        final first = await convert(request(ExportFormat.html));
        // The same plan again: every planned name is taken by now.
        final again = await convert(
          ConvertRequest(
            root: lib.path,
            dir: notes,
            format: ExportFormat.html,
            language: 'en',
            destination: const ConvertBeside(),
            plan: first.plan,
            only: const {'Notes/b.md'},
          ),
        );
        final folder = p.join(out, 'Converted');
        expect(again.written, [p.join(folder, 'b 2.html')]);
        expect(File(p.join(folder, 'b.html')).existsSync(), isTrue);
      },
    );
  });

  group('a failure', () {
    Future<void> badNote() =>
        File(p.join(notes, 'bad.md')).writeAsString('# Bad\n\nFAILME\n');

    test('belongs to its note: the others are written', () async {
      await badNote();
      final result = await convert(request(ExportFormat.pdf));
      expect([for (final f in result.failures) f.path], ['Notes/bad.md']);
      expect(result.failures.single.reason, isNotEmpty);
      expect(result.end, ConvertEnd.finished);
      expect(_tree(Directory(p.join(out, 'Converted'))).keys.toSet(), {
        'a.pdf',
        'b.pdf',
        'sub/c.pdf',
      });
      expect(_hidden(Directory(out)), isEmpty);
    });

    test(
      'an unreadable note fails in every format, and no temp stays',
      () async {
        await makeUnreadable(p.join(notes, 'broken.md'));
        for (final format in [
          ExportFormat.markdown,
          ExportFormat.html,
          ExportFormat.epub,
        ]) {
          final to = ConvertNewFolder(parent: out, name: format.name);
          final result = await convert(request(format, to: to));
          expect(
            [for (final f in result.failures) f.path],
            ['Notes/broken.md'],
            reason: format.name,
          );
          expect(result.written, hasLength(3), reason: format.name);
          expect(_hidden(Directory(out)), isEmpty, reason: format.name);
        }
      },
    );

    test(
      'the retry runs the failed notes again, into the same folder',
      () async {
        await badNote();
        final request0 = request(ExportFormat.pdf);
        final first = await convert(request0);
        final folder = first.plan.folder!;
        expect(first.failures, hasLength(1));
        // Mended, and run again for that note alone.
        await File(p.join(notes, 'bad.md'))
            .writeAsString('# Bad\n\nfine now\n');
        final again = await convert(request0.retrying(first));
        expect(again.failures, isEmpty);
        expect(again.plan.folder, folder);
        expect(again.written, [p.join(folder, 'bad.pdf')]);
        expect(_tree(Directory(folder)).keys.toSet(), {
          'a.pdf',
          'b.pdf',
          'bad.pdf',
          'sub/c.pdf',
        });
      },
    );

    test('a run that writes nothing leaves no folder', () async {
      await Directory(p.join(notes, 'sub')).delete(recursive: true);
      for (final name in ['a.md', 'b.md']) {
        await File(p.join(notes, name)).delete();
      }
      await badNote();
      final result = await convert(request(ExportFormat.pdf));
      expect(result.written, isEmpty);
      expect(result.failures, hasLength(1));
      expect(Directory(p.join(out, 'Converted')).existsSync(), isFalse);
    });

    test('a failure in a subfolder leaves no empty subfolder', () async {
      await File(p.join(notes, 'sub', 'c.md')).writeAsString('FAILME');
      await convert(request(ExportFormat.pdf));
      expect(Directory(p.join(out, 'Converted', 'sub')).existsSync(), isFalse);
      expect(File(p.join(out, 'Converted', 'a.pdf')).existsSync(), isTrue);
    });
  });

  group('what the UI isolate is asked', () {
    test(
      'a todo list is printed as the list, and a plain note asks nothing',
      () async {
        await File(p.join(notes, 'tasks.md'))
            .writeAsString('# Tasks\n\n```todo\nlink: any\n```\n');
        final asked = <String>[];
        final inner = resolver(todo: {'x': 'Fix the tap'});
        final result = await convert(
          request(ExportFormat.html),
          resolve: (ask) {
            asked.add(ask.note);
            return inner(ask);
          },
        );
        final page = File(p.join(result.plan.folder!, 'tasks.html'))
            .readAsStringSync();
        expect(page, contains('Fix the tap'));
        // `a.md` asks for its picture and `tasks.md` for its list; `b.md` and
        // `c.md` need nothing, and no message is sent for them.
        expect(asked.toSet(), {'Notes/a.md', 'Notes/tasks.md'});
      },
    );

    test('a question that cannot be answered fails its note', () async {
      final result = await convert(
        request(ExportFormat.html),
        resolve: (ask) => throw StateError('the index is closed'),
      );
      expect([for (final f in result.failures) f.path], ['Notes/a.md']);
      expect(result.failures.single.reason, contains('the index is closed'));
      expect(result.written, hasLength(2));
    });
  });

  group('the index', () {
    test('is told of the files in batches, and once more at the end', () async {
      for (var n = 0; n < 4; n++) {
        await File(p.join(notes, 'n$n.md')).writeAsString('# N$n\n');
      }
      final batches = <List<String>>[];
      final export = await ConvertExport.start(
        request(ExportFormat.markdown),
        onWritten: (files) async => batches.add(files),
        batchSize: 3,
        batchEvery: const Duration(minutes: 5),
      );
      final result = await export.done;
      expect(result.written, hasLength(7));
      expect([for (final batch in batches) batch.length], [3, 3, 1]);
      expect([for (final batch in batches) ...batch], result.written);
    });
  });

  group('a stop', () {
    void forgetHang() {
      for (final mark in [_hangStarted, _hangEnded]) {
        if (File(mark).existsSync()) File(mark).deleteSync();
      }
    }

    Future<void> waitFor(bool Function() ready) async {
      final stopwatch = Stopwatch()..start();
      while (!ready()) {
        if (stopwatch.elapsed > const Duration(seconds: 60)) {
          fail('waited too long');
        }
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    }

    test(
      'in the middle of a print kills the engine and keeps the finished files',
      () async {
        forgetHang();
        // `a` and `b` print; `sub/c.md` hangs the engine.
        await File(p.join(notes, 'sub', 'c.md')).writeAsString('# C\n\nHANG\n');
        final export = await ConvertExport.start(
          request(ExportFormat.pdf),
          resolve: resolver(),
        );
        final seen = <String>[];
        export.progress.addListener(() {
          final value = export.progress.value;
          if (value != null) {
            seen.add('${value.done}/${value.total} ${value.current}');
          }
        });
        await waitFor(() => File(_hangStarted).existsSync());
        await export.cancel();
        final result = await export.done;
        expect(result.end, ConvertEnd.cancelled);
        expect(result.stopped, isTrue);
        expect(result.failures, isEmpty);
        expect(result.unfinished, ['Notes/sub/c.md']);
        expect(_tree(Directory(p.join(out, 'Converted'))).keys.toSet(), {
          'a.pdf',
          'b.pdf',
        });
        expect(_hidden(Directory(out)), isEmpty);
        // The engine's process was killed — it ended with a killed process's
        // exit code, not its own timeout — and the isolate came back on its
        // own: it was not killed after the grace a stop gives it.
        expect(File(_hangEnded).existsSync(), isTrue);
        expect(int.parse(File(_hangEnded).readAsStringSync()), isNot(0));
        expect(export.killed, isFalse);
        // What the dialog shows: how many are done, of how many, and which.
        expect(seen, contains('2/3 Notes/sub/c.md'));
        expect(seen.first, '0/3 Notes/a.md');
      },
    );

    test('before anything is written leaves no folder', () async {
      forgetHang();
      await File(p.join(notes, 'a.md')).writeAsString('# A\n\nHANG\n');
      final export = await ConvertExport.start(request(ExportFormat.pdf));
      await waitFor(() => File(_hangStarted).existsSync());
      await export.cancel();
      final result = await export.done;
      expect(result.end, ConvertEnd.cancelled);
      expect(result.written, isEmpty);
      expect(Directory(p.join(out, 'Converted')).existsSync(), isFalse);
      expect(_hidden(Directory(out)), isEmpty);
    });

    test('while the isolate waits for an answer returns at once', () async {
      final asked = Completer<void>();
      final export = await ConvertExport.start(
        request(ExportFormat.html),
        // Never answers.
        resolve: (ask) {
          if (!asked.isCompleted) asked.complete();
          return Completer<ConvertAnswer>().future;
        },
      );
      await asked.future.timeout(const Duration(seconds: 30));
      await export.cancel();
      final result = await export.done;
      expect(result.end, ConvertEnd.cancelled);
      // It stopped waiting for the answer that never came, rather than being
      // killed once the grace was over.
      expect(export.killed, isFalse);
      expect(Directory(p.join(out, 'Converted')).existsSync(), isFalse);
      expect(_hidden(Directory(out)), isEmpty);
    });

    test('between two notes keeps what is written', () async {
      for (var n = 0; n < 200; n++) {
        await File(p.join(notes, 'n$n.md')).writeAsString('# N$n\n');
      }
      final export = await ConvertExport.start(request(ExportFormat.markdown));
      await waitFor(() => export.progress.value != null);
      await export.cancel();
      final result = await export.done;
      final folder = p.join(out, 'Converted');
      // Every file reported is on disk whole, and none is half-written.
      for (final path in result.written) {
        expect(File(path).existsSync(), isTrue);
      }
      expect(_tree(Directory(folder)).length, result.written.length);
      expect(_hidden(Directory(out)), isEmpty);
      if (result.stopped) {
        expect(result.unfinished.length + result.written.length, 203);
      }
    });
  });

  group('a pause', () {
    void forget() {
      for (final mark in [_hangStarted, _hangEnded, _attempts, _released]) {
        if (File(mark).existsSync()) File(mark).deleteSync();
      }
    }

    setUp(forget);
    tearDown(forget);

    /// A note with a picture, so the isolate asks the test about it.
    Future<void> picture(String name) => File(p.join(notes, name))
        .writeAsString(
          '# ${p.basenameWithoutExtension(name)}\n\n![[attachments/pic.png]]\n',
        );

    /// Completes when the isolate says it is [state].
    Future<void> reaches(ConvertExport export, ConvertHold state) {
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

    test('holds the run before the next note and resume goes on', () async {
      for (final name in ['n1.md', 'n2.md', 'n3.md', 'n4.md']) {
        await picture(name);
      }
      final asked = <String>[];
      late ConvertExport export;
      export = await ConvertExport.start(
        request(ExportFormat.html),
        resolve: (ask) async {
          asked.add(ask.note);
          // Asked while the second note is in hand: it is finished, and the
          // third does not start.
          if (asked.length == 2) export.pause();
          return const ConvertAnswer();
        },
      );
      await reaches(export, ConvertHold.waiting);
      expect(export.isPaused, isTrue);
      // At rest between two notes: two were asked about, and they are all
      // the isolate has done.
      expect(asked, hasLength(2));
      export.resume();
      final result = await export.done.timeout(const Duration(seconds: 60));
      expect(asked, hasLength(5));
      expect(result.end, ConvertEnd.finished);
      expect(result.failures, isEmpty);
      expect(result.written, hasLength(7));
      expect(export.isPaused, isFalse);
    });

    test('asked before the isolate listens is held all the same', () async {
      await picture('n1.md');
      final asked = <String>[];
      final export = await ConvertExport.start(
        request(ExportFormat.html),
        resolve: (ask) async {
          asked.add(ask.note);
          return const ConvertAnswer();
        },
      );
      export.pause();
      await reaches(export, ConvertHold.waiting);
      export.resume();
      final result = await export.done.timeout(const Duration(seconds: 60));
      expect(result.end, ConvertEnd.finished);
      expect(result.written, hasLength(4));
    });

    test('a stop frees a held run', () async {
      for (final name in ['n1.md', 'n2.md', 'n3.md']) {
        await picture(name);
      }
      late ConvertExport export;
      export = await ConvertExport.start(
        request(ExportFormat.html),
        resolve: (ask) async {
          if (!export.isPaused) export.pause();
          return const ConvertAnswer();
        },
      );
      await reaches(export, ConvertHold.waiting);
      await export.cancel();
      final result = await export.done.timeout(const Duration(seconds: 60));
      expect(result.end, ConvertEnd.cancelled);
      expect(result.failures, isEmpty);
      expect(result.unfinished, isNotEmpty);
      expect(export.killed, isFalse);
    });

    test('a print the pause cut short is tried again, not failed', () async {
      // `sub/c.md` is the note whose first print is interrupted.
      await File(p.join(notes, 'sub', 'c.md'))
          .writeAsString('# C\n\nPAUSEFAIL\n');
      final export = await ConvertExport.start(
        request(ExportFormat.pdf),
        resolve: resolver(),
      );
      await _waitFor(() => File(_hangStarted).existsSync());
      export.pause();
      // The isolate has heard it while it waits on the engine; only then does
      // the engine fail.
      await reaches(export, ConvertHold.heard);
      File(_released).writeAsStringSync('go');
      // The failed print is not recorded: the isolate is at rest, waiting to
      // try it again.
      await reaches(export, ConvertHold.waiting);
      expect(export.isOver, isFalse);
      export.resume();
      final result = await export.done.timeout(const Duration(seconds: 60));
      expect(result.failures, isEmpty);
      expect(result.end, ConvertEnd.finished);
      expect(File(_attempts).readAsStringSync(), '2');
      expect(_tree(Directory(p.join(out, 'Converted'))).keys.toSet(), {
        'a.pdf',
        'b.pdf',
        'sub/c.pdf',
      });
    });
  });

  test('a PDF with no engine at all is refused up front', () async {
    await expectLater(
      ConvertExport.start(
        ConvertRequest(
          root: lib.path,
          dir: notes,
          format: ExportFormat.pdf,
          language: 'en',
          destination: const ConvertBeside(),
        ),
      ),
      throwsA(isA<TreeExportNoEngine>()),
    );
  });
}
