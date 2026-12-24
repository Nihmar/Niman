// What stands for an attachment in a row or a tile (#1580): the icon of its
// family until the picture is there, or for good when there is none; asked for
// when drawn, given up when it leaves, and never blinking.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_kind.dart';
import 'package:niman/src/attachments/thumbnails/attachment_thumbnails.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/shelf/covers/cover_outcome.dart';
import 'package:niman/src/ui/attachments/attachment_thumb.dart';
import 'package:niman/src/ui/file_icon.dart';
import 'package:path/path.dart' as p;

import '../fakes/cover_pictures.dart';

void main() {
  late Directory dir;
  late AttachmentThumbnails thumbnails;
  late List<Completer<CoverOutcome>> begun;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_thumb_');
    begun = [];
    thumbnails = AttachmentThumbnails(
      root: dir.path,
      cacheDirectory: () async => Directory(p.join(dir.path, 'cache')),
      concurrency: 1,
      holds: FileHolds(),
      maker: (_, _) {
        begun.add(Completer<CoverOutcome>());
        return begun.last.future;
      },
    );
  });
  tearDown(() {
    thumbnails.close();
    dir.deleteSync(recursive: true);
  });

  Attachment put(String path, {int size = 3, int uses = 0}) {
    final file = File(p.join(dir.path, path))
      ..writeAsBytesSync(Uint8List(size));
    return Attachment(
      id: 1,
      path: path,
      kind: AttachmentKind.of(path),
      isBook: false,
      uses: uses,
      size: size,
      modified: file.lastModifiedSync(),
    );
  }

  Future<void> show(
    WidgetTester tester,
    Attachment file, {
    Size size = const Size(200, 150),
    AttachmentThumbnails? source,
    bool none = false,
    Brightness brightness = Brightness.light,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Center(
        child: SizedBox.fromSize(
          size: size,
          child: AttachmentThumb(
            file: file,
            thumbnails: none ? null : source ?? thumbnails,
            fit: BoxFit.cover,
          ),
        ),
      ),
    ),
  );

  /// Turns both event loops until [done]; the landing is awaited, not a time.
  Future<void> until(
    WidgetTester tester,
    bool Function() done, {
    void Function()? meanwhile,
  }) async {
    final deadline = DateTime.now().add(const Duration(seconds: 30));
    while (!done()) {
      if (DateTime.now().isAfter(deadline)) fail('it never came');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      meanwhile?.call();
    }
  }

  bool pictured() => find
      .byWidgetPredicate((widget) => widget is RawImage && widget.image != null)
      .evaluate()
      .isNotEmpty;

  /// The width in pixels of the picture drawn.
  int drawnWidth(WidgetTester tester) =>
      tester.widget<RawImage>(find.byType(RawImage)).image!.width;

  final pictureIcon = find.byIcon(fileIconFor('a.png'));

  Future<void> answer(WidgetTester tester, int attempt, Uint8List jpeg) async {
    await until(tester, () => begun.length > attempt);
    begun[attempt].complete(CoverOutcome.made(jpeg));
  }

  for (final brightness in Brightness.values) {
    testWidgets('a file that is no picture has its icon, ${brightness.name}', (
      tester,
    ) async {
      await show(tester, put('song.mp3'), brightness: brightness);
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.icon, fileIconFor('song.mp3'));
      final scheme = ThemeData(brightness: brightness).colorScheme;
      expect(icon.color, scheme.onSurfaceVariant);
      expect(find.byType(Image), findsNothing);
    });
  }

  testWidgets('the icon stands until the picture is drawn, in the same place', (
    tester,
  ) async {
    await show(tester, put('a.png'));
    expect(pictureIcon, findsOneWidget);
    final place = tester.getRect(find.byType(AttachmentThumb));

    await answer(tester, 0, solidJpeg(60, 90));
    await until(
      tester,
      pictured,
      // One or the other, at every frame.
      meanwhile: () =>
          expect(pictureIcon.evaluate().isNotEmpty, isNot(pictured())),
    );
    expect(pictureIcon, findsNothing);
    expect(tester.getRect(find.byType(AttachmentThumb)), place);
    expect(tester.getRect(find.byType(RawImage)), place);
  });

  testWidgets('the picture is decoded for the place it fills', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final file = put('a.png');
    await show(tester, file, size: const Size(44, 36));
    await answer(tester, 0, solidJpeg(640, 480));
    await until(tester, pictured);
    expect(drawnWidth(tester), 80);

    await show(tester, file);
    await until(tester, () => drawnWidth(tester) == 240);
  });

  testWidgets('a picture that cannot be made keeps the icon', (tester) async {
    final file = put('a.png');
    await show(tester, file);
    await until(tester, () => begun.isNotEmpty);
    begun.single.complete(const CoverOutcome.none());
    // Asked again, the same file is answered once the first answer was given.
    var answered = false;
    unawaited(thumbnails.request(file).bytes.then((_) => answered = true));
    await until(tester, () => answered);
    expect(pictureIcon, findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('without thumbnails there is the icon', (tester) async {
    await show(tester, put('a.png'), none: true);
    expect(pictureIcon, findsOneWidget);
  });

  testWidgets('what leaves the screen before its turn is given up', (
    tester,
  ) async {
    thumbnails.request(put('first.png'));
    await until(tester, () => begun.length == 1);
    await show(tester, put('a.png'));
    await until(tester, () => thumbnails.waiting == 1);

    await tester.pumpWidget(const SizedBox());
    expect(thumbnails.waiting, 0);
  });

  testWidgets('another file gives the first up, and shows its own icon', (
    tester,
  ) async {
    await show(tester, put('a.png'));
    await answer(tester, 0, solidJpeg(60, 90));
    await until(tester, pictured);

    await show(tester, put('b.png'));
    expect(pictureIcon, findsOneWidget);
    expect(pictured(), isFalse);
    await answer(tester, 1, solidJpeg(60, 90));
    await until(tester, pictured);
  });

  testWidgets('the same file built again does not blink', (tester) async {
    await show(tester, put('a.png'));
    await answer(tester, 0, solidJpeg(60, 90));
    await until(tester, pictured);
    void steady() {
      expect(pictured(), isTrue);
      expect(pictureIcon, findsNothing);
    }

    final file = put('a.png', uses: 4);
    await show(tester, file);
    steady();

    // Changed, it keeps its picture until the new one is drawn.
    await show(tester, put('a.png', size: 9));
    steady();
    await answer(tester, 1, solidJpeg(30, 30));
    await until(tester, () => drawnWidth(tester) == 30, meanwhile: steady);
  });

  testWidgets('a changed file with no picture any more goes to the icon', (
    tester,
  ) async {
    await show(tester, put('a.png'));
    await answer(tester, 0, solidJpeg(60, 90));
    await until(tester, pictured);
    await show(tester, put('a.png', size: 9));
    await until(tester, () => begun.length == 2);
    begun[1].complete(const CoverOutcome.none());
    await until(tester, () => !pictured());
    expect(pictureIcon, findsOneWidget);
  });

  testWidgets('says nothing to a screen reader', (tester) async {
    await show(tester, put('a.png'));
    await answer(tester, 0, solidJpeg(60, 90));
    await until(tester, pictured);
    expect(
      find.descendant(
        of: find.byType(AttachmentThumb),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
  });
}
