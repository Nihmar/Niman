// The settings search as an index of the settings: every row a page draws is
// found, a row whose feature is off is not, and what is found opens where the
// row is.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/dictionary/dictionary_providers.dart';
import 'package:niman/src/ocr/ocr_installation.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/spellcheck/spell_checker.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/transcription/transcription_models.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/close_to_tray.dart';
import 'package:niman/src/ui/comic_labels.dart';
import 'package:niman/src/ui/features/settings_features.dart';
import 'package:niman/src/ui/keyboard_shortcuts.dart';
import 'package:niman/src/ui/settings.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_commands.dart';
import 'package:niman/src/ui/settings_convert.dart';
import 'package:niman/src/ui/settings_help.dart';
import 'package:niman/src/ui/settings_host.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_search.dart';
import 'package:niman/src/ui/settings_themes.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_sync_service.dart';
import '../fakes/idle_dictionary_installation.dart';

/// An engine that is there, so spelling is offered.
final class _ReadyChecker implements SpellChecker {
  const new();

  @override
  bool get available => true;

  @override
  bool isCorrect(String word) => true;

  @override
  List<String> suggest(String word) => const <String>[];

  @override
  void dispose() {}
}

void main() {
  late FakeLibrarySession controller;
  late FakeSyncService sync;
  late EditorSpellCheck spell;
  late TranscriptionModels transcription;
  late OcrInstallation ocr;

  setUp(() async {
    PackageInfo.setMockInitialValues(
      appName: 'Niman',
      packageName: 'dev.niman.niman',
      version: '1.2.3',
      buildNumber: '1',
      buildSignature: '',
    );
    controller = FakeLibrarySession();
    // A server with a certificate trusted for it: every row the sync page has.
    sync = FakeSyncService()
      ..status = SyncStatus(
        destination: FakeSyncService.destination(trustedFingerprint: 'AA:BB'),
      );
    controller.syncService = sync;
    await controller.open('/fake/library', create: true);
    spell = EditorSpellCheck(createChecker: (_) => const _ReadyChecker());
    final nowhere = p.join(Directory.systemTemp.path, 'niman_settings_search');
    transcription = TranscriptionModels(directory: () async => nowhere);
    ocr = OcrInstallation(
      directory: () async => nowhere,
      build: null,
      findInstalled: () async => null,
      probe: (_) async => null,
    );
    addTearDown(spell.dispose);
    addTearDown(transcription.dispose);
    addTearDown(ocr.dispose);
  });

  List<SettingsArea> areas({bool keyboard = true}) => settingsAreas(
    controller: controller,
    spellCheck: spell,
    transcription: transcription,
    ocr: ocr,
    keyboardAttached: keyboard,
  );

  List<SettingsSearchEntry> entries({bool keyboard = true}) =>
      settingsSearchEntries(
        controller: controller,
        areas: areas(keyboard: keyboard),
        spellCheck: spell,
        transcription: transcription,
        ocr: ocr,
        libraryName: 'library',
        keyboardAttached: keyboard,
      );

  /// Pumps [child] with what the areas read around it, on [size].
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(900, 9000),
    double scale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dictionaries = idleDictionaryInstallation();
    addTearDown(dictionaries.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dictionaryInstallationProvider.overrideWithValue(dictionaries),
        ],
        child: MaterialApp(
          // Its own navigator: a page the one before opened is not over it.
          key: UniqueKey(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // What a page draws and the search leaves out, and why.
  final notSearched = {
    // A maintainer's instrument, not a setting.
    const Key('text-input-probe'),
    // The buttons of the card "Check for updates" is found as.
    const Key('settings-update-download'),
    const Key('settings-update-check'),
    // Brings back the note at the top of the page it is on, once closed.
    const Key('features-show-introduction'),
  };

  /// The rows on screen that no entry of [found] points at: a row stands for
  /// itself, or for the row with a key it is drawn in.
  List<String> unfound(WidgetTester tester, List<SettingsSearchEntry> found) {
    final keys = {for (final entry in found) entry.rowKey, ...notSearched};
    final titles = {for (final entry in found) entry.title};
    // A command named like a setting is found as the setting.
    final commands = {
      for (final command in AppCommand.values)
        if (titles.contains(appCommandLabel(command))) ...[
          shortcutRowKey(command),
          commandRowKey(command),
        ],
    };
    final rows = find.byWidgetPredicate(
      (widget) => widget is HighlightRow || widget is SettingsRowFrame,
    );
    return [
      for (final element in rows.evaluate())
        if (!_keysAbove(element).any({...keys, ...commands}.contains))
          '${element.widget} ${_textIn(element)}',
    ];
  }

  testWidgets('every row the pages draw is found by the search', (
    tester,
  ) async {
    for (final keyboard in [true, false]) {
      final found = entries(keyboard: keyboard);
      for (final area in areas(keyboard: keyboard)) {
        if (!area.enabled) continue;
        await pump(tester, area.build(null));
        expect(
          unfound(tester, found),
          isEmpty,
          reason: '${area.id} draws rows the settings search cannot find',
        );
      }
    }
    // The Commands page's rows are found there without a keyboard; with one
    // the search goes to the command's keys instead (#207).
    await pump(tester, SettingsCommandsScreen(features: controller.features));
    expect(unfound(tester, entries(keyboard: false)), isEmpty);
    await pump(
      tester,
      Scaffold(
        body: SettingsBody(
          controller: controller,
          spellCheck: spell,
          transcription: transcription,
          ocr: ocr,
        ),
      ),
    );
    expect(unfound(tester, entries()), isEmpty, reason: 'the settings home');
  });

  // The pages were cut and joined again: a row left out of the new ones, or
  // put on two of them, is a setting lost or a setting with two switches.
  testWidgets('every row is on one page, once, and the search opens that one', (
    tester,
  ) async {
    final convert = SettingsConvert(
      shownNote: () => 'Plan.md',
      convertNote: (_) async {},
      convertLibrary: (_) async {},
      pickAndConvert: (_, {required page}) async {},
    );
    final host = SettingsHost(convert: convert);
    final seen = <Key>{};
    final problems = <String>[];
    try {
      // Between the two, every row but the ones of a platform's own machine.
      for (final platform in [TargetPlatform.android, TargetPlatform.windows]) {
        debugDefaultTargetPlatformOverride = platform;
        final pages = settingsAreas(
          controller: controller,
          spellCheck: spell,
          transcription: transcription,
          ocr: ocr,
          keyboardAttached: true,
          host: host,
        );
        final opens = {
          for (final entry in settingsSearchEntries(
            controller: controller,
            areas: pages,
            spellCheck: spell,
            transcription: transcription,
            ocr: ocr,
            convert: convert,
            libraryName: 'library',
          ))
            if (!entry.isArea) entry.rowKey: entry.areaId,
        };
        final drawnOn = <Key, List<SettingsAreaId?>>{};
        for (final page in [...pages, null]) {
          await pump(
            tester,
            page?.build(null) ??
                Scaffold(
                  body: SettingsBody(
                    controller: controller,
                    spellCheck: spell,
                    transcription: transcription,
                    ocr: ocr,
                    host: host,
                  ),
                ),
          );
          for (final key in _everyRow) {
            for (final _ in find.byKey(key).evaluate()) {
              (drawnOn[key] ??= []).add(page?.id);
            }
          }
        }
        for (final MapEntry(:key, value: areas) in drawnOn.entries) {
          seen.add(key);
          if (areas.length != 1) problems.add('$platform: $key on $areas');
          if (!opens.containsKey(key)) {
            problems.add('$platform: $key is not found');
          } else if (opens[key] != areas.first) {
            problems.add('$platform: $key opens ${opens[key]}, is on $areas');
          }
        }
      }
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
    expect(problems, isEmpty);
    expect(_everyRow.difference(seen), {
      // Asked of the machine itself, not of the platform a test wears.
      if (!CloseToTray.offered) SettingsKeys.closeToTray,
    });
  });

  test('a row says which area it is in, or that it is on the home', () {
    final home = {SettingsKeys.switchLibrary, SettingsKeys.closeLibrary};
    expect({
      for (final entry in entries())
        if (entry.areaId == null) entry.rowKey,
    }, home);
  });

  // A page builds only what is near the screen, so a row further down was
  // neither scrolled to nor flashed: the page just opened at its top.
  testWidgets('a result opens its page with the row in view', (tester) async {
    final pages = {for (final area in areas(keyboard: false)) area.id: area};
    // The last row of each page: the ones above it are nearer.
    final last = {
      for (final entry in entries(keyboard: false))
        if (!entry.isArea) entry.areaId: entry,
    };
    final missing = <String>[];
    for (final entry in last.values) {
      await pump(
        tester,
        pages[entry.areaId]?.build(entry.rowKey) ??
            Scaffold(
              body: SettingsBody(
                controller: controller,
                spellCheck: spell,
                transcription: transcription,
                ocr: ocr,
                target: entry.target,
              ),
            ),
        size: const Size(360, 640),
      );
      if (find.byKey(entry.rowKey).hitTestable().evaluate().isEmpty) {
        missing.add('${entry.areaId?.name}: ${entry.title}');
      }
    }
    expect(missing, isEmpty);
  });

  // Commands is a page Help and info opens, not an area: a command found
  // without a keyboard opens it, with the way back to Help and info.
  testWidgets('a command found without a keyboard opens the Commands page at '
      'its row', (tester) async {
    final entry = entries(keyboard: false).firstWhere(
      (entry) => entry.rowKey == commandRowKey(AppCommand.values.last),
    );
    final area = areas(keyboard: false).firstWhere((a) => a.id == entry.areaId);
    await pump(tester, area.build(entry.rowKey), size: const Size(360, 640));
    expect(find.byType(SettingsCommandsScreen), findsOne);
    expect(find.byKey(entry.rowKey).hitTestable(), findsOne);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsHelpScreen), findsOne);
    expect(find.byKey(SettingsKeys.commands), findsOne);
  });

  test('with a feature off, no row of its area is found', () {
    expect(
      entries().map((entry) => entry.areaId),
      contains(SettingsAreaId.transcription),
    );
    controller.features.value = const Features().withSwitch(
      LibraryFeature.transcription,
      on: false,
    );
    expect(
      entries().map((entry) => entry.areaId),
      isNot(contains(SettingsAreaId.transcription)),
    );
    expect(
      entries().map((entry) => entry.rowKey),
      isNot(contains(SettingsKeys.transcriptionLanguage)),
    );
  });

  /// The settings body on [size], the search asked for [query].
  Future<void> search(
    WidgetTester tester,
    String query, {
    Size size = const Size(360, 800),
    double scale = 1,
  }) async {
    await pump(
      tester,
      Scaffold(
        body: SettingsBody(
          controller: controller,
          spellCheck: spell,
          transcription: transcription,
          ocr: ocr,
        ),
      ),
      size: size,
      scale: scale,
    );
    await tester.enterText(
      find.byKey(const Key('settings-search-field')),
      query,
    );
    // The search waits out a typing pause.
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
  }

  Finder result(Key key) =>
      find.byKey(Key('settings-search-${(key as ValueKey<String>).value}'));

  RenderParagraph paragraph(WidgetTester tester, Finder tile, String text) =>
      tester.renderObject(
        find.descendant(
          of: tile,
          matching: find.textContaining(text, findRichText: true),
        ),
      );

  group('a result', () {
    // Beside the title, a long value left it one letter a line.
    for (final width in [320.0, 360.0]) {
      for (final scale in [1.0, 1.6, 2.0]) {
        testWidgets('keeps the title its room beside a long value, '
            '$width wide at $scale', (tester) async {
          final folder = [
            for (var i = 0; i < 12; i++) 'A folder with a long name $i',
          ].join('/');
          await controller.setTemplateFolder(folder: folder);
          await search(
            tester,
            AppStrings.templateFolderTitle,
            size: Size(width, 1600),
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          final tile = result(SettingsKeys.templateFolder);
          final title = paragraph(tester, tile, AppStrings.templateFolderTitle);
          final second = paragraph(tester, tile, 'A folder with');
          // One column: the value is under the title, both as wide as the
          // row is between its icon and its chevron.
          expect(title.constraints.maxWidth, second.constraints.maxWidth);
          expect(
            title.constraints.maxWidth,
            greaterThan(width - 2 * kMinInteractiveDimension - 40),
          );
          expect(
            tester.getTopLeft(find.byWidget(_widgetOf(tester, second))).dy,
            greaterThan(
              tester.getBottomLeft(find.byWidget(_widgetOf(tester, title))).dy -
                  1,
            ),
          );
          final chevron = find.descendant(
            of: tile,
            matching: find.byIcon(Icons.chevron_right),
          );
          expect(tester.getTopRight(chevron).dx, greaterThan(width - 40));
          // The path is cut rather than listed in full.
          expect(second.didExceedMaxLines, isTrue);
        });
      }
    }

    testWidgets('says where it is and what it is set to', (tester) async {
      await search(tester, AppStrings.comicLookTitle);
      expect(
        find.descendant(
          of: result(SettingsKeys.comicLook),
          matching: find.text(
            '${AppStrings.settingsGroupLibrary('library')} › '
            '${AppStrings.settingsSectionAppearance} · '
            '${comicLookSummary(await controller.comicLook)}',
            findRichText: true,
          ),
        ),
        findsOne,
      );
    });

    testWidgets('found by another word says which', (tester) async {
      await search(tester, 'nextcloud');
      expect(
        find.descendant(
          of: result(const Key('settings-area-sync')),
          matching: find.textContaining('· Nextcloud', findRichText: true),
        ),
        findsOne,
      );
    });
  });

  testWidgets('an area is found by its name, and opens its page', (
    tester,
  ) async {
    await search(tester, AppStrings.settingsSectionThemes);
    final area = result(const Key('settings-area-themes'));
    expect(
      tester.getTopLeft(area).dy,
      lessThan(tester.getTopLeft(result(SettingsKeys.brightness)).dy),
      reason: 'the area comes before its rows',
    );
    await tester.tap(area);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsThemesScreen), findsOne);
  });

  test('the shortcuts without a keyboard are found, and say why they do not '
      'open', () {
    final found = matchSettings(
      entries(keyboard: false),
      AppStrings.keyboardShortcutsTitle,
    );
    expect(found.first.areaId, SettingsAreaId.shortcuts);
    expect(found.first.disabledNote, AppStrings.settingsAreaKeyboardDisabled);
  });

  testWidgets('nothing found says so and offers two ways on', (tester) async {
    await search(tester, 'nextclod');
    expect(find.text(AppStrings.settingsSearchNothing), findsOne);
    expect(find.text(AppStrings.settingsSearchResults(0)), findsNothing);
    expect(result(const Key('settings-area-help')), findsOne);
    await tester.tap(result(const Key('settings-area-features')));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsFeaturesScreen), findsOne);
  });

  group('what people type finds the right place', () {
    /// The place a word should lead to: an area, or a row of one.
    void finds(Map<String, Object> places, {required AppLanguage language}) {
      AppLanguages.choice = language;
      addTearDown(AppLanguages.reset);
      final all = entries();
      for (final MapEntry(key: query, value: place) in places.entries) {
        // Among the first five, which is as many as the palette lists.
        final found = matchSettings(all, query).take(5);
        expect(
          [
            for (final entry in found)
              if (entry.isArea) entry.areaId else entry.rowKey,
          ],
          contains(place),
          reason:
              '"$query" in ${language.name}: '
              '${[for (final entry in found) entry.title]}',
        );
      }
    }

    // There is no tray to close into on a Mac.
    final tray = Platform.isMacOS
        ? const <String, Object>{}
        : {'tray': SettingsKeys.closeToTray};
    final same = <String, Object>{
      ...tray,
      'font': SettingsKeys.sourceFont,
      'zoom': SettingsKeys.uiTextScale,
      'webdav': SettingsAreaId.sync,
      'nextcloud': SettingsAreaId.sync,
      'server': SettingsAreaId.sync,
      'backup': SettingsAreaId.sync,
      'password': SettingsAreaId.sync,
      'whisper': SettingsAreaId.transcription,
      'ocr': SettingsAreaId.textRecognition,
      'tesseract': SettingsAreaId.textRecognition,
      'preset': SettingsAreaId.features,
      'frontmatter': SettingsKeys.frontmatterPanel,
      'yaml': SettingsKeys.frontmatterPanel,
      'opds': SettingsAreaId.catalogs,
      'ics': SettingsKeys.icsImport,
      'log': SettingsKeys.debugLogs,
    };

    test('in Italian', () {
      finds({
        ...same,
        'scuro': SettingsAreaId.themes,
        'tema scuro': SettingsAreaId.themes,
        'notte': SettingsAreaId.themes,
        'colori': SettingsAreaId.themes,
        'testo grande': SettingsKeys.uiTextScale,
        'ortografia': SettingsKeys.spellCheck,
        'correttore': SettingsKeys.spellCheck,
        'tastiera': SettingsAreaId.shortcuts,
        'scorciatoie': SettingsAreaId.shortcuts,
        'percorso': SettingsAreaId.folders,
        'lunedì': SettingsKeys.weekStart,
        'lunedi': SettingsKeys.weekStart,
        'LUNEDÌ': SettingsKeys.weekStart,
        'orologio': SettingsKeys.epubStatusClock,
        'solo note': SettingsAreaId.features,
        'versione': SettingsKeys.appVersion,
        'informazioni': SettingsAreaId.help,
        'proprietà': SettingsKeys.frontmatterPanel,
        'proprieta': SettingsKeys.frontmatterPanel,
        'elimina definitivamente': SettingsKeys.openTrash,
      }, language: AppLanguage.italian);
    });

    test('in English', () {
      finds({
        ...same,
        'dark': SettingsAreaId.themes,
        'dark theme': SettingsAreaId.themes,
        'night': SettingsAreaId.themes,
        'colors': SettingsAreaId.themes,
        'large text': SettingsKeys.uiTextScale,
        'spelling': SettingsKeys.spellCheck,
        'spell check': SettingsKeys.spellCheck,
        'keyboard': SettingsAreaId.shortcuts,
        'shortcuts': SettingsAreaId.shortcuts,
        'path': SettingsAreaId.folders,
        'monday': SettingsKeys.weekStart,
        'clock': SettingsKeys.epubStatusClock,
        'notes only': SettingsAreaId.features,
        'version': SettingsKeys.appVersion,
        'about': SettingsAreaId.help,
        'properties': SettingsKeys.frontmatterPanel,
        'delete permanently': SettingsKeys.openTrash,
      }, language: AppLanguage.english);
    });

    // A list that is empty, or that a stray mark runs together, would fail
    // in silence in a language nobody here reads.
    test('and so does every phrase listed for a place, in every language', () {
      addTearDown(AppLanguages.reset);
      for (final language in AppLanguages.supported) {
        AppLanguages.choice = language;
        final all = entries();
        for (final entry in all) {
          for (final phrase in entry.keywords.split(',')) {
            if (phrase.trim().isEmpty) continue;
            expect(
              matchSettings(all, phrase),
              contains(entry),
              reason: '"$phrase" in ${language.name}',
            );
          }
        }
      }
    });

    test('"log" is not found inside "cronologia"', () {
      AppLanguages.choice = AppLanguage.italian;
      addTearDown(AppLanguages.reset);
      expect(
        matchSettings(entries(), 'log').map((entry) => entry.areaId),
        isNot(
          anyOf(
            contains(SettingsAreaId.trashHistory),
            contains(SettingsAreaId.catalogs),
          ),
        ),
      );
    });
  });
}

/// The widget that [paragraph] draws the text of.
Widget _widgetOf(WidgetTester tester, RenderParagraph paragraph) =>
    tester.allWidgets.whereType<RichText>().firstWhere(
      (w) => identical(tester.renderObject(find.byWidget(w)), paragraph),
    );

/// The keys of the widget at [element] and of those it is drawn in.
Iterable<Key> _keysAbove(Element element) sync* {
  if (element.widget.key case final key?) yield key;
  final above = <Key>[];
  element.visitAncestorElements((ancestor) {
    if (ancestor.widget.key case final key?) above.add(key);
    return true;
  });
  yield* above;
}

/// The first text under [element], to say which row a failure is about.
String _textIn(Element element) {
  String? text;
  void visit(Element child) {
    if (text != null) return;
    if (child.widget case Text(:final data?)) {
      text = data;
      return;
    }
    child.visitChildren(visit);
  }

  element.visitChildren(visit);
  return text ?? '';
}

/// Every row of the settings, wherever it was and wherever it goes.
final _everyRow = <Key>{
  SettingsKeys.language,
  SettingsKeys.weekStart,
  SettingsKeys.uiTextScale,
  SettingsKeys.closeToTray,
  SettingsKeys.keepOpen,
  SettingsKeys.treeBoxes,
  SettingsKeys.holidays,
  SettingsKeys.holidayMotion,
  SettingsKeys.holidayDays,
  SettingsKeys.epubLook,
  SettingsKeys.epubStatusClock,
  SettingsKeys.epubStatusBattery,
  SettingsKeys.comicLook,
  SettingsKeys.pdfPaper,
  SettingsKeys.exportNote,
  SettingsKeys.exportLibrary,
  SettingsKeys.catalogs,
  SettingsKeys.booksFolder,
  SettingsKeys.brightness,
  SettingsKeys.theme,
  SettingsKeys.toolbar,
  SettingsKeys.editorSource,
  SettingsKeys.editorWysiwyg,
  SettingsKeys.lineNumbers,
  SettingsKeys.readableLineLength,
  SettingsKeys.noteColumnWidth,
  SettingsKeys.typewriter,
  SettingsKeys.cascadeChecklist,
  SettingsKeys.linkPreview,
  SettingsKeys.frontmatterPanel,
  SettingsKeys.convertHtmlOnPaste,
  SettingsKeys.smartTypography,
  SettingsKeys.linkType,
  SettingsKeys.linkUpdate,
  SettingsKeys.newItemLocation,
  SettingsKeys.noteTextScale,
  SettingsKeys.sourceFont,
  SettingsKeys.indentWidth,
  SettingsKeys.tidyOnClose,
  SettingsKeys.lintRules,
  SettingsKeys.keyboardOnOpen,
  SettingsKeys.spellCheck,
  SettingsKeys.spellDictionary,
  SettingsKeys.quickNote,
  SettingsKeys.listFolder,
  SettingsKeys.templateFolder,
  SettingsKeys.templateHelp,
  SettingsKeys.attachmentsFolder,
  SettingsKeys.annotationsFolder,
  SettingsKeys.captureFolder,
  SettingsKeys.exportFolder,
  SettingsKeys.libraryPath,
  SettingsKeys.journalFolder,
  SettingsKeys.journalEntryName,
  SettingsKeys.journalTemplate,
  SettingsKeys.journalDayStart,
  SettingsKeys.journalCalendarNewTab,
  SettingsKeys.journalEventTimes,
  SettingsKeys.newCardsPerDay,
  SettingsKeys.suspendLeeches,
  SettingsKeys.resetAllReviews,
  for (final kind in ActivityKind.values) SettingsKeys.recorded(kind),
  SettingsKeys.goalBooks,
  SettingsKeys.goalMinutes,
  SettingsKeys.navigationScope,
  SettingsKeys.navigationStart,
  SettingsKeys.navigationPhoneBar,
  SettingsKeys.searchBooks,
  SettingsKeys.trash,
  SettingsKeys.openTrash,
  SettingsKeys.trashAutoEmpty,
  SettingsKeys.historyVersions,
  SettingsKeys.historyInterval,
  SettingsKeys.autoUpdate,
  SettingsKeys.checkUpdates,
  SettingsKeys.releasePage,
  SettingsKeys.commands,
  SettingsKeys.debugLogs,
  SettingsKeys.exportLog,
  SettingsKeys.appVersion,
  SettingsKeys.changelog,
  SettingsKeys.welcomeDeck,
  SettingsKeys.welcomeTour,
  SettingsKeys.cheatsheet,
  SettingsKeys.syncAuto,
  SettingsKeys.syncInterval,
  SettingsKeys.syncWifiOnly,
  SettingsKeys.syncServer,
  SettingsKeys.syncRetest,
  SettingsKeys.syncForgetCertificate,
  SettingsKeys.syncDisconnect,
  SettingsKeys.reminderShowTokens,
  SettingsKeys.transcriptionModel,
  SettingsKeys.transcriptionLanguage,
  SettingsKeys.ocrQuality,
  SettingsKeys.ocrLanguage,
  SettingsKeys.ocrAlso,
  SettingsKeys.dictionaryDownload,
  SettingsKeys.dictionaryPdfLanguage,
  SettingsKeys.reindex,
  SettingsKeys.rebuildIndex,
  SettingsKeys.notionImport,
  SettingsKeys.icsImport,
  SettingsKeys.icsExport,
  SettingsKeys.importFolder,
  SettingsKeys.epubConvert,
  SettingsKeys.htmlConvert,
  SettingsKeys.switchLibrary,
  SettingsKeys.closeLibrary,
  for (final feature in LibraryFeature.values) SettingsKeys.featureRow(feature),
};
