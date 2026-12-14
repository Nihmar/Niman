// #1521: a download that failed is said wherever the user is by then — the
// book's title and the reason in words, Retry where trying again may help —
// and a cancel, or a book that came, say nothing.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/library_books.dart';
import 'package:niman/src/ui/shelf/download_notices.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_catalog_secret_store.dart';
import '../fakes/fake_library_session.dart';
import '../fakes/fake_opds_server.dart';
import '../fakes/opds_samples.dart';

const Duration _ceiling = Duration(seconds: 120);

void main() {
  late Directory lib;
  late FakeLibrarySession session;
  late LibraryBooks books;
  late DownloadNotices notices;
  FakeOpdsServer? server;
  var shown = true;

  LibraryBooks makeBooks(Directory dir) {
    final repo = LibraryConfigRepo(dir.path);
    return LibraryBooks(
      root: dir.path,
      config: repo,
      catalogs: CatalogService(
        libraryPath: dir.path,
        config: repo,
        secrets: FakeCatalogSecretStore(),
      ),
      wrote: (root, files) async {},
      cacheDirectory: () async => Directory(p.join(dir.path, '.cache')),
    );
  }

  setUp(() async {
    shown = true;
    lib = Directory.systemTemp.createTempSync('niman_notices_');
    session = FakeLibrarySession();
    await session.open(lib.path, create: true);
  });

  tearDown(() async {
    notices.dispose();
    books.dispose();
    await server?.close();
    server = null;
    await session.close();
    await session.dispose();
    lib.deleteSync(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    // The settings' chain of writes is made where it will be run: the real
    // event loop, not the test's.
    books = (await tester.runAsync(() async => makeBooks(lib)))!;
    session.books = books;
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('somewhere else'))),
    );
    notices = DownloadNotices(
      session: session,
      context: () => tester.element(find.byType(Scaffold)),
      mounted: () => shown,
    );
  }

  Catalog catalog() =>
      Catalog(id: 'c1', name: 'calibre', url: server!.url('/opds').toString());

  /// The catalog's server, started where its connections are served: the
  /// real event loop, not the test's.
  Future<void> serve(
    WidgetTester tester,
    FutureOr<void> Function(HttpRequest request) handler,
  ) async {
    server = await tester.runAsync(() => FakeOpdsServer.start(handler));
  }

  /// Starts a download and waits, in real time, until the books have said how
  /// it ended: the failure they say, or null for a book that came or a cancel.
  Future<void> download(
    WidgetTester tester, {
    LibraryBooks? from,
    String title = 'Senilità',
  }) async {
    final source = from ?? books;
    await tester.runAsync(() async {
      final done = Completer<void>();
      final sub = source.failures.listen((_) => done.complete());
      final started = source.download(
        catalog: catalog(),
        entry: sampleEntry(title: title),
        acquisition: sampleAcquisition(server!.url('/get/1.epub')),
        defaultFolder: 'Libri',
        unknownAuthor: 'Autore',
      );
      try {
        await started.result;
      } on Object {
        // Said below, or not at all.
      }
      await Future.any([done.future, Future<void>.delayed(Duration.zero)])
          .timeout(_ceiling);
      await sub.cancel();
    });
    await tester.pump();
  }

  testWidgets('a book that is not there is said, with no Retry', (
    tester,
  ) async {
    await serve(tester, (r) => r.response.statusCode = 404);
    await pumpApp(tester);
    await download(tester);

    expect(find.byKey(const Key('download-failed')), findsOneWidget);
    expect(
      find.text(
        AppStrings.catalogDownloadFailed(
          'Senilità',
          AppStrings.catalogNotFound,
        ),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('download-retry')), findsNothing);
  });

  testWidgets('a server that failed says so, and Retry starts it again', (
    tester,
  ) async {
    var served = 0;
    await serve(tester, (r) {
      served++;
      if (served == 1) {
        r.response.statusCode = 503;
        return;
      }
      r.response.headers.contentType = ContentType.parse(
        'application/epub+zip',
      );
      r.response.add(List.filled(100, 1));
    });
    await pumpApp(tester);
    await download(tester);
    expect(
      find.text(
        AppStrings.catalogDownloadFailed(
          'Senilità',
          AppStrings.catalogUnreachable,
        ),
      ),
      findsOneWidget,
    );

    // Retry starts a download: where downloads are made, the real event
    // loop.
    final retry = tester
        .widget<SnackBarAction>(find.byKey(const Key('download-retry')))
        .onPressed;
    await tester.runAsync(() async {
      retry();
      await books.downloads.activeFor('c1', 'urn:book:1')!.result;
    });
    // What Retry does to the note, as a press does.
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
        .clearSnackBars();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(served, 2);
    expect(
      find.byKey(const Key('download-failed')),
      findsNothing,
      reason: 'a book that came says nothing: its row does',
    );
  });

  testWidgets('goes by itself, with its Retry', (tester) async {
    await serve(tester, (r) => r.response.statusCode = 503);
    await pumpApp(tester);
    await download(tester);
    expect(find.byKey(const Key('download-retry')), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('download-failed')), findsNothing);
  });

  testWidgets('says neither the address nor a raw exception', (tester) async {
    await serve(tester, (r) => r.response.statusCode = 500);
    await pumpApp(tester);
    await download(tester);
    final text =
        (find
                    .descendant(
                      of: find.byKey(const Key('download-failed')),
                      matching: find.byType(Text),
                    )
                    .evaluate()
                    .first
                    .widget
                as Text)
            .data!;
    expect(text, isNot(contains('127.0.0.1')));
    expect(text, isNot(contains('Exception')));
    expect(text, isNot(contains('OpdsFailure')));
  });

  testWidgets('a cancel says nothing', (tester) async {
    final release = Completer<void>();
    await serve(tester, (r) async {
      r.response.headers.chunkedTransferEncoding = true;
      r.response.add(List.filled(20000, 1));
      await r.response.flush();
      await release.future;
    });
    addTearDown(() {
      if (!release.isCompleted) release.complete();
    });
    await pumpApp(tester);
    await tester.runAsync(() async {
      final started = books.download(
        catalog: catalog(),
        entry: sampleEntry(),
        acquisition: sampleAcquisition(server!.url('/get/1.epub')),
        defaultFolder: 'Libri',
        unknownAuthor: 'Autore',
      );
      final some = Completer<void>();
      void check() {
        if (started.progress.value.received >= 20000 && !some.isCompleted) {
          some.complete();
        }
      }

      started.progress.addListener(check);
      check();
      await some.future.timeout(_ceiling);
      started.cancel();
      try {
        await started.result;
      } on Object {
        // The cancel.
      }
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pump();
    expect(find.byKey(const Key('download-failed')), findsNothing);
  });

  testWidgets('nothing is shown over a shell that is gone', (tester) async {
    await serve(tester, (r) => r.response.statusCode = 404);
    await pumpApp(tester);
    shown = false;
    await download(tester);
    expect(find.byKey(const Key('download-failed')), findsNothing);
  });

  testWidgets("follows the library: another one's failures are said, the old "
      "one's no longer", (tester) async {
    await serve(tester, (r) => r.response.statusCode = 404);
    await pumpApp(tester);

    final other = Directory.systemTemp.createTempSync('niman_notices2_');
    addTearDown(() => other.deleteSync(recursive: true));
    final otherBooks = (await tester.runAsync(() async => makeBooks(other)))!;
    addTearDown(otherBooks.dispose);
    session
      ..books = otherBooks
      ..notify();
    await tester.pump();

    await download(tester, from: otherBooks, title: 'Elsewhere');
    expect(
      find.text(
        AppStrings.catalogDownloadFailed(
          'Elsewhere',
          AppStrings.catalogNotFound,
        ),
      ),
      findsOneWidget,
    );
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
        .clearSnackBars();
    await tester.pump();

    await download(tester, title: 'Old');
    expect(find.byKey(const Key('download-failed')), findsNothing);
  });
}
