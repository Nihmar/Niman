// A comic's page as an image (#1420): what becomes of one that fails with
// nobody left to show it to.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_info.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/comic/comic_source.dart';
import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/ui/comic_page_image.dart';
import 'package:niman/src/ui/comic_page_key.dart';
import 'package:path/path.dart' as p;

import '../fakes/comic_builder.dart';

/// A comic whose page 0 is a small picture, said to be a stand-in or not.
final class _Source implements ComicSource {
  new({required this.standIn});

  final bool standIn;

  @override
  final int id = nextComicSourceId();

  @override
  int get pageCount => 1;

  @override
  ComicInfo? get info => null;

  @override
  final ValueNotifier<List<PictureSize?>> sizes = ValueNotifier([null]);

  @override
  void learnSize(int index, PictureSize size) {}

  @override
  Future<Uint8List> page(int index, {int width = 0}) async => testPng(40, 60);

  @override
  bool standsIn(int index, {int width = 0}) => standIn;

  @override
  void focus(int first, int last) {}

  @override
  bool get isClosed => false;

  @override
  Future<void> close() async {}
}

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

  /// Loads page 0 of [source] through the image cache, as an `Image` does.
  Future<ComicPageKey> load(_Source source) async {
    final image = ComicPageImage(source, 0, width: 256);
    final key = await image.obtainKey(ImageConfiguration.empty);
    final loaded = Completer<void>();
    late ImageStreamListener listener;
    final stream = image.resolve(ImageConfiguration.empty);
    listener = ImageStreamListener((info, _) {
      if (!loaded.isCompleted) loaded.complete();
    });
    stream.addListener(listener);
    await loaded.future;
    // The cache is told of an image after the frame it came with.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    stream.removeListener(listener);
    return key;
  }

  testWidgets('a picture that stands in for a sharper one is not kept by the '
      'image cache as that one', (tester) async {
    PaintingBinding.instance.imageCache.clear();
    final key = await tester.runAsync(() => load(_Source(standIn: true)));
    expect(PaintingBinding.instance.imageCache.containsKey(key!), isFalse);
  });

  testWidgets('a picture that is the one asked for is kept', (tester) async {
    PaintingBinding.instance.imageCache.clear();
    final key = await tester.runAsync(() => load(_Source(standIn: false)));
    expect(PaintingBinding.instance.imageCache.containsKey(key!), isTrue);
  });
}
