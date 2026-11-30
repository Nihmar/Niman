// Looking up a word of a scan's recognized line (#1384): *Look up* first in
// the line's menu, the panel opening with the line's words as chips and the
// word under the tap chosen, another chip one tap away, the language of the
// file, and Annotate with the definition writing into the line's own
// annotation. The scan itself needs the PDF engine, so the lines are drawn
// over a plain box, through the same overlays.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/dictionary/dictionary_installation.dart';
import 'package:niman/src/dictionary/dictionary_providers.dart';
import 'package:niman/src/dictionary/dictionary_service.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/ocr/ocr_line.dart';
import 'package:niman/src/ocr/ocr_placed_lines.dart';
import 'package:niman/src/ocr/ocr_sidecar.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/dictionary_panel/panel_popup.dart';
import 'package:niman/src/ui/ocr/ocr_line_layer.dart';
import 'package:niman/src/ui/ocr/ocr_lines_scope.dart';
import 'package:niman/src/ui/pdf_line_menu.dart';
import 'package:niman/src/ui/pdf_look_up.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../unit/dictionary/fixture_packs.dart';

/// A scan's page of 400 by 600, its lines over it; the state owns the
/// look-up, as the PDF's does.
final class _Host extends StatefulWidget {
  const new({required this.make});

  final PdfLineMenu Function(State owner) make;

  @override
  State<_Host> createState() => _HostState();
}

final class _HostState extends State<_Host> {
  late final PdfLineMenu menu = widget.make(this);
  final ValueNotifier<OcrPlacedLine?> selected = ValueNotifier(null);

  /// The lines the sidecar below gives.
  late final OcrPlacedLines lines = readOcrPlacedLines(_sidecar);

  static OcrLine _line(String text, double top) =>
      OcrLine(text, left: 0.1, top: top, right: 0.9, bottom: top + 0.05);

  static final String _sidecar = ocrSidecarText(
    fileName: 'scan.pdf',
    languages: 'ita',
    date: DateTime(2026, 11, 30),
    paged: true,
    pages: {
      1: [
        _line('Le caminetti di acqua amare', 0.1),
        _line('The polished ice', 0.2),
        _line('12 -- 34', 0.3),
      ],
    },
  );

  @override
  void dispose() {
    selected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => OcrLinesScope(
    lines: lines,
    selected: selected,
    child: SizedBox(
      width: 400,
      height: 600,
      child: Builder(
        builder: (context) => Stack(
          children: ocrLineOverlays(
            context,
            const Rect.fromLTWH(0, 0, 400, 600),
            1,
            onPick: (line, tap) => unawaited(menu.show(context, line, tap)),
          ),
        ),
      ),
    ),
  );
}

void main() {
  late Directory dir;
  late DictionaryService service;
  late DictionaryInstallation installation;
  late FakeLibrarySession library;
  late ReadingPositions positions;
  final annotated = <Annotation>[];

  setUp(() async {
    annotated.clear();
    dir = Directory.systemTemp.createTempSync('niman_line_look');
    final packs = Directory(p.join(dir.path, 'dictionary'));
    service = DictionaryService(directory: packs.path);
    await writeFixturePacks(packs.path);
    await service.prepare('it');
    await service.prepare('en');
    installation = DictionaryInstallation(
      directory: () async => packs.path,
      service: () async => service,
    );
    await installation.load();
    library = FakeLibrarySession();
    await library.open('/fake/library', create: true);
    await library.setSpellDictionaries(['it_IT']);
    positions = ReadingPositions(p.join(dir.path, 'library'));
    Directory(p.join(dir.path, 'library', 'papers'))
        .createSync(recursive: true);
  });

  tearDown(() async {
    DictionaryPopup.current?.close();
    installation.dispose();
    await service.dispose();
    for (var i = 0; i < 20 && dir.existsSync(); i++) {
      try {
        dir.deleteSync(recursive: true);
      } on FileSystemException {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
  });

  String pdf() => p.join(dir.path, 'library', 'papers', 'scan.pdf');

  /// The page, in a library when [kept] is given.
  Future<_HostState> pump(
    WidgetTester tester, {
    ReadingPositions? kept,
    bool pointer = false,
    Size size = const Size(400, 800),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dictionaryServiceProvider.overrideWith((ref) async => service),
          dictionaryInstallationProvider.overrideWithValue(installation),
          librarySessionProvider.overrideWithValue(library),
        ],
        child: MaterialApp(
          theme: ThemeData(
            visualDensity: pointer
                ? VisualDensity.compact
                : VisualDensity.standard,
          ),
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: _Host(
                make: (owner) {
                  final lookUp = PdfLookUp(
                    owner: owner,
                    path: pdf(),
                    positions: kept,
                    passage: (selection) async => null,
                    annotate: annotated.add,
                  );
                  return PdfLineMenu(
                    path: kept?.keyOf(pdf()),
                    label: (page) => 'scan, p. $page',
                    linkType: LinkType.wikilink,
                    lookUp: lookUp,
                    onAnnotate: kept == null ? null : annotated.add,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    return tester.state<_HostState>(find.byType(_Host));
  }

  /// Lines are 30 high from 60, 120, 180; the first runs from x 40 to 360.
  Future<void> tapLine(WidgetTester tester, int line, double along) =>
      tester.tapAt(Offset(40 + along * 320, 60.0 + 60 * line + 15));

  Future<void> answered(
    WidgetTester tester, [
    String key = 'lookup-entries',
  ]) async {
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 25));
      if (find.byKey(Key(key)).evaluate().isNotEmpty) break;
    }
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> lookUp(WidgetTester tester, int line, double along) async {
    await tapLine(tester, line, along);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ocr-line-look-up')));
    await answered(tester);
  }

  String title(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('lookup-title'))).data!;

  int chosen(WidgetTester tester, int words) => [
    for (var i = 0; i < words; i++)
      if (tester.widget<ChoiceChip>(find.byKey(Key('lookup-word-$i'))).selected)
        i,
  ].single;

  testWidgets('Look up comes first in the line menu, then the others', (
    tester,
  ) async {
    await pump(tester, kept: positions);
    await tapLine(tester, 0, 0.5);
    await tester.pumpAndSettle();
    final keys = [
      'ocr-line-look-up',
      'ocr-line-annotate',
      'ocr-line-copy',
      'ocr-line-link',
    ];
    final tops = [
      for (final key in keys) tester.getTopLeft(find.byKey(Key(key))).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(tops.toSet(), hasLength(4));
    expect(find.text(AppStrings.lookUpAction), findsOne);
    expect(
      tester.widget<PopupMenuItem<String>>(find.byKey(Key(keys[0]))).enabled,
      isTrue,
    );
  });

  testWidgets('outside a library there is no Annotate and no link, and Look '
      'up is still first', (tester) async {
    await pump(tester);
    await tapLine(tester, 0, 0.5);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ocr-line-look-up')), findsOne);
    expect(find.byKey(const Key('ocr-line-annotate')), findsNothing);
    expect(find.byKey(const Key('ocr-line-link')), findsNothing);
    expect(find.byKey(const Key('ocr-line-copy')), findsOne);
  });

  testWidgets('a line with no letter has Look up greyed, in its place', (
    tester,
  ) async {
    await pump(tester, kept: positions);
    await tapLine(tester, 2, 0.5);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<PopupMenuItem<String>>(
            find.byKey(const Key('ocr-line-look-up')),
          )
          .enabled,
      isFalse,
    );
  });

  testWidgets("the panel opens with the line's words and the one under the "
      'tap chosen', (tester) async {
    await pump(tester, kept: positions);
    // "Le caminetti di acqua amare": the tap's place along the line picks.
    await lookUp(tester, 0, 0.3);
    await tester.pumpAndSettle();
    for (final (i, word) in [
      'Le',
      'caminetti',
      'di',
      'acqua',
      'amare',
    ].indexed) {
      expect(find.widgetWithText(ChoiceChip, word), findsOne, reason: '$i');
    }
    expect(chosen(tester, 5), 1);
    expect(title(tester), 'caminetto');
    // The line stays marked on the scan.
    expect(find.byKey(const Key('lookup-sheet')), findsOne);
  });

  testWidgets('a tap near the start, near the end and at the ends picks the '
      'first and the last word', (tester) async {
    for (final (along, index, lemma) in [(0.0, 0, null), (0.99, 4, 'amare')]) {
      await pump(tester, kept: positions);
      await lookUp(tester, 0, along);
      await tester.pumpAndSettle();
      expect(chosen(tester, 5), index);
      if (lemma != null) expect(title(tester), lemma);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('another chip looks itself up in the same panel', (tester) async {
    await pump(tester, kept: positions);
    await lookUp(tester, 0, 0.3);
    await tester.tap(find.byKey(const Key('lookup-word-3')));
    await answered(tester);
    await tester.pumpAndSettle();
    expect(title(tester), 'acqua');
    expect(chosen(tester, 5), 3);
  });

  testWidgets("the language is the file's: its choice, else the library's", (
    tester,
  ) async {
    await pump(tester, kept: positions);
    await lookUp(tester, 1, 0.5);
    await tester.pumpAndSettle();
    // In Italian "polished" is nothing: the library's language.
    expect(find.byKey(const Key('lookup-not-found')), findsOne);
    await tester.tap(find.byKey(const Key('lookup-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('lookup-language-en')));
    await answered(tester);
    await tester.pumpAndSettle();
    expect(title(tester), 'polish');
    final key = positions.keyOf(pdf())!;
    for (
      var i = 0;
      i < 40 && await tester.runAsync(() => positions.language(key)) == null;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
    }
    expect(await tester.runAsync(() => positions.language(key)), 'en');
  });

  testWidgets('Annotate with the definition annotates the line: its page, '
      'its text as the quote, the definition as the text', (tester) async {
    await pump(tester, kept: positions);
    await lookUp(tester, 0, 0.3);
    await tester.tap(find.byKey(const Key('lookup-word-3')));
    await answered(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('lookup-annotate')));
    await tester.pumpAndSettle();
    final annotation = annotated.single;
    expect(annotation.path, 'papers/scan.pdf');
    expect((annotation.place as PdfLocation).page, 1);
    expect(annotation.label, 'scan, p. 1');
    expect(annotation.quote, 'Le caminetti di acqua amare');
    expect(annotation.comment, startsWith('acqua\n\n'));
  });

  testWidgets('outside a library the panel cannot annotate: the icon is '
      'greyed', (tester) async {
    await pump(tester);
    await lookUp(tester, 0, 0.3);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('lookup-annotate')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('on the desktop the same chips head the panel, under the '
      'line', (tester) async {
    await pump(
      tester,
      kept: positions,
      pointer: true,
      size: const Size(1000, 700),
    );
    await lookUp(tester, 0, 0.99);
    expect(find.byKey(const Key('lookup-popup')), findsOne);
    expect(chosen(tester, 5), 4);
    expect(title(tester), 'amare');
    final popup = tester.getRect(find.byKey(const Key('lookup-popup')));
    // Under the line's box (it ends at y 90), never over it.
    expect(popup.top, 90 + 6);
    await tester.tap(find.byKey(const Key('lookup-word-1')));
    await answered(tester);
    expect(title(tester), 'caminetto');
    expect(find.byKey(const Key('lookup-popup')), findsOne);
  });
}
