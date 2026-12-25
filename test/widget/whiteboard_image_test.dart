// A whiteboard drawn with no window (#1615): as a picture, on one page of a
// PDF, still inside a note, and what the pane's menus save.
// On a Mac: the pictures are decoded and the drawing rastered by the engine.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:niman/src/diagrams/diagram_image.dart';
import 'package:niman/src/markdown/render/embed_view.dart';
import 'package:niman/src/markdown/render/whiteboard_embed_scope.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_embed.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_image.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_pane.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_link_source.dart';

const Color _red = Color(0xFFFF0000);

Map<String, Object?> _card(String id, double x, {String? text, String? file}) =>
    {
      'id': id,
      'type': file == null ? 'text' : 'file',
      'text': ?text,
      'file': ?file,
      'x': x,
      'y': 0,
      'width': 200,
      'height': 100,
    };

WhiteboardDocument _board(List<Map<String, Object?>> nodes) =>
    WhiteboardDocument.parse(jsonEncode({'nodes': nodes, 'edges': <Object>[]}));

void main() {
  late Directory root;
  final theme = ThemeData(brightness: Brightness.light);

  setUp(() {
    root = Directory.systemTemp.createTempSync('niman_whiteboard_image_');
    final picture = img.Image(width: 40, height: 20)
      ..clear(img.ColorRgb8(255, 0, 0));
    File(p.join(root.path, 'red.png')).writeAsBytesSync(img.encodePng(picture));
  });
  tearDown(() => root.deleteSync(recursive: true));

  NoteServices services([List<String> files = const ['red.png']]) =>
      NoteServices(
        libraryRoot: root.path,
        linkSource: FakeLinkSource(notes: files),
      );

  /// The colour of [image] at the whiteboard point [at], its margin's corner
  /// being at `(-24, -24)`.
  Future<Color> colorAt(ui.Image image, Offset at) async {
    final data = (await image.toByteData())!;
    final x = ((at.dx + 24) * diagramImagePixelRatio).round();
    final y = ((at.dy + 24) * diagramImagePixelRatio).round();
    final from = (y * image.width + x) * 4;
    return Color.fromARGB(
      data.getUint8(from + 3),
      data.getUint8(from),
      data.getUint8(from + 1),
      data.getUint8(from + 2),
    );
  }

  testWidgets('the picture has the cards, their pictures and the ground', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final image = (await whiteboardImage(
        _board([
          _card('a', 0, file: 'red.png'),
          _card('b', 300, text: '![[red.png]]'),
        ]),
        theme: theme,
        path: 'Trip.canvas',
        services: services(),
      ))!;
      expect(image.width, ((500 + 48) * diagramImagePixelRatio).round());
      expect(await colorAt(image, const Offset(100, 50)), _red);
      // In the text card the picture starts at the card's own margin.
      expect(await colorAt(image, const Offset(320, 20)), _red);
      expect(
        await colorAt(image, const Offset(250, 50)),
        theme.colorScheme.surface,
      );
      image.dispose();
    });
  });

  testWidgets('an SVG is on its card, in a note and behind a group', (
    tester,
  ) async {
    File(p.join(root.path, 'red.svg')).writeAsStringSync(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 4 2"> '
      '<rect width="4" height="2" fill="#ff0000"/></svg>',
    );
    await tester.runAsync(() async {
      final image = (await whiteboardImage(
        _board([
          _card('a', 0, file: 'red.svg'),
          _card('b', 300, text: '![[red.svg]]'),
        ]),
        theme: theme,
        path: 'Trip.canvas',
        services: services(['red.svg']),
      ))!;
      expect(await colorAt(image, const Offset(100, 50)), _red);
      expect(await colorAt(image, const Offset(320, 20)), _red);
      image.dispose();
    });
  });

  testWidgets('one too large for its text is drawn as from afar', (
    tester,
  ) async {
    final wide = _board([
      _card('a', 0, file: 'red.png'),
      _card('b', 40000, text: 'far'),
    ]);
    final frame = whiteboardFrameOf(WhiteboardScene(wide))!;
    expect(frame.zoom, lessThan(0.35));
    await tester.runAsync(() async {
      final image = (await whiteboardImage(
        wide,
        theme: theme,
        path: 'Trip.canvas',
        services: services(),
      ))!;
      expect(image.width, lessThanOrEqualTo(diagramImageMaxSide + 1));
      image.dispose();
    });
  });

  testWidgets('an empty one is no picture, and a PDF is one page', (
    tester,
  ) async {
    await tester.runAsync(() async {
      expect(
        await whiteboardPng(_board([]), theme: theme, path: 'Trip.canvas'),
        isNull,
      );
      final pdf = (await whiteboardPdf(
        _board([_card('a', 0, text: 'one')]),
        theme: theme,
        path: 'Trip.canvas',
      ))!;
      final text = latin1.decode(pdf);
      expect(text, startsWith('%PDF'));
      expect(text, contains('/Count 1'));
      // Wider than it is tall, on its side.
      final box = RegExp(r'/MediaBox \[0 0 ([\d.]+) ([\d.]+)\]')
          .firstMatch(text)!;
      expect(
        double.parse(box.group(1)!),
        greaterThan(double.parse(box.group(2)!)),
      );
    });
  });

  group('in a note', () {
    Future<void> pump(
      WidgetTester tester,
      WhiteboardRead read,
      List<String> opened, {
      bool on = true,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WhiteboardEmbedScope(
              builder: on
                  ? (path, placeholder) => WhiteboardEmbed(
                      path: path,
                      placeholder: placeholder,
                      services: NoteServices(
                        libraryRoot: root.path,
                        onOpenNote: (path, _) => opened.add(path),
                      ),
                      read: (_) async => read,
                    )
                  : null,
              child: EmbedView(
                target: 'Trip.canvas',
                display: 'Trip.canvas',
                onResolve: (_) async =>
                    p.join(root.path, 'Trips', 'Trip.canvas'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final embed = find.byType(WhiteboardEmbed);

    testWidgets('it is drawn whole, and a tap opens it', (tester) async {
      final opened = <String>[];
      final board = _board([_card('a', 0, text: 'Boots')]);
      await pump(tester, WhiteboardRead.read(board), opened);
      final card = tester.getRect(find.byKey(const Key('whiteboard-card-a')));
      final place = tester.getRect(embed);
      expect(place.contains(card.topLeft), isTrue);
      expect(place.contains(card.bottomRight), isTrue);
      await tester.tap(embed);
      expect(opened, ['Trips/Trip.canvas']);
    });

    testWidgets('one that cannot be read, or the feature off, is words', (
      tester,
    ) async {
      await pump(tester, const WhiteboardRead.failed('broken'), []);
      expect(find.text('![[Trip.canvas]]'), findsOne);
      await pump(tester, WhiteboardRead.read(_board([])), [], on: false);
      expect(embed, findsNothing);
      expect(find.text('![[Trip.canvas]]'), findsOne);
    });
  });

  testWidgets('the menus save all of it, or what is selected', (tester) async {
    final saved = <({String name, Future<Uint8List> Function() make})>[];
    final board = _board([
      _card('a', 0, text: 'one'),
      _card('b', 300, text: 'two'),
    ]);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WhiteboardPane(
            path: p.join(root.path, 'Trip.canvas'),
            libraryPath: 'Trip.canvas',
            root: root.path,
            load: () async => WhiteboardRead.read(board),
            services: NoteServices(
              libraryRoot: root.path,
              saveFile: ({
                required beside,
                required name,
                required label,
                required mimeType,
                required make,
              }) async => saved.add((name: name, make: make)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<int> widthOf(int at) async => (await tester.runAsync(() async {
      final picture = await decodeImageFromList(await saved[at].make());
      final width = picture.width;
      picture.dispose();
      return width;
    }))!;

    await tester.tap(find.byKey(const Key('whiteboard-view-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('whiteboard-view-save-image')));
    await tester.pumpAndSettle();
    expect(saved.single.name, 'Trip.png');
    expect(await widthOf(0), 548 * 3);

    await tester.tap(find.byKey(const Key('whiteboard-card-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('whiteboard-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('whiteboard-save-image')));
    await tester.pumpAndSettle();
    expect(await widthOf(1), 248 * 3);

    await tester.tap(find.byKey(const Key('whiteboard-view-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('whiteboard-view-save-pdf')));
    await tester.pumpAndSettle();
    expect(saved.last.name, 'Trip.pdf');
  });
}
