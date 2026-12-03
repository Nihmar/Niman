// Settings → Export (#1285): the paper a PDF export is printed on, picked
// from the sizes offered, kept app-wide, and found by the settings search;
// and, with a shell around it, the exports it starts (#1411).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/ui/settings.dart';
import 'package:niman/src/ui/settings_export.dart';
import 'package:niman/src/ui/settings_exports.dart';
import 'package:niman/src/ui/settings_host.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession controller;

  setUp(() async {
    controller = FakeLibrarySession();
    await controller.open('/fake/library', create: true);
  });

  tearDown(() async {
    await controller.close();
    await controller.dispose();
  });

  Future<void> pump(
    WidgetTester tester, {
    SettingsHost host = const SettingsHost(),
  }) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsBody(controller: controller, host: host),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the paper is A4 until another is picked, and is kept', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('settings-area-export')));
    await tester.pumpAndSettle();
    final row = find.byKey(const Key('pdf-paper-setting'));
    expect(
      find.descendant(of: row, matching: find.text('A4 · 210 × 297 mm')),
      findsOneWidget,
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    // Every size is offered.
    for (final size in PaperSize.values) {
      expect(find.byKey(Key('settings-choice-$size')), findsOneWidget);
    }
    await tester.tap(find.byKey(Key('settings-choice-${PaperSize.letter}')));
    await tester.pumpAndSettle();
    expect(controller.pdfPaperValue, PaperSize.letter);
    expect(
      find.descendant(of: row, matching: find.text('Letter · 8.5 × 11 in')),
      findsOneWidget,
    );
  });

  group('the exports it starts (#1411)', () {
    var notes = 0;
    var libraries = 0;
    BuildContext? noteContext;

    SettingsHost hostFor({String? shown}) => SettingsHost(
      exports: SettingsExports(
        shownNote: () => shown,
        exportNote: (context) async {
          notes++;
          noteContext = context;
        },
        exportLibrary: (context) async => libraries++,
      ),
    );

    Future<void> openArea(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('settings-area-export')));
      await tester.pumpAndSettle();
    }

    setUp(() {
      notes = 0;
      libraries = 0;
      noteContext = null;
    });

    testWidgets('Export library… exports the library', (tester) async {
      await pump(tester, host: hostFor(shown: 'Docs/Plan.md'));
      await openArea(tester);
      await tester.tap(find.byKey(const Key('export-library-setting')));
      await tester.pumpAndSettle();
      expect(libraries, 1);
      expect(notes, 0);
    });

    testWidgets('Export note… names the note and exports it', (tester) async {
      await pump(tester, host: hostFor(shown: 'Docs/Plan.md'));
      await openArea(tester);
      final row = find.byKey(const Key('export-note-setting'));
      expect(
        find.descendant(of: row, matching: find.text('Plan')),
        findsOneWidget,
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(notes, 1);
      // Run over the screen's own context, so what it shows lands on it.
      expect(noteContext!.widget, isA<SettingsExportScreen>());
    });

    testWidgets('with no note on screen the row stays, disabled', (
      tester,
    ) async {
      await pump(tester, host: hostFor());
      await openArea(tester);
      final row = find.byKey(const Key('export-note-setting'));
      expect(row, findsOneWidget);
      expect(
        find.descendant(
          of: row,
          matching: find.text(AppStrings.exportNoteOpenOne),
        ),
        findsOneWidget,
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(notes, 0);
    });

    testWidgets('a folder is pointed to its row menu', (tester) async {
      await pump(tester, host: hostFor());
      await openArea(tester);
      expect(
        find.text(AppStrings.exportFolderHint(AppStrings.exportFolderTitle)),
        findsOneWidget,
      );
    });

    testWidgets('the settings search finds both', (tester) async {
      await pump(tester, host: hostFor());
      await tester.enterText(
        find.byKey(const Key('settings-search-field')),
        'export',
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      expect(find.text(AppStrings.exportNoteTitle), findsOneWidget);
      expect(find.text(AppStrings.exportLibraryTitle), findsOneWidget);
    });

    testWidgets('without a shell the area holds the paper alone', (
      tester,
    ) async {
      await pump(tester);
      await openArea(tester);
      expect(find.byKey(const Key('export-note-setting')), findsNothing);
      expect(find.byKey(const Key('export-library-setting')), findsNothing);
      expect(find.byKey(const Key('pdf-paper-setting')), findsOneWidget);
    });
  });
}
