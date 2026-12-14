// A comic's page as an image (#1420): what becomes of one that fails with
// nobody left to show it to.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/ui/comic_page_image.dart';
import 'package:path/path.dart' as p;

import '../fakes/comic_builder.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_comic_image_'));
  tearDown(() => dir.deleteSync(recursive: true));

  /// What Flutter is told once the page 0 of [pages] has failed, [closed]
  /// or not, with no widget listening for its errors.
  Future<List<Object>> failing(
    Map<String, Object> pages, {
    required bool closed,
  }) async {
    final told = <Object>[];
    final report = FlutterError.onError;
    FlutterError.onError = (details) => told.add(details.exception);
    try {
      final session = await ComicSession.open(
        writeTestComic(p.join(dir.path, 'a.cbz'), pages).path,
        p.join(dir.path, 'cache'),
      );
      if (closed) await session.close();
      final image = ComicPageImage(session, 0);
      final failed = Completer<void>();
      final completer =
          image.loadImage(
            await image.obtainKey(ImageConfiguration.empty),
            PaintingBinding.instance.instantiateImageCodecWithSize,
          )..addEphemeralErrorListener((error, stack) {
            failed.complete();
            // As if it were not listening: whoever else is told decides.
            Error.throwWithStackTrace(error, stack ?? StackTrace.current);
          });
      await failed.future;
      // The report is made in the same turn as the listeners are told.
      await Future<void>.delayed(Duration.zero);
      expect(completer.hasListeners, isFalse);
      await session.close();
    } finally {
      FlutterError.onError = report;
    }
    return told;
  }

  testWidgets('a page still on its way when the comic closes is no error', (
    tester,
  ) async {
    final told = await tester.runAsync(
      () => failing({'p0.png': testPng(40, 60)}, closed: true),
    );
    expect(told, isEmpty);
  });

  testWidgets('a page that does not decode still is', (tester) async {
    final told = await tester.runAsync(
      () => failing({
        'p0.png': [1, 2, 3, 4],
      }, closed: false),
    );
    expect(told, hasLength(1));
  });
}
