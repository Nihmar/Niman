// #266: the first-run welcome deck — the pages, the Markdown question,
// what leaves it, and the one thing it must never do (stand in front of
// an install that has already been welcomed).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/shortcuts.dart';
import 'package:niman/src/core/welcome.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/ui/welcome/welcome_pages.dart';
import 'package:niman/src/ui/welcome/welcome_screen.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_shortcut_service.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeShortcutService shortcuts;
  late MemoryWelcomeStore store;
  late FakeFilePicker picker;

  setUp(() {
    controller = FakeLibrarySession();
    shortcuts = FakeShortcutService();
    store = MemoryWelcomeStore();
    picker = useFakeFilePicker();
  });

  Widget buildApp({bool noStore = false}) {
    return ProviderScope(
      overrides: [
        librarySessionProvider.overrideWithValue(controller),
        shortcutServiceProvider.overrideWithValue(shortcuts),
        welcomeStoreProvider.overrideWith((ref) async {
          if (noStore) throw StateError('no database');
          return store;
        }),
      ],
      child: const NimanApp(),
    );
  }

  Future<void> close() async {
    await controller.close();
    await controller.dispose();
    await shortcuts.dispose();
  }

  /// Pumps the app on the deck.
  Future<void> pumpDeck(WidgetTester tester, {bool noStore = false}) async {
    await tester.pumpWidget(buildApp(noStore: noStore));
    await tester.pumpAndSettle();
  }

  /// Taps Next until the question is on screen.
  Future<void> reachQuestion(WidgetTester tester) async {
    for (
      var i = 0;
      i < 10 && find.byKey(const Key('welcome-question')).evaluate().isEmpty;
      i++
    ) {
      await tester.tap(find.byKey(const Key('welcome-next')));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('a first run opens on the deck, and Skip leaves it', (
    tester,
  ) async {
    await pumpDeck(tester);

    expect(find.text('Your notes are files'), findsOne);
    expect(find.byKey(const Key('welcome-skip')), findsOne);

    await tester.tap(find.byKey(const Key('welcome-skip')));
    await tester.pumpAndSettle();

    expect(find.text('Your notes are files'), findsNothing);
    expect(
      find.text('Create new'),
      findsOne,
      reason: 'the open-library screen',
    );
    expect(store.deckSeen, isTrue);
    await close();
  });

  testWidgets('Next walks the pages, Back returns, and the last is Start', (
    tester,
  ) async {
    await pumpDeck(tester);

    await tester.tap(find.byKey(const Key('welcome-next')));
    await tester.pumpAndSettle();
    expect(find.text('Write the way you like'), findsOne);

    await tester.tap(find.byKey(const Key('welcome-back')));
    await tester.pumpAndSettle();
    expect(find.text('Your notes are files'), findsOne);

    // Keys do the same.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Write the way you like'), findsOne);

    await reachQuestion(tester);
    expect(find.byKey(const Key('welcome-start')), findsOne);
    expect(find.byKey(const Key('welcome-next')), findsNothing);
    await close();
  });

  testWidgets('the answer is kept as it is tapped, and Start leaves', (
    tester,
  ) async {
    await pumpDeck(tester);
    await reachQuestion(tester);

    await tester.ensureVisible(find.byKey(const Key('welcome-answer-none')));
    await tester.tap(find.byKey(const Key('welcome-answer-none')));
    await tester.pumpAndSettle();
    expect(store.experience, MarkdownExperience.none);

    await tester.ensureVisible(find.byKey(const Key('welcome-answer-fluent')));
    await tester.tap(find.byKey(const Key('welcome-answer-fluent')));
    await tester.pumpAndSettle();
    expect(store.experience, MarkdownExperience.fluent);

    await tester.ensureVisible(find.byKey(const Key('welcome-tour-offer')));
    await tester.tap(find.byKey(const Key('welcome-tour-offer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('welcome-start')));
    await tester.pumpAndSettle();

    expect(store.tourOffer, isTrue);
    expect(store.deckSeen, isTrue);
    expect(find.text('Create new'), findsOne);
    await close();
  });

  testWidgets('a stored answer comes back selected', (tester) async {
    store.experience = MarkdownExperience.some;

    await pumpDeck(tester);
    await reachQuestion(tester);

    final group = tester.widget<RadioGroup<MarkdownExperience>>(
      find.byType(RadioGroup<MarkdownExperience>),
    );
    expect(group.groupValue, MarkdownExperience.some);
    await close();
  });

  testWidgets('a welcomed install never sees the deck', (tester) async {
    store.deckSeen = true;

    await pumpDeck(tester);

    expect(find.text('Your notes are files'), findsNothing);
    expect(find.text('Create new'), findsOne);
    await close();
  });

  testWidgets('no store at all means no deck', (tester) async {
    // The test bed has no application-support folder; the app must open
    // exactly as it did before the deck existed.
    await pumpDeck(tester, noStore: true);

    expect(find.text('Your notes are files'), findsNothing);
    expect(find.text('Create new'), findsOne);
    await close();
  });

  testWidgets("the welcome's offer starts the tour once a library is open", (
    tester,
  ) async {
    store
      ..deckSeen = true
      ..tourOffer = true;
    await pumpDeck(tester);

    await openLibrary(tester, picker);
    expect(find.byKey(const Key('tour-offer')), findsOne);

    await tester.tap(find.byKey(const Key('tour-offer-yes')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tour-card')), findsOne);
    // The first step is the library's item on the rail, which the wide
    // layout is showing.
    expect(find.text('The library menu'), findsOne);
    expect(
      store.tourOffer,
      isFalse,
      reason: 'the offer is spent the moment it is shown',
    );
    await close();
  });

  testWidgets('declining the offer leaves the tour to Help and the palette', (
    tester,
  ) async {
    store
      ..deckSeen = true
      ..tourOffer = true;
    await pumpDeck(tester);

    await openLibrary(tester, picker);
    await tester.tap(find.byKey(const Key('tour-offer-no')));
    await tester.pumpAndSettle();

    expect(store.tourOffer, isFalse);
    expect(find.byKey(const Key('tour-card')), findsNothing);
    await close();
  });

  testWidgets('a tour already taken is never offered again', (tester) async {
    store
      ..deckSeen = true
      ..tourOffer = true
      ..tourSeen = true;
    await pumpDeck(tester);

    await openLibrary(tester, picker);

    expect(find.byKey(const Key('tour-offer')), findsNothing);
    await close();
  });

  testWidgets('the read-only deck has the pages and no question', (
    tester,
  ) async {
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: WelcomeScreen(readOnly: true, onClose: () => closed = true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your notes are files'), findsOne);
    expect(find.byKey(const Key('welcome-skip')), findsNothing);
    expect(find.byKey(const Key('welcome-close')), findsOne);

    // Through every page: no question, and the last page's primary
    // button closes — a Next there would be a control that does nothing.
    for (var i = 0; i < 10; i++) {
      expect(find.byKey(const Key('welcome-question')), findsNothing);
      final next = find.byKey(const Key('welcome-next'));
      if (next.evaluate().isEmpty) break;
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('welcome-next')), findsNothing);
    await tester.tap(find.byKey(const Key('welcome-close-primary')));
    expect(closed, isTrue);
  });

  testWidgets('every page fits every language, on a phone and on a desktop', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    addTearDown(() => AppLanguages.choice = AppLanguage.english);
    tester.view.devicePixelRatio = 1;
    for (final size in const [Size(360, 640), Size(1024, 640)]) {
      tester.view.physicalSize = size;
      for (final language in AppLanguages.supported) {
        AppLanguages.choice = language;
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(size: size, disableAnimations: true),
              child: WelcomeScreen(key: UniqueKey()),
            ),
          ),
        );
        await reachQuestion(tester);
        // An overflow on the way is an exception, and fails the test here.
        expect(
          tester.takeException(),
          isNull,
          reason: '${language.name} at $size',
        );
        expect(find.byKey(const Key('welcome-start')).hitTestable(), findsOne);
      }
    }
  });

  testWidgets('the drawing is over the words on a phone, beside on a desktop', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    final drawing = find.byKey(const Key('welcome-drawing'));
    final title = find.byKey(const Key('welcome-title'));

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    await tester.pumpAndSettle();
    expect(tester.getCenter(drawing).dy, lessThan(tester.getTopLeft(title).dy));

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(drawing).dx,
      greaterThan(tester.getTopRight(title).dx),
    );
  });

  test('every page has a drawing that ships', () {
    for (final page in welcomePages()) {
      expect(File(page.drawing).existsSync(), isTrue, reason: page.drawing);
      expect(page.points, isNotEmpty);
    }
  });

  testWidgets('Escape leaves the deck, and closes the read-only one', (
    tester,
  ) async {
    // The interactive deck: Escape is a skip.
    await pumpDeck(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Your notes are files'), findsNothing);
    expect(store.deckSeen, isTrue);
    await close();

    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: WelcomeScreen(readOnly: true, onClose: () => closed = true),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(closed, isTrue);
  });
}
