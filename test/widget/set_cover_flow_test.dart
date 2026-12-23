// Setting the cover of a book (the Shelf's page): the picture from the
// picker, the clipboard or an address, shown beside the one there is, and
// written into the book, over a real library with fake pickers and a server
// on this machine.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/capture/capture_pictures.dart';
import 'package:niman/src/capture/paste/clipboard_files.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/covers/epub_cover.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/cover/cover_picture_from_clipboard.dart';
import 'package:niman/src/ui/shelf/cover/cover_picture_from_file.dart';
import 'package:niman/src/ui/shelf/cover/cover_picture_from_library.dart';
import 'package:niman/src/ui/shelf/cover/cover_picture_source.dart';
import 'package:niman/src/ui/shelf/cover/set_cover_flow.dart';
import 'package:niman/src/ui/shelf/cover/set_cover_seams.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/cover_pictures.dart';
import '../fakes/epub_library.dart';
import '../fakes/fake_library_session.dart';
import '../fakes/fake_opds_server.dart';

/// What the flow asks of a session: the library's folder and operations.
final class _Session implements LibrarySession {
  const new(this._library);

  final EpubTestLibrary _library;

  @override
  String? get root => _library.root.path;

  @override
  NoteOperations? get ops => _library.ops;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _Clipboard implements ClipboardFilesReader {
  const new(this.paths);

  final List<String> paths;

  @override
  Future<List<String>> read() async => paths;
}

/// Another place the pictures come from, that the dialog knows nothing of.
final class _Search implements CoverPictureSource {
  const new(this.bytes);

  final Uint8List bytes;

  @override
  Key get key => const Key('set-cover-search');

  @override
  IconData get icon => Icons.search;

  @override
  String get label => 'Search';

  @override
  Future<Uint8List?> pick(BuildContext context) async => bytes;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late EpubTestLibrary lib;
  String? picked;
  var pasted = <String>[];

  final set = find.byKey(const Key('set-cover-set'));
  final choose = find.byKey(const Key('set-cover-choose'));
  final link = find.byKey(const Key('set-cover-link'));
  final fetch = find.byKey(const Key('set-cover-fetch'));
  final error = find.byKey(const Key('set-cover-error'));
  final picture = find.byKey(const Key('set-cover-new'));

  /// Turns both event loops until [done]; what happened is awaited, no time.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    final deadline = DateTime.now().add(const Duration(seconds: 60));
    while (!done()) {
      if (DateTime.now().isAfter(deadline)) fail('it never came');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(1000, 800),
    bool trash = true,
    BookKind kind = BookKind.epub,
    List<CoverPictureSource> more = const [],
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      lib = await EpubTestLibrary.make(trash: trash);
    });
    addTearDown(() => tester.runAsync(lib.dispose));
    picked = null;
    pasted = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => unawaited(
                showSetCoverFlow(
                  context,
                  session: _Session(lib),
                  book: ShelfBook(
                    id: 1,
                    path: epubTestRel,
                    kind: kind,
                    title: 'Dune',
                  ),
                  drafts: lib.drafts,
                  seams: SetCoverSeams(
                    sources: [
                      CoverPictureFromFile(pickFile: () async => picked),
                      CoverPictureFromClipboard(() => _Clipboard(pasted)),
                      ...more,
                    ],
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    // Whether the trash is on is read from the library's settings.
    if (kind == BookKind.epub) {
      await until(tester, () => set.evaluate().isNotEmpty);
    }
    await tester.pumpAndSettle();
  }

  /// Writes [bytes] in a file of the device; its path.
  String fileOf(List<int> bytes, [String name = 'photo.jpg']) =>
      (File(p.join(lib.device.path, name))..writeAsBytesSync(bytes)).path;

  bool enabled(WidgetTester tester) =>
      tester.widget<FilledButton>(set).onPressed != null;

  String said(WidgetTester tester) => tester.widget<Text>(error).data!;

  testWidgets('a picture chosen is shown, then written into the book', (
    tester,
  ) async {
    await open(tester);
    expect(find.byKey(const Key('set-cover-dialog')), findsOneWidget);
    expect(enabled(tester), isFalse);
    expect(picture, findsNothing);
    expect(find.text(AppStrings.epubReviewTrash), findsOneWidget);

    final jpeg = solidJpeg(300, 480);
    picked = fileOf(jpeg);
    await tester.tap(choose);
    await until(tester, () => picture.evaluate().isNotEmpty);
    expect(enabled(tester), isTrue);

    await tester.tap(set);
    await until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('set-cover-dialog')), findsNothing);
    expect(find.text(AppStrings.epubCoverSetTrash), findsOneWidget);
    expect(await tester.runAsync(() => epubCoverPicture(lib.bookPath)), jpeg);
  });

  testWidgets('without the trash it says there is no way back', (tester) async {
    await open(tester, trash: false);
    expect(find.text(AppStrings.epubReviewNoTrash), findsOneWidget);
    picked = fileOf(solidJpeg(30, 48));
    await tester.tap(choose);
    await until(tester, () => picture.evaluate().isNotEmpty);
    await tester.tap(set);
    await until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
    expect(find.text(AppStrings.epubCoverSet), findsOneWidget);
  });

  testWidgets('a picker left without a choice changes nothing', (tester) async {
    await open(tester);
    await tester.tap(choose);
    await tester.pumpAndSettle();
    expect(error, findsNothing);
    expect(enabled(tester), isFalse);
  });

  testWidgets('a file that is no picture is said, and the last one kept', (
    tester,
  ) async {
    await open(tester);
    picked = fileOf(solidJpeg(30, 48));
    await tester.tap(choose);
    await until(tester, () => picture.evaluate().isNotEmpty);
    picked = fileOf([1, 2, 3], 'other.jpg');
    await tester.tap(choose);
    await until(tester, () => error.evaluate().isNotEmpty);
    expect(said(tester), AppStrings.epubCoverNotAPicture);
    expect(picture, findsOneWidget);
    expect(enabled(tester), isTrue);
  });

  testWidgets('the clipboard gives its picture, or says it has none', (
    tester,
  ) async {
    await open(tester);
    final paste = find.byKey(const Key('set-cover-paste'));
    await tester.tap(paste);
    await until(tester, () => error.evaluate().isNotEmpty);
    expect(said(tester), AppStrings.epubCoverClipboardEmpty);
    pasted = [fileOf(solidPng(30, 48), 'clip.png')];
    await tester.tap(paste);
    await until(tester, () => picture.evaluate().isNotEmpty);
    expect(error, findsNothing);
  });

  testWidgets('a picture of the library is chosen in its tree', (tester) async {
    final session = FakeLibrarySession();
    await session.open('library', create: true);
    addTearDown(session.dispose);
    await session.seedFile('Cover.png');
    final read = <String>[];
    await open(
      tester,
      more: [
        CoverPictureFromLibrary(
          session,
          read: (path) async {
            read.add(path);
            return solidJpeg(30, 48);
          },
        ),
      ],
    );
    await tester.tap(find.byKey(const Key('set-cover-library')));
    final row = find.descendant(
      of: find.byKey(const Key('note-picker')),
      matching: find.textContaining('Cover'),
    );
    await until(tester, () => row.evaluate().isNotEmpty);
    await tester.tap(row);
    await until(tester, () => picture.evaluate().isNotEmpty);
    expect(read, [p.join('library', 'Cover.png')]);
    expect(enabled(tester), isTrue);
  });

  testWidgets('the app offers the device, the library and the clipboard', (
    tester,
  ) async {
    final session = FakeLibrarySession();
    addTearDown(session.dispose);
    expect(
      [for (final source in SetCoverSeams.of(session).sources) source.key],
      const [
        Key('set-cover-choose'),
        Key('set-cover-library'),
        Key('set-cover-paste'),
      ],
    );
  });

  testWidgets('another source is one more button', (tester) async {
    await open(tester, more: [_Search(solidJpeg(30, 48))]);
    await tester.tap(find.byKey(const Key('set-cover-search')));
    await until(tester, () => picture.evaluate().isNotEmpty);
    expect(enabled(tester), isTrue);
  });

  group('from a link', () {
    /// A server that sends [answer], and what it was asked.
    Future<FakeOpdsServer> serve(
      WidgetTester tester,
      FutureOr<void> Function(HttpRequest request) answer,
    ) async {
      final server = (await tester.runAsync(
        () => FakeOpdsServer.start(answer),
      ))!;
      addTearDown(() => tester.runAsync(server.close));
      return server;
    }

    testWidgets('the picture there, whatever the server says it is', (
      tester,
    ) async {
      final jpeg = solidJpeg(30, 48);
      final server = await serve(tester, (request) {
        if (request.uri.path == '/moved') {
          request.response
            ..statusCode = HttpStatus.found
            ..headers.set(HttpHeaders.locationHeader, '/cover');
          return;
        }
        request.response
          ..headers.contentType = ContentType.binary
          ..add(jpeg);
      });
      await open(tester);
      await tester.enterText(link, ' ${server.url('/moved')} ');
      await tester.tap(fetch);
      await until(tester, () => picture.evaluate().isNotEmpty);
      expect(server.requests.map((r) => r.path), ['/moved', '/cover']);
      expect(server.requests.map((r) => r.authorization), [null, null]);
      expect(server.requests.first.accept, startsWith('image/*'));
      await tester.tap(set);
      await until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
      expect(await tester.runAsync(() => epubCoverPicture(lib.bookPath)), jpeg);
    });

    testWidgets('a page is no picture, and an error is said', (tester) async {
      final server = await serve(tester, (request) {
        if (request.uri.path == '/gone') {
          request.response.statusCode = HttpStatus.notFound;
          return;
        }
        request.response
          ..headers.contentType = ContentType('image', 'jpeg')
          ..write('<html><body>Sign in</body></html>');
      });
      await open(tester);
      await tester.enterText(link, '${server.url('/page.jpg')}');
      await tester.tap(fetch);
      await until(tester, () => error.evaluate().isNotEmpty);
      expect(said(tester), AppStrings.epubCoverNotAPicture);
      await tester.enterText(link, '${server.url('/gone')}');
      await tester.tap(fetch);
      await until(
        tester,
        () =>
            error.evaluate().isNotEmpty &&
            said(tester) == AppStrings.captureFailStatus('404'),
      );
      expect(enabled(tester), isFalse);
    });

    testWidgets('one that is too heavy is said to be', (tester) async {
      final server = await serve(tester, (request) {
        request.response.add(Uint8List(maxCapturedPictureBytes + 1));
      });
      await open(tester);
      await tester.enterText(link, '${server.url('/big.jpg')}');
      await tester.tap(fetch);
      await until(tester, () => error.evaluate().isNotEmpty);
      expect(said(tester), AppStrings.epubCoverTooLarge);
    });

    testWidgets('only http and https are asked', (tester) async {
      await open(tester);
      for (final text in ['', 'file:///C:/a.jpg', 'a picture', 'ftp://a/b']) {
        await tester.enterText(link, text);
        await tester.tap(fetch);
        await tester.pump();
        expect(said(tester), AppStrings.captureInvalidUrl, reason: text);
      }
    });
  });

  testWidgets('a book with changes not saved keeps the dialog, and says it', (
    tester,
  ) async {
    await open(tester);
    await tester.runAsync(
      () => lib.drafts.write(
        EpubDraft(
          root: lib.root.path,
          path: epubTestRel,
          size: 1,
          modifiedMs: 1,
          chapters: const {
            epubTestOne: DraftChapter(original: 'a\n', edited: 'b\n'),
          },
          savedAt: DateTime.now(),
        ),
      ),
    );
    final before = File(lib.bookPath).readAsBytesSync();
    picked = fileOf(solidJpeg(30, 48));
    await tester.tap(choose);
    await until(tester, () => picture.evaluate().isNotEmpty);
    await tester.tap(set);
    await until(tester, () => error.evaluate().isNotEmpty);
    expect(said(tester), AppStrings.epubRewriteUnsaved);
    expect(find.byKey(const Key('set-cover-dialog')), findsOneWidget);
    expect(File(lib.bookPath).readAsBytesSync(), before);
    // It can be asked again once they are saved.
    expect(enabled(tester), isTrue);
  });

  testWidgets('a phone has a sheet, with room for all of it', (tester) async {
    await open(tester, size: const Size(320, 640));
    expect(find.byKey(const Key('set-cover-sheet')), findsOneWidget);
    expect(find.byKey(const Key('set-cover-dialog')), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const Key('set-cover-cancel')));
    await tester.tap(find.byKey(const Key('set-cover-cancel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('set-cover-sheet')), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a sheet dragged away while the book is written says how it '
      'ended', (tester) async {
    await open(tester, size: const Size(400, 800));
    picked = fileOf(solidJpeg(30, 48));
    await tester.tap(choose);
    await until(tester, () => picture.evaluate().isNotEmpty);
    await tester.ensureVisible(set);
    await tester.tap(set);
    // The writing waits for real I/O, which these pumps do not turn.
    await tester.pump();
    expect(find.text(AppStrings.epubSaving), findsOneWidget);
    await tester.fling(
      find.text(AppStrings.epubCoverTitle).first,
      const Offset(0, 600),
      2000,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('set-cover-sheet')), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    await until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
    expect(find.text(AppStrings.epubCoverSetTrash), findsOneWidget);
  });

  testWidgets('a book that is no EPUB is asked nothing', (tester) async {
    await open(tester, kind: BookKind.pdf);
    expect(find.byKey(const Key('set-cover-dialog')), findsNothing);
  });
}
