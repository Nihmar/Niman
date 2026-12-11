// The picture editor (#1480): the turns, the frame, and the two ways to keep
// the result.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:niman/src/ui/picture_crop_overlay.dart';
import 'package:niman/src/ui/picture_editor.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  late String path;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_pic_editor_');
    path = p.join(dir.path, 'wide.png');
    // 40 wide, 20 high.
    File(path)
        .writeAsBytesSync(img.encodePng(img.Image(width: 40, height: 20)));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> pump(
    WidgetTester tester, {
    required PictureKeep saveCopy,
    PictureKeep? replace,
    VoidCallback? onDone,
  }) async {
    tester.view.physicalSize = const Size(800, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PictureEditor(
            path: path,
            saveCopy: saveCopy,
            replace: replace,
            onDone: onDone ?? () {},
          ),
        ),
      ),
    );
    // The picture is read from disk, in real time.
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      if (find.byType(PictureCropOverlay).evaluate().isNotEmpty) break;
    }
  }

  Size frame(WidgetTester tester) =>
      tester.getSize(find.byKey(const Key('picture-editor-image')));

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pump();
  }

  testWidgets('shows the picture with its frame, and turns it', (tester) async {
    await pump(tester, saveCopy: (_, _) async {});
    expect(frame(tester).width / frame(tester).height, closeTo(2, 0.01));
    await tapKey(tester, 'picture-rotate-right');
    expect(frame(tester).width / frame(tester).height, closeTo(0.5, 0.01));
    await tapKey(tester, 'picture-rotate-left');
    expect(frame(tester).width / frame(tester).height, closeTo(2, 0.01));
  });

  testWidgets('keeps nothing until it has changed something', (tester) async {
    await pump(tester, saveCopy: (_, _) async {}, replace: (_, _) async {});
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('picture-save-copy')))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<TextButton>(find.byKey(const Key('picture-replace')))
          .onPressed,
      isNull,
    );
    await tapKey(tester, 'picture-rotate-right');
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('picture-save-copy')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('saves the turned and cropped picture as a copy', (tester) async {
    Uint8List? kept;
    String? extension;
    var done = false;
    await pump(
      tester,
      saveCopy: (bytes, ext) async {
        kept = bytes;
        extension = ext;
      },
      onDone: () => done = true,
    );
    await tapKey(tester, 'picture-rotate-right');
    // Drag the frame's top left corner to the middle of the turned picture.
    final box = tester.getRect(find.byType(PictureCropOverlay));
    await tester.dragFrom(
      box.topLeft + const Offset(1, 1),
      box.size.center(Offset.zero),
    );
    await tester.pump();

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('picture-save-copy')));
      for (var i = 0; i < 100 && kept == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();
    expect(kept, isNotNull);
    expect(extension, '.png');
    final out = img.decodeImage(kept!)!;
    // 40 by 20, turned: 20 by 40; the top left half of each side cut away.
    // The drag loses the touch slop on the way: about, not exactly, half.
    expect(out.width, closeTo(10, 3));
    expect(out.height, closeTo(20, 3));
    expect(done, isTrue);
  });

  testWidgets('says when it could not keep the picture, and stays', (
    tester,
  ) async {
    var done = false;
    await pump(
      tester,
      saveCopy: (_, _) async => throw const FileSystemException('full'),
      onDone: () => done = true,
    );
    await tapKey(tester, 'picture-rotate-left');
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('picture-save-copy')));
      for (var i = 0; i < 100; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
        if (find
            .byKey(const Key('picture-editor-error'))
            .evaluate()
            .isNotEmpty) {
          break;
        }
      }
    });
    await tester.pump();
    expect(find.byKey(const Key('picture-editor-error')), findsOneWidget);
    expect(done, isFalse);
  });

  testWidgets('offers no replacement where there is none', (tester) async {
    await pump(tester, saveCopy: (_, _) async {});
    expect(find.byKey(const Key('picture-replace')), findsNothing);
  });

  testWidgets('cancel leaves it', (tester) async {
    var done = false;
    await pump(tester, saveCopy: (_, _) async {}, onDone: () => done = true);
    await tapKey(tester, 'picture-cancel');
    expect(done, isTrue);
  });
}
