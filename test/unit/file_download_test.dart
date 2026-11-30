import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/download/download_files.dart';
import 'package:niman/src/core/download/file_download.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  late HttpServer server;
  late Future<void> Function(HttpRequest request) handler;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('niman_file_download_');
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
      ..listen((request) => unawaited(handler(request)));
  });

  tearDown(() async {
    await server.close(force: true);
    // The download isolate may still be letting go of a handle.
    for (var i = 0; i < 20 && dir.existsSync(); i++) {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
  });

  Uri url() => Uri.parse('http://127.0.0.1:${server.port}/ggml-tiny.bin');
  String target() => p.join(dir.path, 'models', 'ggml-tiny.bin');
  final payload = Uint8List.fromList(
    List<int>.generate(300000, (i) => i % 251),
  );

  test('writes the model under its final name and reports progress', () async {
    handler = (request) async {
      request.response.contentLength = payload.length;
      for (var i = 0; i < payload.length; i += 65536) {
        request.response.add(payload.sublist(i, (i + 65536).clamp(0, 300000)));
        await request.response.flush();
      }
      await request.response.close();
    };
    int? announced;
    final progress = <int>[];
    final download = await FileDownload.start(
      uri: url(),
      target: target(),
      onHeaders: (total, _, _) => announced = total,
      onProgress: progress.add,
      progressInterval: Duration.zero,
    );
    expect(await download.done, payload.length);
    expect(announced, payload.length);
    expect(progress.last, payload.length);
    expect(await File(target()).readAsBytes(), payload);
    expect(File('${target()}${DownloadFiles.partSuffix}').existsSync(), false);
  });

  test('a cut-off download resumes from its partial file', () async {
    final ranges = <String?>[];
    handler = (request) async {
      final range = request.headers.value(HttpHeaders.rangeHeader);
      ranges.add(range);
      final from = range == null
          ? 0
          : int.parse(range.substring('bytes='.length, range.length - 1));
      request.response
        ..statusCode = from == 0 ? HttpStatus.ok : HttpStatus.partialContent
        ..contentLength = payload.length - from;
      if (from > 0) {
        request.response.headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes $from-${payload.length - 1}/${payload.length}',
        );
      }
      request.response.add(payload.sublist(from));
      await request.response.close();
    };
    // What a download cut off at 120 kB leaves behind.
    final part = File('${target()}${DownloadFiles.partSuffix}');
    await part.parent.create(recursive: true);
    await part.writeAsBytes(payload.sublist(0, 120000));

    int? resumedFrom;
    final download = await FileDownload.start(
      uri: url(),
      target: target(),
      onHeaders: (_, _, from) => resumedFrom = from,
      onProgress: (_) {},
    );

    expect(await download.done, payload.length);
    expect(ranges, ['bytes=120000-']);
    expect(resumedFrom, 120000);
    expect(await File(target()).readAsBytes(), payload);
  });

  test('a response cut short fails, keeping the bytes for a resume', () async {
    // A raw socket: announce the full length, send a little, hang up.
    final raw = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(raw.close);
    raw.listen((socket) async {
      await socket.first;
      socket
        ..write(
          'HTTP/1.1 200 OK\r\n'
          'Content-Length: ${payload.length}\r\n\r\n',
        )
        ..add(payload.sublist(0, 1000));
      await socket.flush();
      socket.destroy();
    });
    final download = await FileDownload.start(
      uri: Uri.parse('http://127.0.0.1:${raw.port}/ggml-tiny.bin'),
      target: target(),
      onProgress: (_) {},
    );
    await expectLater(
      download.done,
      throwsA(
        isA<DownloadException>().having((e) => e.transient, 'transient', true),
      ),
    );
    expect(File(target()).existsSync(), false);
    expect(File('${target()}${DownloadFiles.partSuffix}').lengthSync(), 1000);
  });

  test('an HTTP error fails with the status', () async {
    handler = (request) async {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
    };
    final download = await FileDownload.start(
      uri: url(),
      target: target(),
      onProgress: (_) {},
    );
    await expectLater(
      download.done,
      throwsA(
        isA<DownloadException>().having(
          (e) => (e.reason, e.transient),
          'reason, transient',
          ('HTTP 404', false),
        ),
      ),
    );
  });

  Future<void> servePayload(HttpRequest request) async {
    request.response.contentLength = payload.length;
    request.response.add(payload);
    await request.response.close();
  }

  test('a file matching its pinned sha256 lands', () async {
    handler = servePayload;
    final download = await FileDownload.start(
      uri: url(),
      target: target(),
      onProgress: (_) {},
      sha256: sha256.convert(payload).toString(),
    );
    expect(await download.done, payload.length);
    expect(await File(target()).readAsBytes(), payload);
  });

  test('a file not matching its pinned sha256 fails for good and is '
      'removed', () async {
    handler = servePayload;
    final download = await FileDownload.start(
      uri: url(),
      target: target(),
      onProgress: (_) {},
      sha256: sha256.convert([1, 2, 3]).toString(),
    );
    await expectLater(
      download.done,
      throwsA(
        isA<DownloadException>()
            .having((e) => e.reason, 'reason', startsWith('sha256 mismatch'))
            .having((e) => e.transient, 'transient', false),
      ),
    );
    expect(File(target()).existsSync(), false);
    expect(File('${target()}${DownloadFiles.partSuffix}').existsSync(), false);
  });

  test('cancel stops the download and removes the partial file', () async {
    handler = (request) async {
      request.response.contentLength = payload.length;
      request.response.add(payload.sublist(0, 1000));
      await request.response.flush();
      // Never finishes on its own.
      await Future<void>.delayed(const Duration(seconds: 20));
    };
    final headers = Completer<void>();
    final download = await FileDownload.start(
      uri: url(),
      target: target(),
      onHeaders: (_, _, _) => headers.complete(),
      onProgress: (_) {},
    );
    await headers.future;
    await download.cancel();
    await expectLater(download.done, throwsA(isA<DownloadCancelled>()));
    expect(File(target()).existsSync(), false);
    expect(File('${target()}${DownloadFiles.partSuffix}').existsSync(), false);
  });

  /// A response that never ends: 8 kB chunks until the client hangs up.
  Future<void> streamForever(HttpRequest request) async {
    request.response.contentLength = 100 * 1024 * 1024;
    final chunk = Uint8List(8192);
    try {
      while (true) {
        request.response.add(chunk);
        await request.response.flush();
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
    } on Object {
      // The client went away.
    }
  }

  /// Starts the download of [target] and waits until [bytes] are on disk.
  Future<FileDownload> startStreaming(int bytes) async {
    final reached = Completer<void>();
    final download = await FileDownload.start(
      uri: url(),
      target: target(),
      progressInterval: Duration.zero,
      onProgress: (received) {
        if (received >= bytes && !reached.isCompleted) reached.complete();
      },
    );
    await reached.future;
    return download;
  }

  File part() => File('${target()}${DownloadFiles.partSuffix}');

  test(
    'cancel while bytes are streaming leaves nothing, then or later',
    () async {
      handler = streamForever;
      final download = await startStreaming(50000);
      expect(part().existsSync(), true);
      await download.cancel();
      await expectLater(download.done, throwsA(isA<DownloadCancelled>()));
      expect(File(target()).existsSync(), false);
      expect(part().existsSync(), false);
      // Nothing writes to the file once the cancel has returned.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(part().existsSync(), false);
    },
  );

  test('a download started right after a cancel starts from scratch', () async {
    final ranges = <String?>[];
    handler = (request) async {
      ranges.add(request.headers.value(HttpHeaders.rangeHeader));
      await (ranges.length == 1
          ? streamForever(request)
          : servePayload(request));
    };
    final first = await startStreaming(50000);
    await first.cancel();

    final second = await FileDownload.start(
      uri: url(),
      target: target(),
      onProgress: (_) {},
    );
    expect(await second.done, payload.length);
    expect(ranges, [null, null]);
    expect(await File(target()).readAsBytes(), payload);
    expect(part().existsSync(), false);
  });

  test('stop keeps the partial file, which a resume completes', () async {
    final ranges = <String?>[];
    handler = (request) async {
      final range = request.headers.value(HttpHeaders.rangeHeader);
      ranges.add(range);
      final from = range == null
          ? 0
          : int.parse(range.substring('bytes='.length, range.length - 1));
      request.response
        ..statusCode = from == 0 ? HttpStatus.ok : HttpStatus.partialContent
        ..contentLength = payload.length - from;
      if (from > 0) {
        request.response.headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes $from-${payload.length - 1}/${payload.length}',
        );
      }
      try {
        if (from > 0) {
          request.response.add(payload.sublist(from));
          await request.response.close();
          return;
        }
        // The first attempt sends 100 kB, then waits for the client to go.
        request.response.add(payload.sublist(0, 100000));
        await request.response.flush();
        await Future<void>.delayed(const Duration(seconds: 20));
      } on Object {
        // The client went away.
      }
    };
    final reached = Completer<void>();
    final first = await FileDownload.start(
      uri: url(),
      target: target(),
      progressInterval: Duration.zero,
      onProgress: (received) {
        if (received >= 100000 && !reached.isCompleted) reached.complete();
      },
    );
    await reached.future;
    await first.stop();
    await expectLater(first.done, throwsA(isA<DownloadCancelled>()));
    expect(File(target()).existsSync(), false);
    final kept = await part().readAsBytes();
    expect(kept.length, greaterThanOrEqualTo(100000));
    expect(kept, payload.sublist(0, kept.length));

    final second = await FileDownload.start(
      uri: url(),
      target: target(),
      onProgress: (_) {},
    );
    expect(await second.done, payload.length);
    expect(ranges.last, 'bytes=${kept.length}-');
    expect(await File(target()).readAsBytes(), payload);
    expect(part().existsSync(), false);
  });

  test('an isolate that does not answer is killed, its file removed', () async {
    final download = await FileDownload.startForTest(
      entry: _unresponsive,
      target: target(),
      stopTimeout: const Duration(milliseconds: 200),
    );
    while (!part().existsSync()) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    await download.cancel();
    await expectLater(download.done, throwsA(isA<DownloadCancelled>()));
    expect(part().existsSync(), false);
  });
}

/// A download isolate stuck in a loop that never yields, after leaving a
/// partial file.
void _unresponsive((SendPort, String) message) {
  File('${message.$2}${DownloadFiles.partSuffix}')
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync([1, 2, 3]);
  final clock = Stopwatch()..start();
  while (clock.elapsed < const Duration(minutes: 1)) {}
}
