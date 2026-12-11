// A picture written anew under its own name (#1480) is shown anew: the
// image cache keys on the path, so the views that draw a picture by its path
// start again when it is said to have changed.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:niman/src/core/picture_changes.dart';
import 'package:niman/src/markdown/render/embed_view.dart';
import 'package:niman/src/ui/attachment_picture.dart';
import 'package:path/path.dart' as p;

Uint8List _png(int r, int g, int b) {
  final image = img.Image(width: 4, height: 4);
  img.fill(image, color: img.ColorRgb8(r, g, b));
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  late Directory dir;
  late String path;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_pic_changes_');
    path = p.join(dir.path, 'pic.png');
    File(path).writeAsBytesSync(_png(255, 0, 0));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  /// The first pixel of the picture on screen, as red, green, blue.
  Future<List<int>> shown(WidgetTester tester) async {
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      if (find.byType(RawImage).evaluate().isNotEmpty &&
          tester.widget<RawImage>(find.byType(RawImage)).image != null) {
        break;
      }
    }
    final image = tester.widget<RawImage>(find.byType(RawImage)).image!;
    final bytes = (await tester.runAsync(image.toByteData))!;
    return [bytes.getUint8(0), bytes.getUint8(1), bytes.getUint8(2)];
  }

  Future<void> rewrite(WidgetTester tester) async {
    File(path).writeAsBytesSync(_png(0, 0, 255));
    PictureChanges.changed(path);
    await tester.pump();
  }

  testWidgets('the picture pane shows the new pixels', (tester) async {
    tester.view.physicalSize = const Size(400, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AttachmentPicture(path: path)),
      ),
    );
    expect(await shown(tester), [255, 0, 0]);
    await rewrite(tester);
    expect(await shown(tester), [0, 0, 255]);
  });

  testWidgets("a note's embed shows the new pixels", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmbedView(
            target: 'pic.png',
            display: 'pic.png',
            onResolve: (_) async => path,
          ),
        ),
      ),
    );
    expect(await shown(tester), [255, 0, 0]);
    await rewrite(tester);
    expect(await shown(tester), [0, 0, 255]);
  });
}
