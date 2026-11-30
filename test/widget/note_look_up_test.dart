// Look up in the note's editor (#1385): Significato in the word's group of the
// context menu, for the selection or the word at the caret, greyed with
// neither; the panel under the word on a desktop and a sheet on a phone, in
// the library's first spelling language, with *Annotate with the definition*
// greyed and *Copy* working; and Ctrl+D, which a command of the app or a
// formatting action keeps from it.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/dictionary/dictionary_installation.dart';
import 'package:niman/src/dictionary/dictionary_providers.dart';
import 'package:niman/src/dictionary/dictionary_service.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../unit/dictionary/fixture_packs.dart';

// Line 0 is the word looked up; line 2 is empty, with no word to look up.
const String _note = 'caminetti nella stanza\n\n\nacqua\n';

void main() {
  late Directory dir;
  late DictionaryService service;
  late DictionaryInstallation installation;
  late FakeLibrarySession library;

  setUp(() async {
    AppKeyMap.current.value = KeyMap.defaults;
    dir = Directory.systemTemp.createTempSync('niman_note_look');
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
    await library.setSpellDictionaries(['it_IT', 'en_US']);
  });

  tearDown(() async {
    AppKeyMap.current.value = KeyMap.defaults;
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

  /// The note in an editor, as a desktop draws it (a pointer's density) or as
  /// a phone does.
  Future<void> pump(WidgetTester tester, {bool phone = false}) async {
    tester.view
      ..physicalSize = const Size(1600, 900)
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
          theme: ThemeData(visualDensity: phone ? null : VisualDensity.compact),
          home: Scaffold(
            body: NoteView(
              path: '/fake/library/a.md',
              options: const NoteEditorOptions(
                showLineNumbers: false,
                autofocusEditor: false,
              ),
              services: NoteServices(
                libraryRoot: '/fake/library',
                readNote: (_) async => _note,
                writeNote: (_, _) async {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  MarkdownSourceViewState editor(WidgetTester tester) =>
      tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));

  /// A right click on the character at [offset].
  Future<void> rightClickAt(WidgetTester tester, int offset) async {
    await tester.tapAt(
      editor(tester).caretRectAt(offset)!.center,
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
  }

  Future<void> answered(WidgetTester tester) async {
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
      if (find.byKey(const Key('lookup-entries')).evaluate().isNotEmpty) break;
    }
    await tester.pumpAndSettle();
  }

  Finder row(String id) => find.byKey(Key(id));

  VoidCallback? pressed(WidgetTester tester, String id) =>
      tester.widget<InkWell>(row(id)).onTap;

  Future<void> ctrlD(WidgetTester tester) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
  }

  /// A test on the platform whose menu is the desktop's flyout, or the
  /// phone's selection bar: the override is put back before the framework
  /// checks it.
  void onPlatform(
    TargetPlatform platform,
    String name,
    Future<void> Function(WidgetTester tester) body,
  ) {
    testWidgets(name, (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      try {
        await body(tester);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  void desktopTest(
    String name,
    Future<void> Function(WidgetTester tester) body,
  ) => onPlatform(TargetPlatform.windows, name, body);

  void phoneTest(
    String name,
    Future<void> Function(WidgetTester tester) body,
  ) => onPlatform(TargetPlatform.android, name, body);

  group('on a desktop', () {
    desktopTest("the menu holds Look up in the word's group, above the "
        'formats and the clipboard, with its key', (tester) async {
      await pump(tester);
      await rightClickAt(tester, 3);

      expect(row('menu-look-up'), findsOne);
      expect(pressed(tester, 'menu-look-up'), isNotNull);
      expect(
        find.descendant(of: row('menu-look-up'), matching: find.text('Ctrl+D')),
        findsOne,
      );
      final top = tester.getTopLeft(row('menu-look-up')).dy;
      expect(tester.getTopLeft(row('menu-format')).dy, greaterThan(top));
      expect(tester.getTopLeft(row('context-paste')).dy, greaterThan(top));
    });

    desktopTest('the word at the caret is looked up in the first spelling '
        'language, in a panel under the word', (tester) async {
      await pump(tester);
      editor(tester).placeCaret(4);
      await tester.pump();
      final word = editor(tester).caretRectAt(9)!;
      await rightClickAt(tester, 4);
      await tester.tap(row('menu-look-up'));
      await tester.pump();
      await answered(tester);

      expect(
        tester.widget<Text>(find.byKey(const Key('lookup-title'))).data,
        'caminetto',
      );
      final popup = find.byKey(const Key('lookup-popup'));
      expect(popup, findsOne);
      expect(tester.getTopLeft(popup).dy, greaterThanOrEqualTo(word.bottom));
      // A note has no passage to annotate; the definition can be copied.
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('lookup-annotate')))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('lookup-copy')))
            .onPressed,
        isNotNull,
      );
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.tap(find.byKey(const Key('lookup-copy')));
      await tester.pump();
      expect(copied, isNotNull);
      expect(copied, contains('caminetto'));
      await tester.pumpWidget(const SizedBox());
    });

    desktopTest('a selection is what is looked up', (tester) async {
      await pump(tester);
      editor(tester).select(const SelectionModel(anchor: 0, extent: 9));
      await tester.pump();
      await rightClickAt(tester, 9);
      expect(pressed(tester, 'menu-look-up'), isNotNull);
      await tester.tap(row('menu-look-up'));
      await tester.pump();
      await answered(tester);

      expect(
        tester.widget<Text>(find.byKey(const Key('lookup-title'))).data,
        'caminetto',
      );
      await tester.pumpWidget(const SizedBox());
    });

    desktopTest('with no word at the caret and no selection the entry is '
        'greyed, not hidden', (tester) async {
      await pump(tester);
      // Line 2 is empty.
      await rightClickAt(tester, _note.indexOf('\n\n\n') + 2);

      expect(row('menu-look-up'), findsOne);
      expect(pressed(tester, 'menu-look-up'), isNull);
      await tester.tap(row('menu-look-up'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lookup-popup')), findsNothing);
    });

    desktopTest('a selection of spaces has no word either', (tester) async {
      await pump(tester);
      editor(tester).select(const SelectionModel(anchor: 22, extent: 24));
      await tester.pump();
      await rightClickAt(tester, 23);
      expect(pressed(tester, 'menu-look-up'), isNull);
    });

    desktopTest('Ctrl+D looks the word at the caret up', (tester) async {
      await pump(tester);
      await tester.tapAt(editor(tester).caretRectAt(3)!.center);
      await tester.pump();
      await ctrlD(tester);
      await answered(tester);

      expect(
        tester.widget<Text>(find.byKey(const Key('lookup-title'))).data,
        'caminetto',
      );
      expect(find.byKey(const Key('lookup-popup')), findsOne);
      await tester.pumpWidget(const SizedBox());
    });

    desktopTest('Ctrl+D does nothing with no word at the caret', (
      tester,
    ) async {
      await pump(tester);
      await tester.tapAt(
        editor(tester).caretRectAt(_note.indexOf('\n\n\n') + 2)!.center,
      );
      await tester.pump();
      await ctrlD(tester);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('lookup-popup')), findsNothing);
    });

    desktopTest('a command of the app on Ctrl+D keeps it: the editor does '
        'not look up, and the menu does not write the key', (tester) async {
      AppKeyMap.current.value = KeyMap.defaults.withBinding(
        AppCommand.newNote,
        const SingleActivator(LogicalKeyboardKey.keyD, control: true),
      );
      await pump(tester);
      await tester.tapAt(editor(tester).caretRectAt(3)!.center);
      await tester.pump();
      await ctrlD(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lookup-popup')), findsNothing);

      await rightClickAt(tester, 3);
      expect(pressed(tester, 'menu-look-up'), isNotNull);
      expect(
        find.descendant(of: row('menu-look-up'), matching: find.text('Ctrl+D')),
        findsNothing,
      );
    });

    desktopTest('a formatting action on Ctrl+D keeps it too', (tester) async {
      AppKeyMap.current.value = KeyMap.defaults.withEditorBinding(
        ToolbarItem.bold,
        const SingleActivator(LogicalKeyboardKey.keyD, control: true),
      );
      await pump(tester);
      await tester.tapAt(editor(tester).caretRectAt(3)!.center);
      await tester.pump();
      await ctrlD(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lookup-popup')), findsNothing);
    });
  });

  group('on a phone', () {
    /// The words the selection bar shows, in order.
    List<String> bar(WidgetTester tester) => [
      for (final button in tester.widgetList<TextSelectionToolbarTextButton>(
        find.byType(TextSelectionToolbarTextButton),
      ))
        ((button.child as Text).data ?? ''),
    ];

    phoneTest('the bar holds Look up after the clipboard and the '
        'spelling, and the sheet opens on the word', (tester) async {
      await pump(tester, phone: true);
      await tester.longPressAt(editor(tester).caretRectAt(3)!.center);
      await tester.pumpAndSettle();

      final words = bar(tester);
      final look = words.indexOf(AppStrings.lookUpAction);
      expect(look, greaterThan(-1));
      expect(words.indexOf(AppStrings.menuAddLink), greaterThan(look));
      expect(words.indexOf('Copy'), lessThan(look));

      await tester.tap(find.text(AppStrings.lookUpAction));
      await tester.pump();
      await answered(tester);
      expect(find.byKey(const Key('lookup-sheet')), findsOne);
      expect(find.byKey(const Key('lookup-popup')), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(const Key('lookup-title'))).data,
        'caminetto',
      );
      await tester.pumpWidget(const SizedBox());
    });

    phoneTest('with no word the entry stays in the bar, dimmed, and says '
        'what to do', (tester) async {
      await pump(tester, phone: true);
      final at = _note.indexOf('\n\n\n') + 2;
      editor(tester).placeCaret(at);
      await tester.pump();
      await tester.tapAt(editor(tester).caretRectAt(at)!.center);
      await tester.pumpAndSettle();

      final words = bar(tester);
      expect(words, contains(AppStrings.lookUpAction));
      expect(
        words.indexOf(AppStrings.lookUpAction),
        lessThan(words.indexOf(AppStrings.menuAddLink)),
      );
      await tester.tap(find.text(AppStrings.lookUpAction));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.lookUpSelectWord), findsOne);
      expect(find.byKey(const Key('lookup-sheet')), findsNothing);
    });
  });
}
