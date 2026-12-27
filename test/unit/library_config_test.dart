import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/activity/activity_goals.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_settings.dart'
    show
        EditorKind,
        LinkType,
        LinkUpdate,
        SourceFont,
        TreeSort,
        TreeView,
        defaultAnnotationsFolder,
        defaultAttachmentsFolder,
        defaultCaptureFolder,
        defaultHighlightColour,
        defaultListFolder;
import 'package:niman/src/library/new_item_folder.dart';
import 'package:niman/src/lint/lint_rule.dart';
import 'package:niman/src/todo/todo_sections.dart' show todoDoneSectionId;
import 'package:path/path.dart' as p;

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.current.createTemp('niman_library_config_');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<Directory> makeLibrary() => tempDir.createTemp('lib_');

  group('LibraryConfigStore', () {
    test('writes to <library>/.niman/settings.json', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      // Joined, not spelled with '/': the store builds the path with
      // `package:path`, which uses '\' on Windows.
      expect(store.file.path, p.join(lib.path, '.niman', 'settings.json'));
      expect(store.file.existsSync(), isFalse);
      await store.write(LibraryConfig.defaults);
      expect(store.file.existsSync(), isTrue);
    });

    test(
      'a lost settings file says so, and a new library does not shout',
      () async {
        // #258's second half: the fallback to defaults is not neutral — engine,
        // editors, toolbar and tree all revert — and it used to happen with no
        // line anywhere. A library that has been written to before and has no
        // settings file is a warning; one with no `.niman/` at all is just new.
        final lib = await makeLibrary();
        final store = LibraryConfigStore(lib.path);
        AppLog.clear();
        expect(await store.read(), LibraryConfig.defaults);
        expect(
          AppLog.lines().where((line) => line.contains('WARNING')).length,
          0,
          reason: 'a new library is not a problem: ${AppLog.lines()}',
        );

        await store.write(LibraryConfig.defaults);
        store.file.deleteSync();
        AppLog.clear();
        expect(await store.read(), LibraryConfig.defaults);
        final warnings = AppLog.lines()
            .where((line) => line.contains('WARNING'))
            .toList();
        expect(warnings, hasLength(1));
        expect(warnings.single, contains('settings.json is missing'));
        expect(warnings.single, contains('on defaults'));

        store.file.writeAsStringSync('{ not json');
        AppLog.clear();
        expect(await store.read(), LibraryConfig.defaults);
        expect(
          AppLog.lines().any((line) => line.contains('could not be parsed')),
          isTrue,
          reason: AppLog.lines().join('\n'),
        );
      },
    );

    test('round trips a config through the file', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      const config = LibraryConfig(
        trashEnabled: false,
        historyVersions: 3,
        quickNotePath: 'Inbox/Quick note.md',
        listNoteFolder: 'Notes/Lists',
      );
      await store.write(config);
      expect(await store.read(), config);
    });

    test(
      'round trips the history interval; nonsense reads back as 5',
      () async {
        final lib = await makeLibrary();
        final store = LibraryConfigStore(lib.path);
        const config = LibraryConfig(
          trashEnabled: true,
          historyVersions: 10,
          quickNotePath: null,
          listNoteFolder: 'Lists',
          historyIntervalMinutes: 15,
        );
        await store.write(config);
        expect((await store.read()).historyIntervalMinutes, 15);
        expect(normalizeHistoryIntervalMinutes(0), 5);
        expect(normalizeHistoryIntervalMinutes(61), 5);
        expect(normalizeHistoryIntervalMinutes('10'), 5);
        expect(normalizeHistoryIntervalMinutes(60), 60);
      },
    );

    test('round trips where new notes and folders go (issue #850)', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      const config = LibraryConfig(
        trashEnabled: true,
        historyVersions: 10,
        quickNotePath: null,
        listNoteFolder: 'Lists',
        newItemLocation: NewItemLocation.libraryRoot,
      );
      await store.write(config);
      expect((await store.read()).newItemLocation, NewItemLocation.libraryRoot);
    });

    test("new notes and folders default to the open note's folder", () {
      expect(
        LibraryConfig.defaults.newItemLocation,
        NewItemLocation.openNoteFolder,
      );
      expect(
        LibraryConfig.fromJsonMap(const <String, Object?>{}).newItemLocation,
        NewItemLocation.openNoteFolder,
      );
      expect(
        LibraryConfig.fromJsonMap(const <String, Object?>{
          'newItemLocation': 'libraryRoot',
        }).newItemLocation,
        NewItemLocation.libraryRoot,
      );
      expect(
        LibraryConfig.fromJsonMap(const <String, Object?>{
          'newItemLocation': 'nonsense',
        }).newItemLocation,
        NewItemLocation.openNoteFolder,
      );
    });

    test('the old missingNoteLocation key reads into the new setting', () {
      NewItemLocation read(Map<String, Object?> json) =>
          LibraryConfig.fromJsonMap(json).newItemLocation;
      expect(
        read(const {'missingNoteLocation': 'libraryRoot'}),
        NewItemLocation.libraryRoot,
      );
      expect(
        read(const {'missingNoteLocation': 'currentFolder'}),
        NewItemLocation.openNoteFolder,
      );
      // The new key wins over a stale old one.
      expect(
        read(const {
          'newItemLocation': 'openNoteFolder',
          'missingNoteLocation': 'libraryRoot',
        }),
        NewItemLocation.openNoteFolder,
      );
    });

    test('the link update setting defaults to automatic and round trips '
        '(#848)', () async {
      expect(LibraryConfig.defaults.linkUpdate, LinkUpdate.automatic);
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      for (final mode in LinkUpdate.values) {
        await store.write(LibraryConfig.defaults.copyWith(linkUpdate: mode));
        expect((await store.read()).linkUpdate, mode);
      }
      expect(
        LibraryConfig.defaults.copyWith(linkUpdate: LinkUpdate.never),
        isNot(LibraryConfig.defaults),
      );
    });

    test('an older config without the link update key reads as automatic, '
        'and an unknown value does too (#848)', () {
      expect(
        LibraryConfig.fromJsonMap(const <String, Object?>{}).linkUpdate,
        LinkUpdate.automatic,
      );
      expect(
        LibraryConfig.fromJsonMap(const <String, Object?>{
          'linkType': 'markdown',
        }).linkUpdate,
        LinkUpdate.automatic,
      );
      expect(
        LibraryConfig.fromJsonMap(const <String, Object?>{
          'linkUpdate': 'nonsense',
        }).linkUpdate,
        LinkUpdate.automatic,
      );
      expect(
        LibraryConfig.fromJsonMap(const <String, Object?>{'linkUpdate': 'ask'})
            .linkUpdate,
        LinkUpdate.ask,
      );
    });

    test('the old key is no longer written, and no longer preserved', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      store.file
        ..createSync(recursive: true)
        ..writeAsStringSync('{"missingNoteLocation": "libraryRoot"}');
      final read = await store.read();
      expect(read.newItemLocation, NewItemLocation.libraryRoot);
      await store.write(read);
      final written =
          jsonDecode(store.file.readAsStringSync()) as Map<String, Object?>;
      expect(written['newItemLocation'], 'libraryRoot');
      expect(written.containsKey('missingNoteLocation'), isFalse);
    });

    test('round trips the spell-check dictionaries', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      const config = LibraryConfig(
        trashEnabled: true,
        historyVersions: 10,
        quickNotePath: null,
        listNoteFolder: 'Lists',
        spellDictionaries: ['it_IT', 'en_US'],
      );
      await store.write(config);
      expect((await store.read()).spellDictionaries, ['it_IT', 'en_US']);
      // Clearing writes no key and reads back as the locale default.
      await store.write(config.copyWith(spellDictionaries: const []));
      expect((await store.read()).spellDictionaries, isEmpty);
    });

    test('migrates the legacy single-dictionary key', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      await store.file.parent.create(recursive: true);
      await store.file.writeAsString('{"spellDictionary": "it_IT"}');
      expect((await store.read()).spellDictionaries, ['it_IT']);
    });

    test('the lint rules turned off round trip', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      final config = LibraryConfig.defaults.copyWith(
        lintRulesOff: const {'tight-lists', 'closing-fence'},
      );
      await store.write(config);
      expect((await store.read()).lintRulesOff, const {
        'tight-lists',
        'closing-fence',
      });
      // The defaults write no key and read back as every rule on but the
      // ones off until a library turns them on.
      await store.write(LibraryConfig.defaults);
      expect(await store.file.readAsString(), isNot(contains('lintRules')));
      expect((await store.read()).lintRulesOff, LintRule.offByDefaultIds);
    });

    test('a rule off by default turned on round trips', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      await store.write(
        LibraryConfig.defaults.copyWith(lintRulesOff: const {'tight-lists'}),
      );
      // The file stores what changed from the defaults.
      final json = await store.file.readAsString();
      expect(json, contains('"lintRulesOff"'));
      expect(json, contains('"lintRulesOn"'));
      expect((await store.read()).lintRulesOff, const {'tight-lists'});
    });

    test('an unknown or malformed lint rule id is dropped', () async {
      expect(
        LibraryConfig.fromJsonMap(const {
          'lintRulesOff': ['tight-lists', 'byVibes'],
          'lintRulesOn': ['hard-breaks-as-paragraphs', 'byVibes'],
        }).lintRulesOff,
        const {'tight-lists'},
      );
      expect(
        LibraryConfig.fromJsonMap(const {'lintRulesOff': 'tight-lists'})
            .lintRulesOff,
        LintRule.offByDefaultIds,
      );
    });

    test('the rules off by default are the ones the enum says', () {
      expect(LintRule.offByDefaultIds, {
        for (final rule in LintRule.values)
          if (!rule.onByDefault) rule.id,
      });
      expect(
        LintRule.defaults,
        isNot(contains(LintRule.hardBreaksAsParagraphs)),
      );
    });

    test('an older file reads back as the shipped editor defaults', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      expect((await store.read()).editorKind, EditorKind.source);
    });

    test('the retired engine switch is read and let go (#247)', () async {
      // One engine now: a file written while there were two still opens,
      // and the key is not handed back as an unknown one to keep forever.
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      await store.file.create(recursive: true);
      store.file.writeAsStringSync(
        '{"markdownEngine": "unified", "editorKind": "wysiwyg"}',
      );
      final config = await store.read();
      expect(config.editorKind, EditorKind.wysiwyg);
      await store.write(config);
      expect(store.file.readAsStringSync(), isNot(contains('markdownEngine')));
    });

    test('round trips the editor kind', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      const config = LibraryConfig(
        trashEnabled: true,
        historyVersions: 10,
        quickNotePath: null,
        listNoteFolder: 'Lists',
        editorKind: EditorKind.wysiwyg,
      );
      await store.write(config);
      final read = await store.read();
      expect(read.editorKind, EditorKind.wysiwyg);
      expect(read, config);
    });

    test('the dropped preview switch is read but never written back', () async {
      // The key stays understood — a file that carries it must not have it
      // handed back as an unknown one to preserve forever — and the preview
      // is part of the app now, so nothing writes it again.
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      await store.file.parent.create(recursive: true);
      await store.file.writeAsString(
        '{"previewEnabled": false, "lineNumbers": false}',
      );
      final read = await store.read();
      expect(read.extra, isNot(contains('previewEnabled')));
      expect(read.lineNumbers, isFalse);
      await store.write(read);
      expect(
        await store.file.readAsString(),
        isNot(contains('previewEnabled')),
      );
    });

    test('round trips a single enabled editor', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      const config = LibraryConfig(
        trashEnabled: true,
        historyVersions: 10,
        quickNotePath: null,
        listNoteFolder: 'Lists',
        enabledEditors: {EditorKind.wysiwyg},
      );
      await store.write(config);
      expect(await store.read(), config);
    });

    test('a file without enabledEditors offers both', () async {
      // Files written before the switch existed always offered both (the
      // status row switched), so the key's absence keeps both on — with
      // the stored current editor untouched.
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      await store.file.create(recursive: true);
      store.file.writeAsStringSync('{"editorKind": "wysiwyg"}');
      final read = await store.read();
      expect(read.editorKind, EditorKind.wysiwyg);
      expect(read.enabledEditors, {EditorKind.source, EditorKind.wysiwyg});
    });

    test('an empty or unknown enabledEditors list offers both', () async {
      Set<EditorKind> enabledOf(Object? raw) =>
          LibraryConfig.fromJsonMap({'enabledEditors': raw}).enabledEditors;
      expect(enabledOf([]), {EditorKind.source, EditorKind.wysiwyg});
      expect(enabledOf(['byVibes']), {EditorKind.source, EditorKind.wysiwyg});
      expect(enabledOf(['wysiwyg', 'wysiwyg']), {EditorKind.wysiwyg});
      expect(enabledOf('wysiwyg'), {EditorKind.source, EditorKind.wysiwyg});
    });

    test('a config without a quick note round trips as default', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      await store.write(
        const LibraryConfig(
          trashEnabled: false,
          historyVersions: 25,
          quickNotePath: null,
          listNoteFolder: 'Lists',
        ),
      );
      expect(
        await store.read(),
        const LibraryConfig(
          trashEnabled: false,
          historyVersions: 25,
          quickNotePath: null,
          listNoteFolder: 'Lists',
        ),
      );
    });

    test('a missing file gives the defaults', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      expect(await store.read(), LibraryConfig.defaults);
    });

    test('an empty object gives the defaults', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      await store.file.create(recursive: true);
      store.file.writeAsStringSync('{}');
      expect(await store.read(), LibraryConfig.defaults);
    });

    test('a malformed file does not throw and gives the defaults', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      await store.file.create(recursive: true);
      store.file.writeAsStringSync('{ not json ,,');
      expect(await store.read(), LibraryConfig.defaults);
    });

    test('a non-object JSON value gives the defaults', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      await store.file.create(recursive: true);
      store.file.writeAsStringSync('[1, 2, 3]');
      expect(await store.read(), LibraryConfig.defaults);
    });

    test('a wrong-typed known key falls back to the default', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      await store.file.create(recursive: true);
      store.file.writeAsStringSync(
        '{"trashEnabled": "no", "historyVersions": "ten", '
        '"quickNotePath": 42, "listNoteFolder": 7}',
      );
      expect(await store.read(), LibraryConfig.defaults);
    });

    test('an unreadable file gives the defaults', () async {
      // A directory where the file should be. `read()` opens the path
      // without checking first, so this throws on the read the way a
      // permission error would, and it does so on every platform —
      // unlike `chmod`, which does not exist on Windows and made this
      // test throw a ProcessException instead of skipping.
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      await Directory(store.file.path).create(recursive: true);
      expect(await store.read(), LibraryConfig.defaults);
    });

    test('an unknown key survives a write', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      // Hand-written by a "newer build" the app does not understand.
      await store.file.create(recursive: true);
      store.file.writeAsStringSync(
        '{"trashEnabled": false, "historyVersions": 4, '
        '"futureSetting": {"a": 1}}',
      );
      final read = await store.read();
      expect(read.trashEnabled, isFalse);
      expect(read.extra['futureSetting'], isNotNull);

      await store.write(read);
      // Read straight from disk: the key is still there.
      final content = store.file.readAsStringSync();
      expect(content, contains('"futureSetting"'));
      expect(content, contains('"a"'));
      expect(await store.read(), read);
    });

    test('preserves unknown keys through repeated writes', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      const config = LibraryConfig(
        trashEnabled: true,
        historyVersions: 10,
        quickNotePath: null,
        listNoteFolder: defaultListFolder,
        extra: {'editorTheme': 'dark'},
      );
      await store.write(config);
      await store.write(
        config.copyWith(trashEnabled: false, historyVersions: 2),
      );
      final read = await store.read();
      expect(read.trashEnabled, isFalse);
      expect(read.historyVersions, 2);
      expect(read.extra, {'editorTheme': 'dark'});
    });

    test('the editor settings round trip through the file', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      const config = LibraryConfig(
        trashEnabled: true,
        historyVersions: 10,
        quickNotePath: null,
        listNoteFolder: defaultListFolder,
        lineNumbers: false,
        editorAutofocus: true,
        reminderShowTokens: true,
        treeSort: TreeSort.nameDesc,
        linkType: LinkType.markdown,
        indentWidth: 4,
        newCardsPerDay: 35,
        editorToolbar: 'link,-bold',
        findOptions: 'case,regex',
        readableLineLength: false,
        noteColumnWidth: 900,
        typewriter: true,
        tidyOnClose: false,
        cascadeChecklist: false,
        frontmatterPanel: false,
        frontmatterPanelInSource: false,
        spellCheck: false,
      );
      await store.write(config);
      expect(await store.read(), config);
    });

    test('every setting is written, so the file explains itself', () async {
      // A user opening it in an editor sees the whole set, not only what
      // has been changed away from a default.
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      await store.write(LibraryConfig.defaults);
      final content = store.file.readAsStringSync();
      for (final key in [
        'trashEnabled',
        'historyVersions',
        'listNoteFolder',
        'lineNumbers',
        'editorAutofocus',
        'reminderShowTokens',
        'treeSort',
        'todoCollapsedSections',
        'linkType',
        'indentWidth',
        'newCardsPerDay',
        'editorToolbar',
        'findOptions',
        'enabledEditors',
        'treeWidth',
        'readableLineLength',
        'noteColumnWidth',
        'typewriter',
        'tidyOnClose',
        'cascadeChecklist',
        'linkPreview',
        'searchBooks',
        'frontmatterPanel',
        'frontmatterPanelInSource',
        'spellCheck',
      ]) {
        expect(content, contains('"$key"'), reason: key);
      }
    });

    test('writes indented, human-readable JSON', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      await store.write(LibraryConfig.defaults);
      final content = store.file.readAsStringSync();
      expect(content, contains('\n  "trashEnabled": true'));
    });
  });

  group('LibraryConfig', () {
    test('defaults match a fresh library', () {
      expect(LibraryConfig.defaults.trashEnabled, isTrue);
      expect(LibraryConfig.defaults.historyVersions, 10);
      expect(LibraryConfig.defaults.quickNotePath, isNull);
      expect(LibraryConfig.defaults.listNoteFolder, defaultListFolder);
    });

    test('an out-of-range historyVersions reads back as the default', () {
      // The file is hand-editable, so the number in it is an input.
      for (final absurd in [-5, -1, maxHistoryVersions + 1, 100000]) {
        expect(
          LibraryConfig.fromJsonMap({'historyVersions': absurd})
              .historyVersions,
          defaultHistoryVersions,
          reason: '$absurd should not reach the history code',
        );
      }
    });

    test('the ends of the range are kept', () {
      for (final count in [minHistoryVersions, 7, maxHistoryVersions]) {
        expect(
          LibraryConfig.fromJsonMap({'historyVersions': count}).historyVersions,
          count,
        );
      }
    });

    test('a fractional historyVersions truncates, then is ranged', () {
      expect(
        LibraryConfig.fromJsonMap(const {'historyVersions': 4.9})
            .historyVersions,
        4,
      );
      expect(
        LibraryConfig.fromJsonMap(const {'historyVersions': -0.5})
            .historyVersions,
        0,
      );
    });

    test('the automatic trash empty is off until it is asked for', () {
      // Issue #79: the setting is permission to delete notes for good,
      // so a fresh library, a file without the key and a value nobody
      // can read all mean the same thing — empty nothing.
      int daysOf(Object? raw) =>
          LibraryConfig.fromJsonMap({'trashAutoEmptyDays': raw})
              .trashAutoEmptyDays;
      expect(LibraryConfig.defaults.trashAutoEmptyDays, trashAutoEmptyOff);
      expect(LibraryConfig.fromJsonMap(const {}).trashAutoEmptyDays, 0);
      expect(daysOf(30), 30);
      expect(daysOf(minTrashAutoEmptyDays), minTrashAutoEmptyDays);
      expect(daysOf(maxTrashAutoEmptyDays), maxTrashAutoEmptyDays);
      expect(daysOf(0), trashAutoEmptyOff);
      expect(daysOf(-1), trashAutoEmptyOff);
      expect(daysOf(maxTrashAutoEmptyDays + 1), trashAutoEmptyOff);
      expect(daysOf('30'), trashAutoEmptyOff);
      expect(daysOf(30.5), trashAutoEmptyOff);
      expect(daysOf(null), trashAutoEmptyOff);
    });

    test('the automatic trash empty survives a write and a read', () {
      final written = LibraryConfig.defaults
          .copyWith(trashAutoEmptyDays: 90)
          .toJsonMap();
      expect(written['trashAutoEmptyDays'], 90);
      expect(LibraryConfig.fromJsonMap(written).trashAutoEmptyDays, 90);
    });

    test('a hand-written listNoteFolder is sanitized on read', () {
      String folderOf(String raw) =>
          LibraryConfig.fromJsonMap({'listNoteFolder': raw}).listNoteFolder;
      expect(folderOf('/Lists/'), 'Lists');
      expect(folderOf('  Notes/Lists  '), 'Notes/Lists');
      expect(folderOf('../../etc'), 'etc');
      expect(folderOf('//'), defaultListFolder);
      expect(folderOf('  '), defaultListFolder);
    });

    test('a hand-written attachmentsFolder is sanitized on read', () {
      String folderOf(String raw) =>
          LibraryConfig.fromJsonMap({'attachmentsFolder': raw})
              .attachmentsFolder;
      expect(folderOf('/Attachments/'), 'Attachments');
      expect(folderOf('  '), defaultAttachmentsFolder);
      expect(
        LibraryConfig.fromJsonMap(const {}).attachmentsFolder,
        defaultAttachmentsFolder,
      );
      expect(LibraryConfig.defaults.attachmentsFolder, 'assets');
    });

    test('the capture folder round-trips, sanitized on read', () {
      String folderOf(String raw) =>
          LibraryConfig.fromJsonMap({'captureFolder': raw}).captureFolder;
      expect(folderOf('/Web/Articles/'), 'Web/Articles');
      expect(folderOf('../'), defaultCaptureFolder);
      expect(LibraryConfig.defaults.captureFolder, 'Clippings');
      expect(LibraryConfig.fromJsonMap(const {}).captureFolder, 'Clippings');
      final config = LibraryConfig.defaults.copyWith(captureFolder: 'Web');
      expect(
        LibraryConfig.fromJsonMap(config.toJsonMap()).captureFolder,
        'Web',
      );
    });

    test('the books folder is unnamed until a download names it (#1521)', () {
      expect(LibraryConfig.defaults.booksFolder, isEmpty);
      expect(
        LibraryConfig.defaults.toJsonMap(),
        isNot(contains('booksFolder')),
      );
      String folderOf(String raw) =>
          LibraryConfig.fromJsonMap({'booksFolder': raw}).booksFolder;
      expect(folderOf('/Libri/Letti/'), 'Libri/Letti');
      expect(folderOf('../'), isEmpty);
      final config = LibraryConfig.defaults.copyWith(booksFolder: 'Libri');
      expect(config.toJsonMap()['booksFolder'], 'Libri');
      expect(LibraryConfig.fromJsonMap(config.toJsonMap()), config);
    });

    test('the books folder follows its folder when it is renamed', () {
      final config = LibraryConfig.defaults.copyWith(booksFolder: 'Libri');
      expect(
        config.renamed('Libri', 'Letture', isDir: true).booksFolder,
        'Letture',
      );
      expect(
        LibraryConfig.defaults.renamed('a', 'b', isDir: true).booksFolder,
        isEmpty,
      );
    });

    test('the annotations folder round-trips, sanitized on read (#284)', () {
      String folderOf(String raw) =>
          LibraryConfig.fromJsonMap({'annotationsFolder': raw})
              .annotationsFolder;
      expect(folderOf('/Reading/Notes/'), 'Reading/Notes');
      expect(folderOf('  '), defaultAnnotationsFolder);
      expect(LibraryConfig.defaults.annotationsFolder, 'Annotations');
      final config = LibraryConfig.defaults.copyWith(annotationsFolder: 'R');
      expect(
        LibraryConfig.fromJsonMap(config.toJsonMap()).annotationsFolder,
        'R',
      );
    });

    test('the highlight colour round-trips, yellow to start (#626)', () {
      expect(LibraryConfig.defaults.highlightColour, 'yellow');
      expect(
        LibraryConfig.fromJsonMap(const {'highlightColour': '  '})
            .highlightColour,
        defaultHighlightColour,
      );
      final config = LibraryConfig.defaults.copyWith(highlightColour: 'green');
      expect(
        LibraryConfig.fromJsonMap(config.toJsonMap()).highlightColour,
        'green',
      );
    });

    test('a fresh library gets the shipped editor settings', () {
      // T-ML-10: they are the library's own, seeded from these.
      const config = LibraryConfig.defaults;
      expect(config.lineNumbers, isTrue);
      expect(config.editorAutofocus, isFalse);
      expect(config.reminderShowTokens, isFalse);
      expect(config.treeSort, TreeSort.nameAsc);
      expect(config.linkType, LinkType.wikilink);
      expect(config.indentWidth, defaultIndentWidth);
      expect(config.newCardsPerDay, defaultNewCardsPerDay);
      expect(config.editorToolbar, '');
      // #171: the note is a centred column unless someone says otherwise.
      expect(config.readableLineLength, isTrue);
      expect(config.noteColumnWidth, defaultNoteColumnWidth);
      // #70: typewriter mode is asked for, never assumed.
      expect(config.typewriter, isFalse);
      // A note closed after an edit is tidied unless someone says otherwise.
      expect(config.tidyOnClose, isTrue);
      // #326: the sweep is on unless someone turns it off.
      expect(config.cascadeChecklist, isTrue);
    });

    test('cascadeChecklist is on unless the file says false', () {
      bool cascadeOf(Object? raw) =>
          LibraryConfig.fromJsonMap({'cascadeChecklist': raw}).cascadeChecklist;
      expect(LibraryConfig.fromJsonMap(const {}).cascadeChecklist, isTrue);
      expect(cascadeOf(false), isFalse);
      expect(cascadeOf(true), isTrue);
      // A value nobody can read is the default, not "off".
      expect(cascadeOf('no'), isTrue);
      expect(cascadeOf(0), isTrue);
      final off = LibraryConfig.defaults.copyWith(cascadeChecklist: false);
      expect(off.toJsonMap()['cascadeChecklist'], isFalse);
      expect(LibraryConfig.fromJsonMap(off.toJsonMap()), off);
      expect(off, isNot(LibraryConfig.defaults));
    });

    test('tidyOnClose is on unless the file says false', () {
      bool tidyOf(Object? raw) =>
          LibraryConfig.fromJsonMap({'tidyOnClose': raw}).tidyOnClose;
      expect(LibraryConfig.fromJsonMap(const {}).tidyOnClose, isTrue);
      expect(tidyOf(false), isFalse);
      expect(tidyOf(true), isTrue);
      // A value nobody can read is the default, not "off".
      expect(tidyOf('no'), isTrue);
      expect(tidyOf(0), isTrue);
      final off = LibraryConfig.defaults.copyWith(tidyOnClose: false);
      expect(off.toJsonMap()['tidyOnClose'], isFalse);
      expect(LibraryConfig.fromJsonMap(off.toJsonMap()), off);
      expect(off, isNot(LibraryConfig.defaults));
    });

    test('tidyOnClose travels with the library, not the device', () {
      // It decides how the library's files are written, so every device
      // opening the library must read the same answer.
      final off = LibraryConfig.defaults.copyWith(tidyOnClose: false);
      expect(LibraryConfig.deviceKeys, isNot(contains('tidyOnClose')));
      expect(off.libraryJsonMap()['tidyOnClose'], isFalse);
      expect(off.deviceJsonMap().containsKey('tidyOnClose'), isFalse);
    });

    test(
      'the find bar toggles are a device key, none on by default (#1394)',
      () {
        expect(LibraryConfig.defaults.findOptions, '');
        expect(LibraryConfig.deviceKeys, contains('findOptions'));
        final on = LibraryConfig.defaults.copyWith(findOptions: 'regex,word');
        expect(on.deviceJsonMap()['findOptions'], 'regex,word');
        expect(on.libraryJsonMap().containsKey('findOptions'), isFalse);
        expect(LibraryConfig.fromJsonMap(on.toJsonMap()), on);
        expect(
          LibraryConfig.fromJsonMap(const {'findOptions': 3}).findOptions,
          '',
        );
      },
    );

    test(
      'converting HTML on paste is a device key, off by default (#1397)',
      () {
        expect(LibraryConfig.defaults.convertHtmlOnPaste, isFalse);
        expect(LibraryConfig.deviceKeys, contains('convertHtmlOnPaste'));
        final on = LibraryConfig.defaults.copyWith(convertHtmlOnPaste: true);
        expect(on.deviceJsonMap()['convertHtmlOnPaste'], isTrue);
        expect(on.libraryJsonMap().containsKey('convertHtmlOnPaste'), isFalse);
        expect(LibraryConfig.fromJsonMap(on.toJsonMap()), on);
        expect(
          LibraryConfig.fromJsonMap(const {'convertHtmlOnPaste': 'yes'})
              .convertHtmlOnPaste,
          isFalse,
        );
      },
    );

    test(
      'the check boxes of the list are a device key, off by default (#1549)',
      () {
        expect(LibraryConfig.defaults.treeBoxes, isFalse);
        expect(LibraryConfig.deviceKeys, contains('treeBoxes'));
        final on = LibraryConfig.defaults.copyWith(treeBoxes: true);
        expect(on.deviceJsonMap()['treeBoxes'], isTrue);
        expect(on.libraryJsonMap().containsKey('treeBoxes'), isFalse);
        expect(LibraryConfig.fromJsonMap(on.toJsonMap()), on);
        expect(
          LibraryConfig.fromJsonMap(const {'treeBoxes': 1}).treeBoxes,
          isFalse,
        );
      },
    );

    test('smart typography is a library setting, off by default (#1469)', () {
      expect(LibraryConfig.defaults.smartTypography, isFalse);
      expect(LibraryConfig.deviceKeys, isNot(contains('smartTypography')));
      final on = LibraryConfig.defaults.copyWith(smartTypography: true);
      expect(on.libraryJsonMap()['smartTypography'], isTrue);
      expect(LibraryConfig.fromJsonMap(on.toJsonMap()), on);
      expect(
        LibraryConfig.fromJsonMap(const {'smartTypography': 'yes'})
            .smartTypography,
        isFalse,
      );
    });

    test('the Files pane view is a device key, list by default (#727)', () {
      expect(LibraryConfig.defaults.treeView, TreeView.list);
      expect(LibraryConfig.deviceKeys, contains('treeView'));
      final grid = LibraryConfig.defaults.copyWith(treeView: TreeView.grid);
      expect(grid.deviceJsonMap()['treeView'], 'grid');
      expect(grid.libraryJsonMap().containsKey('treeView'), isFalse);
      expect(LibraryConfig.fromJsonMap(grid.toJsonMap()), grid);
      // A value this build does not know is no more informative than a
      // missing key.
      expect(
        LibraryConfig.fromJsonMap(const {'treeView': 'mosaic'}).treeView,
        TreeView.list,
      );
      expect(LibraryConfig.fromJsonMap(const {}).treeView, TreeView.list);
    });

    test('the attachment manager’s view is a device key (#1580)', () {
      expect(LibraryConfig.defaults.attachmentsView, TreeView.list);
      final grid = LibraryConfig.defaults.copyWith(
        attachmentsView: TreeView.grid,
      );
      expect(grid.deviceJsonMap()['attachmentsView'], 'grid');
      expect(grid.libraryJsonMap().containsKey('attachmentsView'), isFalse);
      expect(LibraryConfig.fromJsonMap(grid.toJsonMap()), grid);
      expect(grid, isNot(LibraryConfig.defaults));
      expect(
        LibraryConfig.fromJsonMap(const {'attachmentsView': 'mosaic'})
            .attachmentsView,
        TreeView.list,
      );
    });

    test('the folded todo sections are a device key, Done folded (#1003)', () {
      const config = LibraryConfig.defaults;
      expect(config.todoCollapsedSections, {'done'});
      expect(defaultTodoCollapsedSections, {todoDoneSectionId});
      expect(LibraryConfig.deviceKeys, contains('todoCollapsedSections'));
      final folded = config.copyWith(
        todoCollapsedSections: {'priority.B', 'due.later'},
      );
      // Sorted in the file, so a rebuilt set does not churn it.
      expect(folded.deviceJsonMap()['todoCollapsedSections'], [
        'due.later',
        'priority.B',
      ]);
      expect(
        folded.libraryJsonMap().containsKey('todoCollapsedSections'),
        isFalse,
      );
      expect(LibraryConfig.fromJsonMap(folded.toJsonMap()), folded);
      expect(folded == config, isFalse);
    });

    test('an absent folded-sections key is the default, an empty list is '
        'not', () {
      expect(LibraryConfig.fromJsonMap(const {}).todoCollapsedSections, {
        'done',
      });
      expect(
        LibraryConfig.fromJsonMap(const {'todoCollapsedSections': <String>[]})
            .todoCollapsedSections,
        isEmpty,
      );
      // Written out even when empty, so "all open" survives a round trip.
      final open = LibraryConfig.defaults.copyWith(
        todoCollapsedSections: <String>{},
      );
      expect(open.toJsonMap()['todoCollapsedSections'], isEmpty);
      expect(
        LibraryConfig.fromJsonMap(open.toJsonMap()).todoCollapsedSections,
        isEmpty,
      );
    });

    test('malformed folded-sections values are read leniently', () {
      expect(
        LibraryConfig.fromJsonMap(const {'todoCollapsedSections': 'done'})
            .todoCollapsedSections,
        {'done'},
        reason: 'not a list: the default',
      );
      expect(
        LibraryConfig.fromJsonMap(const {
          'todoCollapsedSections': ['due.none', 3, '', null, 'due.none'],
        }).todoCollapsedSections,
        {'due.none'},
        reason: 'non-strings, blanks and repeats dropped',
      );
    });

    test('the folded sections round trip through the files', () async {
      final lib = await makeLibrary();
      final store = LibraryConfigStore(lib.path);
      final config = LibraryConfig.defaults.copyWith(
        todoCollapsedSections: {'priority.none'},
      );
      await store.write(config);
      expect((await store.read()).todoCollapsedSections, {'priority.none'});
    });

    test('an out-of-range indentWidth is brought into range', () {
      // Clamped rather than defaulted: 1 and 40 are both plausible things
      // to type, and the nearest legal width is closer to what was meant.
      expect(normalizeIndentWidth(1), minIndentWidth);
      expect(normalizeIndentWidth(40), maxIndentWidth);
      expect(normalizeIndentWidth(4), 4);
      expect(normalizeIndentWidth('four'), defaultIndentWidth);
    });

    test('newCardsPerDay is 20 by default, 0 for none, clamped otherwise', () {
      expect(defaultNewCardsPerDay, 20);
      expect(normalizeNewCardsPerDay(null), 20);
      expect(normalizeNewCardsPerDay('many'), 20);
      expect(normalizeNewCardsPerDay(double.nan), 20);
      expect(normalizeNewCardsPerDay(0), 0);
      expect(normalizeNewCardsPerDay(-5), 0);
      expect(normalizeNewCardsPerDay(35), 35);
      expect(normalizeNewCardsPerDay(7.9), 7);
      expect(normalizeNewCardsPerDay(1000000), maxNewCardsPerDay);
      expect(
        LibraryConfig.fromJsonMap(const {'newCardsPerDay': 5}).newCardsPerDay,
        5,
      );
      expect(
        LibraryConfig.defaults
            .copyWith(newCardsPerDay: 0)
            .toJsonMap()['newCardsPerDay'],
        0,
      );
    });

    test("the activity answer is the library's, its writer the device's "
        '(#1576)', () {
      expect(LibraryConfig.defaults.activity, isNull, reason: 'never asked');
      expect(
        LibraryConfig.fromJsonMap(const {'activity': 'yes'}).activity,
        isNull,
      );
      final config = LibraryConfig.defaults.copyWith(
        activity: ActivityChoice(
          on: const {ActivityKind.study},
          since: {ActivityKind.study: DateTime(2026, 3, 10)},
        ),
        activityDevice: 'a1b2c3d4',
      );
      expect(config.libraryJsonMap()['activity'], {
        'reading': {'on': false},
        'study': {'on': true, 'since': '2026-03-10'},
        'words': {'on': false},
      });
      expect(config.libraryJsonMap(), isNot(contains('activityDevice')));
      expect(
        config.deviceJsonMap(),
        containsPair('activityDevice', 'a1b2c3d4'),
      );
      expect(
        LibraryConfig.fromJsonMap({
          ...config.libraryJsonMap(),
          ...config.deviceJsonMap(),
        }),
        config,
      );
    });

    test("the goals are the library's, and what is no number is none "
        '(#1578)', () {
      expect(
        LibraryConfig.defaults.toJsonMap(),
        isNot(contains('activityGoals')),
      );
      final config = LibraryConfig.defaults.copyWith(
        activityGoals: const ActivityGoals(books: 20),
      );
      expect(config.libraryJsonMap()['activityGoals'], {'books': 20});
      expect(LibraryConfig.fromJsonMap(config.libraryJsonMap()), config);
      expect(
        LibraryConfig.fromJsonMap(const {
          'activityGoals': {'books': 'many', 'minutes': -3},
        }).activityGoals,
        const ActivityGoals(),
      );
    });

    test('an out-of-range noteColumnWidth is clamped into range', () {
      expect(normalizeNoteColumnWidth(100), minNoteColumnWidth);
      expect(normalizeNoteColumnWidth(9000), maxNoteColumnWidth);
      expect(normalizeNoteColumnWidth(820), 820);
      expect(normalizeNoteColumnWidth(double.nan), defaultNoteColumnWidth);
      expect(normalizeNoteColumnWidth('wide'), defaultNoteColumnWidth);
    });

    test('an out-of-range treeWidth is clamped into range', () {
      expect(normalizeTreeWidth(50), minTreeWidth);
      expect(normalizeTreeWidth(5000), maxTreeWidth);
      expect(normalizeTreeWidth(400), 400);
      expect(normalizeTreeWidth('wide'), defaultTreeWidth);
    });

    test('an unreadable enum falls back to its default', () {
      final config = LibraryConfig.fromJsonMap(const {
        'treeSort': 'byVibes',
        'linkType': 42,
        'lineNumbers': 'yes',
      });
      expect(config.treeSort, TreeSort.nameAsc);
      expect(config.linkType, LinkType.wikilink);
      expect(config.lineNumbers, isTrue);
    });

    test('the source font round-trips, and an older file reads as mono '
        '(#259)', () {
      // The face the editor shipped in, so a file written before the
      // setting existed opens exactly as it did.
      expect(LibraryConfig.defaults.sourceFont, defaultSourceFont);
      expect(defaultSourceFont, SourceFont.monospace);
      expect(
        LibraryConfig.fromJsonMap(const {}).sourceFont,
        SourceFont.monospace,
      );

      final serif = LibraryConfig.defaults.copyWith(
        sourceFont: SourceFont.serif,
      );
      expect(serif.toJsonMap()['sourceFont'], 'serif');
      final back = LibraryConfig.fromJsonMap(serif.toJsonMap());
      expect(back.sourceFont, SourceFont.serif);
      expect(back, serif);
      expect(serif, isNot(LibraryConfig.defaults));

      // A name this build does not know — a newer build's, or a
      // hand-typed one — is no more informative than a missing key.
      for (final raw in <Object?>['comic sans', 42, true, null]) {
        expect(
          LibraryConfig.fromJsonMap({'sourceFont': raw}).sourceFont,
          defaultSourceFont,
          reason: '$raw',
        );
      }
    });

    test('value equality', () {
      expect(
        const LibraryConfig(
          trashEnabled: false,
          historyVersions: 3,
          quickNotePath: 'q.md',
          listNoteFolder: 'L',
        ),
        const LibraryConfig(
          trashEnabled: false,
          historyVersions: 3,
          quickNotePath: 'q.md',
          listNoteFolder: 'L',
        ),
      );
    });
  });
}
