// The cards of a whiteboard (#1609): what each kind shows, where its file is
// found, and what a tap on it does.
import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/links/suggester.dart';
import 'package:niman/src/preview/cover_resize_image.dart';
import 'package:niman/src/preview/picture_file.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/file_family.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_add_sheet.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_file.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_open.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_sources.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_file_panel.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_inline_editor.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_markdown.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_note_picker.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_pane.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_picture.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/workspace/note_memento.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_link_source.dart';
import '../fakes/fake_wikilink_suggester.dart';

WhiteboardNode _node(
  String type, {
  String? text,
  String? file,
  String? subpath,
  String? url,
  String? label,
  String? background,
  String? backgroundStyle,
  Map<String, Object?> extra = const {},
}) => WhiteboardNode(
  id: 'n',
  type: type,
  text: text,
  file: file,
  subpath: subpath,
  url: url,
  label: label,
  background: background,
  backgroundStyle: backgroundStyle,
  extra: extra,
  x: 0,
  y: 0,
  width: 260,
  height: 160,
);

void main() {
  late FakeLinkSource links;
  late List<(String, String?)> opened;

  setUp(() {
    links = FakeLinkSource();
    opened = [];
  });

  NoteServices services({Future<ShelfBook?> Function(String path)? bookAt}) =>
      NoteServices(
        libraryRoot: p.join('lib', 'root'),
        linkSource: links,
        onOpenNote: (path, anchor) => opened.add((path, anchor)),
        // Nothing of a test is written to the disk.
        saveNote: (path, content, {required editSession, expected}) async =>
            null,
        bookAt: bookAt,
      );

  WhiteboardCardSources sourcesOf(NoteServices services) {
    final sources = WhiteboardCardSources(
      whiteboard: 'Travel/Plan.canvas',
      services: services,
    );
    addTearDown(sources.dispose);
    return sources;
  }

  Future<void> show(
    WidgetTester tester,
    WhiteboardNode node, {
    WhiteboardCardSources? sources,
    NoteServices? lent,
    Size size = const Size(260, 160),
    WhiteboardCardDetail detail = WhiteboardCardDetail.full,
    bool selected = false,
    double zoom = 1,
    double textScale = 1,
    TextDirection direction = TextDirection.ltr,
    VoidCallback? onOpen,
    VoidCallback? onLookFor,
  }) async {
    final library = lent ?? services();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Directionality(
            textDirection: direction,
            child: MediaQuery.withClampedTextScaling(
              minScaleFactor: textScale,
              maxScaleFactor: textScale,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox.fromSize(
                  size: size,
                  child: WhiteboardCardView(
                    node: node,
                    detail: detail,
                    services: library,
                    sources: sources ?? sourcesOf(library),
                    selected: selected,
                    zoom: zoom,
                    onOpen: onOpen ?? () {},
                    onLookFor: onLookFor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('a text card', () {
    testWidgets('is drawn as Markdown, not as its source', (tester) async {
      await show(
        tester,
        _node(
          'text',
          text:
              '# Loop\nA **bold** `code`\n- [ ] boots\n- [x] rope\n'
              '\n[Roads](https://roads.example) [[Teo]]',
        ),
        size: const Size(300, 400),
      );
      expect(find.textContaining('**', findRichText: true), findsNothing);
      expect(find.textContaining('# Loop', findRichText: true), findsNothing);
      expect(find.textContaining('[ ]', findRichText: true), findsNothing);
      expect(find.textContaining('](', findRichText: true), findsNothing);
      expect(find.textContaining('Loop', findRichText: true), findsOneWidget);
      expect(find.textContaining('boots', findRichText: true), findsWidgets);
      expect(find.textContaining('Roads', findRichText: true), findsWidgets);
    });

    testWidgets('fills its box and is cut there', (tester) async {
      final text = [for (var i = 0; i < 400; i++) 'line $i'].join('\n\n');
      await show(tester, _node('text', text: text), size: const Size(200, 500));
      expect(tester.takeException(), isNull);
      // Past the eight lines it used to stop at, and far from all of it.
      expect(find.textContaining('line 9', findRichText: true), findsOneWidget);
      expect(find.textContaining('line 399', findRichText: true), findsNothing);
    });

    test('only as much of it is read as its box can show', () {
      final long = 'word ' * 100000;
      final head = whiteboardMarkdownHead(long, const Size(260, 160));
      expect(head.length, lessThan(5000));
      const box = Size(260, 160);
      expect(whiteboardMarkdownHead('short\n', box), 'short\n');
      // A little larger or smaller reads the same text.
      expect(
        whiteboardMarkdownHead(long, const Size(261, 161)),
        whiteboardMarkdownHead(long, const Size(262, 162)),
      );
    });

    testWidgets('a tap on its link selects it, and follows it once selected', (
      tester,
    ) async {
      links.notes = ['People/Teo.md'];
      var taps = 0;
      final node = _node('text', text: '[[Teo]]');
      await show(tester, node, onOpen: () => taps++);
      final link = find.textContaining('Teo', findRichText: true);
      await tester.tapAt(tester.getTopLeft(link) + const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(opened, isEmpty);

      await show(tester, node, selected: true, onOpen: () => taps++);
      await tester.tapAt(tester.getTopLeft(link) + const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(opened.single.$1, 'People/Teo.md');
    });
  });

  group('a note card', () {
    testWidgets('shows title and first lines, never the frontmatter', (
      tester,
    ) async {
      links
        ..notes = ['Loop.md']
        ..previews['Loop.md'] = '---\ntags: [road]\n---\nTwo **days**.';
      await show(tester, _node('file', file: 'Loop.md'));
      expect(find.text('Loop'), findsOneWidget);
      expect(find.textContaining('days', findRichText: true), findsOneWidget);
      expect(find.textContaining('tags', findRichText: true), findsNothing);
      expect(find.textContaining('**', findRichText: true), findsNothing);
    });

    testWidgets('of a note with a type shows its fields', (tester) async {
      links
        ..notes = ['Teo.md']
        ..previews['Teo.md'] =
            '---\ntype: person\nrole: Ally\nscenes: 6\n---\nA friend.';
      await show(tester, _node('file', file: 'Teo.md'));
      expect(find.text('role'), findsOneWidget);
      expect(find.text('Ally'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.text('type'), findsNothing);
      expect(find.textContaining('friend', findRichText: true), findsOneWidget);
    });

    testWidgets('of an empty note is not a missing one', (tester) async {
      links
        ..notes = ['Empty.md']
        ..previews['Empty.md'] = '';
      await show(tester, _node('file', file: 'Empty.md'));
      expect(find.text('Empty'), findsOneWidget);
      expect(find.text(AppStrings.whiteboardNoteMissing), findsNothing);
    });

    testWidgets('of a note that cannot be read is not a missing one', (
      tester,
    ) async {
      links.notes = ['Locked.md'];
      await show(tester, _node('file', file: 'Locked.md'));
      expect(find.text('Locked'), findsOneWidget);
      expect(find.text(AppStrings.whiteboardNoteMissing), findsNothing);
    });

    testWidgets('starts at the heading it names', (tester) async {
      links
        ..notes = ['Loop.md']
        ..previews['Loop.md'] = '# One\nfirst\n\n# Two\nsecond';
      await show(tester, _node('file', file: 'Loop.md', subpath: '#Two'));
      expect(find.textContaining('second', findRichText: true), findsOneWidget);
      expect(find.textContaining('first', findRichText: true), findsNothing);
    });
  });

  group('a missing file', () {
    for (final (file, name, words) in [
      ('Gone.md', 'Gone', AppStrings.whiteboardNoteMissing),
      ('pics/gone.jpg', 'gone.jpg', AppStrings.whiteboardFileMissing),
      ('gone.pdf', 'gone.pdf', AppStrings.whiteboardFileMissing),
    ]) {
      testWidgets('$file says so and can be looked for', (tester) async {
        var looked = 0;
        await show(
          tester,
          _node('file', file: file),
          onLookFor: () => looked++,
        );
        expect(find.text(name), findsOneWidget);
        expect(find.text(words), findsOneWidget);
        await tester.tap(find.byKey(const Key('whiteboard-look-for-n')));
        expect(looked, 1);
      });
    }

    testWidgets('is one only once looked for', (tester) async {
      final gate = Completer<void>();
      links.queryGate = (_) => gate.future;
      final sources = sourcesOf(services());
      await show(tester, _node('file', file: 'Gone.md'), sources: sources);
      expect(find.text(AppStrings.whiteboardNoteMissing), findsNothing);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.whiteboardNoteMissing), findsOneWidget);
    });
  });

  group('the files of the cards', () {
    ValueNotifier<WhiteboardCardFile> follow(
      WhiteboardCardSources sources,
      String written, {
      bool content = true,
    }) {
      final seen = ValueNotifier(const WhiteboardCardFile.looking());
      final file = sources.fileOf(written, content: content);
      void copy() => seen.value = file.value;
      file.addListener(copy);
      addTearDown(() => file.removeListener(copy));
      return seen;
    }

    Future<void> until(
      ValueNotifier<WhiteboardCardFile> file,
      bool Function(WhiteboardCardFile file) holds,
    ) async {
      if (holds(file.value)) return;
      final done = Completer<void>();
      void look() {
        if (!done.isCompleted && holds(file.value)) done.complete();
      }

      file.addListener(look);
      await done.future;
      file.removeListener(look);
    }

    test('are looked for in one batch', () async {
      links.notes = ['a.md', 'b.md', 'c.md'];
      final sources = sourcesOf(services());
      final files = [
        for (final path in ['a.md', 'b.md', 'c.md', 'd.md'])
          follow(sources, path),
      ];
      for (final file in files) {
        await until(file, (file) => file.path != null || file.missing);
      }
      expect(links.queryBatches, 1);
      expect(files.last.value.missing, isTrue);
    });

    test('are found where the library has them now, not as written', () async {
      links
        ..notes = ['Vault/Notes/Loop.md']
        ..previews['Vault/Notes/Loop.md'] = 'here';
      final sources = sourcesOf(services());
      final file = follow(sources, 'Notes/loop.md');
      await until(file, (file) => file.note != null);
      expect(file.value.path, 'Vault/Notes/Loop.md');
      expect(file.value.note?.body, 'here');
      // The same name in a folder the path does not say is another file, as
      // it is for the index.
      final other = follow(sources, 'Old/Loop.md');
      await until(other, (file) => file.missing);
    });

    test('are followed: edited, deleted, brought back', () async {
      links
        ..notes = ['Loop.md']
        ..previews['Loop.md'] = 'one';
      final file = follow(sourcesOf(services()), 'Loop.md');
      await until(file, (file) => file.note?.body == 'one');
      links
        ..previews['Loop.md'] = 'two'
        ..announceChange();
      await until(file, (file) => file.note?.body == 'two');
      links
        ..notes = []
        ..announceChange();
      await until(file, (file) => file.missing);
      links
        ..notes = ['Loop.md']
        ..announceChange();
      await until(file, (file) => file.note?.body == 'two');
    });

    test('no more are remembered than kept, but the ones shown', () async {
      links.notes = [for (var i = 0; i < 10; i++) 'n$i.md'];
      final sources = WhiteboardCardSources(
        whiteboard: 'A.canvas',
        services: services(),
        kept: 2,
      );
      addTearDown(sources.dispose);
      final shown = follow(sources, 'n0.md');
      await until(shown, (file) => file.path != null);
      for (var i = 1; i < 10; i++) {
        final file = follow(sources, 'n$i.md');
        await until(file, (file) => file.path != null);
      }
      final batches = links.queryBatches;
      // Still followed, so still known.
      expect(sources.fileOf('n0.md').value.path, 'n0.md');
      expect(links.queryBatches, batches);
      expect(sources.remembered, 10);
    });

    test('one no card shows any more is let go of', () async {
      links.notes = [for (var i = 0; i < 10; i++) 'n$i.md'];
      final sources = WhiteboardCardSources(
        whiteboard: 'A.canvas',
        services: services(),
        kept: 2,
      );
      addTearDown(sources.dispose);
      for (var i = 0; i < 10; i++) {
        final file = sources.fileOf('n$i.md');
        final found = Completer<void>();
        void look() {
          if (file.value.path != null && !found.isCompleted) found.complete();
        }

        file.addListener(look);
        await found.future;
        file.removeListener(look);
      }
      expect(sources.remembered, lessThanOrEqualTo(3));
    });

    test('a far card does not read the note', () async {
      links.notes = ['Loop.md'];
      final file = follow(sourcesOf(services()), 'Loop.md', content: false);
      await until(file, (file) => file.path != null);
      expect(links.previewReads, isEmpty);
    });

    test('a change while they are looked for is not lost', () async {
      final first = Completer<void>();
      final asked = Completer<void>();
      links.queryGate = (batch) async {
        if (batch > 1) {
          // Only the second question finds it: the first was answered before.
          links.notes = ['Loop.md'];
          return;
        }
        asked.complete();
        await first.future;
      };
      final file = follow(sourcesOf(services()), 'Loop.md');
      await asked.future;
      links.announceChange();
      first.complete();
      await until(file, (file) => file.path != null);
      expect(links.queryBatches, 2);
    });
  });

  group('a picture', () {
    testWidgets('is decoded for the size it is shown at', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      links.notes = ['pics/fall.png'];
      final node = _node('file', file: 'pics/fall.png');
      CoverResizeImage shown() =>
          tester.widget<Image>(find.byType(Image)).image as CoverResizeImage;

      await show(tester, node);
      expect((shown().width, shown().height), (512, 256));
      expect(
        (shown().source as FileImage).file.path,
        File(p.join('lib', 'root', 'pics/fall.png')).path,
      );
      await show(tester, node, zoom: 1.2);
      final near = (shown().width, shown().height);
      expect(near, (768, 512));
      // A zoom that goes on decodes nothing until it has doubled.
      await show(tester, node, zoom: 1.9);
      expect((shown().width, shown().height), near);
    });

    testWidgets('that is an SVG is drawn for its box, again when nearer', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      links.notes = ['pics/plan.svg'];
      final node = _node('file', file: 'pics/plan.svg');
      SvgFileImage shown() =>
          tester.widget<Image>(find.byType(Image)).image as SvgFileImage;

      await show(tester, node);
      expect(shown().path, p.join('lib', 'root', 'pics', 'plan.svg'));
      expect((shown().width, shown().height), (512, 256));
      expect(shown().cover, isTrue);
      await show(tester, node, zoom: 1.2);
      expect((shown().width, shown().height), (768, 512));
    });

    test('covers its box without being decoded larger than it is', () {
      final wide = CoverResizeImage.sizeFor(
        4000,
        1000,
        width: 512,
        height: 512,
      );
      expect((wide.width, wide.height), (2048, 512));
      final small = CoverResizeImage.sizeFor(100, 80, width: 512, height: 512);
      expect((small.width, small.height), (100, 80));
    });

    testWidgets('of a kind the app does not draw is a file', (tester) async {
      links.notes = ['pics/plan.tiff'];
      await show(tester, _node('file', file: 'pics/plan.tiff'));
      expect(find.text('plan.tiff'), findsOneWidget);
      expect(find.byIcon(FileFamily.image.outline), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    for (final (style, fit, repeat) in [
      (null, BoxFit.cover, ImageRepeat.noRepeat),
      ('cover', BoxFit.cover, ImageRepeat.noRepeat),
      ('ratio', BoxFit.contain, ImageRepeat.noRepeat),
      ('repeat', BoxFit.none, ImageRepeat.repeat),
    ]) {
      testWidgets('behind a group, $style', (tester) async {
        links.notes = ['pics/fall.png'];
        await show(
          tester,
          _node(
            'group',
            label: 'Ideas',
            background: 'pics/fall.png',
            backgroundStyle: style,
          ),
          detail: WhiteboardCardDetail.title,
        );
        final image = tester.widget<Image>(find.byType(Image));
        expect(image.fit, fit);
        expect(image.repeat, repeat);
        expect(find.text('Ideas'), findsOneWidget);
      });
    }

    test('is decoded in steps of the zoom', () {
      expect(whiteboardDecodeScale(1), 1);
      expect(whiteboardDecodeScale(0.4), 0.5);
      expect(whiteboardDecodeScale(1.1), 2);
      expect(whiteboardDecodeScale(4), 4);
      expect(whiteboardDecodeScale(double.nan), 1);
    });
  });

  group('other files', () {
    testWidgets('have the icon of their family and their full name', (
      tester,
    ) async {
      links.notes = ['a/Other.canvas', 'a/song.mp3'];
      await show(tester, _node('file', file: 'a/Other.canvas'));
      expect(find.text('Other.canvas'), findsOneWidget);
      expect(find.byIcon(FileFamily.whiteboard.outline), findsOneWidget);
      await show(tester, _node('file', file: 'a/song.mp3'));
      expect(find.text('song.mp3'), findsOneWidget);
      expect(find.byIcon(FileFamily.audio.outline), findsOneWidget);
    });

    testWidgets('a book has its cover and its title', (tester) async {
      links.notes = ['a/dune.epub'];
      await show(
        tester,
        _node('file', file: 'a/dune.epub'),
        lent: services(
          bookAt: (path) async => ShelfBook(
            id: 1,
            path: path,
            kind: BookKind.of(path)!,
            title: 'The dunes',
            authors: const ['A. Writer'],
          ),
        ),
      );
      expect(find.byKey(const Key('book-cover')), findsOneWidget);
      expect(find.text('The dunes'), findsWidgets);
      expect(find.text('A. Writer'), findsWidgets);
    });

    testWidgets('a page has its title or host, and its address', (
      tester,
    ) async {
      const url = 'https://www.roads.example/today';
      await show(tester, _node('link', url: url));
      expect(find.text('roads.example'), findsOneWidget);
      expect(find.text(url), findsOneWidget);
      await show(
        tester,
        _node('link', url: url, extra: const {'title': 'Roads today'}),
      );
      expect(find.text('Roads today'), findsOneWidget);
    });
  });

  group('opening', () {
    Future<BuildContext> page(WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SizedBox())),
      );
      return tester.element(find.byType(SizedBox).first);
    }

    testWidgets('a file goes where the library has it', (tester) async {
      links.notes = ['Vault/Notes/Loop.md'];
      final lent = services();
      final context = await page(tester);
      await openWhiteboardNode(
        context,
        _node('file', file: 'Notes/Loop.md', subpath: '#Two'),
        sources: sourcesOf(lent),
        services: lent,
      );
      expect(opened, [('Vault/Notes/Loop.md', 'Two')]);
    });

    testWidgets('a file the library does not have says so', (tester) async {
      final lent = services();
      final context = await page(tester);
      await openWhiteboardNode(
        context,
        _node('file', file: 'gone.pdf'),
        sources: sourcesOf(lent),
        services: lent,
      );
      await tester.pump();
      expect(opened, isEmpty);
      expect(find.textContaining('gone.pdf'), findsOneWidget);
    });

    testWidgets('an address of an unknown scheme is asked about first', (
      tester,
    ) async {
      final context = await page(tester);
      final open = openWhiteboardAddress(context, 'ms-word:ofe|u|x');
      await tester.pumpAndSettle();
      expect(find.text('ms-word:ofe|u|x'), findsOneWidget);
      await tester.tap(find.text(AppStrings.actionCancel));
      await tester.pumpAndSettle();
      await open;
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a web address is not asked about', (tester) async {
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      final launched = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.arguments case {'url': final Object url}) launched.add(url);
        return true;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      final context = await page(tester);
      unawaited(openWhiteboardAddress(context, 'https://roads.example'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('whiteboard-open-address')), findsNothing);
      expect(launched, contains('https://roads.example'));
    });
  });

  group('writing in a card', () {
    late List<String> written;
    late int ended;
    late List<LogicalKeyboardKey> outside;
    late FocusNode surface;

    setUp(() {
      written = [];
      ended = 0;
      outside = [];
      surface = FocusNode();
    });
    tearDown(() => surface.dispose());

    /// The editor as the surface holds it: the surface takes the focus at
    /// every press, and single keys are its commands.
    Future<void> edit(
      WidgetTester tester, {
      String text = '',
      WikilinkSuggester? suggester,
      double scale = 1,
      VisualDensity density = VisualDensity.compact,
      Size size = const Size(220, 110),
      Offset at = const Offset(100, 200),
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(visualDensity: density),
          home: Scaffold(
            body: Focus(
              focusNode: surface,
              onKeyEvent: (_, event) {
                if (event is! KeyDownEvent) return KeyEventResult.ignored;
                outside.add(event.logicalKey);
                return KeyEventResult.handled;
              },
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) => surface.requestFocus(),
                child: Stack(
                  children: [
                    Positioned(
                      left: at.dx,
                      top: at.dy,
                      width: size.width * scale,
                      height: size.height * scale,
                      child: FittedBox(
                        fit: BoxFit.fill,
                        child: SizedBox.fromSize(
                          size: size,
                          child: WhiteboardInlineEditor(
                            nodeId: 'n',
                            initialText: text,
                            suggester: suggester,
                            onChanged: written.add,
                            onDone: () => ended++,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final field = find.byKey(const Key('whiteboard-inline-field-n'));
    String shown(WidgetTester tester) =>
        tester.widget<TextField>(field).controller!.text;

    testWidgets('a tap inside does not end it, one outside does', (
      tester,
    ) async {
      await edit(tester, text: 'some words here');
      await tester.tapAt(tester.getCenter(field));
      await tester.pumpAndSettle();
      expect(ended, 0);
      await tester.enterText(field, 'more');
      expect(written, ['more']);
      await tester.tapAt(const Offset(600, 500));
      await tester.pumpAndSettle();
      expect(ended, greaterThan(0));
    });

    testWidgets('its keys act on the text, not on the cards', (tester) async {
      await edit(tester, text: 'abc');
      tester.widget<TextField>(field).controller!.selection =
          const TextSelection.collapsed(offset: 3);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyH);
      await tester.pump();
      expect(shown(tester), 'ab');
      expect(written, ['ab']);
      expect(
        tester.widget<TextField>(field).controller!.selection.extentOffset,
        1,
      );
      expect(outside, isEmpty);
    });

    testWidgets('undo is of the text while it is written', (tester) async {
      await edit(tester, text: 'one');
      // The field keeps a step once the typing pauses: its own timer.
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(field, 'one two');
      await tester.pump(const Duration(seconds: 1));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.pump();
      expect(shown(tester), 'one');
      expect(written.last, 'one');
      await tester.sendKeyEvent(LogicalKeyboardKey.keyY);
      await tester.pump();
      expect(shown(tester), 'one two');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      expect(outside, isNot(contains(LogicalKeyboardKey.keyZ)));
      expect(outside, isNot(contains(LogicalKeyboardKey.keyY)));
    });

    testWidgets('a `[[` offers the notes, readable at any zoom', (
      tester,
    ) async {
      final suggester = FakeWikilinkSuggester(
        notes: const [
          NoteSuggestion(name: 'Teo Varga', target: 'Teo Varga', folder: ''),
          NoteSuggestion(name: 'Tide', target: 'Tide', folder: 'Sea'),
        ],
      );
      await edit(tester, suggester: suggester, scale: 0.5);
      await tester.enterText(field, 'Ask [[T');
      await tester.pumpAndSettle();
      final row = find.byKey(const Key('todo-link-option-0'));
      expect(row, findsOneWidget);
      // Not scaled with the card.
      expect(tester.getSize(row).width, greaterThan(300));
      expect(tester.getRect(row).top, greaterThanOrEqualTo(255));

      // Escape closes the list, and only then the card.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(row, findsNothing);
      expect(ended, 0);

      await tester.enterText(field, 'Ask [[Ti');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(shown(tester), 'Ask [[Tide]]');
      expect(written.last, 'Ask [[Tide]]');

      await tester.enterText(field, '[[Te');
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(written.last, '[[Teo Varga]]');
      expect(ended, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(ended, 1);
    });

    testWidgets('a phone has a Done, on screen wherever the card is', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(360, 640);
      addTearDown(tester.view.reset);
      final done = find.byKey(const Key('whiteboard-inline-done'));
      await edit(
        tester,
        density: VisualDensity.standard,
        at: const Offset(200, -20),
      );
      const screen = Rect.fromLTWH(0, 0, 360, 640);
      expect(screen.contains(tester.getTopLeft(done)), isTrue);
      expect(screen.contains(tester.getBottomRight(done)), isTrue);
      await tester.tap(done);
      expect(ended, 1);
      await edit(tester);
      expect(done, findsNothing);
    });

    testWidgets('another window in front does not end it', (tester) async {
      await edit(tester, text: 'one');
      final focus = tester.widget<TextField>(field).focusNode!;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      focus.unfocus();
      await tester.pump();
      expect(ended, 0);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      focus.requestFocus();
      await tester.pump();
      focus.unfocus();
      await tester.pump();
      expect(ended, 1);
    });

    testWidgets('on the surface itself, a tap in the text goes on with it', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WhiteboardPane(
              path: p.join('lib', 'A.canvas'),
              libraryPath: 'A.canvas',
              root: 'lib',
              services: services(),
              initialMemento: const NoteMemento(
                canvasX: 0,
                canvasY: 0,
                canvasZoom: 1,
              ),
              load: () async => WhiteboardRead.read(
                WhiteboardDocument.parse(
                  '{"nodes":[{"id":"n","type":"text","text":"some words", '
                  '"x":100,"y":100,"width":240,"height":120}],"edges":[]}',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final card = find.byKey(const Key('whiteboard-card-n'));
      await tester.tap(card);
      await tester.pumpAndSettle();
      if (field.evaluate().isEmpty) {
        await tester.tap(card);
        await tester.pumpAndSettle();
      }
      expect(field, findsOneWidget);
      await tester.tapAt(tester.getCenter(field));
      await tester.pumpAndSettle();
      expect(field, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pumpAndSettle();
      // The key took a letter, not the card.
      expect(field, findsOneWidget);
      expect(shown(tester).length, 'some words'.length - 1);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('a long text scrolls in its card', (tester) async {
      await edit(tester, text: [for (var i = 0; i < 60; i++) '$i'].join('\n'));
      expect(tester.takeException(), isNull);
      final scroll = tester.state<ScrollableState>(
        find.descendant(of: field, matching: find.byType(Scrollable)).first,
      );
      expect(scroll.position.maxScrollExtent, greaterThan(200));
    });
  });

  group('adding a card', () {
    Future<void> panel(
      WidgetTester tester, {
      required List<String> found,
      required List<String> picked,
      List<String> recent = const [],
      Set<String> present = const {},
      String? exclude,
      bool draggable = false,
      List<String>? asked,
      List<String>? dropped,
      Size size = const Size(360, 400),
      double textScale = 1,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MediaQuery.withClampedTextScaling(
              minScaleFactor: textScale,
              maxScaleFactor: textScale,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox.fromSize(
                    size: size,
                    child: WhiteboardFilePanel(
                      find: (query) async {
                        asked?.add(query);
                        return query.isEmpty ? const [] : found;
                      },
                      recent: () async => recent,
                      present: present,
                      exclude: exclude,
                      draggable: draggable,
                      onPicked: picked.add,
                    ),
                  ),
                  if (dropped != null)
                    Expanded(
                      child: DragTarget<List<String>>(
                        onAcceptWithDetails: (details) =>
                            dropped.addAll(details.data),
                        builder: (_, _, _) => const SizedBox(
                          key: Key('surface'),
                          width: 300,
                          height: 100,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final search = find.byKey(const Key('whiteboard-note-search'));
    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(search, text);
      // The pause the panel waits for before it asks.
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
    }

    testWidgets('notes and files are found, the open whiteboard is not', (
      tester,
    ) async {
      final picked = <String>[];
      await panel(
        tester,
        found: ['Travel/Loop.md', 'pics/loop.jpg', 'My.canvas', 'Loop.canvas'],
        recent: ['Diary.md'],
        exclude: 'My.canvas',
        picked: picked,
      );
      expect(find.text('Diary'), findsOneWidget);
      await type(tester, 'loop');
      expect(find.text('Diary'), findsNothing);
      expect(find.text('Loop'), findsOneWidget);
      expect(find.text('Travel'), findsOneWidget);
      expect(find.text('Loop.canvas'), findsOneWidget);
      expect(find.text('My.canvas'), findsNothing);
      expect(find.byIcon(FileFamily.image.outline), findsOneWidget);
      await tester.tap(find.text('loop.jpg'));
      expect(picked, ['pics/loop.jpg']);
    });

    testWidgets('one already here is said in words', (tester) async {
      final handle = tester.ensureSemantics();
      await panel(
        tester,
        found: ['Loop.md', 'Costs.md'],
        present: {'Loop.md'},
        picked: [],
      );
      await type(tester, 'xx');
      expect(
        tester.getSemantics(find.text('Loop')).label,
        contains(AppStrings.whiteboardAlreadyHere),
      );
      expect(
        tester.getSemantics(find.text('Costs')).label,
        isNot(contains(AppStrings.whiteboardAlreadyHere)),
      );
      handle.dispose();
    });

    testWidgets('the arrows and Enter choose, the field keeps the focus', (
      tester,
    ) async {
      final picked = <String>[];
      final asked = <String>[];
      await panel(
        tester,
        found: [for (var i = 0; i < 40; i++) 'n$i.md'],
        picked: picked,
        asked: asked,
      );
      await type(tester, 'nn');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(picked, ['n2.md']);
      expect(tester.testTextInput.hasAnyClients, isTrue);
      // Up from the first is the last, brought into view.
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      }
      await tester.pumpAndSettle();
      expect(find.text('n39'), findsOneWidget);
      // Enter before the pause is over is about the text just typed.
      asked.clear();
      await tester.enterText(search, 'other');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(asked, ['other']);
      expect(picked.last, 'n0.md');
    });

    testWidgets('nothing found says so', (tester) async {
      await panel(tester, found: const [], picked: []);
      expect(find.byKey(const Key('whiteboard-note-none')), findsNothing);
      await type(tester, 'xx');
      expect(find.text(AppStrings.searchNoMatches), findsOneWidget);
    });

    testWidgets('beside the surface a row is dragged as a tree row is', (
      tester,
    ) async {
      final dropped = <String>[];
      final picked = <String>[];
      await panel(
        tester,
        found: const [],
        recent: ['Travel/Loop.md'],
        draggable: true,
        picked: picked,
        dropped: dropped,
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Loop')),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(0, 40));
      await gesture.moveTo(tester.getCenter(find.byKey(const Key('surface'))));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(dropped, ['Travel/Loop.md']);
      expect(picked, isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('fits a phone with large text', (tester) async {
      await panel(
        tester,
        found: ['${'long ' * 30}.pdf', 'a/${'deep/' * 30}b.md'],
        present: {'${'long ' * 30}.pdf'},
        picked: [],
        textScale: 2.5,
      );
      await type(tester, 'xx');
      expect(tester.takeException(), isNull);
    });

    testWidgets('the dialog says what it is for and answers', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (inner) {
              context = inner;
              return const Scaffold();
            },
          ),
        ),
      );
      final answer = showWhiteboardNotePicker(
        context,
        findNotes: (_) async => ['Loop.md'],
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.whiteboardAddFromLibrary), findsOneWidget);
      await tester.tap(find.text('Loop'));
      await tester.pumpAndSettle();
      expect(await answer, 'Loop.md');
    });

    for (final desktop in [true, false]) {
      testWidgets('is chosen by kind, desktop $desktop', (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(360, 640);
        addTearDown(tester.view.reset);
        WhiteboardAddKind? chosen;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(visualDensity: VisualDensity.standard),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () async => chosen = await showWhiteboardAddSheet(
                    context,
                    desktop: desktop,
                  ),
                  child: const Text('Add'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();
        expect(
          find.byType(BottomSheet),
          desktop ? findsNothing : findsOneWidget,
        );
        expect(find.text(AppStrings.whiteboardAddHere), findsOneWidget);
        for (final kind in WhiteboardAddKind.values) {
          expect(
            find.byKey(Key('whiteboard-add-${kind.name}')),
            findsOneWidget,
          );
        }
        await tester.tap(find.byKey(const Key('whiteboard-add-newNote')));
        await tester.pumpAndSettle();
        expect(chosen, WhiteboardAddKind.newNote);
      });
    }
  });

  group('sizes', () {
    final kinds = {
      'text': _node('text', text: '# ${'Long words ' * 40}\n- one\n- two'),
      'note': _node('file', file: 'Teo.md'),
      'missing': _node('file', file: 'gone/${'long ' * 30}.pdf'),
      'file': _node('file', file: 'a/${'long ' * 30}.zip'),
      'book': _node('file', file: 'a/dune.epub'),
      'page': _node('link', url: 'https://roads.example/${'x' * 300}'),
      'group': _node('group', label: 'Long name ' * 20),
    };
    for (final MapEntry(key: kind, value: node) in kinds.entries) {
      testWidgets('$kind fits small and large, in both directions', (
        tester,
      ) async {
        links
          ..notes = ['Teo.md', 'a/${'long ' * 30}.zip', 'a/dune.epub']
          ..previews['Teo.md'] =
              '---\ntype: person\n'
              '${'field: ${'v ' * 50}\n' * 1}'
              'other: ${'w ' * 50}'
              '\n---\n${'text ' * 400}';
        for (final size in const [Size(40, 30), Size(120, 60), Size(360, 90)]) {
          for (final detail in [
            WhiteboardCardDetail.title,
            WhiteboardCardDetail.full,
          ]) {
            await show(
              tester,
              node,
              size: size,
              detail: detail,
              textScale: 2.5,
              direction: TextDirection.rtl,
            );
            expect(tester.takeException(), isNull, reason: '$size $detail');
          }
        }
      });
    }
  });
}
