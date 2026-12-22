// The settings search as an index of the settings: every row a page draws is
// found, a row whose feature is off is not, and what is found opens where the
// row is.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/dictionary/dictionary_providers.dart';
import 'package:niman/src/ocr/ocr_installation.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/spellcheck/spell_checker.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/transcription/transcription_models.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/keyboard_shortcuts.dart';
import 'package:niman/src/ui/settings.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_commands.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_search.dart';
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
    // The second half of "Check for updates", off until that has found one.
    const Key('settings-update-download'),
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
        // The Commands page's rows are found there without a keyboard; with
        // one the search goes to the command's keys instead (#207).
        if (keyboard && area.id == SettingsAreaId.commands) continue;
        await pump(tester, area.build(null));
        expect(
          unfound(tester, found),
          isEmpty,
          reason: '${area.id} draws rows the settings search cannot find',
        );
      }
    }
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

  test('a row says which area it is in, or that it is on the home', () {
    final home = {
      SettingsKeys.reindex,
      SettingsKeys.rebuildIndex,
      SettingsKeys.notionImport,
      SettingsKeys.icsImport,
      SettingsKeys.icsExport,
      SettingsKeys.importFolder,
      SettingsKeys.switchLibrary,
      SettingsKeys.closeLibrary,
    };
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
      for (final entry in entries(keyboard: false)) entry.areaId: entry,
    };
    final missing = <String>[];
    for (final entry in last.values) {
      await pump(
        tester,
        KeyedSubtree(
          key: UniqueKey(),
          child:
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
        ),
        size: const Size(360, 640),
      );
      if (find.byKey(entry.rowKey).hitTestable().evaluate().isEmpty) {
        missing.add('${entry.areaId?.name}: ${entry.title}');
      }
    }
    expect(missing, isEmpty);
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
    // end of a result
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
