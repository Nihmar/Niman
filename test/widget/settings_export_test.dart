// Settings → Import, convert, export: the paper a PDF export is printed on
// (#1285), picked from the sizes offered, kept app-wide, and found by the
// settings search; and, with a shell around it, the conversions it starts
// (#1411, #1548).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/ui/settings.dart';
import 'package:niman/src/ui/settings_convert.dart';
import 'package:niman/src/ui/settings_convert_section.dart';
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
    await tester.tap(find.byKey(const Key('settings-area-transfer')));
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

  group('the conversions it starts (#1411, #1548)', () {
    var notes = 0;
    var libraries = 0;
    BuildContext? noteContext;

    SettingsHost hostFor({String? shown}) => SettingsHost(
      convert: SettingsConvert(
        shownNote: () => shown,
        convertNote: (context) async {
          notes++;
          noteContext = context;
        },
        convertLibrary: (context) async => libraries++,
        pickAndConvert: (context, {required page}) async {},
      ),
    );

    Future<void> openArea(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('settings-area-transfer')));
      await tester.pumpAndSettle();
    }

    setUp(() {
      notes = 0;
      libraries = 0;
      noteContext = null;
    });

    testWidgets('Convert library… converts the library', (tester) async {
      await pump(tester, host: hostFor(shown: 'Docs/Plan.md'));
      await openArea(tester);
      await tester.tap(find.byKey(const Key('export-library-setting')));
      await tester.pumpAndSettle();
      expect(libraries, 1);
      expect(notes, 0);
    });

    testWidgets('Convert… names the note and converts it', (tester) async {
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
      expect(noteContext!.widget, isA<SettingsConvertSection>());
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

    Future<void> search(WidgetTester tester, String query) async {
      await tester.enterText(
        find.byKey(const Key('settings-search-field')),
        query,
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
    }

    // What the rows were called when they were exports, and the formats they
    // made, still find them (#1548).
    for (final query in ['export', 'markdown', 'epub', 'pdf', 'html']) {
      testWidgets('the settings search finds both by "$query"', (tester) async {
        await pump(tester, host: hostFor());
        await search(tester, query);
        expect(find.text(AppStrings.convertCommand), findsOneWidget);
        expect(find.text(AppStrings.convertLibraryCommand), findsOneWidget);
      });
    }

    testWidgets('a book and a page picked here are found by their '
        'old words', (tester) async {
      await pump(tester, host: hostFor());
      for (final query in ['epub', 'markdown']) {
        await search(tester, query);
        expect(find.text(AppStrings.convertBookCommand), findsOneWidget);
      }
      await search(tester, 'html');
      expect(find.text(AppStrings.convertPageCommand), findsOneWidget);
    });

    testWidgets('in Italian, "esporta" finds them too', (tester) async {
      AppLanguages.choice = AppLanguage.italian;
      addTearDown(AppLanguages.reset);
      await pump(tester, host: hostFor());
      await search(tester, 'esporta');
      expect(find.text(AppStrings.convertCommand), findsOneWidget);
      expect(find.text(AppStrings.convertLibraryCommand), findsOneWidget);
    });

    testWidgets('a book or a page is picked, and converted', (
      tester,
    ) async {
      final picked = <bool>[];
      await pump(
        tester,
        host: SettingsHost(
          convert: SettingsConvert(
            shownNote: () => null,
            convertNote: (context) async {},
            convertLibrary: (context) async {},
            pickAndConvert: (context, {required page}) async =>
                picked.add(page),
          ),
        ),
      );
      await openArea(tester);
      await tester.tap(find.byKey(const Key('epub-convert-setting')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('html-convert-setting')));
      await tester.pump();
      expect(picked, [false, true]);
    });

    testWidgets('without a shell the area has no conversion', (tester) async {
      await pump(tester);
      await openArea(tester);
      expect(find.byKey(const Key('export-note-setting')), findsNothing);
      expect(find.byKey(const Key('export-library-setting')), findsNothing);
      expect(find.text(AppStrings.settingsSectionConvert), findsNothing);
      expect(find.byKey(const Key('notion-import-setting')), findsOneWidget);
      expect(find.byKey(const Key('pdf-paper-setting')), findsOneWidget);
    });
  });
}
