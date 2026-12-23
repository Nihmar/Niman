// #1109, Settings → Library → Features: the presets pinned over the list
// with Custom always last, a switch written as it is flipped, a child
// greyed with "Needs …" while its parent is off and keeping its own value,
// the snackbar with Undo after a switch that cancelled reminders, the
// introduction above the presets (recorded when the screen is left, never
// when it opens), and *Show this introduction again*.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/feature_preset.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/features_introduction.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/dictionary/dictionary_providers.dart';
import 'package:niman/src/todo/reminder_cancellation.dart';
import 'package:niman/src/ui/feature_names.dart';
import 'package:niman/src/ui/features/feature_row_text.dart';
import 'package:niman/src/ui/features/settings_features.dart';
import 'package:niman/src/ui/features_link.dart';
import 'package:niman/src/ui/settings.dart';
import 'package:niman/src/ui/settings_area_features.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_convert.dart';
import 'package:niman/src/ui/settings_host.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/idle_dictionary_installation.dart';

void main() {
  late FakeLibrarySession controller;

  setUp(() async {
    controller = FakeLibrarySession();
    await controller.open('/fake/library', create: true);
  });

  Features off(Iterable<LibraryFeature> features) => features.fold(
    const Features(),
    (all, feature) => all.withSwitch(feature, on: false),
  );

  /// Pumps the screen over a home route, so leaving it has a place to go.
  Future<void> pump(
    WidgetTester tester, {
    SettingsHost host = const SettingsHost(),
    Size size = const Size(900, 2000),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // A second pump in one test starts over from the home route.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                key: const Key('open-features'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SettingsFeaturesScreen(
                      controller: controller,
                      host: host,
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-features')));
    await tester.pumpAndSettle();
  }

  Finder rowOf(LibraryFeature feature) =>
      find.byKey(SettingsKeys.featureRow(feature));

  Finder switchOf(LibraryFeature feature) =>
      find.descendant(of: rowOf(feature), matching: find.byType(Switch));

  ChoiceChip chip(WidgetTester tester, String key) =>
      tester.widget<ChoiceChip>(find.byKey(Key(key)));

  Future<void> flip(WidgetTester tester, LibraryFeature feature) async {
    await tester.ensureVisible(switchOf(feature));
    await tester.tap(switchOf(feature));
    await tester.pumpAndSettle();
  }

  group('the screen', () {
    testWidgets('lists every feature under its section, in cards', (
      tester,
    ) async {
      await pump(tester);
      for (final heading in [
        AppStrings.featuresSectionFinding,
        AppStrings.featuresSectionPlanning,
        AppStrings.featuresSectionKinds,
        AppStrings.featuresSectionReading,
        AppStrings.featuresSectionAround,
      ]) {
        expect(find.text(heading), findsOneWidget);
      }
      for (final feature in LibraryFeature.values) {
        await tester.ensureVisible(rowOf(feature));
        expect(rowOf(feature), findsOneWidget);
        expect(
          find.descendant(
            of: rowOf(feature),
            matching: find.text(featureName(feature)),
          ),
          findsOneWidget,
        );
        expect(tester.widget<Switch>(switchOf(feature)).value, isTrue);
      }
    });

    testWidgets('the widgets row is tagged Android, on every platform', (
      tester,
    ) async {
      await pump(tester);
      await tester.ensureVisible(rowOf(LibraryFeature.widgets));
      expect(
        find.descendant(
          of: rowOf(LibraryFeature.widgets),
          matching: find.text('Android'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: rowOf(LibraryFeature.search),
          matching: find.text('Android'),
        ),
        findsNothing,
      );
    });

    testWidgets('a switch is written as it is flipped', (tester) async {
      await pump(tester);

      await flip(tester, LibraryFeature.journal);
      expect(controller.features.value.own(LibraryFeature.journal), isFalse);
      expect(controller.features.value.own(LibraryFeature.todo), isTrue);
      expect(
        tester.widget<Switch>(switchOf(LibraryFeature.journal)).value,
        isFalse,
      );

      await flip(tester, LibraryFeature.journal);
      expect(controller.features.value, const Features());
    });

    testWidgets('a child of an off parent is greyed, says what it needs, and '
        'keeps its own value', (tester) async {
      await pump(tester);

      await flip(tester, LibraryFeature.kindAudio);
      await tester.ensureVisible(rowOf(LibraryFeature.transcription));
      final child = tester.widget<Switch>(
        switchOf(LibraryFeature.transcription),
      );
      expect(child.onChanged, isNull);
      expect(child.value, isTrue);
      expect(
        find.descendant(
          of: rowOf(LibraryFeature.transcription),
          matching: find.text(
            AppStrings.featureNeeds(featureName(LibraryFeature.kindAudio)),
          ),
        ),
        findsOneWidget,
      );

      // A tap on the greyed row changes nothing.
      await tester.tap(rowOf(LibraryFeature.transcription));
      await tester.pumpAndSettle();
      expect(
        controller.features.value.own(LibraryFeature.transcription),
        isTrue,
      );

      // The parent back on: the child is back as it was, and flippable.
      await flip(tester, LibraryFeature.kindAudio);
      final back = tester.widget<Switch>(
        switchOf(LibraryFeature.transcription),
      );
      expect(back.onChanged, isNotNull);
      expect(back.value, isTrue);
      expect(
        find.descendant(
          of: rowOf(LibraryFeature.transcription),
          matching: find.text(featureAbout(LibraryFeature.transcription)),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Needs '), findsNothing);
    });

    testWidgets('every row says what the feature does, and what off means '
        'only while it is off', (tester) async {
      Finder inRow(LibraryFeature feature, String text) =>
          find.descendant(of: rowOf(feature), matching: find.text(text));

      await pump(tester);
      for (final feature in LibraryFeature.values) {
        await tester.ensureVisible(rowOf(feature));
        expect(inRow(feature, featureAbout(feature)), findsOneWidget);
        expect(inRow(feature, featureOffLine(feature)), findsNothing);
      }

      await flip(tester, LibraryFeature.capture);
      const capture = LibraryFeature.capture;
      expect(inRow(capture, featureAbout(capture)), findsOneWidget);
      expect(inRow(capture, featureOffLine(capture)), findsOneWidget);
      // The other rows keep to what they do.
      expect(
        inRow(LibraryFeature.search, featureOffLine(LibraryFeature.search)),
        findsNothing,
      );
    });

    testWidgets('holds on the narrowest phone with the largest text', (
      tester,
    ) async {
      for (final scale in [1.0, 1.6, 2.0]) {
        await pump(
          tester,
          size: const Size(320, 568),
          textScale: scale,
          host: const SettingsHost(introduction: FeaturesIntroduction.existing),
        );
        expect(tester.takeException(), isNull, reason: 'at $scale');
        await tester.scrollUntilVisible(
          rowOf(LibraryFeature.widgets),
          200,
          scrollable: find.descendant(
            of: find.byKey(const Key('features-list')),
            matching: find.byType(Scrollable),
          ),
        );
        expect(tester.takeException(), isNull, reason: 'at $scale');
      }
    });

    testWidgets('an off child stays off when its parent comes back', (
      tester,
    ) async {
      await pump(tester);
      await flip(tester, LibraryFeature.transcription);
      await flip(tester, LibraryFeature.kindAudio);
      await flip(tester, LibraryFeature.kindAudio);
      expect(
        tester.widget<Switch>(switchOf(LibraryFeature.transcription)).value,
        isFalse,
      );
    });
  });

  group('the presets', () {
    testWidgets('Everything is selected on a library that never touched the '
        'screen, and Custom is dimmed and last', (tester) async {
      await pump(tester);
      expect(chip(tester, 'feature-preset-everything').selected, isTrue);
      expect(chip(tester, 'feature-preset-custom').selected, isFalse);
      final opacity = tester.widget<Opacity>(
        find.ancestor(
          of: find.byKey(const Key('feature-preset-custom')),
          matching: find.byType(Opacity),
        ),
      );
      expect(opacity.opacity, lessThan(1));

      // Custom is the strip's last chip, on whichever line it falls.
      final custom = tester.getRect(
        find.byKey(const Key('feature-preset-custom')),
      );
      for (final preset in FeaturePreset.values) {
        final at = tester.getRect(
          find.byKey(Key('feature-preset-${preset.name}')),
        );
        expect(
          at.top < custom.top || at.top == custom.top && at.left < custom.left,
          isTrue,
          reason: preset.name,
        );
      }
    });

    testWidgets('the chips wrap where one line is too narrow, and none is '
        'cut at the edge', (tester) async {
      for (final width in [320.0, 360.0, 680.0]) {
        await pump(tester, size: Size(width, 1200));
        for (final name in [
          for (final preset in FeaturePreset.values) preset.name,
          'custom',
        ]) {
          final at = tester.getRect(find.byKey(Key('feature-preset-$name')));
          expect(at.left, greaterThanOrEqualTo(0), reason: '$name at $width');
          expect(at.right, lessThanOrEqualTo(width), reason: '$name at $width');
        }
      }
    });

    testWidgets('a check marks the selected chip, and no chip moves when it '
        'changes', (tester) async {
      Finder checkIn(String name) => find.descendant(
        of: find.byKey(Key('feature-preset-$name')),
        matching: find.byIcon(Icons.check),
      );
      List<Rect> places() => [
        for (final name in [
          for (final preset in FeaturePreset.values) preset.name,
          'custom',
        ])
          tester.getRect(find.byKey(Key('feature-preset-$name'))),
      ];

      await pump(tester, size: const Size(360, 1200));
      expect(checkIn('everything'), findsOneWidget);
      expect(checkIn('writing'), findsNothing);
      final before = places();

      await tester.tap(find.byKey(const Key('feature-preset-writing')));
      await tester.pumpAndSettle();
      expect(checkIn('everything'), findsNothing);
      expect(checkIn('writing'), findsOneWidget);
      expect(places(), before);

      await flip(tester, LibraryFeature.journal);
      expect(checkIn('custom'), findsOneWidget);
      expect(places(), before);
    });

    testWidgets('a preset writes every switch', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('feature-preset-notesOnly')));
      await tester.pumpAndSettle();

      expect(
        controller.features.value,
        const Features().withPreset(FeaturePreset.notesOnly),
      );
      expect(chip(tester, 'feature-preset-notesOnly').selected, isTrue);
      expect(chip(tester, 'feature-preset-everything').selected, isFalse);
      await tester.ensureVisible(switchOf(LibraryFeature.todo));
      expect(
        tester.widget<Switch>(switchOf(LibraryFeature.todo)).value,
        isFalse,
      );
    });

    testWidgets('Custom is selected when the switches match no preset, and '
        'tapping it is not an action', (tester) async {
      await pump(tester);
      await flip(tester, LibraryFeature.capture);

      expect(chip(tester, 'feature-preset-custom').selected, isTrue);
      for (final preset in FeaturePreset.values) {
        expect(chip(tester, 'feature-preset-${preset.name}').selected, isFalse);
      }
      final before = controller.features.value;
      await tester.tap(
        find.byKey(const Key('feature-preset-custom')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(controller.features.value, before);
    });

    testWidgets('the strip stays pinned while the list scrolls', (
      tester,
    ) async {
      await pump(tester, size: const Size(600, 500));
      final at = tester.getTopLeft(
        find.byKey(const Key('feature-preset-everything')),
      );
      await tester.drag(
        find.byKey(const Key('features-list')),
        const Offset(0, -900),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byKey(const Key('feature-preset-everything'))),
        at,
      );
    });
  });

  group('the snackbar', () {
    Future<ReminderCancellation> three() async =>
        const ReminderCancellation(todo: 2, calendar: 1);

    testWidgets('a switch that cancelled reminders says how many, and Undo '
        'turns it back on', (tester) async {
      await pump(tester, host: SettingsHost(featureReconcile: three));

      await flip(tester, LibraryFeature.todo);
      expect(controller.features.value.isOn(LibraryFeature.todo), isFalse);
      expect(
        find.text(AppStrings.featuresRemindersCancelled(3)),
        findsOneWidget,
      );

      await tester.tap(find.text(AppStrings.actionUndo));
      await tester.pumpAndSettle();
      expect(controller.features.value, const Features());
      expect(
        tester.widget<Switch>(switchOf(LibraryFeature.todo)).value,
        isTrue,
      );
    });

    testWidgets('Undo leaves the switches changed since as they are', (
      tester,
    ) async {
      await pump(tester, host: SettingsHost(featureReconcile: three));
      await flip(tester, LibraryFeature.todo);
      await flip(tester, LibraryFeature.capture);

      await tester.tap(find.text(AppStrings.actionUndo));
      await tester.pumpAndSettle();
      expect(controller.features.value, off([LibraryFeature.capture]));
    });

    testWidgets('a preset that turned Todo off says it too', (tester) async {
      await pump(tester, host: SettingsHost(featureReconcile: three));
      await tester.tap(find.byKey(const Key('feature-preset-notesOnly')));
      await tester.pumpAndSettle();
      expect(
        find.text(AppStrings.featuresRemindersCancelled(3)),
        findsOneWidget,
      );
    });

    testWidgets('no reminders cancelled, no snackbar; a switch that is not '
        'Todo or Calendar never asks', (tester) async {
      var asked = 0;
      await pump(
        tester,
        host: SettingsHost(
          featureReconcile: () async {
            asked++;
            return ReminderCancellation.none;
          },
        ),
      );
      await flip(tester, LibraryFeature.calendar);
      expect(asked, 1);
      expect(find.byType(SnackBar), findsNothing);

      await flip(tester, LibraryFeature.capture);
      await flip(tester, LibraryFeature.calendar);
      expect(asked, 1);
    });

    testWidgets('one reminder is said in the singular', (tester) async {
      await pump(
        tester,
        host: SettingsHost(
          featureReconcile: () async => const ReminderCancellation(todo: 1),
        ),
      );
      await flip(tester, LibraryFeature.todo);
      expect(
        find.text(AppStrings.featuresRemindersCancelled(1)),
        findsOneWidget,
      );
      expect(
        AppStrings.featuresRemindersCancelled(1),
        isNot(AppStrings.featuresRemindersCancelled(2)),
      );
    });
  });

  group('the introduction', () {
    testWidgets('opening it writes nothing; Done leaves and records it', (
      tester,
    ) async {
      await pump(
        tester,
        host: const SettingsHost(introduction: FeaturesIntroduction.existing),
      );
      expect(find.text(AppStrings.featuresIntroTitle), findsOneWidget);
      expect(find.text(AppStrings.featuresIntroBody), findsOneWidget);
      expect(controller.featuresReviewed, isFalse);
      expect(controller.features.value, const Features());

      await tester.tap(find.byKey(const Key('features-introduction-done')));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsFeaturesScreen), findsNothing);
      expect(controller.featuresReviewed, isTrue);
    });

    testWidgets('back records it', (tester) async {
      await pump(
        tester,
        host: const SettingsHost(introduction: FeaturesIntroduction.existing),
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(controller.featuresReviewed, isTrue);
    });

    testWidgets('a screen still open has recorded nothing, so a kill shows '
        'the introduction again', (tester) async {
      controller.pendingIntroduction = FeaturesIntroduction.existing;
      await pump(
        tester,
        host: const SettingsHost(introduction: FeaturesIntroduction.existing),
      );
      await flip(tester, LibraryFeature.capture);
      await tester.pump(const Duration(seconds: 5));
      expect(controller.featuresReviewed, isFalse);
      expect(
        await controller.featuresIntroduction,
        FeaturesIntroduction.existing,
      );
    });

    testWidgets('without an introduction, leaving records nothing', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byKey(const Key('features-introduction-done')), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(controller.featuresReviewed, isFalse);
    });

    testWidgets('a library being created asks what it is for: the presets '
        'are large cards, Everything preselected, and a pick applies live', (
      tester,
    ) async {
      await pump(
        tester,
        host: const SettingsHost(introduction: FeaturesIntroduction.created),
      );
      expect(find.text(AppStrings.featuresCreatedTitle), findsOneWidget);
      expect(find.text(AppStrings.featuresCreatedBody), findsOneWidget);
      // The cards replace the chip row.
      expect(find.byKey(const Key('feature-preset-custom')), findsNothing);
      expect(find.byKey(const Key('feature-preset-everything')), findsNothing);
      for (final preset in FeaturePreset.values) {
        expect(
          find.byKey(Key('feature-preset-card-${preset.name}')),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(
          of: find.byKey(const Key('feature-preset-card-everything')),
          matching: find.byIcon(Icons.radio_button_checked),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('feature-preset-card-notesOnly')));
      await tester.pumpAndSettle();
      expect(
        controller.features.value,
        const Features().withPreset(FeaturePreset.notesOnly),
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('feature-preset-card-notesOnly')),
          matching: find.byIcon(Icons.radio_button_checked),
        ),
        findsOneWidget,
      );
      // The switches below follow it.
      await tester.ensureVisible(switchOf(LibraryFeature.todo));
      expect(
        tester.widget<Switch>(switchOf(LibraryFeature.todo)).value,
        isFalse,
      );
      expect(controller.featuresReviewed, isFalse);

      await tester.tap(find.byKey(const Key('features-introduction-done')));
      await tester.pumpAndSettle();
      expect(controller.featuresReviewed, isTrue);
    });

    testWidgets('Show this introduction again shows the card and changes '
        'nothing', (tester) async {
      controller.features.value = off([LibraryFeature.journal]);
      await pump(tester);
      expect(
        find.byKey(const Key('features-introduction-existing')),
        findsNothing,
      );
      final before = controller.features.value;

      await tester.scrollUntilVisible(
        find.text(AppStrings.featuresShowIntroAction),
        200,
        scrollable: find.descendant(
          of: find.byKey(const Key('features-list')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.featuresShowIntroAction));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('features-introduction-existing')),
        findsOneWidget,
      );
      expect(controller.features.value, before);
      expect(controller.featuresReviewed, isFalse);

      // Leaving a screen that was opened for its own sake records nothing,
      // even after the card was asked for.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(controller.featuresReviewed, isFalse);
    });
  });

  group('in the settings', () {
    testWidgets('the area is always listed and its rows are found by search', (
      tester,
    ) async {
      expect(featureOfArea(SettingsAreaId.features), isNull);
      expect(
        areaShown(SettingsAreaId.features, off(LibraryFeature.values)),
        isTrue,
      );

      tester.view.physicalSize = const Size(900, 2800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      controller.features.value = off(LibraryFeature.values);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SettingsBody(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settings-area-features')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('settings-search-field')),
        featureName(LibraryFeature.search),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(
        find.byKey(
          Key('settings-search-feature-row-${LibraryFeature.search.id}'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('featuresTarget opens the Features area', (tester) async {
      expect(featuresTarget.area, SettingsAreaId.features);
      tester.view.physicalSize = const Size(900, 2800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsBody(controller: controller, target: featuresTarget),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SettingsFeaturesScreen), findsOneWidget);
      expect(controller.featuresReviewed, isFalse);
    });
  });

  // "Gone from every place it showed" was not true of the settings: only a
  // feature's own area went, and the folders, the books' look and the .ics
  // rows stayed.
  group('the rows of a feature that is off', () {
    final convert = SettingsConvert(
      shownNote: () => null,
      convertNote: (_) async {},
      convertLibrary: (_) async {},
      pickAndConvert: (_, {required page}) async {},
    );

    /// Every row that is a feature's own within an area it is not the whole of.
    final rows = <(SettingsAreaId, Key, String, LibraryFeature)>[
      (
        SettingsAreaId.appearance,
        SettingsKeys.epubLook,
        AppStrings.epubLookTitle,
        LibraryFeature.readers,
      ),
      (
        SettingsAreaId.appearance,
        SettingsKeys.epubStatusClock,
        AppStrings.epubStatusClockTitle,
        LibraryFeature.readers,
      ),
      (
        SettingsAreaId.appearance,
        SettingsKeys.epubStatusBattery,
        AppStrings.epubStatusBatteryTitle,
        LibraryFeature.readers,
      ),
      (
        SettingsAreaId.appearance,
        SettingsKeys.comicLook,
        AppStrings.comicLookTitle,
        LibraryFeature.readers,
      ),
      (
        SettingsAreaId.editor,
        SettingsKeys.convertHtmlOnPaste,
        AppStrings.convertHtmlOnPasteTitle,
        LibraryFeature.capture,
      ),
      (
        SettingsAreaId.dictionaries,
        SettingsKeys.dictionaryPdfLanguage,
        AppStrings.dictionaryPdfLanguageTitle,
        LibraryFeature.readers,
      ),
      (
        SettingsAreaId.folders,
        SettingsKeys.listFolder,
        AppStrings.listFolderTitle,
        LibraryFeature.kindList,
      ),
      (
        SettingsAreaId.folders,
        SettingsKeys.templateFolder,
        AppStrings.templateFolderTitle,
        LibraryFeature.templates,
      ),
      (
        SettingsAreaId.folders,
        SettingsKeys.templateHelp,
        AppStrings.templateHelpTitle,
        LibraryFeature.templates,
      ),
      (
        SettingsAreaId.folders,
        SettingsKeys.annotationsFolder,
        AppStrings.annotationsFolderTitle,
        LibraryFeature.annotations,
      ),
      (
        SettingsAreaId.folders,
        SettingsKeys.captureFolder,
        AppStrings.captureFolderTitle,
        LibraryFeature.capture,
      ),
      (
        SettingsAreaId.folders,
        SettingsKeys.quickNote,
        AppStrings.quickNoteTitle,
        LibraryFeature.quickNote,
      ),
      (
        SettingsAreaId.journal,
        SettingsKeys.journalFolder,
        AppStrings.journalFolderTitle,
        LibraryFeature.journal,
      ),
      (
        SettingsAreaId.journal,
        SettingsKeys.journalEntryName,
        AppStrings.journalEntryNameTitle,
        LibraryFeature.journal,
      ),
      (
        SettingsAreaId.journal,
        SettingsKeys.journalDayStart,
        AppStrings.journalDayStartTitle,
        LibraryFeature.journal,
      ),
      (
        SettingsAreaId.journal,
        SettingsKeys.journalCalendarNewTab,
        AppStrings.journalCalendarNewTabTitle,
        LibraryFeature.journal,
      ),
      (
        SettingsAreaId.journal,
        SettingsKeys.journalTemplate,
        AppStrings.journalTemplateTitle,
        LibraryFeature.templates,
      ),
      (
        SettingsAreaId.journal,
        SettingsKeys.journalEventTimes,
        AppStrings.journalEventTimesTitle,
        LibraryFeature.calendar,
      ),
      (
        SettingsAreaId.journal,
        SettingsKeys.icsImport,
        AppStrings.icsImportTitle,
        LibraryFeature.calendar,
      ),
      (
        SettingsAreaId.journal,
        SettingsKeys.icsExport,
        AppStrings.icsExportTitle,
        LibraryFeature.calendar,
      ),
      (
        SettingsAreaId.searchIndex,
        SettingsKeys.searchBooks,
        AppStrings.searchBooksTitle,
        LibraryFeature.search,
      ),
    ];

    /// Pumps [area]'s page.
    Future<void> pumpPage(WidgetTester tester, SettingsAreaId area) async {
      tester.view.physicalSize = const Size(900, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final dictionaries = idleDictionaryInstallation();
      addTearDown(dictionaries.dispose);
      final host = SettingsHost(convert: convert);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dictionaryInstallationProvider.overrideWithValue(dictionaries),
          ],
          child: MaterialApp(
            home: settingsAreas(
              controller: controller,
              spellCheck: null,
              transcription: null,
              keyboardAttached: true,
              host: host,
            ).firstWhere((a) => a.id == area).build(null),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    for (final area in {for (final (area, _, _, _) in rows) area}) {
      testWidgets('leave ${area.name} as the switch is '
          'flipped, and come back', (tester) async {
        await pumpPage(tester, area);
        for (final (_, _, title, feature) in rows.where((r) => r.$1 == area)) {
          expect(find.text(title), findsOne);
          controller.features.value = off([feature]);
          await tester.pumpAndSettle();
          expect(find.text(title), findsNothing, reason: title);
          controller.features.value = const Features();
          await tester.pumpAndSettle();
          expect(find.text(title), findsOne, reason: title);
        }
      });
    }

    test('are not found by the search', () {
      final areas = settingsAreas(
        controller: controller,
        spellCheck: null,
        transcription: null,
        keyboardAttached: true,
      );
      Set<Key> found() => {
        for (final entry in settingsSearchEntries(
          controller: controller,
          areas: areas,
          libraryName: 'Notes',
          convert: convert,
        ))
          entry.rowKey,
      };
      for (final (_, key, title, feature) in rows) {
        controller.features.value = const Features();
        expect(found(), contains(key), reason: title);
        controller.features.value = off([feature]);
        expect(found(), isNot(contains(key)), reason: title);
      }
    });

    testWidgets('are the only ones to go: with everything off the core rows '
        'stay', (tester) async {
      controller.features.value = off(LibraryFeature.values);
      await pumpPage(tester, SettingsAreaId.folders);
      expect(find.text(AppStrings.attachmentsFolderTitle), findsOne);
      expect(find.text(AppStrings.exportOpensInTitle), findsOne);
      expect(find.text(AppStrings.libraryPathTitle), findsOne);

      await pumpPage(tester, SettingsAreaId.appearance);
      expect(find.text(AppStrings.weekStartTitle), findsOne);

      await pumpPage(tester, SettingsAreaId.searchIndex);
      expect(find.text(AppStrings.rebuildIndexTitle), findsOne);

      await pumpPage(tester, SettingsAreaId.transfer);
      expect(find.text(AppStrings.importFolderSettingsTitle), findsOne);
      // Its command is core too: a conversion asks nothing of the readers.
      expect(find.text(AppStrings.convertBookCommand), findsOne);
    });

    // The month the journal is read by is the journal's own: only the events
    // under its days are the calendar's.
    testWidgets("the journal's calendar keeps its row with the calendar's "
        'events off', (tester) async {
      controller.features.value = off([LibraryFeature.calendar]);
      await pumpPage(tester, SettingsAreaId.journal);
      expect(find.text(AppStrings.journalCalendarNewTabTitle), findsOne);
      expect(find.text(AppStrings.journalEventTimesTitle), findsNothing);
    });
  });
}
