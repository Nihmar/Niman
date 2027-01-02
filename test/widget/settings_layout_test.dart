// 2026-09-08 user feedback: the settings screen read as one wall. It is
// now grouped under headings, and every setting with more than two
// choices is a row showing its current value, changed in a dialog.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/dictionary/dictionary_providers.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/library/new_item_folder.dart';
import 'package:niman/src/lint/lint_rule.dart';
import 'package:niman/src/ui/close_to_tray.dart';
import 'package:niman/src/ui/keyboard_presence.dart';
import 'package:niman/src/ui/keyboard_shortcuts.dart';
import 'package:niman/src/ui/settings.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_area_rows.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_group_heading.dart';
import 'package:niman/src/ui/settings_help.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_search.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/idle_dictionary_installation.dart';

void main() {
  late FakeLibrarySession controller;

  setUp(() async {
    PackageInfo.setMockInitialValues(
      appName: 'Niman',
      packageName: 'dev.niman.niman',
      version: '1.2.3',
      buildNumber: '1',
      buildSignature: '',
    );
    controller = FakeLibrarySession();
    await controller.open('/fake/library', create: true);
  });

  /// Pumps the settings body on a surface tall enough to hold the list.
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dictionaries = idleDictionaryInstallation();
    addTearDown(dictionaries.dispose);
    await tester.pumpWidget(
      // The Dictionaries area reads its installation from the providers.
      ProviderScope(
        overrides: [
          dictionaryInstallationProvider.overrideWithValue(dictionaries),
        ],
        child: MaterialApp(
          home: Scaffold(body: SettingsBody(controller: controller)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Opens [area]'s screen from the settings home (issue #104): the
  /// rows the tests drive live in the pushed area screen.
  Future<void> openArea(WidgetTester tester, Key area) async {
    await tester.tap(find.byKey(area));
    await tester.pumpAndSettle();
  }

  /// The switch inside the [HighlightRow] wrapper (issue #104): the
  /// row's key sits on the wrapper, so the switch is a descendant of it.
  Switch switchOf(WidgetTester tester, Finder row) => tester.widget<Switch>(
    find.descendant(of: row, matching: find.byType(Switch)),
  );

  testWidgets('the areas wear outline icons', (tester) async {
    await pump(tester);
    // A filled icon says a state is on.
    expect(find.byIcon(Icons.help), findsNothing);
    expect(find.byIcon(Icons.help_outline), findsOne);
  });

  testWidgets('the home groups the settings under its areas', (tester) async {
    await pump(tester);
    for (final heading in [
      AppStrings.settingsAreaGeneral,
      AppStrings.settingsSectionAppearance,
      AppStrings.settingsSectionEditor,
      AppStrings.settingsAreaFolders,
      AppStrings.settingsAreaTrashHistory,
      AppStrings.settingsAreaJournal,
      AppStrings.settingsAreaHelp,
      AppStrings.settingsAreaIndex,
      AppStrings.settingsAreaTransfer,
    ]) {
      expect(find.text(heading), findsOne, reason: heading);
    }
    // The About section is gone: its rows sit in Help and info.
    expect(find.text('About'), findsNothing);
  });

  testWidgets('the list is what the app is for every library, then what is '
      "this one's", (tester) async {
    await pump(tester);
    // The rows of the list itself, by their place in it.
    List<String> under(SettingsGroup group) => [
      for (final area in settingsAreas(
        controller: controller,
        spellCheck: null,
        transcription: null,
        keyboardAttached: true,
      ))
        if (area.group == group) area.id.name,
    ];
    expect(under(SettingsGroup.app), [
      'general',
      'themes',
      'shortcuts',
      'dictionaries',
      'help',
    ]);
    expect(under(SettingsGroup.library), [
      'features',
      'appearance',
      'editor',
      'folders',
      'navigation',
      'journal',
      'study',
      'statistics',
      'catalogs',
      'trashHistory',
      'searchIndex',
      'transfer',
    ]);

    // Two headings in one style, each with what its settings apply to on the
    // line of its name.
    final headings = tester
        .widgetList<SettingsGroupHeading>(find.byType(SettingsGroupHeading))
        .toList();
    expect(
      [for (final heading in headings) heading.hint],
      [AppStrings.settingsGroupAppHint, AppStrings.settingsGroupLibraryHint],
    );
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    final library = find.byType(SettingsGroupHeading).last;
    final help = find.text(AppStrings.settingsAreaHelp);
    expect(top(library), greaterThan(top(help)));
    expect(top(library), lessThan(top(find.text(AppStrings.featuresTitle))));
  });

  testWidgets('Look and reading says which rows stay on this device, under '
      "the library's name", (tester) async {
    await pump(tester);
    await openArea(tester, const Key('settings-area-appearance'));
    // Of this library, all of them: its name is under the title.
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text(AppStrings.settingsGroupLibrary('library')),
      ),
      findsOne,
    );
    final scopes = {
      for (final section in tester.widgetList<SettingsSection>(
        find.byType(SettingsSection),
      ))
        section.title: section.scope,
    };
    expect(scopes, {
      AppStrings.themeEditorChrome: SettingsScope.device,
      AppStrings.holidaysTitle: SettingsScope.device,
      AppStrings.settingsSectionCalendars: SettingsScope.library,
      AppStrings.tabShelf: SettingsScope.device,
      AppStrings.shelfComics: SettingsScope.device,
    });
    // As the values are kept: a caption that says otherwise is a lie.
    expect(LibraryConfig.deviceKeys, contains('uiTextScale'));
    expect(LibraryConfig.deviceKeys, contains('treeBoxes'));
    expect(LibraryConfig.deviceKeys, isNot(contains('weekStart')));
    expect(LibraryConfig.deviceKeys, containsAll(EpubLook.keys));
    expect(LibraryConfig.deviceKeys, containsAll(ComicLook.keys));
  });

  testWidgets('General holds the language, the tray and the updates', (
    tester,
  ) async {
    await pump(tester);
    // What the app is for every library, out of the look of this one.
    await openArea(tester, const Key('settings-area-appearance'));
    expect(find.byKey(SettingsKeys.language), findsNothing);
    expect(find.byKey(SettingsKeys.closeToTray), findsNothing);
    await tester.tap(find.backButton());
    await tester.pumpAndSettle();
    await openArea(tester, const Key('settings-area-general'));
    expect(find.byKey(SettingsKeys.language), findsOne);
    expect(
      find.byKey(SettingsKeys.closeToTray),
      CloseToTray.offered ? findsOne : findsNothing,
    );
    expect(find.text(AppStrings.settingsSectionUpdates), findsOne);
    expect(find.text('${AppStrings.versionTitle} 1.2.3'), findsOne);
  });

  testWidgets('Android can keep Niman open, and no other platform says so', (
    tester,
  ) async {
    await pump(tester);
    await openArea(tester, const Key('settings-area-general'));
    final row = find.descendant(
      of: find.byKey(SettingsKeys.keepOpen),
      matching: find.byType(Switch),
    );
    if (defaultTargetPlatform != TargetPlatform.android) {
      expect(row, findsNothing);
      return;
    }
    expect(tester.widget<Switch>(row).value, isFalse, reason: 'as shipped');
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(row).value, isTrue);
    expect(controller.keepOpenValue, isTrue);
  }, variant: TargetPlatformVariant.all());

  testWidgets('no setting is a SegmentedButton any more', (tester) async {
    // The inline segmented blocks are what made the screen a wall: each
    // cost three lines where a switch cost one. The home has no setting
    // rows at all (issue #104): the areas hold the switches and the
    // dialogs.
    await pump(tester);
    expect(find.byType(SegmentedButton<int>), findsNothing);
    expect(find.byType(SegmentedButton<LinkType>), findsNothing);
  });

  testWidgets('a choice row reads its current value', (tester) async {
    await pump(tester);
    await openArea(tester, const Key('settings-area-editor'));
    final row = find.byKey(const Key('indent-width'));
    expect(
      find.descendant(
        of: row,
        matching: find.text(AppStrings.indentWidthValue(2)),
      ),
      findsOne,
    );
  });

  testWidgets('tapping a choice row opens the dialog and applies it', (
    tester,
  ) async {
    await pump(tester);
    await openArea(tester, const Key('settings-area-editor'));
    await tester.tap(find.byKey(const Key('indent-width')));
    await tester.pumpAndSettle();

    // The explanation is under the row's label (#172) and in the dialog,
    // where the choice is made.
    expect(find.text(AppStrings.indentWidthSubtitle), findsNWidgets(2));
    await tester.tap(find.byKey(const Key('settings-choice-6')));
    await tester.pumpAndSettle();

    expect(await controller.indentWidth, 6);
    expect(
      find.descendant(
        of: find.byKey(const Key('indent-width')),
        matching: find.text(AppStrings.indentWidthValue(6)),
      ),
      findsOne,
    );
  });

  // Issue #79: the row is there, it starts at never, and it is what
  // turns the automatic empty on — nothing else does.
  testWidgets('the trash empties itself only once the row asks it to', (
    tester,
  ) async {
    await pump(tester);
    await openArea(tester, const Key('settings-area-trash-history'));
    final row = find.byKey(const Key('trash-auto-empty-setting'));
    await tester.pumpAndSettle();
    expect(await controller.trashAutoEmptyDays, trashAutoEmptyOff);
    expect(
      find.descendant(
        of: row,
        matching: find.text(AppStrings.trashAutoEmptyValue(trashAutoEmptyOff)),
      ),
      findsOne,
    );

    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-choice-30')));
    await tester.pumpAndSettle();

    expect(await controller.trashAutoEmptyDays, 30);
    expect(
      find.descendant(
        of: row,
        matching: find.text(AppStrings.trashAutoEmptyValue(30)),
      ),
      findsOne,
    );
  });

  // User, 2026-09-17: the quick note was set from its own tab and the
  // settings row went on showing the old one. This body is mounted once
  // and kept alive, so it has to re-read when the session says a setting
  // moved.
  testWidgets('a setting changed elsewhere reaches the row', (tester) async {
    await pump(tester);
    await openArea(tester, const Key('settings-area-folders'));
    final row = find.byKey(const Key('quick-note-setting'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: row, matching: find.text(AppStrings.quickNoteUnset)),
      findsOne,
    );

    // What the quick-note tab and the tree row menu do: write it, then
    // say so.
    await controller.setQuickNotePath(path: 'Notes/Quick.md');
    controller.notify();
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: row, matching: find.text('Notes/Quick.md')),
      findsOne,
    );
  });

  testWidgets('cancelling a choice changes nothing', (tester) async {
    await pump(tester);
    await openArea(tester, const Key('settings-area-editor'));
    await tester.tap(find.byKey(const Key('link-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.actionCancel));
    await tester.pumpAndSettle();

    expect(await controller.linkType, LinkType.wikilink);
  });

  testWidgets('where new notes go is the first row of Folders and paths, and '
      'reads and applies its value', (tester) async {
    await pump(tester);
    await openArea(tester, const Key('settings-area-folders'));
    expect(
      tester.widget(find.byType(HighlightRow).first).key,
      SettingsKeys.newItemLocation,
    );
    final row = find.byKey(const Key('new-item-location'));
    expect(
      find.descendant(
        of: row,
        matching: find.text(AppStrings.newItemLocationOpenNote),
      ),
      findsOne,
    );

    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.newItemLocationRoot));
    await tester.pumpAndSettle();

    expect(await controller.newItemLocation, NewItemLocation.libraryRoot);
    expect(
      find.descendant(
        of: row,
        matching: find.text(AppStrings.newItemLocationRoot),
      ),
      findsOne,
    );
  });

  testWidgets('the link update row reads and applies its value (#848)', (
    tester,
  ) async {
    await pump(tester);
    await openArea(tester, const Key('settings-area-editor'));
    final row = find.byKey(const Key('link-update'));
    expect(
      find.descendant(
        of: row,
        matching: find.text(AppStrings.linkUpdateAutomatic),
      ),
      findsOne,
    );

    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.linkUpdateAsk));
    await tester.pumpAndSettle();

    expect(await controller.linkUpdate, LinkUpdate.ask);
    expect(
      find.descendant(of: row, matching: find.text(AppStrings.linkUpdateAsk)),
      findsOne,
    );
  });

  testWidgets('the toolbar row sits under Editor, not Appearance', (
    tester,
  ) async {
    // It decides what the editor can do, not how the app looks (user,
    // 2026-09-09); issue #104 makes the split explicit: the row sits in
    // the editor area, not in appearance.
    await pump(tester);
    await openArea(tester, const Key('settings-area-appearance'));
    expect(find.byKey(const Key('toolbar-setting')), findsNothing);
    await tester.tap(find.backButton());
    await tester.pumpAndSettle();
    await openArea(tester, const Key('settings-area-editor'));
    expect(find.byKey(const Key('toolbar-setting')), findsOne);
  });

  testWidgets('each section of Editor says where its rows are kept, and it is '
      'true', (tester) async {
    await pump(tester);
    await openArea(tester, const Key('settings-area-editor'));
    final headings = [
      for (final section in tester.widgetList<SettingsSection>(
        find.byType(SettingsSection),
      ))
        (section.title, section.scope),
    ];
    expect(headings, [
      (AppStrings.settingsEditorLook, SettingsScope.device),
      (AppStrings.featurePresetWriting, SettingsScope.library),
      (AppStrings.cheatLinks, SettingsScope.library),
      (AppStrings.settingsEditorTidy, SettingsScope.library),
    ]);
    // Each row under a heading, by the key its value is stored under.
    final stored = {
      SettingsKeys.toolbar: 'editorToolbar',
      SettingsKeys.editorSource: 'enabledEditors',
      SettingsKeys.editorWysiwyg: 'enabledEditors',
      SettingsKeys.noteTextScale: 'noteTextScale',
      SettingsKeys.sourceFont: 'sourceFont',
      SettingsKeys.readableLineLength: 'readableLineLength',
      SettingsKeys.noteColumnWidth: 'noteColumnWidth',
      SettingsKeys.lineNumbers: 'lineNumbers',
      SettingsKeys.typewriter: 'typewriter',
      SettingsKeys.convertHtmlOnPaste: 'convertHtmlOnPaste',
      SettingsKeys.keyboardOnOpen: 'editorAutofocus',
      SettingsKeys.indentWidth: 'indentWidth',
      SettingsKeys.smartTypography: 'smartTypography',
      SettingsKeys.cascadeChecklist: 'cascadeChecklist',
      SettingsKeys.frontmatterPanel: 'frontmatterPanel',
      SettingsKeys.frontmatterPanelInSource: 'frontmatterPanelInSource',
      SettingsKeys.linkPreview: 'linkPreview',
      SettingsKeys.linkType: 'linkType',
      SettingsKeys.linkUpdate: 'linkUpdate',
      SettingsKeys.tidyOnClose: 'tidyOnClose',
      SettingsKeys.lintRules: 'lintRulesOff',
    };
    // The rules are written once one is turned off.
    final json = LibraryConfig.defaults
        .copyWith(lintRulesOff: {LintRule.tightLists.id})
        .toJsonMap();
    final rows = <Key>[];
    SettingsScope? scope;
    for (final widget in tester.widgetList(
      find.byWidgetPredicate((w) => w is SettingsSection || w is HighlightRow),
    )) {
      if (widget is SettingsSection) {
        scope = widget.scope;
        continue;
      }
      rows.add(widget.key!);
      final key = stored[widget.key];
      expect(json, contains(key), reason: '${widget.key}');
      expect(
        LibraryConfig.deviceKeys.contains(key),
        scope == SettingsScope.device,
        reason: '$key is under ${scope?.name}',
      );
    }
    expect(rows, stored.keys);
  });

  testWidgets('switches keep their explanation, having no dialog', (
    tester,
  ) async {
    await pump(tester);
    await openArea(tester, const Key('settings-area-trash-history'));
    expect(find.text(AppStrings.trashSubtitle), findsOne);
  });

  testWidgets('Trash and history: two sections, and the way into the trash '
      'and its switch do not share a name', (tester) async {
    await pump(tester);
    await openArea(tester, const Key('settings-area-trash-history'));
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    // The heading alone is called Trash.
    final heading = find.text(AppStrings.trashTitle);
    expect(heading, findsOne);
    final open = find.text(AppStrings.trashOpenTitle);
    final use = find.text(AppStrings.trashUseTitle);
    final history = find.text(AppStrings.noteHistoryTitle);
    expect(top(open), greaterThan(top(heading)));
    expect(top(use), greaterThan(top(open)));
    expect(top(history), greaterThan(top(use)));
    expect(
      top(find.text(AppStrings.historyVersionsTitle)),
      greaterThan(top(history)),
    );
    // Plain words: no folder of the library's own, no "off =".
    expect(find.textContaining('.trash'), findsNothing);
    expect(find.textContaining('.history'), findsNothing);
    expect(find.textContaining('off ='), findsNothing);
  });

  testWidgets('the reminders toggle flips and persists', (tester) async {
    // Restored from the single-column settings: the split dropped the
    // section with no UI at all (issue #104).
    await pump(tester);
    await openArea(tester, const Key('settings-area-journal'));
    final row = find.byKey(const Key('reminder-show-tokens'));
    expect(switchOf(tester, row).value, isFalse);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(await controller.reminderShowTokens, isTrue);
    expect(switchOf(tester, row).value, isTrue);
  });

  testWidgets('the home ends with switching and closing the library', (
    tester,
  ) async {
    // The other actions that sat with them (issue #104) are on the pages of
    // what they act on.
    await pump(tester);
    expect(find.byKey(const Key('switch-library-setting')), findsOneWidget);
    expect(find.byKey(const Key('close-library-setting')), findsOneWidget);
    expect(find.byKey(const Key('reindex-setting')), findsNothing);
    expect(find.byKey(const Key('notion-import-setting')), findsNothing);
    await openArea(tester, const Key('settings-area-index'));
    // Which of the two to try first is what the lines under them are for.
    expect(find.text(AppStrings.settingsSectionSearchMisses), findsOne);
    expect(find.text(AppStrings.reindexSubtitle), findsOne);
    expect(find.text(AppStrings.rebuildIndexSubtitle), findsOne);
    await tester.tap(find.backButton());
    await tester.pumpAndSettle();
    await openArea(tester, const Key('settings-area-transfer'));
    expect(find.byKey(const Key('notion-import-setting')), findsOneWidget);
    expect(find.byKey(const Key('import-folder-setting')), findsOneWidget);
    expect(find.byKey(const Key('pdf-paper-setting')), findsOneWidget);
  });

  testWidgets('the welcome and the tour sit beside the changelog', (
    tester,
  ) async {
    // #266: the deck is once, but nothing of it is lost — the pages come
    // back read-only, and the tour picks up where it stopped.
    await pump(tester);
    await openArea(tester, const Key('settings-area-help'));
    expect(find.byKey(const Key('welcome-deck-setting')), findsOneWidget);
    expect(find.byKey(const Key('welcome-tour-setting')), findsOneWidget);
  });

  testWidgets("a release does not list the developers' text input probe", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 2800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final probe = find.byKey(const Key('text-input-probe'));
    for (final (tools, found) in [(true, findsOne), (false, findsNothing)]) {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: SettingsHelpScreen(
              controller: controller,
              developerTools: tools,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(SettingsKeys.debugLogs), findsOne);
      expect(probe, found);
    }
  });

  testWidgets('a folder the library does not hold yet is no warning', (
    tester,
  ) async {
    // A fresh library holds none of them, and nothing is wrong: one line
    // over the rows says they are created on first use.
    await pump(tester);
    await openArea(tester, const Key('settings-area-folders'));
    expect(find.text(AppStrings.settingsFolderOnUse), findsOne);
    expect(find.text(AppStrings.settingsFolderToCreate), findsNothing);
    expect(find.byIcon(Icons.warning_amber_outlined), findsNothing);
  });

  testWidgets('a file in the place of a folder is a warning, on its row', (
    tester,
  ) async {
    final dir = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('niman_settings_folders_'),
    ))!;
    addTearDown(() => tester.runAsync(() => dir.delete(recursive: true)));
    await tester.runAsync(
      () => File(p.join(dir.path, defaultAttachmentsFolder)).writeAsString(''),
    );
    await controller.close();
    await controller.open(dir.path, create: true);
    await pump(tester);
    await openArea(tester, const Key('settings-area-folders'));

    // The disk is looked at off the main isolate, on a real clock.
    final warning = find.text(AppStrings.settingsFolderIsFile);
    final deadline = DateTime.now().add(const Duration(seconds: 20));
    while (warning.evaluate().isEmpty) {
      if (DateTime.now().isAfter(deadline)) fail('the warning never came');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    expect(warning, findsOne);
    expect(
      find.descendant(
        of: find.byKey(SettingsKeys.attachmentsFolder),
        matching: find.byIcon(Icons.warning_amber_outlined),
      ),
      findsOne,
    );
  });

  testWidgets('the keyboard row shows on phones only, hidden on desktop', (
    tester,
  ) async {
    // The test host is a desktop platform, so the row — gated on
    // Android/iOS — is never offered here (user, 2026-09-09).
    await pump(tester);
    expect(find.text(AppStrings.keyboardOnOpenSubtitle), findsNothing);
  });

  group('the editor switches', () {
    final source = find.byKey(const Key('editor-source-setting'));
    final wysiwyg = find.byKey(const Key('editor-wysiwyg-setting'));

    testWidgets('both editors are on by default', (tester) async {
      await pump(tester);
      await openArea(tester, const Key('settings-area-editor'));
      expect(switchOf(tester, source).value, isTrue);
      expect(switchOf(tester, wysiwyg).value, isTrue);
    });

    testWidgets('one editor switches off, never the last', (tester) async {
      await pump(tester);
      await openArea(tester, const Key('settings-area-editor'));
      await tester.tap(wysiwyg);
      await tester.pumpAndSettle();
      expect(await controller.enabledEditors, {EditorKind.source});
      // The last one on disables its own switch rather than offering a
      // library with no editor.
      expect(switchOf(tester, source).onChanged, isNull);
      await tester.tap(source);
      await tester.pumpAndSettle();
      expect(await controller.enabledEditors, {EditorKind.source});
      // Back on: both again.
      await tester.tap(wysiwyg);
      await tester.pumpAndSettle();
      expect(await controller.enabledEditors, {
        EditorKind.source,
        EditorKind.wysiwyg,
      });
    });
  });

  testWidgets('the shortcuts row opens the reference where a keyboard exists', (
    tester,
  ) async {
    // The test host is a desktop platform, so a physical keyboard is
    // assumed and the home row stays enabled: it pushes the reference
    // straight from the home (issue #104), with no keyboard area.
    await pump(tester);
    final row = find.byKey(const Key('keyboard-shortcuts'));
    expect(row, findsOneWidget);
    expect(
      tester
          .widget<ListTile>(
            find.descendant(of: row, matching: find.byType(ListTile)),
          )
          .enabled,
      isTrue,
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byType(KeyboardShortcutsScreen), findsOneWidget);
  });

  // Settings listened for a keyboard of its own, from when it was opened: one
  // the app had already seen did not count, and the row stayed disabled.
  testWidgets('a keyboard seen before Settings opened enables the shortcuts', (
    tester,
  ) async {
    final wasAttached = KeyboardPresence.shared.attached;
    addTearDown(() => KeyboardPresence.shared.attached = wasAttached);
    bool enabled() => tester
        .widget<ListTile>(
          find.descendant(
            of: find.byKey(const Key('keyboard-shortcuts')),
            matching: find.byType(ListTile),
          ),
        )
        .enabled;

    KeyboardPresence.shared.attached = false;
    // The binding drops the handlers between tests: listening again, as the
    // app does from its start.
    KeyboardPresence.shared
      ..stopListening()
      ..listen();
    await pump(tester);
    expect(enabled(), isFalse);

    // The first press is heard with Settings open too.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(enabled(), isTrue);

    // Settings closed and opened again: still there.
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester);
    expect(enabled(), isTrue);
  });

  // The sentence saying why the shortcuts cannot be opened sat where the
  // chevron is and took the row: 892 px tall in German at 360 wide, and an
  // assertion of the framework at larger text.
  group('an area that cannot be opened', () {
    tearDown(() => AppLanguages.choice = AppLanguage.system);

    SettingsArea shortcuts() => settingsAreas(
      controller: controller,
      spellCheck: null,
      transcription: null,
      keyboardAttached: false,
    ).firstWhere((area) => area.id == SettingsAreaId.shortcuts);

    Future<void> pumpRow(
      WidgetTester tester,
      Widget row, {
      required double width,
      required double textScale,
    }) async {
      tester.view.physicalSize = Size(width, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(body: ListView(children: [row])),
        ),
      );
    }

    for (final width in [320.0, 360.0]) {
      for (final textScale in [1.0, 1.6, 2.0]) {
        testWidgets('says why under its title, in every language '
            '($width wide, text at $textScale)', (tester) async {
          for (final language in AppLanguages.supported) {
            AppLanguages.choice = language;
            var opened = false;
            final area = shortcuts();
            await pumpRow(
              tester,
              SettingsAreaRow.of(area, onTap: () => opened = true),
              width: width,
              textScale: textScale,
            );
            expect(tester.takeException(), isNull, reason: language.id);
            final title = tester.getRect(find.text(area.title));
            final note = tester.getRect(find.text(area.disabledNote!));
            expect(title.width, greaterThan(width / 2), reason: language.id);
            expect(
              note.top,
              greaterThanOrEqualTo(title.bottom),
              reason: language.id,
            );
            // The chevron keeps its place, disabled.
            expect(find.byIcon(Icons.chevron_right), findsOne);
            await tester.tap(find.byType(ListTile), warnIfMissed: false);
            expect(opened, isFalse, reason: language.id);
          }
        });
      }
    }

    for (final textScale in [1.0, 2.0]) {
      testWidgets('says why under its name in the left column too '
          '(text at $textScale)', (tester) async {
        for (final language in AppLanguages.supported) {
          AppLanguages.choice = language;
          final area = shortcuts();
          await pumpRow(
            tester,
            SettingsNavItem(area: area, selected: false, onTap: () {}),
            width: 280,
            textScale: textScale,
          );
          expect(tester.takeException(), isNull, reason: language.id);
          final title = tester.getRect(find.text(area.title));
          final note = tester.getRect(find.text(area.disabledNote!));
          expect(
            note.top,
            greaterThanOrEqualTo(title.bottom),
            reason: language.id,
          );
          expect(
            note.bottom,
            lessThanOrEqualTo(
              tester.getRect(find.byType(SettingsNavItem)).bottom,
            ),
            reason: language.id,
          );
        }
      });
    }
  });

  testWidgets('a disabled row cannot be tapped', (tester) async {
    // Phones and tablets have no physical keyboard: the shortcuts row
    // reads as disabled and its tap goes nowhere.
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsValueRow(
            title: 'Shortcuts',
            subtitle: 'What they do',
            disabledNote: 'Needs a keyboard',
            onTap: () => tapped = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final tile = find.text('Shortcuts');
    await tester.tap(tile, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(tapped, isFalse);
    // Why, in place of what it does, and not greyed with the row.
    expect(find.text('What they do'), findsNothing);
    expect(
      find.ancestor(
        of: find.text('Needs a keyboard'),
        matching: find.byType(Opacity),
      ),
      findsNothing,
    );
  });

  group('a row that waits on another says so', () {
    Finder inRow(Key row, String text) =>
        find.descendant(of: find.byKey(row), matching: find.text(text));

    testWidgets('Trash and history', (tester) async {
      await pump(tester);
      await openArea(tester, const Key('settings-area-trash-history'));
      final needsTrash = AppStrings.settingTurnOnFirst(
        AppStrings.trashUseTitle,
      );
      expect(inRow(SettingsKeys.trashAutoEmpty, needsTrash), findsNothing);
      await tester.tap(find.byKey(SettingsKeys.trash));
      await tester.pumpAndSettle();
      expect(inRow(SettingsKeys.trashAutoEmpty, needsTrash), findsOne);

      final keepsNone = AppStrings.historyIntervalOff;
      expect(inRow(SettingsKeys.historyInterval, keepsNone), findsNothing);
      await tester.tap(find.byKey(SettingsKeys.historyVersions));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('settings-choice-0')));
      await tester.pumpAndSettle();
      expect(inRow(SettingsKeys.historyInterval, keepsNone), findsOne);
    });

    testWidgets('the column width and the last editor', (tester) async {
      await pump(tester);
      await openArea(tester, const Key('settings-area-editor'));
      await tester.tap(find.byKey(SettingsKeys.readableLineLength));
      await tester.pumpAndSettle();
      expect(
        inRow(
          SettingsKeys.noteColumnWidth,
          AppStrings.settingTurnOnFirst(AppStrings.readableLineLengthTitle),
        ),
        findsOne,
      );

      expect(find.text(AppStrings.editorKindLastOn), findsNothing);
      await tester.tap(find.byKey(SettingsKeys.editorWysiwyg));
      await tester.pumpAndSettle();
      expect(
        inRow(SettingsKeys.editorSource, AppStrings.editorKindLastOn),
        findsOne,
      );
    });
  });

  // #1109: the area of a feature that is off is not listed, and the search
  // does not find its rows.
  group('the features', () {
    Features off(Iterable<LibraryFeature> features) =>
        [for (final feature in features) feature]
            .fold(const Features(), (all, f) => all.withSwitch(f, on: false));

    const journalArea = Key('settings-area-journal');
    const studyArea = Key('settings-area-study');

    testWidgets('the home drops the area of an off feature, and brings it '
        'back', (tester) async {
      await pump(tester);
      expect(find.byKey(studyArea), findsOne);

      controller.features.value = off([LibraryFeature.kindFlashcards]);
      await tester.pumpAndSettle();
      expect(find.byKey(studyArea), findsNothing);
      expect(find.byKey(const Key('settings-area-folders')), findsOne);

      controller.features.value = const Features();
      await tester.pumpAndSettle();
      expect(find.byKey(studyArea), findsOne);
    });

    testWidgets('Journal and calendar keeps the sections of what is on, and '
        'goes with the last', (tester) async {
      await pump(tester);
      expect(find.text(AppStrings.settingsJournalHint), findsOne);

      // With the tasks alone, the reminders are all there is: the name of the
      // area does not say so, the line under it does.
      controller.features.value = off([
        LibraryFeature.journal,
        LibraryFeature.calendar,
      ]);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.settingsJournalHint), findsNothing);
      expect(find.text(AppStrings.settingsSectionReminders), findsOne);
      await openArea(tester, journalArea);
      expect(find.byKey(SettingsKeys.reminderShowTokens), findsOne);
      expect(find.text(AppStrings.journalFolderTitle), findsNothing);
      expect(find.text(AppStrings.paletteGroupJournal), findsNothing);
      expect(find.text(AppStrings.journalCalendarTitle), findsNothing);

      controller.features.value = off([LibraryFeature.todo]);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.journalFolderTitle), findsOne);
      expect(find.text(AppStrings.icsImportTitle), findsOne);
      expect(find.text(AppStrings.reminderShowTokensTitle), findsOne);
      await tester.tap(find.backButton());
      await tester.pumpAndSettle();

      controller.features.value = off([
        LibraryFeature.journal,
        LibraryFeature.calendar,
        LibraryFeature.todo,
      ]);
      await tester.pumpAndSettle();
      expect(find.byKey(journalArea), findsNothing);
    });

    testWidgets('the search does not find the rows of an off feature', (
      tester,
    ) async {
      Future<void> search() async {
        await tester.enterText(
          find.byKey(const Key('settings-search-field')),
          AppStrings.journalFolderTitle,
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
      }

      await pump(tester);
      await search();
      expect(
        find.widgetWithText(ListTile, AppStrings.journalFolderTitle),
        findsWidgets,
      );

      controller.features.value = off([LibraryFeature.journal]);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(ListTile, AppStrings.journalFolderTitle),
        findsNothing,
      );
    });
  });

  group('the settings search', () {
    /// Types [query] into the home's search field and lets the debounce
    /// and the value loads settle (issue #104).
    Future<void> search(WidgetTester tester, String query) async {
      await pump(tester);
      await tester.enterText(
        find.byKey(const Key('settings-search-field')),
        query,
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
    }

    testWidgets('a result carries its area and opens its screen', (
      tester,
    ) async {
      await search(tester, 'indent');
      // The indent width, Indent's formatting key (#205), and the books' look,
      // which has a first line's.
      expect(find.text(AppStrings.settingsSearchResults(3)), findsOne);
      expect(
        find.byKey(const Key('settings-search-epub-look-setting')),
        findsOne,
      );
      final result = find.byKey(const Key('settings-search-indent-width'));
      expect(
        find.descendant(
          of: result,
          matching: find.text(
            '${AppStrings.settingsGroupLibrary('library')} › '
            '${AppStrings.settingsSectionEditor} · '
            '${AppStrings.indentWidthValue(2)}',
            findRichText: true,
          ),
        ),
        findsOne,
      );
      await tester.tap(result);
      await tester.pumpAndSettle();
      // The editor screen opened on the row.
      expect(find.byKey(const Key('indent-width')), findsOneWidget);
    });

    testWidgets('a result on the home flashes its row in place', (
      tester,
    ) async {
      // Switching the library sits on the home itself: opening it clears the
      // search instead of pushing a screen.
      await search(tester, 'switch library');
      expect(find.text(AppStrings.settingsSearchResults(1)), findsOne);
      await tester.tap(
        find.byKey(const Key('settings-search-switch-library-setting')),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.settingsSearchResults(1)), findsNothing);
      expect(find.byKey(const Key('switch-library-setting')), findsOneWidget);
    });

    testWidgets('finds Import a folder (#1295)', (tester) async {
      await search(tester, 'import a folder');
      expect(
        find.byKey(const Key('settings-search-import-folder-setting')),
        findsOne,
      );
    });

    // A query matches a row's area as well as its title, so one word can
    // bring a whole area back — and every one of those rows is a tile in
    // one list, which Flutter will not have sharing a key.
    testWidgets('a word that matches a whole area lists its rows', (
      tester,
    ) async {
      await search(tester, 'trash');
      expect(tester.takeException(), isNull);
      final keys = [
        for (final widget in tester.allWidgets)
          if (widget.key case ValueKey<String>(:final value)
              when value.startsWith('settings-search-') &&
                  !_searchChrome.contains(value))
            value,
      ];
      expect(keys, isNotEmpty);
      expect(keys.toSet().length, keys.length, reason: '$keys');
    });

    // The index and the screens name each row through `SettingsKeys`, so
    // they cannot spell it differently. They can still disagree about
    // whether the row exists at all: a row deleted from its screen
    // leaves an entry that opens the screen and highlights nothing.
    testWidgets('every entry points at a row that is really there', (
      tester,
    ) async {
      await pump(tester);
      final context = tester.element(
        find.byKey(const Key('settings-search-field')),
      );
      // The phone's way in: the area's own screen, pushed.
      final areas = settingsAreas(
        controller: controller,
        spellCheck: null,
        transcription: null,
        keyboardAttached: true,
      );
      final entries = settingsSearchEntries(
        controller: controller,
        areas: areas,
        libraryName: 'Notes',
      );
      expect(entries, isNotEmpty);

      for (final entry in entries) {
        if (entry.isArea) continue;
        final area = areas.where((a) => a.id == entry.areaId).firstOrNull;
        if (area == null) {
          // Switching and closing the library sit on the home itself.
          expect(find.byKey(entry.rowKey), findsOneWidget, reason: entry.title);
          continue;
        }
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => area.build(entry.rowKey)),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(entry.rowKey), findsOneWidget, reason: entry.title);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    });
  });

  testWidgets('a highlighted row flashes once: come back to by hand, it does '
      'not take the list again', (tester) async {
    const target = Key('row-5');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsHighlight(
            target: target,
            child: ListView.builder(
              itemCount: 100,
              itemBuilder: (_, i) => HighlightRow(
                key: Key('row-$i'),
                child: const SizedBox(height: 100),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    Future<void> scrollTo(double pixels) async {
      position.jumpTo(pixels);
      await tester.pumpAndSettle();
    }

    await scrollTo(5000);
    expect(find.byKey(target), findsNothing);
    // Built again, below the screen's top but not where the flash puts it.
    await scrollTo(200);
    expect(find.byKey(target), findsOne);
    expect(position.pixels, 200);
  });
}

/// The keys of the search that are not results.
const _searchChrome = {
  'settings-search-field',
  'settings-search-clear',
  'settings-search-count',
};
