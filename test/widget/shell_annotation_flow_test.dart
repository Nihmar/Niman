// Annotating a PDF or a book from its pane (#284): the comment asked over
// the file, the companion written, the reader told and offered the note,
// and nothing written when they cancel. A passage highlighted (#626) in
// the colour last chosen, recoloured and removed.
//
// A link is written in pieces, which run on without spaces.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/annotation_picture.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/shell_annotation_flow.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession session;
  late UnsavedTracker unsaved;
  var written = 0;
  final opened = <(String, int)>[];

  setUp(() async {
    session = FakeLibrarySession();
    await session.open('/library', create: true);
    unsaved = UnsavedTracker();
    written = 0;
    opened.clear();
  });
  tearDown(() => unsaved.dispose());

  const annotation = Annotation(
    path: 'Books/Dune.pdf',
    place: PdfLocation(page: 34, chars: (start: 5, end: 25)),
    label: 'Dune, p. 34',
    quote: 'The spice must flow.',
  );

  Future<void> start(
    WidgetTester tester, {
    Annotation toAnnotate = annotation,
  }) async {
    final flow = ShellAnnotationFlow(
      controller: session,
      unsaved: unsaved,
      linkType: () => LinkType.wikilink,
      onWritten: () => written++,
      onOpen: (path, offset) => opened.add((path, offset)),
    );
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => flow.annotate(context, toAnnotate),
              child: const Text('annotate'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('annotate'));
    await tester.pumpAndSettle();
  }

  const note = 'Annotations/Dune - Annotation.md';

  testWidgets('the companion is written, and the note offered', (tester) async {
    await start(tester);
    await tester.enterText(
      find.byKey(const Key('annotation-comment')),
      'Remember this.',
    );
    await tester.tap(find.byKey(const Key('annotation-save')));
    await tester.pumpAndSettle();
    final text = session.contentOf(note);
    expect(text, startsWith('---\nannotates: "[[Books/Dune.pdf]]"\n---\n'));
    expect(
      text,
      contains(
        '> — [[Books/Dune.pdf#page=34&chars=5-25|Dune, p. 34]]\n'
        '\nRemember this.\n',
      ),
    );
    expect(written, 1);
    expect(find.text(AppStrings.annotationSaved), findsOneWidget);
    await tester.tap(find.text(AppStrings.annotationOpenNote));
    await tester.pumpAndSettle();
    expect(opened.single.$1, note);
    expect(text!.substring(opened.single.$2), startsWith('## Dune, p. 34'));
  });

  testWidgets('a passage annotated with a definition (#1383) opens with it '
      'written in, and writes it as the comment', (tester) async {
    await start(
      tester,
      toAnnotate: annotation.withComment('caminetto\n\n1. A small fireplace.'),
    );
    final field = tester.widget<TextField>(
      find.byKey(const Key('annotation-comment')),
    );
    expect(field.controller!.text, 'caminetto\n\n1. A small fireplace.');
    expect(find.text(annotation.quote), findsOneWidget);
    // Kept as it is.
    await tester.tap(find.byKey(const Key('annotation-save')));
    await tester.pumpAndSettle();
    expect(
      session.contentOf(note),
      contains('\ncaminetto\n\n1. A small fireplace.\n'),
    );
  });

  testWidgets('cancelled, nothing is written', (tester) async {
    await start(tester);
    await tester.tap(find.byKey(const Key('annotation-cancel')));
    await tester.pumpAndSettle();
    expect(session.contentOf(note), isNull);
    expect(written, 0);
    expect(find.text(AppStrings.annotationSaved), findsNothing);
  });

  group('highlights (#626)', () {
    ShellAnnotationFlow flow() => ShellAnnotationFlow(
      controller: session,
      unsaved: unsaved,
      linkType: () => LinkType.wikilink,
      onWritten: () => written++,
      onOpen: (path, offset) => opened.add((path, offset)),
    );

    test('a passage is highlighted in the colour last chosen', () async {
      session.highlightColourId = 'blue';
      await flow().highlight(annotation);
      expect(
        session.contentOf(note),
        endsWith(
          '> The spice must flow.\n'
          '> — [[Books/Dune.pdf#page=34&chars=5-25&highlight=blue'
          '|Dune, p. 34]]\n',
        ),
      );
      expect(written, 1);
    });

    test('a passage is highlighted in the colour given, which is the last '
        'chosen then', () async {
      session.highlightColourId = 'blue';
      final shell = flow();
      expect(await shell.colour, HighlightColour.blue);
      await shell.highlight(annotation, colour: HighlightColour.pink);
      expect(session.contentOf(note), contains('&highlight=pink|'));
      expect(await shell.colour, HighlightColour.pink);
    });

    test('a colour chosen is the one the next highlight takes', () async {
      // The highlight as its note holds it: the mark `marksOf` gives, read
      // here from the text, the fake keeping no index of frontmatter.
      AnnotationMark highlighted() {
        final link = annotationLinksIn(session.contentOf(note)!).single;
        return AnnotationMark(
          note: note,
          offset: link.offset,
          place: link.place,
          highlight: link.highlight,
          end: link.end,
          quote: link.quote,
          label: link.label,
        );
      }

      final shell = flow();
      await shell.highlight(annotation);
      expect(highlighted().highlight, HighlightColour.yellow);
      await shell.recolour(highlighted(), HighlightColour.pink);
      expect(session.highlightColourId, 'pink');
      expect(highlighted().highlight, HighlightColour.pink);
      await shell.removeHighlight(highlighted());
      expect(session.contentOf(note), isNot(contains('The spice')));
      expect(written, 3);
    });
  });

  group('a comic page or area with its picture (#1420)', () {
    late Directory dir;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('niman_flow_pic_');
    });
    tearDown(() => dir.deleteSync(recursive: true));

    final comic = Annotation(
      path: 'Comics/Saga.cbz',
      place: const PdfLocation(
        page: 12,
        area: (left: 52.0, top: 27.0, right: 96.0, bottom: 50.0),
      ),
      label: 'Page 12',
      picture: AnnotationPicture(
        bytes: img.encodeJpg(img.Image(width: 8, height: 8)),
        name: 'Saga - p12',
      ),
    );

    /// Opens the library at [root], and annotates [comic] with [comment]; the
    /// note cannot be written when [fails].
    Future<void> annotateAt(
      WidgetTester tester,
      String root, {
      bool fails = false,
    }) async {
      await session.close();
      await session.open(root, create: true);
      if (fails) session.createNoteError = Exception('disk full');
      await start(tester, toAnnotate: comic);
      expect(find.byKey(const Key('annotation-picture')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('annotation-comment')),
        'Look.',
      );
      await tester.tap(find.byKey(const Key('annotation-save')));
      // The picture is written on an isolate, which fake time never lets run.
      final failed = find.text(AppStrings.annotationFailed);
      for (var i = 0; i < 100; i++) {
        if (written > 0 || failed.evaluate().isNotEmpty) break;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    List<String> pictures() => [
      for (final f in Directory(p.join(dir.path, 'assets')).listSync())
        p.basename(f.path),
    ];

    testWidgets('is written into the attachments folder and embedded above '
        'the link', (tester) async {
      await annotateAt(tester, dir.path);
      final folder = Directory(
        p.join(dir.path, await session.attachmentsFolder),
      );
      final files = folder.listSync().map((f) => p.basename(f.path)).toList();
      expect(files, hasLength(1));
      expect(files.single, matches(r'^Saga - p12 - [0-9a-f]{4}\.jpg$'));
      expect(
        folder.listSync().single.statSync().size,
        comic.picture!.bytes.length,
      );
      expect(
        session.contentOf('Annotations/Saga - Annotation.md'),
        contains(
          '## Page 12\n'
          '\n'
          '![[${await session.attachmentsFolder}/${files.single}]]\n'
          '\n'
          '[[Comics/Saga.cbz#page=12&area=52,27,96,50|Page 12]]\n'
          '\n'
          'Look.\n',
        ),
      );
      expect(find.text(AppStrings.annotationSaved), findsOneWidget);
    });

    testWidgets('a picture that cannot be written leaves the annotation '
        'without one, and says so', (tester) async {
      // A library whose root is a file: nothing can be made under it.
      final blocker = File(p.join(dir.path, 'blocker'))..writeAsStringSync('x');
      await annotateAt(tester, blocker.path);
      final text = session.contentOf('Annotations/Saga - Annotation.md')!;
      expect(text, isNot(contains('![')));
      expect(
        text,
        contains('[[Comics/Saga.cbz#page=12&area=52,27,96,50|Page 12]]'),
      );
      expect(
        find.textContaining(AppStrings.annotationPictureFailed),
        findsOneWidget,
      );
    });

    testWidgets('is removed again when its note cannot be written, as nothing '
        'links to it', (tester) async {
      await annotateAt(tester, dir.path, fails: true);
      expect(find.text(AppStrings.annotationFailed), findsOneWidget);
      expect(session.contentOf('Annotations/Saga - Annotation.md'), isNull);
      expect(pictures(), isEmpty);
    });

    testWidgets('a file that was there before is kept when the note cannot '
        'be written', (tester) async {
      await session.close();
      await session.open(dir.path, create: true);
      final folder = await session.attachmentsFolder;
      final before = await tester.runAsync(
        () => storeAnnotationPicture(
          comic.picture!,
          libraryRoot: dir.path,
          folder: folder,
        ),
      );
      expect(before!.created, isTrue);
      await annotateAt(tester, dir.path, fails: true);
      expect(find.text(AppStrings.annotationFailed), findsOneWidget);
      expect(pictures(), [p.basename(before.picture.path!)]);
    });

    testWidgets('cancelled, no picture is written', (tester) async {
      await session.close();
      await session.open(dir.path, create: true);
      await start(tester, toAnnotate: comic);
      await tester.tap(find.byKey(const Key('annotation-cancel')));
      await tester.pumpAndSettle();
      expect(Directory(p.join(dir.path, 'assets')).existsSync(), isFalse);
      expect(dir.listSync(), isEmpty);
    });
  });
}
