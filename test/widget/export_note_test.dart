// Exporting the open note as a file (#24): the ⋮ menu's entry, the format
// chooser, the save seam and the message that says where it landed.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/settings/library_settings.dart'
    show ExportFolder;
import 'package:niman/src/export/epub_note.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/export/export_folder.dart';
import 'package:niman/src/export/export_tree_book.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:niman/src/export/printed_todo_block.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

void main() {
  // A desktop that prints with an engine it finds (Linux, Windows): on a
  // Mac host the system WebView would print instead.
  setUp(() => debugSystemWebViewPrints = false);
  tearDown(() => debugSystemWebViewPrints = null);

  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  ({String name, Uint8List bytes, String mimeType, String dialogTitle})? saved;
  String? place;
  String? pickedFolder;
  String? pickedTitle;

  /// Where the save dialog and the folder picker were told to open (#1286).
  String? savedFrom;
  String? pickedFrom;
  late EpubNoteExport epubExport;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
    saved = null;
    place = null;
    pickedFolder = null;
    pickedTitle = null;
    savedFrom = null;
    pickedFrom = null;
    // The real book builder typesets in an isolate the fake-async zone
    // cannot wait on; a test that does not care gets an empty book.
    epubExport =
        ({
          required text,
          required title,
          required path,
          required root,
          required language,
          linkSource,
          isCancelled,
          todoBlocks = const {},
          kanban = false,
        }) async => (
          name: 'note.epub',
          bytes: Uint8List(0),
          mimeType: 'application/epub+zip',
        );
  });

  Future<void> pumpShell(
    WidgetTester tester, {
    Size size = const Size(1400, 900),
    String? pdfEngine,
    EpubMetadataProblem? epubProblem,
    PdfPrinter? pdfPrinter,
    String noteText = '# Note\n',
    List<String> todo = const <String>[],
    String libraryParent = '/fake',
  }) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue(
            (_) => FakeTodoSource(todo: todo),
          ),
          windowControllerProvider.overrideWithValue(
            FakeWindowController(customTitleBar: true),
          ),
          saveExportFileProvider.overrideWithValue(({
            required name,
            required bytes,
            required mimeType,
            required dialogTitle,
            initialDirectory,
          }) async {
            savedFrom = initialDirectory;
            saved = (
              name: name,
              bytes: bytes,
              mimeType: mimeType,
              dialogTitle: dialogTitle,
            );
            return place;
          }),
          pickExportFolderProvider.overrideWithValue(({
            required dialogTitle,
            initialDirectory,
          }) async {
            pickedFrom = initialDirectory;
            pickedTitle = dialogTitle;
            return pickedFolder;
          }),
          // The engine search is the machine's; the tests answer for it.
          pdfEngineProvider.overrideWith((ref) => pdfEngine),
          // As is the printer a note's PDF goes through: the tests hand in
          // one that cannot print, which is the machine the fallback is
          // for.
          if (pdfPrinter != null)
            pdfPrinterProvider.overrideWithValue(pdfPrinter),
          // The metadata pre-flight reads the library root, which is not a
          // real folder here: the test answers for it.
          epubMetadataProblemProvider.overrideWithValue(
            (folder) async => epubProblem,
          ),
          // The book builder is the machine's isolate: the tests hand in
          // their own, which they can hold open and watch.
          epubNoteExportProvider.overrideWithValue(epubExport),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker, parent: libraryParent);
    await controller.createNote(
      parentPath: '',
      name: 'note',
      content: noteText,
    );
    await settle(tester);
    await tester.tap(noteRow('note.md'));
    await settle(tester);
  }

  /// Chooses [format] from the export menu, and "Outside the app" where it
  /// goes. [sweep] runs the shared settle, which is past the banner's own
  /// timeout; a test that wants to see the banner itself passes false and
  /// pumps only enough for it to appear.
  Future<void> chooseExport(
    WidgetTester tester,
    String format, {
    bool sweep = true,
  }) async {
    await tester.tap(find.byKey(const Key('note-menu')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('note-menu-export')));
    await settle(tester);
    await tester.tap(find.byKey(Key('export-format-$format')));
    await settle(tester);
    // Outside the app is the choice the dialog starts with.
    await tester.tap(find.byKey(const Key('export-destination-start')));
    if (sweep) {
      await settle(tester);
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  /// Opens the export menu on the note and chooses [format]: the
  /// destination dialog is up after it.
  Future<void> openDestination(WidgetTester tester, String format) async {
    await tester.tap(find.byKey(const Key('note-menu')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('note-menu-export')));
    await settle(tester);
    await tester.tap(find.byKey(Key('export-format-$format')));
    await settle(tester);
  }

  /// Opens Settings → Export from the shell's Settings tab (#1411).
  Future<void> openExportArea(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('rail-settings')));
    await settle(tester);
    final area = find.byKey(const Key('settings-area-export'));
    await tester.ensureVisible(area);
    await tester.tap(area);
    await settle(tester);
  }

  group('written to disk', () {
    late Directory root;

    // The fake library is in memory; what is written into it is real, in a
    // folder of its own.
    Future<void> pumpLibrary(WidgetTester tester) async {
      final parent = Directory.systemTemp.createTempSync('niman-export-');
      addTearDown(() => parent.deleteSync(recursive: true));
      await pumpShell(tester, libraryParent: parent.path);
      root = Directory(controller.root!)..createSync();
    }

    /// Gives the real work real time, a turn at a time, until the banner
    /// says how it ended: the fake clock never delivers I/O or isolates.
    Future<void> untilBanner(WidgetTester tester) async {
      for (
        var i = 0;
        i < 200 && find.byType(SnackBar).evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 300));
    }

    /// Chooses the library in the destination dialog, [folder] in its
    /// picker when given, and starts.
    Future<void> startIntoLibrary(WidgetTester tester, {String? folder}) async {
      await tester.tap(find.byKey(const Key('export-destination-library')));
      await tester.pump();
      if (folder != null) {
        await tester.tap(find.byKey(const Key('export-destination-folder')));
        await settle(tester);
        await tester.tap(find.byKey(Key('folder-picker-row-$folder')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('folder-picker-choose')));
        await settle(tester);
      }
      await tester.tap(find.byKey(const Key('export-destination-start')));
      await tester.pump();
    }

    Future<void> exportIntoLibrary(
      WidgetTester tester, {
      String? folder,
    }) async {
      await openDestination(tester, 'markdown');
      await startIntoLibrary(tester, folder: folder);
      await untilBanner(tester);
    }

    /// Exports the folder `Docs` (a real one, with a note in it) as
    /// [format] into the library.
    Future<void> exportDocsIntoLibrary(
      WidgetTester tester,
      String format, {
      String? folder,
    }) async {
      await tester.longPress(noteRow('Docs'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('menu-export-folder')));
      await settle(tester);
      await tester.tap(find.byKey(Key('export-tree-$format')));
      await settle(tester);
      await startIntoLibrary(tester, folder: folder);
      await untilBanner(tester);
    }

    Future<void> seedDocs(WidgetTester tester) async {
      await controller.createFolder(parentPath: '', name: 'Docs');
      Directory(p.join(root.path, 'Docs')).createSync();
      File(p.join(root.path, 'Docs', 'a.md')).writeAsStringSync('# A\n');
      await settle(tester);
    }

    /// The entries of the archive at [relative] in the library.
    List<String> entriesOf(String relative) => [
      for (final file in ZipDecoder().decodeBytes(
        File(p.join(root.path, relative)).readAsBytesSync(),
      ))
        file.name,
    ];

    List<String> names(String relative) => [
      for (final entry in Directory(p.join(root.path, relative)).listSync())
        p.basename(entry.path),
    ]..sort();

    testWidgets('a note lands in its own folder, as it is on disk', (
      tester,
    ) async {
      await pumpLibrary(tester);
      await exportIntoLibrary(tester);

      expect(saved, isNull, reason: 'no system dialog');
      expect(names(''), ['note.md']);
      expect(File(p.join(root.path, 'note.md')).readAsStringSync(), '# Note\n');
      expect(find.text(AppStrings.exportDone('note.md')), findsOne);
    });

    testWidgets('a second export takes the next free name', (tester) async {
      await pumpLibrary(tester);
      await exportIntoLibrary(tester);
      await settle(tester);
      await exportIntoLibrary(tester);

      // No temporary file is left beside them.
      expect(names(''), ['note.md', 'note_1.md']);
      expect(find.text(AppStrings.exportDone('note_1.md')), findsOne);
    });

    testWidgets('the folder picked is where it goes', (tester) async {
      await pumpLibrary(tester);
      await controller.createFolder(parentPath: '', name: 'Docs');
      Directory(p.join(root.path, 'Docs')).createSync();
      await settle(tester);
      await exportIntoLibrary(tester, folder: 'Docs');

      expect(names(''), ['Docs']);
      expect(names('Docs'), ['note.md']);
      expect(find.text(AppStrings.exportDone('Docs/note.md')), findsOne);
    });

    testWidgets('a folder that is not there says the export failed', (
      tester,
    ) async {
      await pumpLibrary(tester);
      await controller.createFolder(parentPath: '', name: 'Gone');
      await settle(tester);
      await exportIntoLibrary(tester, folder: 'Gone');

      expect(names(''), isEmpty);
      expect(find.textContaining('Export failed'), findsOne);
    });

    testWidgets('a folder is published as a zip beside it', (tester) async {
      await pumpLibrary(tester);
      await seedDocs(tester);
      await exportDocsIntoLibrary(tester, 'markdown');

      // Beside the folder, by default; no staging file left.
      expect(names(''), ['Docs', 'Docs.zip']);
      expect(entriesOf('Docs.zip').any((n) => n.endsWith('a.md')), isTrue);
      expect(find.text(AppStrings.exportDone('Docs.zip')), findsOne);
      expect(pickedTitle, isNull, reason: 'no system folder picker');
    });

    testWidgets('a folder exported into itself does not zip its own file', (
      tester,
    ) async {
      await pumpLibrary(tester);
      await seedDocs(tester);
      await exportDocsIntoLibrary(tester, 'markdown', folder: 'Docs');

      expect(names('Docs'), ['Docs.zip', 'a.md']);
      expect(entriesOf(p.join('Docs', 'Docs.zip')), hasLength(1));
      expect(find.text(AppStrings.exportDone('Docs/Docs.zip')), findsOne);

      // The next one takes a free name, and holds the first — a file of the
      // folder — and not itself.
      await settle(tester);
      await exportDocsIntoLibrary(tester, 'markdown', folder: 'Docs');
      expect(names('Docs'), ['Docs.zip', 'Docs_1.zip', 'a.md']);
      expect(
        entriesOf(p.join('Docs', 'Docs_1.zip')).any((n) => n.endsWith('.zip')),
        isTrue,
      );
    });

    testWidgets('a book is published as an EPUB', (tester) async {
      await pumpLibrary(tester);
      await seedDocs(tester);
      await exportDocsIntoLibrary(tester, 'epub');

      expect(names(''), ['Docs', 'Docs.epub']);
      expect(find.text(AppStrings.exportDone('Docs.epub')), findsOne);
    });

    testWidgets('outside the app the system picker takes the folder zip', (
      tester,
    ) async {
      await pumpLibrary(tester);
      await seedDocs(tester);
      final outside = Directory.systemTemp.createTempSync('niman-outside-');
      addTearDown(() => outside.deleteSync(recursive: true));
      pickedFolder = outside.path;

      for (final expected in ['Docs.zip', 'Docs (2).zip']) {
        await tester.longPress(noteRow('Docs'));
        await settle(tester);
        await tester.tap(find.byKey(const Key('menu-export-folder')));
        await settle(tester);
        await tester.tap(find.byKey(const Key('export-tree-markdown')));
        await settle(tester);
        await tester.tap(find.byKey(const Key('export-destination-start')));
        await tester.pump();
        await untilBanner(tester);
        expect(
          find.text(AppStrings.exportDone(p.join(outside.path, expected))),
          findsOne,
        );
        await settle(tester);
      }

      // An existing export is never overwritten, and the library holds none.
      expect([for (final e in outside.listSync()) p.basename(e.path)]..sort(), [
        'Docs (2).zip',
        'Docs.zip',
      ]);
      expect(names(''), ['Docs']);
    });

    testWidgets('Settings → Export writes the library zip (#1411)', (
      tester,
    ) async {
      await pumpLibrary(tester);
      await seedDocs(tester);
      final outside = Directory.systemTemp.createTempSync('niman-outside-');
      addTearDown(() => outside.deleteSync(recursive: true));
      pickedFolder = outside.path;

      await openExportArea(tester);
      await tester.tap(find.byKey(const Key('export-library-setting')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('export-tree-markdown')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('export-destination-start')));
      await tester.pump();
      await untilBanner(tester);

      final zips = [
        for (final e in outside.listSync())
          if (p.extension(e.path) == '.zip') e,
      ];
      expect(zips, hasLength(1));
      final entries = [
        for (final file in ZipDecoder().decodeBytes(
          File(zips.single.path).readAsBytesSync(),
        ))
          file.name,
      ];
      expect(entries.where((name) => name.endsWith('a.md')), hasLength(1));
    });

    testWidgets('Cancel on a folder export writes nothing', (tester) async {
      await pumpLibrary(tester);
      await seedDocs(tester);
      await tester.longPress(noteRow('Docs'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('menu-export-folder')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('export-tree-markdown')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('export-destination-library')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('export-destination-cancel')));
      await settle(tester);

      expect(names(''), ['Docs']);
      expect(names('Docs'), ['a.md']);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('Cancel on the destination writes nothing', (tester) async {
      await pumpLibrary(tester);
      await openDestination(tester, 'markdown');
      await tester.tap(find.byKey(const Key('export-destination-library')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('export-destination-cancel')));
      await settle(tester);

      expect(saved, isNull);
      expect(names(''), isEmpty);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  testWidgets('Cancel on the destination asks the save dialog nothing', (
    tester,
  ) async {
    place = '/tmp/note.md';
    await pumpShell(tester);
    await openDestination(tester, 'markdown');
    await tester.tap(find.byKey(const Key('export-destination-cancel')));
    await settle(tester);

    expect(saved, isNull);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('the ⋮ menu exports the note as Markdown', (tester) async {
    place = '/tmp/note.md';
    await pumpShell(tester);
    await chooseExport(tester, 'markdown', sweep: false);

    expect(saved?.name, 'note.md');
    expect(saved?.mimeType, 'text/markdown');
    expect(saved?.dialogTitle, AppStrings.exportTitle);
    expect(utf8.decode(saved!.bytes), '# Note\n');
    expect(find.text(AppStrings.exportDone('/tmp/note.md')), findsOne);
  });

  group('the save dialog opens where the library says (#1286)', () {
    setUp(() => debugExportDialogsOpenWhereTold = true);
    tearDown(() => debugExportDialogsOpenWhereTold = null);

    testWidgets('wherever the system opens it, by default', (tester) async {
      place = '/tmp/note.md';
      await pumpShell(tester);
      await chooseExport(tester, 'markdown', sweep: false);
      expect(saved?.name, 'note.md');
      expect(savedFrom, isNull);
    });

    testWidgets("in the library's folder, a note's and a folder's", (
      tester,
    ) async {
      place = '/tmp/note.md';
      await pumpShell(tester);
      await controller.librarySettings.setExportFolder(ExportFolder.library);
      await chooseExport(tester, 'markdown', sweep: false);
      expect(savedFrom, controller.root);

      pickedFolder = null;
      await controller.createFolder(parentPath: '', name: 'Docs');
      await settle(tester);
      await tester.longPress(noteRow('Docs'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('menu-export-folder')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('export-tree-markdown')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('export-destination-start')));
      await settle(tester);
      expect(pickedFrom, controller.root);
    });
  });

  testWidgets('the export banner times out, and closes on demand (#508)', (
    tester,
  ) async {
    place = '/tmp/note.md';
    await pumpShell(tester);
    await chooseExport(tester, 'markdown', sweep: false);

    final bar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(bar.persist, isFalse, reason: 'an action must not pin it forever');
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.byIcon(Icons.close),
      ),
      findsOneWidget,
      reason: 'a way to drop it without going to the folder',
    );
    // A few seconds on it goes on its own.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('the chooser offers Markdown, HTML, PDF and EPUB', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(find.byKey(const Key('note-menu')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('note-menu-export')));
    await settle(tester);

    expect(find.text(AppStrings.exportFormatMarkdown), findsOneWidget);
    expect(find.text(AppStrings.exportFormatHtml), findsOneWidget);
    expect(find.text(AppStrings.exportFormatPdf), findsOneWidget);
    expect(find.text(AppStrings.exportFormatEpub), findsOneWidget);
    // The page is built off the UI isolate, and the PDF goes through the
    // printer seam: what a widget test's fake-async zone cannot wait on
    // has its own unit tests (`exportNote`'s HTML payload, `exportNotePdf`,
    // the raster pages).
    await tester.tapAt(const Offset(4, 4));
    await settle(tester);
  });

  testWidgets('choosing nothing writes nothing', (tester) async {
    await pumpShell(tester);
    await tester.tap(find.byKey(const Key('note-menu')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('note-menu-export')));
    await settle(tester);
    await tester.tapAt(const Offset(4, 4));
    await settle(tester);
    expect(saved, isNull);
  });

  testWidgets('a dismissed save dialog says nothing', (tester) async {
    place = null;
    await pumpShell(tester);
    await chooseExport(tester, 'markdown');

    expect(saved, isNotNull, reason: 'the picker was asked');
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('the palette runs it too', (tester) async {
    place = '/tmp/note.md';
    await pumpShell(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    await tester.enterText(
      find.byKey(const Key('palette-field')),
      '${AppStrings.paletteGroupNote}: ${AppStrings.exportTitle}',
    );
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);

    // The command asks the format, then the save seam.
    expect(find.byKey(const Key('export-dialog')), findsOne);
    await tester.tap(find.byKey(const Key('export-format-markdown')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('export-destination-start')));
    await settle(tester);
    expect(saved?.name, 'note.md');
  });

  testWidgets('a phone offers the formats in a sheet', (tester) async {
    place = '/tmp/note.md';
    await pumpShell(tester, size: const Size(400, 800));
    await tester.tap(find.byKey(const Key('note-menu')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('note-menu-export')));
    await settle(tester);

    expect(find.byKey(const Key('export-sheet')), findsOne);
    expect(find.byKey(const Key('export-dialog')), findsNothing);
    await tester.tap(find.byKey(const Key('export-format-markdown')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('export-destination-start')));
    await settle(tester);
    expect(saved?.name, 'note.md');
  });

  testWidgets('a note EPUB export says it is working while it builds', (
    tester,
  ) async {
    place = '/tmp/note.epub';
    final release = Completer<void>();
    epubExport =
        ({
          required text,
          required title,
          required path,
          required root,
          required language,
          linkSource,
          isCancelled,
          todoBlocks = const {},
          kanban = false,
        }) async {
          await release.future;
          return (
            name: 'note.epub',
            bytes: Uint8List(0),
            mimeType: 'application/epub+zip',
          );
        };
    await pumpShell(tester);
    await chooseExport(tester, 'epub');

    // The build is under way and the dialog says so; the save picker has
    // not been asked yet.
    expect(find.byKey(const Key('export-working')), findsOneWidget);
    expect(saved, isNull);

    release.complete();
    await settle(tester);
    expect(find.byKey(const Key('export-working')), findsNothing);
    expect(saved?.name, 'note.epub');
  });

  testWidgets('an export hands over the lists its todo fences are (#1152)', (
    tester,
  ) async {
    place = '/tmp/note.epub';
    PrintedTodoBlocks? handed;
    epubExport =
        ({
          required text,
          required title,
          required path,
          required root,
          required language,
          linkSource,
          isCancelled,
          todoBlocks = const {},
          kanban = false,
        }) async {
          handed = todoBlocks;
          return (
            name: 'note.epub',
            bytes: Uint8List(0),
            mimeType: 'application/epub+zip',
          );
        };
    await pumpShell(
      tester,
      noteText: '# Note\n\n```todo\nlink: any\n```\n',
      todo: ['Pay the bill +house'],
    );
    await chooseExport(tester, 'epub');

    final block = handed![todoBlockKey('link: any')]!;
    expect(block.head, 'Tasks · 1');
    expect(block.tasks, [(done: false, text: 'Pay the bill +house')]);
  });

  testWidgets('an EPUB export can be stopped from its dialog', (tester) async {
    final release = Completer<void>();
    epubExport =
        ({
          required text,
          required title,
          required path,
          required root,
          required language,
          linkSource,
          isCancelled,
          todoBlocks = const {},
          kanban = false,
        }) async {
          await release.future;
          if (isCancelled?.call() ?? false) throw const EpubExportCancelled();
          return (
            name: 'note.epub',
            bytes: Uint8List(0),
            mimeType: 'application/epub+zip',
          );
        };
    await pumpShell(tester);
    await chooseExport(tester, 'epub');

    await tester.tap(find.byKey(const Key('export-working-cancel')));
    await settle(tester);
    release.complete();
    await settle(tester);

    // The dialog closes itself and a stop says nothing: no file, no
    // message.
    expect(find.byKey(const Key('export-working')), findsNothing);
    expect(saved, isNull);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a row that is not Markdown offers no export', (tester) async {
    await pumpShell(tester);
    await controller.seedFile('picture.png', content: 'not an image');
    await settle(tester);
    await tester.longPress(noteRow('picture.png'));
    await settle(tester);
    // Exporting a binary as Markdown would re-encode it silently (M1).
    expect(find.byKey(const Key('menu-export')), findsNothing);
    await tester.tapAt(const Offset(4, 4));
    await settle(tester);
    await tester.longPress(noteRow('note.md'));
    await settle(tester);
    expect(find.byKey(const Key('menu-export')), findsOneWidget);
    await tester.tapAt(const Offset(4, 4));
    await settle(tester);
  });

  testWidgets('a note PDF with nothing to print with asks first', (
    tester,
  ) async {
    await pumpShell(tester, pdfPrinter: const _NoEnginePrinter());
    await chooseExport(tester, 'pdf');

    // What is written would be a picture of the pages — no text to select
    // or search, and minutes of drawing on a long note — and that is said
    // before the note is even read, so a stop costs nothing (#63).
    expect(find.byKey(const Key('export-pdf-picture-dialog')), findsOneWidget);
    expect(find.text(AppStrings.exportPdfNoEngine), findsOneWidget);
    expect(saved, isNull);

    await tester.tap(find.byKey(const Key('export-pdf-picture-cancel')));
    await settle(tester);
    expect(saved, isNull);
    expect(find.byKey(const Key('pdf-export-progress')), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a folder row exports it as one zip', (tester) async {
    // The destination dialog is dismissed: the picker was asked, and
    // nothing was written.
    pickedFolder = null;
    await pumpShell(tester);
    await controller.createFolder(parentPath: '', name: 'Docs');
    await settle(tester);
    await tester.longPress(noteRow('Docs'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('menu-export-folder')));
    await settle(tester);

    expect(find.byKey(const Key('export-tree-dialog')), findsOne);
    await tester.tap(find.byKey(const Key('export-tree-markdown')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('export-destination-start')));
    await settle(tester);
    expect(pickedTitle, AppStrings.exportTitle);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a folder is offered PDF where an engine is', (tester) async {
    await pumpShell(tester, pdfEngine: '/usr/bin/chromium');
    await controller.createFolder(parentPath: '', name: 'Docs');
    await settle(tester);
    await tester.longPress(noteRow('Docs'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('menu-export-folder')));
    await settle(tester);
    expect(find.byKey(const Key('export-tree-pdf')), findsOne);
    // EPUB needs nothing to print with: it is offered everywhere.
    expect(find.byKey(const Key('export-tree-epub')), findsOne);
    await tester.tapAt(const Offset(4, 4));
    await settle(tester);
  });

  testWidgets('a folder with no index.md asks before the book is written', (
    tester,
  ) async {
    await pumpShell(tester, epubProblem: EpubMetadataProblem.missingIndex);
    await controller.createFolder(parentPath: '', name: 'Docs');
    await settle(tester);
    await tester.longPress(noteRow('Docs'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('menu-export-folder')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('export-tree-epub')));
    await settle(tester);

    expect(find.byKey(const Key('export-epub-metadata-dialog')), findsOne);
    expect(find.text(AppStrings.exportEpubNoIndex), findsOneWidget);

    // Stopping is before the destination is even asked for (E3).
    await tester.tap(find.byKey(const Key('export-epub-cancel')));
    await settle(tester);
    expect(find.byKey(const Key('export-destination-dialog')), findsNothing);
    expect(pickedTitle, isNull);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets(
    'an index.md without frontmatter says so, and the export can go on',
    (tester) async {
      // The destination is dismissed: the picker was asked, nothing written.
      await pumpShell(
        tester,
        epubProblem: EpubMetadataProblem.missingFrontmatter,
      );
      await controller.createFolder(parentPath: '', name: 'Docs');
      await settle(tester);
      await tester.longPress(noteRow('Docs'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('menu-export-folder')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('export-tree-epub')));
      await settle(tester);

      expect(find.text(AppStrings.exportEpubNoFrontmatter), findsOneWidget);
      await tester.tap(find.byKey(const Key('export-epub-anyway')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('export-destination-start')));
      await settle(tester);
      expect(pickedTitle, AppStrings.exportTitle);
    },
  );

  testWidgets('a source in place needs no asking', (tester) async {
    await pumpShell(tester);
    await controller.createFolder(parentPath: '', name: 'Docs');
    await settle(tester);
    await tester.longPress(noteRow('Docs'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('menu-export-folder')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('export-tree-epub')));
    await settle(tester);

    expect(find.byKey(const Key('export-epub-metadata-dialog')), findsNothing);
    await tester.tap(find.byKey(const Key('export-destination-start')));
    await settle(tester);
    expect(pickedTitle, AppStrings.exportTitle);
  });

  testWidgets('a folder is not offered PDF where no engine is', (tester) async {
    await pumpShell(tester);
    await controller.createFolder(parentPath: '', name: 'Docs');
    await settle(tester);
    await tester.longPress(noteRow('Docs'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('menu-export-folder')));
    await settle(tester);
    expect(find.byKey(const Key('export-tree-pdf')), findsNothing);
    expect(find.byKey(const Key('export-tree-markdown')), findsOne);
    await tester.tapAt(const Offset(4, 4));
    await settle(tester);
  });

  testWidgets('the palette exports the library', (tester) async {
    pickedFolder = null;
    await pumpShell(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    await tester.enterText(
      find.byKey(const Key('palette-field')),
      AppStrings.exportLibraryTitle,
    );
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);

    // The format chooser, titled for the library, then where it goes, then
    // the folder picker.
    expect(find.byKey(const Key('export-tree-dialog')), findsOne);
    expect(find.text(AppStrings.exportLibraryTitle), findsOneWidget);
    await tester.tap(find.byKey(const Key('export-tree-markdown')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('export-destination-start')));
    await settle(tester);
    expect(pickedTitle, AppStrings.exportTitle);
  });

  testWidgets('Settings → Export exports the library (#1411)', (tester) async {
    pickedFolder = null;
    await pumpShell(tester);
    await openExportArea(tester);
    await tester.tap(find.byKey(const Key('export-library-setting')));
    await settle(tester);

    // The same chooser the palette's command opens, titled for the library.
    expect(find.byKey(const Key('export-tree-dialog')), findsOne);
    expect(find.text(AppStrings.exportLibraryTitle), findsWidgets);
    await tester.tap(find.byKey(const Key('export-tree-markdown')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('export-destination-start')));
    await settle(tester);
    expect(pickedTitle, AppStrings.exportTitle);
  });

  testWidgets('Settings → Export exports the note on screen (#1411)', (
    tester,
  ) async {
    place = '/out/note.md';
    await pumpShell(tester);
    await openExportArea(tester);
    final row = find.byKey(const Key('export-note-setting'));
    expect(
      find.descendant(of: row, matching: find.text('note')),
      findsOneWidget,
    );
    await tester.tap(row);
    await settle(tester);
    await tester.tap(find.byKey(const Key('export-format-markdown')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('export-destination-start')));
    await settle(tester);

    expect(saved?.name, 'note.md');
    expect(utf8.decode(saved!.bytes), '# Note\n');
  });

  testWidgets('Settings → Export has no note to export on a picture', (
    tester,
  ) async {
    await pumpShell(tester);
    await controller.seedFile('photo.png');
    await settle(tester);
    await tester.tap(noteRow('photo.png'));
    await settle(tester);
    await openExportArea(tester);
    final row = find.byKey(const Key('export-note-setting'));
    // As the palette's Export: a picture shown is not a note to export.
    expect(
      find.descendant(
        of: row,
        matching: find.text(AppStrings.exportNoteOpenOne),
      ),
      findsOneWidget,
    );
    await tester.tap(row);
    await settle(tester);
    expect(find.byKey(const Key('export-dialog')), findsNothing);
  });
}

/// A machine with nothing to print a page with — no Edge, no Chromium — so
/// a note's PDF would be drawn here instead (#63).
final class _NoEnginePrinter implements PdfPrinter {
  const new();

  @override
  Future<bool> get canPrint async => false;

  @override
  Future<PdfOutcome> print(
    String htmlPath,
    String pdfPath, {
    PdfPaper paper = PdfPaper.a4,
  }) async => const PdfNoEngine();
}
