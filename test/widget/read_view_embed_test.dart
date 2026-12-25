// `![[…]]` embeds in the read mode: images render inline, other binaries and
// missing targets render as the note's own text, and a plain wikilink beside
// one stays a wikilink.
//
// The same five cases `embed_test.dart` holds for the legacy preview — which is
// where they only existed until now: the read view's embed path was written in
// phase 2 and never verified, so "images render" was a claim rather than a test
// (asked on a device, 2026-09-21).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:katex_dart/katex_dart.dart' show KatexOptions, renderToBox;
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/preview/aspect_image.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/preview/picture_file.dart';

import '../fakes/text_tops.dart';

/// The transparent 1x1 PNG the test image uses.
const _onePxPng =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42'
    'mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

void main() {
  late Directory temp;
  late File png;
  late File epub;

  setUpAll(() async {
    temp = await Directory.current.createTemp('niman_read_embed_');
    png = File('${temp.path}/img.png')
      ..writeAsBytesSync(base64Decode(_onePxPng));
    epub = File('${temp.path}/book.epub')..writeAsStringSync('not a zip');
  });

  tearDownAll(() async {
    await temp.delete(recursive: true);
  });

  Future<void> pump(
    WidgetTester tester,
    String data, {
    Future<String?> Function(String target)? resolve,
    void Function(String ref, String? display)? onWikiLink,
  }) async {
    tester.view.physicalSize = const Size(600, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cache = MathCache(
      renderer: (tex, {required displayMode}) =>
          renderToBox(tex, options: KatexOptions(displayMode: displayMode)),
    );
    addTearDown(cache.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownReadView(
            buffer: SourceBuffer.fromText(data),
            parser: ReadParser(),
            mathCache: cache,
            embedResolver: resolve,
            onTapWikiLink: onWikiLink == null
                ? null
                : (inner) => onWikiLink(inner, null),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('an image embed renders inline', (tester) async {
    await pump(
      tester,
      'before ![[img.png]] after\n',
      resolve: (_) async => png.path,
    );
    expect(find.byType(Image), findsOneWidget);
    expect(find.textContaining('![[img.png]]'), findsNothing);
  });

  testWidgets('an SVG embed is drawn as wide as the text', (tester) async {
    final svg = File('${temp.path}${Platform.pathSeparator}plan.svg')
      ..writeAsStringSync(
        '<svg xmlns="http://www.w3.org/2000/svg" width="8" height="2"/>',
      );
    await pump(tester, '![[plan.svg]]\n', resolve: (_) async => svg.path);
    // The width is known after the first layout.
    await tester.pump();
    final image = tester.widget<Image>(find.byType(Image)).image;
    expect(image, isA<SvgFileImage>());
    expect((image as SvgFileImage).path, svg.path);
    expect(image.width, greaterThanOrEqualTo(512));
    expect(find.textContaining('![[plan.svg]]'), findsNothing);
  });

  testWidgets('a picture whose target has no extension draws by its file', (
    tester,
  ) async {
    // An EPUB's pictures: `epub-picture:N`, resolved to `<dir>/N.png`.
    final cover = File('${temp.path}${Platform.pathSeparator}0.png')
      ..writeAsBytesSync(base64Decode(_onePxPng));
    for (final source in ['![](epub-picture:0)', '![Cover](epub-picture:0)']) {
      await pump(
        tester,
        '$source\n\nText.\n',
        resolve: (target) async =>
            target == 'epub-picture:0' ? cover.path : null,
      );
      expect(find.byType(Image), findsOneWidget, reason: source);
      expect(
        find.textContaining('epub-picture', findRichText: true),
        findsNothing,
        reason: source,
      );
    }
  });

  testWidgets("a binary embed renders the note's own text", (tester) async {
    await pump(
      tester,
      'see ![[book.epub]] here\n',
      resolve: (_) async => epub.path,
    );
    expect(find.byType(Image), findsNothing);
    expect(
      find.textContaining('![[book.epub]]', findRichText: true),
      findsWidgets,
    );
  });

  testWidgets('a missing target renders its text (no crash)', (tester) async {
    await pump(tester, 'gone ![[nowhere.jpeg]]\n', resolve: (_) async => null);
    expect(tester.takeException(), isNull);
    expect(
      find.textContaining('![[nowhere.jpeg]]', findRichText: true),
      findsWidgets,
    );
  });

  testWidgets('an alias displays instead of the raw target', (tester) async {
    await pump(
      tester,
      '![[book.epub|The book]]\n',
      resolve: (_) async => epub.path,
    );
    expect(
      find.textContaining('![[The book]]', findRichText: true),
      findsWidgets,
    );
  });

  testWidgets('an escaped pipe in an embed is the separator, in a table or '
      'out of it (#932)', (tester) async {
    for (final data in [
      '| a |\n| - |\n| ![[img.png\\|200]] |\n',
      'before ![[img.png\\|200]] after\n',
    ]) {
      final asked = <String>[];
      await pump(
        tester,
        data,
        resolve: (target) async {
          asked.add(target);
          return png.path;
        },
      );
      expect(asked, ['img.png'], reason: data);
      expect(find.byType(Image), findsOneWidget, reason: data);
    }
  });

  testWidgets('a plain wikilink beside an embed stays a wikilink', (
    tester,
  ) async {
    final tapped = <String>[];
    await pump(
      tester,
      '![[img.png]] and [[Other]]\n',
      resolve: (_) async => png.path,
      onWikiLink: (ref, display) => tapped.add(ref),
    );
    expect(find.byType(Image), findsOneWidget);
    // Tap the wikilink's own glyphs: the paragraph is a whole line wide, and
    // its centre is not where the word is.
    await tester.tapOnText(find.textRange.ofSubstring('Other'));
    await tester.pump();
    expect(tapped, isNotEmpty, reason: 'the wikilink still follows');
  });

  for (final (above, where) in [
    (10.0, "across the view's top"),
    (90.0, 'above the view'),
  ]) {
    testWidgets('a picture that comes in late $where moves nothing under it', (
      tester,
    ) async {
      final resolved = Completer<String?>();
      // A file of its own: a load a test before left under way is cached by
      // its path, and never ends.
      final late = png.copySync('${temp.path}/late-${above.round()}.png');
      final prose = List.filled(12, 'prose').join(' ');
      await pump(
        tester,
        [
          for (var at = 0; at < 60; at++)
            if (at == 30) '![[late.png]]' else 'P$at. $prose',
        ].join('\n\n'),
        resolve: (_) => resolved.future,
      );
      final view = tester.state<MarkdownReadViewState>(
        find.byType(MarkdownReadView),
      )..jumpToLine(60);
      await tester.pumpAndSettle();
      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byWidget(view.widget),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      position.jumpTo(position.pixels + above);
      await tester.pumpAndSettle();
      final marks = RegExp(r'P\d+\.');
      final before = textTops(tester, marks);
      resolved.complete(late.path);
      // Off screen too, the picture is decoded, and takes its own height.
      final picture = find.descendant(
        of: find.byType(AspectImage, skipOffstage: false),
        matching: find.byType(AspectRatio, skipOffstage: false),
        skipOffstage: false,
      );
      while (picture.evaluate().isEmpty) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(tester.getSize(picture).height, greaterThan(200));
      expectMovedBy(before, textTops(tester, marks), 0);
    });
  }
}
