// The sheet that sets how the books look (#280): every pick is kept in the
// library's settings and put on screen at once, where an open book reads
// it; the text size shows on the book while the slider moves. Its choice
// menus are the app's own (#1119): compact on a pointer, a thumb's on a phone.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/epub/epub_spacing.dart';
import 'package:niman/src/ui/epub_look_sheet.dart';
import 'package:niman/src/ui/epub_look_tab.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/pointer_menu_scope.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession session;

  setUp(() => session = FakeLibrarySession());
  tearDown(EpubLooks.reset);

  Future<void> open(
    WidgetTester tester, {
    ThemeData? theme,
    EpubLookTab tab = EpubLookTab.text,
    Size size = const Size(900, 900),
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
              onPressed: () => showEpubLookSheet(context, session: session),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('epub-look-sheet')), findsOneWidget);
    await tester.tap(find.byKey(Key('epub-look-tab-${tab.name}')));
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, Key dropdown, String label) async {
    await tester.tap(find.byKey(dropdown));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('a face picked is kept and shown', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('epub-look-font-serif')));
    await tester.pumpAndSettle();
    expect((await session.epubLook).font, EpubFont.serif);
    expect(EpubLooks.look.font, EpubFont.serif);
  });

  testWidgets('a theme and a brightness picked are kept and shown', (
    tester,
  ) async {
    await open(tester, tab: EpubLookTab.theme);
    await pick(
      tester,
      const Key('epub-look-theme'),
      AppStrings.themePaletteGruvbox,
    );
    expect((await session.epubLook).theme, AppPalette.gruvbox.id);
    expect(EpubLooks.theme, const BuiltinAppTheme(AppPalette.gruvbox));

    await pick(
      tester,
      const Key('epub-look-brightness'),
      AppStrings.themeBrightnessNight,
    );
    expect((await session.epubLook).brightness, AppBrightness.night);

    // Back to the app's: nothing of the books' own is left.
    await pick(tester, const Key('epub-look-theme'), AppStrings.epubSameAsApp);
    expect((await session.epubLook).theme, isNull);
    expect(EpubLooks.theme, isNull);
  });

  testWidgets('the text size shows as it moves, and is kept let go', (
    tester,
  ) async {
    await open(tester);
    final slider = find.byKey(const Key('epub-look-size'));
    final gesture = await tester.startGesture(tester.getCenter(slider));
    await gesture.moveBy(Offset(tester.getSize(slider).width / 4, 0));
    await tester.pump();
    final moving = EpubLooks.look.textScale;
    expect(moving, greaterThan(1));
    expect((await session.epubLook).textScale, 1, reason: 'not kept yet');
    await gesture.up();
    await tester.pumpAndSettle();
    expect((await session.epubLook).textScale, moving);
  });

  testWidgets("the size slider runs from 80% to the books' 250% (#1274)", (
    tester,
  ) async {
    await open(tester);
    final slider = tester.widget<Slider>(
      find.byKey(const Key('epub-look-size')),
    );
    expect(slider.min, minTextScale);
    expect(slider.max, maxBookTextScale);
    expect(slider.divisions, 34, reason: 'steps of 5%');
  });

  testWidgets('the clock and the battery are picked on the book (#1414)', (
    tester,
  ) async {
    await open(tester, tab: EpubLookTab.theme);
    await tester.ensureVisible(find.byKey(const Key('epub-look-clock')));
    await tester.tap(find.byKey(const Key('epub-look-clock')));
    await tester.pumpAndSettle();
    expect((await session.epubLook).showClock, isTrue);
    expect(EpubLooks.look.showClock, isTrue);

    await tester.ensureVisible(find.byKey(const Key('epub-look-battery')));
    await tester.tap(find.byKey(const Key('epub-look-battery')));
    await tester.pumpAndSettle();
    expect((await session.epubLook).showBattery, isTrue);

    // Each goes off on its own, the other staying.
    await tester.tap(find.byKey(const Key('epub-look-clock')));
    await tester.pumpAndSettle();
    expect((await session.epubLook).showClock, isFalse);
    expect((await session.epubLook).showBattery, isTrue);
  });

  testWidgets('a measure shows as it moves, and is kept let go', (
    tester,
  ) async {
    await open(tester, tab: EpubLookTab.paragraphs);
    double lines(EpubLook look) => look.spacing.of(EpubMeasure.lines);
    final slider = find.byKey(const Key('epub-look-lines'));
    final gesture = await tester.startGesture(tester.getCenter(slider));
    await gesture.moveBy(Offset(tester.getSize(slider).width / 4, 0));
    await tester.pump();
    final moving = lines(EpubLooks.look);
    expect(moving, greaterThan(1.7));
    expect(lines(await session.epubLook), 1.5, reason: 'not kept yet');
    await gesture.up();
    await tester.pumpAndSettle();
    expect(lines(await session.epubLook), moving);
  });

  testWidgets('a tab goes back to its defaults, the others as they were', (
    tester,
  ) async {
    await open(tester, tab: EpubLookTab.paragraphs);
    final reset = find.byKey(const Key('epub-look-reset-paragraphs'));
    TextButton button() => tester.widget(reset);
    expect(button().onPressed, isNull, reason: 'nothing to put back');

    await session.setEpubLook(
      EpubLook(
        font: EpubFont.serif,
        spacing: const EpubSpacing()
            .withMeasure(EpubMeasure.margin, 48)
            .withMeasure(EpubMeasure.lines, 2),
      ),
    );
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await open(tester, tab: EpubLookTab.paragraphs);
    await tester.tap(find.byKey(const Key('epub-look-justify')));
    await tester.pumpAndSettle();
    expect((await session.epubLook).spacing.isOn(EpubToggle.justify), isTrue);
    await tester.ensureVisible(reset);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(
      await session.epubLook,
      EpubLook(
        font: EpubFont.serif,
        spacing: const EpubSpacing().withMeasure(EpubMeasure.margin, 48),
      ),
    );
    expect(button().onPressed, isNull);
  });

  test('every tab goes back to a fresh look, all of them together', () {
    var look = const EpubLook(
      theme: 'gruvbox',
      brightness: AppBrightness.night,
      font: EpubFont.mono,
      textScale: 2,
      showClock: true,
      showBattery: true,
    );
    var spacing = const EpubSpacing();
    for (final measure in EpubMeasure.values) {
      spacing = spacing.withMeasure(measure, measure.max);
    }
    for (final toggle in EpubToggle.values) {
      spacing = spacing.withToggle(toggle, on: !toggle.standard);
    }
    look = look.copyWith(spacing: spacing);
    for (final tab in EpubLookTab.values) {
      expect(tab.reset(look), isNot(look), reason: '$tab');
      look = tab.reset(look);
    }
    expect(look, const EpubLook(), reason: 'no setting is in no tab');
  });

  testWidgets('the column follows the notes until it is set apart', (
    tester,
  ) async {
    await open(tester, tab: EpubLookTab.page);
    final slider = find.byKey(const Key('epub-look-column'));
    Slider shown() => tester.widget(slider);
    expect(find.text(AppStrings.epubColumnAsNotes), findsOneWidget);
    expect(shown().value, defaultNoteColumnWidth);

    shown().onChangeEnd!(840);
    await tester.pumpAndSettle();
    expect((await session.epubLook).spacing[EpubMeasure.column], 840);
    expect(find.text('840 px'), findsOneWidget);

    shown().onChangeEnd!(defaultNoteColumnWidth);
    await tester.pumpAndSettle();
    expect((await session.epubLook).spacing[EpubMeasure.column], isNull);
  });

  testWidgets('a book is scrolled or turned, as picked on its page', (
    tester,
  ) async {
    await open(tester, tab: EpubLookTab.page);
    await tester.tap(find.text(AppStrings.comicModePages));
    await tester.pumpAndSettle();
    expect(EpubLooks.look.spacing.isOn(EpubToggle.pages), isTrue);
    expect((await session.epubLook).spacing.isOn(EpubToggle.pages), isTrue);
    await tester.tap(find.text(AppStrings.comicModeStream));
    await tester.pumpAndSettle();
    expect((await session.epubLook).spacing, const EpubSpacing());
  });

  testWidgets('the weight is for the face that has weights', (tester) async {
    await open(tester);
    Slider weight() => tester.widget(find.byKey(const Key('epub-look-weight')));
    expect(weight().onChanged, isNotNull);
    weight().onChangeEnd!(550);
    await tester.pumpAndSettle();
    expect((await session.epubLook).spacing[EpubMeasure.weight], 550);
    await tester.tap(find.byKey(const Key('epub-look-font-serif')));
    await tester.pumpAndSettle();
    expect(weight().onChanged, isNull);
    expect(find.text(AppStrings.epubWeightOnlyLiterata), findsOneWidget);
  });

  testWidgets('on a phone, the sheet leaves half the book in sight', (
    tester,
  ) async {
    await open(tester, tab: EpubLookTab.page, size: const Size(390, 844));
    final sheet = find.byKey(const Key('epub-look-sheet'));
    expect(tester.getTopLeft(sheet).dy, greaterThan(844 * 0.4));
    final barriers = tester.widgetList<ModalBarrier>(find.byType(ModalBarrier));
    expect(barriers.last.color?.a ?? 0, 0, reason: 'nothing dims it');
    // The text is as wide as the phone: there is no column to set.
    expect(
      tester
          .widget<Slider>(find.byKey(const Key('epub-look-column')))
          .onChanged,
      isNull,
    );
    expect(find.text(AppStrings.epubColumnFull), findsOneWidget);
    // No tab is taller or shorter than another.
    final height = tester.getSize(sheet).height;
    for (final tab in EpubLookTab.values) {
      await tester.ensureVisible(find.byKey(Key('epub-look-tab-${tab.name}')));
      await tester.tap(find.byKey(Key('epub-look-tab-${tab.name}')));
      await tester.pumpAndSettle();
      expect(tester.getSize(sheet).height, height);
    }
  });

  testWidgets("a custom theme gone since it was picked reads as the app's", (
    tester,
  ) async {
    await session.setEpubLook(const EpubLook(theme: 'custom:gone'));
    expect(EpubLooks.theme, isNull);
    await open(tester, tab: EpubLookTab.theme);
    expect(find.text(AppStrings.epubSameAsApp), findsNWidgets(2));
  });

  group("the theme's menu", () {
    final rows = find.byWidgetPredicate((w) => w is PopupMenuItem<int>);

    Future<void> openMenu(WidgetTester tester, ThemeData theme) async {
      await open(tester, theme: theme, tab: EpubLookTab.theme);
      await tester.tap(find.byKey(const Key('epub-look-theme')));
      await tester.pumpAndSettle();
      expect(rows, findsNWidgets(AppPalette.values.length + 1));
    }

    /// The width every popup menu in the app takes: its widest row,
    /// rounded up to Material's 56 px steps and capped at five of them —
    /// not the drop-down's, as wide as the route that opened it.
    void expectPopupWidth(WidgetTester tester) {
      final width = tester.getSize(rows.first).width;
      expect(width % 56, 0, reason: 'a popup menu grows in 56 px steps');
      expect(width, lessThanOrEqualTo(5 * 56));
    }

    testWidgets("on a pointer, has the app's compact rows", (tester) async {
      await openMenu(tester, ThemeData(visualDensity: VisualDensity.compact));
      for (final row in rows.evaluate()) {
        expect(row.size!.height, pointerDenseItemHeight);
      }
      expectPopupWidth(tester);
      final body = Theme.of(tester.element(find.byType(Scaffold).first))
          .textTheme
          .bodyMedium!;
      final label = tester
          .widget<RichText>(
            find
                .descendant(of: rows.first, matching: find.byType(RichText))
                .first,
          )
          .text
          .style!;
      expect(label.fontSize, body.fontSize);
      expect(label.fontWeight, body.fontWeight);
    });

    testWidgets("on a phone, keeps a thumb's rows", (tester) async {
      await openMenu(tester, ThemeData(visualDensity: VisualDensity.standard));
      for (final row in rows.evaluate()) {
        expect(row.size!.height, kMinInteractiveDimension);
      }
      expectPopupWidth(tester);
    });

    testWidgets('checks the theme in use', (tester) async {
      await session.setEpubLook(EpubLook(theme: AppPalette.gruvbox.id));
      await openMenu(tester, ThemeData(visualDensity: VisualDensity.compact));
      final checked = find.descendant(
        of: rows,
        matching: find.byIcon(Icons.check),
      );
      expect(checked, findsOneWidget);
      expect(
        find.ancestor(
          of: checked,
          matching: find.widgetWithText(
            PopupMenuItem<int>,
            AppStrings.themePaletteGruvbox,
          ),
        ),
        findsOneWidget,
      );
    });
  });
}
