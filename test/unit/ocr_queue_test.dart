import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/download/download_state.dart';
import 'package:niman/src/core/download/file_download.dart';
import 'package:niman/src/ocr/ocr_engine_locator.dart';
import 'package:niman/src/ocr/ocr_installation.dart';
import 'package:niman/src/ocr/ocr_job.dart';
import 'package:niman/src/ocr/ocr_language.dart';
import 'package:niman/src/ocr/ocr_line.dart';
import 'package:niman/src/ocr/ocr_page_source.dart';
import 'package:niman/src/ocr/ocr_queue.dart';
import 'package:niman/src/ocr/ocr_sidecar.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

void main() {
  late Directory dir;
  late OcrInstallation installation;
  late FakeLibrarySession library;
  final ita = ocrLanguageByCode('ita')!;
  const system = (
    name: 'libtesseract.so.5',
    source: OcrEngineSource.system,
    version: '5.5.3',
  );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('niman_ocr_queue_');
    final file = ita.file(OcrQuality.fast)!;
    File(p.join(dir.path, file.fileName))
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync([1]);
    installation = OcrInstallation(
      directory: () async => dir.path,
      build: null,
      findInstalled: () async => system,
      probe: (_) async => '5.5.3',
    );
    await installation.load();
    library = FakeLibrarySession();
    await library.open('/fake/library', create: true);
  });

  tearDown(() async {
    installation.dispose();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  OcrPixels pixels(int page) => (
    data: TransferableTypedData.fromList([Uint8List(4)]),
    width: 1,
    height: page,
    bgra: false,
    ppi: 300,
  );

  /// A queue over a [count]-page file whose page N reads "page N".
  OcrQueue queue({
    int count = 3,
    Completer<void>? hold,
    List<String>? started,
  }) {
    final queue = OcrQueue(
      installation: installation,
      now: () => DateTime(2026, 10, 7),
      openPages: (path) async => (
        count: count,
        render: (int page) async => pixels(page),
        close: () async {},
      ),
      startRecognizer:
          ({required engine, required datapath, required languages}) async {
            started?.add('$engine $datapath $languages');
            return (
              recognize: (OcrPixels page) async {
                await hold?.future;
                return [
                  OcrLine(
                    'page ${page.height}',
                    left: 0.1,
                    top: 0.1,
                    right: 0.5,
                    bottom: 0.2,
                    paragraphStart: true,
                  ),
                ];
              },
              close: () {},
            );
          },
    );
    addTearDown(queue.dispose);
    return queue;
  }

  OcrWriter writer({List<String>? log}) => (
    root: '/fake/library',
    ops: library,
    before: () async => log?.add('before'),
    after: (sidecar) => log?.add('after $sidecar'),
  );

  Future<OcrJob> finished(OcrQueue queue) => queue.finished.first;

  test('reads every page and writes the sidecar next to the file', () async {
    final log = <String>[];
    final started = <String>[];
    await library.createFolder(parentPath: '', name: 'Contratti');
    final q = queue(started: started);
    final done = finished(q);
    final job = q.enqueue(
      path: 'Contratti/scan.pdf',
      languages: [ita],
      writer: writer(log: log),
    );
    expect(await done, same(job));
    expect(job.error, isNull);
    expect(job.phase, OcrJobPhase.done);
    expect(job.pagesTotal, 3);
    expect(job.sidecar, 'Contratti/scan.ocr.md');
    expect(job.words, 6);
    expect(started, ['libtesseract.so.5 ${p.join(dir.path, 'fast')} ita']);
    expect(log, ['before', 'after Contratti/scan.ocr.md']);
    final text = await library.readNote('Contratti/scan.ocr.md');
    expect(text, startsWith('---\nocr: "[[scan.pdf]]"\nlanguage: ita\n'));
    expect(text, contains('## p. 3\n\npage 3 <!-- ocr'));
  });

  test(
    'a language deleted since the scan is downloaded again (#606)',
    () async {
      final asked = <String>[];
      installation.dispose();
      installation = OcrInstallation(
        directory: () async => dir.path,
        build: null,
        findInstalled: () async => system,
        probe: (_) async => '5.5.3',
        retryDelays: const [],
        startDownload:
            ({
              required uri,
              required target,
              required onProgress,
              sha256,
              onHeaders,
            }) async {
              asked.add(p.basename(target));
              throw const SocketException('offline');
            },
      );
      await installation.load();
      expect(installation.missingFor([ita]), isEmpty);
      File(p.join(dir.path, ita.file(OcrQuality.fast)!.fileName)).deleteSync();
      final q = queue();
      final done = finished(q);
      final job = q.enqueue(
        path: 'scan.pdf',
        languages: [ita],
        writer: writer(),
      );
      await done;
      expect(asked, [p.basename(ita.file(OcrQuality.fast)!.fileName)]);
      expect(job.phase, OcrJobPhase.failed);
      expect(job.error, contains('not downloaded'));
    },
  );

  test('a cancel while downloading stops at once, and only what it started '
      '(#605)', () async {
    // A server that never answers: a download runs until cancelled.
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((_) {});
    addTearDown(() => server.close(force: true));
    installation.dispose();
    installation = OcrInstallation(
      directory: () async => dir.path,
      build: null,
      findInstalled: () async => system,
      probe: (_) async => '5.5.3',
      startDownload:
          ({
            required uri,
            required target,
            required onProgress,
            sha256,
            onHeaders,
          }) => FileDownload.start(
            uri: Uri.parse('http://127.0.0.1:${server.port}/f'),
            target: target,
            onProgress: onProgress,
            onHeaders: onHeaders,
          ),
    );
    await installation.load();
    final deu = ocrLanguageByCode('deu')!.file(OcrQuality.fast)!;
    final fra = ocrLanguageByCode('fra')!.file(OcrQuality.fast)!;
    // The reader started this one from the settings page.
    final fromSettings = installation.download(fra);
    expect(installation.stateOf(fra), isA<Downloading>());

    final q = queue(count: 1);
    final downloading = Completer<void>();
    q.addListener(() {
      if (q.running?.phase == OcrJobPhase.downloading &&
          !downloading.isCompleted) {
        downloading.complete();
      }
    });
    var done = finished(q);
    final job = q.enqueue(
      path: 'scan.pdf',
      languages: [deu.language, fra.language],
      writer: writer(),
    );
    await downloading.future;
    q.cancel(job);
    expect(await done, same(job));
    expect(job.phase, OcrJobPhase.cancelled);
    expect(installation.stateOf(deu), isA<NotDownloaded>());
    expect(installation.stateOf(fra), isA<Downloading>());

    // The queue is free: the next job runs.
    done = finished(q);
    final next = q.enqueue(
      path: 'other.pdf',
      languages: [ita],
      writer: writer(),
    );
    expect(await done, same(next));
    expect(next.phase, OcrJobPhase.done);

    await installation.cancel(fra);
    await fromSettings;
    expect(installation.stateOf(fra), isA<NotDownloaded>());
  }, timeout: const Timeout(Duration(seconds: 30)));

  test('a page read again is merged into the sidecar', () async {
    final q = queue();
    var done = finished(q);
    q.enqueue(path: 'scan.pdf', languages: [ita], writer: writer());
    await done;
    final first = await library.readNote('scan.ocr.md');
    await library.saveNote(
      'scan.ocr.md',
      first.replaceFirst('page 1 <!--', 'PAGE ONE <!--'),
    );
    done = finished(q);
    final again = q.enqueue(
      path: 'scan.pdf',
      languages: [ita],
      writer: writer(),
      pages: [2],
    );
    await done;
    expect(again.pagesTotal, 1);
    final merged = await library.readNote('scan.ocr.md');
    expect(merged, contains('PAGE ONE'));
    expect(merged, contains('page 2'));
  });

  test('an edit of the sidecar saved while it is merged is kept', () async {
    final q = queue();
    var done = finished(q);
    q.enqueue(path: 'scan.pdf', languages: [ita], writer: writer());
    await done;
    final first = await library.readNote('scan.ocr.md');
    library.afterNextRead = () => library.saveNote(
      'scan.ocr.md',
      first.replaceFirst('page 1 <!--', 'PAGE ONE <!--'),
    );
    done = finished(q);
    q.enqueue(path: 'scan.pdf', languages: [ita], writer: writer(), pages: [2]);
    await done;
    expect(library.afterNextRead, isNull);
    expect(await library.readNote('scan.ocr.md'), contains('PAGE ONE'));
  });

  test('a name a note cannot hold is merged on the next run (#604)', () async {
    final q = queue(count: 2);
    for (final name in ['Scan 10:30.pdf', 'say "hi".pdf']) {
      for (var run = 0; run < 3; run++) {
        final done = finished(q);
        final job = q.enqueue(path: name, languages: [ita], writer: writer());
        await done;
        expect(job.phase, OcrJobPhase.done, reason: '$name, run $run');
        expect(job.sidecar, '${ocrSidecarName(name)}.md');
      }
    }
    expect(await library.find('Scan 1030.ocr 2.md'), isNull);
    expect(await library.find('Scan 1030.pdf.ocr.md'), isNull);
    expect(await library.find('say hi.pdf.ocr.md'), isNull);
  });

  test("another file's sidecar of the same stem is left alone", () async {
    await library.createNote(
      parentPath: '',
      name: 'scan.ocr',
      content: '---\nocr: "[[scan.jpg]]"\n---\n',
    );
    final q = queue(count: 1);
    final done = finished(q);
    final job = q.enqueue(path: 'scan.pdf', languages: [ita], writer: writer());
    await done;
    expect(job.sidecar, 'scan.pdf.ocr.md');
    expect(await library.readNote('scan.ocr.md'), contains('scan.jpg'));
  });

  test('pages out of range are skipped', () async {
    final q = queue(count: 2);
    final done = finished(q);
    final job = q.enqueue(
      path: 'a.pdf',
      languages: [ita],
      writer: writer(),
      pages: [0, 2, 9],
    );
    await done;
    expect(job.pagesTotal, 1);
  });

  test('cancel stops the job and writes nothing', () async {
    final hold = Completer<void>();
    final q = queue(hold: hold);
    final done = finished(q);
    final job = q.enqueue(path: 'a.pdf', languages: [ita], writer: writer());
    await Future<void>.delayed(Duration.zero);
    q.cancel(job);
    hold.complete();
    expect((await done).phase, OcrJobPhase.cancelled);
    expect(await library.find('a.ocr.md'), isNull);
  });

  test('one job at a time; the same file answers its job', () async {
    final hold = Completer<void>();
    final q = queue(count: 1, hold: hold);
    final first = q.enqueue(path: 'a.pdf', languages: [ita], writer: writer());
    final again = q.enqueue(path: 'a.pdf', languages: [ita], writer: writer());
    final second = q.enqueue(path: 'b.png', languages: [ita], writer: writer());
    expect(again, same(first));
    await Future<void>.delayed(Duration.zero);
    expect(q.running, same(first));
    expect(second.phase, OcrJobPhase.queued);
    final done = q.finished.take(2).toList();
    hold.complete();
    final order = await done;
    expect(order, [first, second]);
    expect(second.sidecar, 'b.ocr.md');
    expect(await library.readNote('b.ocr.md'), isNot(contains('## p.')));
  });
}
