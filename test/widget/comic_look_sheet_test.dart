// The sheet that sets how the comics look and read (#1420): over one comic it
// sets the choice made for that comic, which wins over what the comic says of
// itself and over the library's look; over all the comics it sets the look,
// the starting point of each. Every pick is kept at once; a control that does
// not apply keeps its place, disabled; a comic opened from outside any
// library has the device's look, and says so.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_hints.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/comic/comic_recognised.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/outside_comic_look.dart';
import 'package:niman/src/ui/app_switch_list_tile.dart';
import 'package:niman/src/ui/comic_look_sheet.dart';
import 'package:niman/src/ui/comic_look_target.dart';
import 'package:niman/src/ui/pointer_menu_scope.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession session;
  late List<ComicChoice> choices;
  late List<ComicChoice> adjusted;

  setUp(() {
    session = FakeLibrarySession();
    choices = [];
    adjusted = [];
  });
  tearDown(() {
    ComicLooks.clearOverride();
    ComicLooks.reset();
  });

  /// The comic the sheet is opened on: what it says of itself and what was
  /// chosen for it; every choice made is recorded.
  ComicLookTarget comic({
    ComicChoice choice = const ComicChoice(),
    ComicHints hints = const ComicHints(),
    Set<ComicRecognised> recognised = const {},
  }) => ComicLookTarget(
    name: 'Orion 01.cbz',
    choice: choice,
    hints: hints,
    recognised: recognised,
    onChoice: (picked) async => choices.add(picked),
    onAdjust: adjusted.add,
  );

  Future<void> open(
    WidgetTester tester, {
    ComicLookTarget? target,
    OutsideComicLook? outside,
    ThemeData? theme,
    Size size = const Size(900, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        builder: (context, child) => PointerMenuScope(child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showComicLookSheet(
                context,
                session: outside == null ? session : null,
                source: outside,
                target: target,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    // A look on the disk answers on an isolate, in real time.
    for (var i = 0; i < 100 && outside != null; i++) {
      if (find.byKey(const Key('comic-look-mode')).evaluate().isNotEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('comic-look-sheet')), findsOneWidget);
  }

  /// Picks the segment called [label] of the row [row].
  Future<void> segment(WidgetTester tester, String row, String label) async {
    final finder = find.descendant(
      of: find.byKey(Key(row)),
      matching: find.text(label),
    );
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// The labels of [row] that are picked now.
  Set<Object?> picked(WidgetTester tester, String row) => tester
      .widget<SegmentedButton<Object?>>(
        find.descendant(
          of: find.byKey(Key(row)),
          matching: find.byWidgetPredicate((w) => w is SegmentedButton),
        ),
      )
      .selected;

  bool enabled(WidgetTester tester, String row) {
    final button = tester.widget(
      find.descendant(
        of: find.byKey(Key(row)),
        matching: find.byWidgetPredicate((w) => w is SegmentedButton),
      ),
    ) as dynamic;
    // A getter on a widget of a generic the test does not know.
    // ignore: avoid_dynamic_calls
    return button.onSelectionChanged != null;
  }

  bool coverEnabled(WidgetTester tester) =>
      tester
          .widget<AppSwitchListTile>(find.byKey(const Key('comic-look-cover')))
          .onChanged !=
      null;

  Finder reset() => find.byKey(const Key('comic-look-reset'));

  group('over one comic', () {
    testWidgets('opens on this comic, with the library’s look shown', (
      tester,
    ) async {
      await open(tester, target: comic());
      expect(
        picked(tester, 'comic-look-scope').single.toString(),
        contains('comic'),
      );
      expect(picked(tester, 'comic-look-mode'), {ComicMode.pages});
      expect(picked(tester, 'comic-look-axis'), {ComicAxis.horizontal});
      expect(picked(tester, 'comic-look-direction'), {
        ComicDirection.leftToRight,
      });
      expect(picked(tester, 'comic-look-spreads'), {ComicSpreads.wide});
      expect(
        find.text(AppStrings.comicScopeThisHint('Orion 01.cbz')),
        findsOneWidget,
      );
      // The library's own look is for the other scope.
      expect(find.byKey(const Key('comic-look-theme')), findsNothing);
      expect(find.byKey(const Key('comic-look-clock')), findsNothing);
    });

    testWidgets('shows the look the library keeps, then the comic’s hint, '
        'then its choice', (tester) async {
      await session.setComicLook(
        const ComicLook(direction: ComicDirection.rightToLeft),
      );
      await open(
        tester,
        target: comic(
          hints: const ComicHints(stream: true),
          choice: const ComicChoice(direction: ComicDirection.leftToRight),
        ),
      );
      // The hint's mode over the look's; the choice's direction over both.
      expect(picked(tester, 'comic-look-mode'), {ComicMode.stream});
      expect(picked(tester, 'comic-look-direction'), {
        ComicDirection.leftToRight,
      });
    });

    testWidgets('a pick is a choice for this comic, not the library’s look', (
      tester,
    ) async {
      await open(tester, target: comic());
      await segment(
        tester,
        'comic-look-direction',
        AppStrings.comicDirectionRtl,
      );
      expect(choices, [
        const ComicChoice(direction: ComicDirection.rightToLeft),
      ]);
      expect(picked(tester, 'comic-look-direction'), {
        ComicDirection.rightToLeft,
      });
      expect((await session.comicLook).direction, ComicDirection.leftToRight);
      expect(ComicLooks.look.direction, ComicDirection.leftToRight);

      // Each field is the choice's own, the others staying.
      await segment(tester, 'comic-look-spreads', AppStrings.comicSpreadsNever);
      expect(
        choices.last,
        const ComicChoice(
          direction: ComicDirection.rightToLeft,
          spreads: ComicSpreads.never,
        ),
      );
      await segment(tester, 'comic-look-mode', AppStrings.comicModeStream);
      await tester.ensureVisible(find.byKey(const Key('comic-look-cover')));
      expect(choices.last.mode, ComicMode.stream);
    });

    testWidgets('the cover and the axis are choices too', (tester) async {
      await open(tester, target: comic());
      await tester.ensureVisible(find.byKey(const Key('comic-look-cover')));
      await tester.tap(find.byKey(const Key('comic-look-cover')));
      await tester.pumpAndSettle();
      expect(choices.single, const ComicChoice(coverAlone: false));
      await segment(tester, 'comic-look-axis', AppStrings.comicAxisVertical);
      expect(choices.last.axis, ComicAxis.vertical);
    });

    testWidgets('use the library’s look clears the choice, and is disabled '
        'while there is none', (tester) async {
      await open(
        tester,
        target: comic(choice: const ComicChoice(mode: ComicMode.stream)),
      );
      expect(tester.widget<TextButton>(reset()).onPressed, isNotNull);
      expect(find.text(AppStrings.comicUseLibraryLook), findsOneWidget);
      await tester.ensureVisible(reset());
      await tester.tap(reset());
      await tester.pumpAndSettle();
      expect(choices, [const ComicChoice()]);
      expect(picked(tester, 'comic-look-mode'), {ComicMode.pages});
      expect(tester.widget<TextButton>(reset()).onPressed, isNull);
    });

    testWidgets('names what the comic was recognised as', (tester) async {
      await open(
        tester,
        target: comic(
          recognised: {ComicRecognised.manga, ComicRecognised.strips},
        ),
      );
      expect(find.text(AppStrings.comicRecognisedManga), findsOneWidget);
      expect(find.text(AppStrings.comicRecognisedStrips), findsOneWidget);
      expect(find.text(AppStrings.comicRecognisedWebtoon), findsNothing);
    });

    testWidgets('says nothing of a comic that said nothing', (tester) async {
      await open(tester, target: comic());
      expect(find.byIcon(Icons.auto_awesome_outlined), findsNothing);
    });
  });

  group('a control that does not apply keeps its place, disabled', () {
    testWidgets('in a stream the axis, the direction, the spreads and the '
        'cover do nothing', (tester) async {
      await open(
        tester,
        target: comic(choice: const ComicChoice(mode: ComicMode.stream)),
      );
      expect(enabled(tester, 'comic-look-mode'), isTrue);
      expect(enabled(tester, 'comic-look-axis'), isFalse);
      expect(enabled(tester, 'comic-look-direction'), isFalse);
      expect(enabled(tester, 'comic-look-spreads'), isFalse);
      expect(coverEnabled(tester), isFalse);
    });

    testWidgets('turning up and down, the direction does nothing', (
      tester,
    ) async {
      await open(tester, target: comic());
      expect(enabled(tester, 'comic-look-direction'), isTrue);
      await segment(tester, 'comic-look-axis', AppStrings.comicAxisVertical);
      expect(enabled(tester, 'comic-look-direction'), isFalse);
      expect(enabled(tester, 'comic-look-spreads'), isTrue);
      expect(coverEnabled(tester), isTrue);
    });

    testWidgets('with no two pages to a view, the cover does nothing', (
      tester,
    ) async {
      await open(tester, target: comic());
      expect(coverEnabled(tester), isTrue);
      await segment(tester, 'comic-look-spreads', AppStrings.comicSpreadsNever);
      expect(coverEnabled(tester), isFalse);
      expect(enabled(tester, 'comic-look-spreads'), isTrue);
      await segment(
        tester,
        'comic-look-spreads',
        AppStrings.comicSpreadsAlways,
      );
      expect(coverEnabled(tester), isTrue);
    });

    testWidgets('a hint that makes a stream disables them as a pick does', (
      tester,
    ) async {
      await open(tester, target: comic(hints: const ComicHints(stream: true)));
      expect(enabled(tester, 'comic-look-axis'), isFalse);
    });
  });

  group('over all the comics', () {
    testWidgets('the scope switch shows the look, with its theme, its '
        'brightness and the full screen switches', (tester) async {
      await open(tester, target: comic());
      await segment(tester, 'comic-look-scope', AppStrings.comicScopeLibrary);
      expect(find.text(AppStrings.comicScopeLibraryHint), findsOneWidget);
      expect(find.byKey(const Key('comic-look-theme')), findsOneWidget);
      expect(find.byKey(const Key('comic-look-brightness')), findsOneWidget);
      expect(find.byKey(const Key('comic-look-clock')), findsOneWidget);
      expect(find.byKey(const Key('comic-look-battery')), findsOneWidget);
      // What is only of one comic goes.
      expect(reset(), findsNothing);
      expect(find.byIcon(Icons.auto_awesome_outlined), findsNothing);
    });

    testWidgets('a pick is the library’s look, kept and shown at once', (
      tester,
    ) async {
      await open(tester, target: comic());
      await segment(tester, 'comic-look-scope', AppStrings.comicScopeLibrary);
      await segment(
        tester,
        'comic-look-direction',
        AppStrings.comicDirectionRtl,
      );
      expect((await session.comicLook).direction, ComicDirection.rightToLeft);
      await segment(tester, 'comic-look-mode', AppStrings.comicModeStream);
      expect((await session.comicLook).mode, ComicMode.stream);
      expect(ComicLooks.look.mode, ComicMode.stream);
      expect(choices, isEmpty, reason: 'no comic was chosen for');
    });

    testWidgets('the rows follow the look, disabled as they are for a comic', (
      tester,
    ) async {
      await session.setComicLook(const ComicLook(mode: ComicMode.stream));
      await open(tester);
      expect(picked(tester, 'comic-look-mode'), {ComicMode.stream});
      expect(enabled(tester, 'comic-look-axis'), isFalse);
      expect(coverEnabled(tester), isFalse);
    });

    testWidgets('a theme and a brightness are kept and shown', (tester) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('comic-look-theme')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.themePaletteGruvbox).last);
      await tester.pumpAndSettle();
      expect((await session.comicLook).theme, AppPalette.gruvbox.id);
      expect(ComicLooks.theme, const BuiltinAppTheme(AppPalette.gruvbox));

      await tester.tap(find.byKey(const Key('comic-look-brightness')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.themeBrightnessNight).last);
      await tester.pumpAndSettle();
      expect((await session.comicLook).brightness, AppBrightness.night);

      // Back to the app's: nothing of the comics' own is left.
      await tester.tap(find.byKey(const Key('comic-look-theme')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.epubSameAsApp).last);
      await tester.pumpAndSettle();
      expect((await session.comicLook).theme, isNull);
      expect(ComicLooks.theme, isNull);
    });

    testWidgets('the clock and the battery go on and off on their own', (
      tester,
    ) async {
      await open(tester);
      await tester.ensureVisible(find.byKey(const Key('comic-look-clock')));
      await tester.tap(find.byKey(const Key('comic-look-clock')));
      await tester.pumpAndSettle();
      expect((await session.comicLook).showClock, isTrue);
      await tester.ensureVisible(find.byKey(const Key('comic-look-battery')));
      await tester.tap(find.byKey(const Key('comic-look-battery')));
      await tester.pumpAndSettle();
      expect((await session.comicLook).showBattery, isTrue);
      await tester.tap(find.byKey(const Key('comic-look-clock')));
      await tester.pumpAndSettle();
      expect((await session.comicLook).showClock, isFalse);
      expect((await session.comicLook).showBattery, isTrue);
    });
  });

  testWidgets('fits a phone’s width, its long labels wrapped', (tester) async {
    await open(tester, target: comic(), size: const Size(360, 800));
    expect(tester.takeException(), isNull);
    await segment(tester, 'comic-look-scope', AppStrings.comicScopeLibrary);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('comic-look-theme')), findsOneWidget);
  });

  testWidgets('on a pointer it is a menu, and picks as the sheet does', (
    tester,
  ) async {
    await open(
      tester,
      target: comic(),
      theme: ThemeData(visualDensity: VisualDensity.compact),
    );
    expect(find.byType(BottomSheet), findsNothing);
    await segment(tester, 'comic-look-direction', AppStrings.comicDirectionRtl);
    expect(choices.single.direction, ComicDirection.rightToLeft);
  });

  group('the width of the pages', () {
    const stream = ComicChoice(mode: ComicMode.stream);
    final slider = find.byKey(const Key('comic-look-width-slider'));

    testWidgets('is the notes’ column by itself, and greyed when the pages '
        'are turned', (tester) async {
      await session.setNoteColumnWidth(910);
      await open(tester, target: comic());
      expect(enabled(tester, 'comic-look-width'), isFalse);
      expect(tester.widget<Slider>(slider).onChanged, isNull);
      await segment(tester, 'comic-look-mode', AppStrings.comicModeStream);
      expect(enabled(tester, 'comic-look-width'), isTrue);
      expect(picked(tester, 'comic-look-width'), {ComicWidthKind.automatic});
      expect(find.text(AppStrings.comicWidthValue(910)), findsOneWidget);
      expect(tester.widget<Slider>(slider).value, 910);
    });

    testWidgets('is picked for this comic, and the one set comes back', (
      tester,
    ) async {
      await open(
        tester,
        target: comic(choice: stream.copyWith(width: ComicWidth.custom(820))),
      );
      expect(picked(tester, 'comic-look-width'), {ComicWidthKind.custom});
      await segment(tester, 'comic-look-width', AppStrings.comicWidthWindow);
      expect(choices.last.width, ComicWidth.window);
      await segment(tester, 'comic-look-width', AppStrings.comicWidthCustom);
      expect(choices.last.width, ComicWidth.custom(820));
      await segment(tester, 'comic-look-width', AppStrings.comicWidthAutomatic);
      expect(choices.last.width, ComicWidth.automatic);
      await tester.ensureVisible(reset());
      await tester.tap(reset());
      await tester.pumpAndSettle();
      expect(choices.last.width, isNull);
    });

    testWidgets('set for this comic is not what the others are offered', (
      tester,
    ) async {
      await session.setComicLook(const ComicLook(mode: ComicMode.stream));
      await open(
        tester,
        target: comic(choice: stream.copyWith(width: ComicWidth.custom(820))),
      );
      await segment(tester, 'comic-look-scope', AppStrings.comicScopeLibrary);
      await segment(tester, 'comic-look-width', AppStrings.comicWidthCustom);
      expect((await session.comicLook).width, ComicWidth.custom(700));
    });

    testWidgets('follows the slider as it moves, and is kept once, when it is '
        'let go', (tester) async {
      await open(tester, target: comic(choice: stream));
      await tester.ensureVisible(slider);
      final drag = await tester.startGesture(tester.getCenter(slider));
      await drag.moveBy(const Offset(40, 0));
      await tester.pump();
      await drag.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(adjusted, hasLength(greaterThan(1)));
      expect(choices, isEmpty);
      await drag.up();
      await tester.pumpAndSettle();
      expect(choices.single, adjusted.last);
      expect(choices.single.width!.kind, ComicWidthKind.custom);
      expect(choices.single.mode, ComicMode.stream);
    });

    testWidgets('over all the comics, shows on them as it moves and is the '
        'library’s when it is let go', (tester) async {
      await session.setComicLook(const ComicLook(mode: ComicMode.stream));
      ComicLooks.apply(await session.comicLook);
      await open(tester);
      await tester.ensureVisible(slider);
      final drag = await tester.startGesture(tester.getCenter(slider));
      await drag.moveBy(const Offset(60, 0));
      await tester.pump();
      final shown = ComicLooks.look.width;
      expect(shown.kind, ComicWidthKind.custom);
      expect((await session.comicLook).width, ComicWidth.automatic);
      await drag.up();
      await tester.pumpAndSettle();
      expect((await session.comicLook).width, shown);
    });
  });

  group('from the settings, with no comic', () {
    testWidgets('has no scope row, and the look alone', (tester) async {
      await open(tester);
      expect(find.byKey(const Key('comic-look-scope')), findsNothing);
      expect(find.text(AppStrings.comicScopeLibraryHint), findsOneWidget);
      expect(find.byKey(const Key('comic-look-theme')), findsOneWidget);
      expect(reset(), findsNothing);
    });
  });

  group('for a comic opened from outside any library', () {
    late Directory dir;
    late OutsideBooks books;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('niman_comic_look_');
      books = OutsideBooks(() async => dir.path);
    });
    tearDown(() => dir.deleteSync(recursive: true));

    testWidgets('all the comics are the ones opened from outside, on this '
        'device', (tester) async {
      final outside = OutsideComicLook(books, FakeLibrarySession());
      await tester.runAsync(outside.show);
      await open(tester, target: comic(), outside: outside);
      expect(find.text(AppStrings.comicScopeDevice), findsOneWidget);
      expect(find.text(AppStrings.comicScopeLibrary), findsNothing);
      expect(find.text(AppStrings.comicUseDeviceLook), findsOneWidget);
      expect(find.text(AppStrings.comicUseLibraryLook), findsNothing);

      await segment(tester, 'comic-look-scope', AppStrings.comicScopeDevice);
      expect(find.text(AppStrings.comicScopeDeviceHint), findsOneWidget);

      // The device's look is kept in its own file, and shown on the comic.
      await tester.runAsync(() async {
        await tester.tap(
          find.descendant(
            of: find.byKey(const Key('comic-look-mode')),
            matching: find.text(AppStrings.comicModeStream),
          ),
        );
        for (var i = 0; i < 100; i++) {
          if ((await books.storedComicLook())?.mode == ComicMode.stream) break;
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await tester.pumpAndSettle();
      expect(
        (await tester.runAsync(books.storedComicLook))?.mode,
        ComicMode.stream,
      );
      expect(ComicLooks.look.mode, ComicMode.stream);
      outside.hide();
      expect(ComicLooks.look, const ComicLook());
    });
  });
}
