// Reading in incognito through the shell — the row's menu that opens a file
// so, and what ends it — and in the PDF's own pane, with pdfium itself.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/incognito_reading.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/file_tree_context.dart' show OsLauncher;
import 'package:niman/src/ui/pdf_document_view.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/shell_harness.dart';
import '../support/tiny_pdf.dart';

void main() {
  Finder key(String key) => find.byKey(Key(key));

  group('from the tree', () {
    late FakeLibrarySession controller;
    late FakeFilePicker filePicker;
    setUp(() {
      controller = FakeLibrarySession();
      filePicker = useFakeFilePicker();
    });

    Future<void> pumpShell(WidgetTester tester, Size size) async {
      setSurfaceSize(tester, size);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            librarySessionProvider.overrideWithValue(controller),
            todoSourceFactoryProvider.overrideWithValue(
              (_) => FakeTodoSource(),
            ),
          ],
          child: const NimanApp(),
        ),
      );
      await tester.pump();
      await openLibrary(tester, filePicker);
      await controller.seedFile('book.epub');
      await controller.seedFile('photo.png');
      await controller.createNote(parentPath: '', name: 'note');
      await settle(tester);
    }

    bool on() =>
        IncognitoReading.shared.isOn((root: controller.root, key: 'book.epub'));

    Future<void> readIncognito(WidgetTester tester) async {
      await tester.longPress(noteRow('book.epub'));
      await settle(tester);
      await tester.ensureVisible(key('menu-incognito'));
      await settle(tester);
      await tester.tap(key('menu-incognito'));
      await settle(tester);
    }

    testWidgets('a book has it, a note and a picture do not', (tester) async {
      await pumpShell(tester, const Size(1200, 900));
      for (final name in ['note.md', 'photo.png']) {
        await tester.longPress(noteRow(name));
        await settle(tester);
        expect(key('menu-rename'), findsOneWidget, reason: name);
        expect(key('menu-incognito'), findsNothing, reason: name);
        await tester.binding.handlePopRoute();
        await settle(tester);
      }
      await readIncognito(tester);
      expect(on(), isTrue);
      expect(controller.workspace.activePath, 'book.epub');
    });

    testWidgets('wide, the next note keeps the book open; its tab closed ends '
        'it', (tester) async {
      await pumpShell(tester, const Size(1200, 900));
      await readIncognito(tester);
      await tester.tap(noteRow('note.md'));
      await settle(tester);
      expect(
        [for (final tab in controller.workspace.tabs) tab.path],
        ['book.epub', 'note.md'],
      );
      expect(on(), isTrue);
      await tester.tap(noteRow('book.epub'));
      await settle(tester);
      expect(on(), isTrue);
      await controller.close();
      await settle(tester);
      expect(on(), isFalse);
    });

    testWidgets('on a phone, Back to the list ends it', (tester) async {
      await pumpShell(tester, const Size(400, 800));
      await readIncognito(tester);
      expect(on(), isTrue);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(on(), isFalse);
    });
  });

  group('a PDF', () {
    late Directory dir;
    String? noPdfium;
    setUpAll(() async {
      dir = Directory.systemTemp.createTempSync('niman_incognito_pdf_');
      try {
        await startPdfiumForTests(dir);
      } on Object catch (error) {
        noPdfium = 'pdfium cannot be loaded here: $error';
      }
    });
    tearDownAll(() => dir.deleteSync(recursive: true));

    Future<void> until(WidgetTester tester, bool Function() done) async {
      // Waits for the event; the ceiling is only for one that never comes.
      final waited = Stopwatch()..start();
      while (!done()) {
        if (waited.elapsed > const Duration(minutes: 1)) fail('it never came');
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('opens again where it was left', (tester) async {
      if (noPdfium case final why?) return markTestSkipped(why);
      tester.view.physicalSize = const Size(900, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final path = p.join(dir.path, 'atlas.pdf');
      File(path).writeAsBytesSync(
        tinyPdf([
          for (var i = 1; i <= 6; i++) ['page $i'],
        ]),
      );
      final positions = ReadingPositions(dir.path);
      final id = (root: dir.path, key: 'atlas.pdf');
      addTearDown(() => IncognitoReading.shared.end(id));
      await tester.runAsync(
        () => positions.write(
          'atlas.pdf',
          const PdfLocation(page: 2),
          at: DateTime.utc(2026),
        ),
      );
      Future<void> show(String? anchor) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PdfDocumentView(
              path: path,
              launcher: const OsLauncher(),
              positions: positions,
              anchor: anchor,
            ),
          ),
        ),
      );
      await show(null);
      await until(
        tester,
        () =>
            key('pdf-find-button').evaluate().isNotEmpty &&
            tester.widget<IconButton>(key('pdf-find-button')).onPressed != null,
      );
      await tester.tap(key('incognito-button'));
      await tester.pump();
      expect(key('incognito-strip'), findsOneWidget);
      expect(
        tester.widget<IconButton>(key('incognito-button')).isSelected,
        isTrue,
      );
      // A link followed inside it, and the reader at rest there.
      await show('page=5');
      await until(
        tester,
        () => switch (IncognitoReading.shared.held(id)?.location) {
          PdfLocation(:final page) => page >= 4,
          _ => false,
        },
      );
      // Turned off, back where it was left.
      await tester.tap(key('incognito-stop'));
      await until(tester, () => key('incognito-back').evaluate().isNotEmpty);
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(key('incognito-back'));
      await until(tester, () => key('incognito-strip').evaluate().isEmpty);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      // Once every write asked for has landed.
      var landed = false;
      unawaited(
        positions.setLanguage('other.pdf', 'en').then((_) => landed = true),
      );
      await until(tester, () => landed);
      expect(
        File(p.join(dir.path, ReadingPositions.filePath)).readAsStringSync(),
        contains('2026-01-01T00:00:00.000Z'),
      );
    });
  });
}
