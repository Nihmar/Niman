// The words of a scan's line as chips over the meaning (#1384): the chosen
// one looked up, another one tap away, the row where it was whatever is
// chosen, and the same chips on the desktop's panel. Over the real engine and
// the fixture packs.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/dictionary/dictionary_installation.dart';
import 'package:niman/src/dictionary/dictionary_providers.dart';
import 'package:niman/src/dictionary/dictionary_service.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/ui/dictionary_lookup_flow.dart';
import 'package:niman/src/ui/dictionary_panel/panel_popup.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../unit/dictionary/fixture_packs.dart';

void main() {
  late Directory dir;
  late DictionaryService service;
  late DictionaryInstallation installation;
  late FakeLibrarySession library;
  final annotated = <String>[];

  setUp(() async {
    annotated.clear();
    dir = Directory.systemTemp.createTempSync('niman_chips');
    final root = Directory(p.join(dir.path, 'dictionary'));
    service = DictionaryService(directory: root.path);
    await writeFixturePacks(root.path);
    await service.prepare('it');
    await service.prepare('en');
    installation = DictionaryInstallation(
      directory: () async => root.path,
      service: () async => service,
    );
    await installation.load();
    library = FakeLibrarySession();
    await library.open('/fake/library', create: true);
    await library.setSpellDictionaries(['it_IT']);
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

  /// Lets the real engine answer: until [key] is on screen.
  Future<void> answered(WidgetTester tester, String key) async {
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 25));
      if (find.byKey(Key(key)).evaluate().isNotEmpty) break;
    }
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// A button that looks a line's [words] up, [chosen] being the tapped one.
  Future<void> pump(
    WidgetTester tester, {
    required List<String> words,
    required int chosen,
    required bool pointer,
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
            body: Builder(
              builder: (context) => TextButton(
                key: const Key('look-up'),
                onPressed: () => unawaited(
                  showDictionaryLookup(
                    context,
                    selection: words[chosen],
                    surface: DictionarySurface.pdf,
                    anchor: const Rect.fromLTWH(100, 100, 200, 20),
                    annotate: (definition) async => annotated.add(definition),
                    words: words,
                    chosenWord: chosen,
                  ),
                ),
                child: const Text('look up'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('look-up')));
    await answered(tester, 'lookup-entries');
  }

  String title(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('lookup-title'))).data!;

  bool chosen(WidgetTester tester, int i) =>
      tester.widget<ChoiceChip>(find.byKey(Key('lookup-word-$i'))).selected;

  const line = ['Le', 'caminetti', 'di', 'acqua', 'amare'];

  group('a phone', () {
    testWidgets('the words head the meaning, the tapped one chosen and '
        'looked up', (tester) async {
      await pump(tester, words: line, chosen: 1, pointer: false);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lookup-sheet')), findsOne);
      for (var i = 0; i < line.length; i++) {
        expect(find.widgetWithText(ChoiceChip, line[i]), findsOne);
        expect(chosen(tester, i), i == 1);
      }
      expect(title(tester), 'caminetto');
      // Above the meaning: the chips are over the title.
      expect(
        tester.getTopLeft(find.byKey(const Key('lookup-words'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('lookup-title'))).dy),
      );
    });

    testWidgets('another chip looks itself up in the same panel, and the '
        'row stays where it was', (tester) async {
      await pump(tester, words: line, chosen: 1, pointer: false);
      await tester.pumpAndSettle();
      final before = [
        for (var i = 0; i < line.length; i++)
          tester.getRect(find.byKey(Key('lookup-word-$i'))),
      ];
      await tester.tap(find.byKey(const Key('lookup-word-3')));
      await answered(tester, 'lookup-entries');
      await tester.pumpAndSettle();
      expect(title(tester), 'acqua');
      expect(
        [for (var i = 0; i < line.length; i++) chosen(tester, i)],
        [false, false, false, true, false],
      );
      // Nothing moved under the thumb: not a chip, by a pixel.
      expect([
        for (var i = 0; i < line.length; i++)
          tester.getRect(find.byKey(Key('lookup-word-$i'))),
      ], before);
      expect(find.byKey(const Key('lookup-sheet')), findsOne);
    });

    testWidgets('a word with no definition says so and keeps the chips', (
      tester,
    ) async {
      await pump(tester, words: ['Il', 'zzzz'], chosen: 0, pointer: false);
      await tester.tap(find.byKey(const Key('lookup-word-1')));
      await answered(tester, 'lookup-not-found');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lookup-not-found')), findsOne);
      expect(find.byKey(const Key('lookup-word-0')), findsOne);
      expect(chosen(tester, 1), isTrue);
    });

    testWidgets('a long line takes three rows of chips at most, and the '
        'chosen word, far down, is in view', (tester) async {
      final words = [for (var i = 0; i < 40; i++) 'parola$i'];
      words[38] = 'amare';
      await pump(tester, words: words, chosen: 38, pointer: false);
      await tester.pumpAndSettle();
      final area = tester.getRect(find.byKey(const Key('lookup-words')));
      expect(area.height, lessThanOrEqualTo(3 * 36 + 2 * 6));
      final chip = tester.getRect(find.byKey(const Key('lookup-word-38')));
      expect(chip.top, greaterThanOrEqualTo(area.top));
      expect(chip.bottom, lessThanOrEqualTo(area.bottom));
      expect(title(tester), 'amare');
    });

    testWidgets('Annotate with the definition carries the chosen word\'s '
        'definition', (tester) async {
      await pump(tester, words: line, chosen: 1, pointer: false);
      await tester.tap(find.byKey(const Key('lookup-word-3')));
      await answered(tester, 'lookup-entries');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lookup-annotate')));
      await tester.pumpAndSettle();
      expect(annotated.single, startsWith('acqua\n\n'));
    });
  });

  group('the desktop', () {
    testWidgets('the same chips head the panel under the line', (tester) async {
      await pump(
        tester,
        words: line,
        chosen: 4,
        pointer: true,
        size: const Size(1000, 700),
      );
      expect(find.byKey(const Key('lookup-popup')), findsOne);
      expect(chosen(tester, 4), isTrue);
      expect(title(tester), 'amare');
      final popup = tester.getRect(find.byKey(const Key('lookup-popup')));
      expect(popup.top, 100 + 20 + 6);
      expect(
        tester.getTopLeft(find.byKey(const Key('lookup-word-0'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('lookup-title'))).dy),
      );

      // A chip looks its word up in the same panel, and a click inside the
      // panel does not close it.
      await tester.tap(find.byKey(const Key('lookup-word-1')));
      await answered(tester, 'lookup-entries');
      expect(title(tester), 'caminetto');
      expect(chosen(tester, 1), isTrue);
      expect(find.byKey(const Key('lookup-popup')), findsOne);
      expect(
        tester.getRect(find.byKey(const Key('lookup-popup'))).top,
        popup.top,
      );
    });

    testWidgets('the key on another line restarts the panel with its words, '
        'and on a selection with none', (tester) async {
      await pump(
        tester,
        words: line,
        chosen: 4,
        pointer: true,
        size: const Size(1000, 700),
      );
      final session = DictionaryPopup.current!.session;
      expect(session.words, line);
      final context = tester.element(find.byKey(const Key('look-up')));
      unawaited(
        showDictionaryLookup(
          context,
          selection: 'acqua',
          surface: DictionarySurface.pdf,
          anchor: const Rect.fromLTWH(100, 300, 200, 20),
          words: const ['acqua', 'amare'],
        ),
      );
      await answered(tester, 'lookup-entries');
      for (var i = 0; i < 40 && title(tester) != 'acqua'; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump();
      }
      expect(DictionaryPopup.current!.session, same(session));
      expect(session.words, ['acqua', 'amare']);
      expect(find.byKey(const Key('lookup-word-2')), findsNothing);

      unawaited(
        showDictionaryLookup(
          context,
          selection: 'amare',
          surface: DictionarySurface.pdf,
          anchor: const Rect.fromLTWH(100, 300, 200, 20),
        ),
      );
      for (var i = 0; i < 40 && title(tester) != 'amare'; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump();
      }
      expect(session.words, isEmpty);
      expect(find.byKey(const Key('lookup-words')), findsNothing);
    });
  });
}
