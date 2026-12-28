// The rename by rules of the marked rows: the names shown as the rules are
// made, the rename itself and its undo, the recipes kept, and the rules read
// from an example, in the dialog of a wide window and on a phone's page.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/rename/rename_file.dart';
import 'package:niman/src/rename/rename_rule.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/rename/rename_editing.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

const _phone = Size(400, 800);
const _wide = Size(1400, 900);

const _names = [
  'bozza (1)',
  'riunione_12-03-2024_budget',
  'riunione_21-05-2024_chiusura trimestre',
  'Visita 3 aprile',
];

void main() {
  test('an undo that cannot start leaves the files renamed, and can be asked '
      'again', () async {
    var free = true;
    final editing = RenameEditing(
      (files: const [RenameFile('a_b.md')], others: const {}),
      (work, {required linking}) async {
        if (free) await work((path, name, {required asIs}) async => name);
        return free;
      },
    );
    addTearDown(editing.dispose);
    await pumpEventQueue();
    await editing.apply();
    expect(editing.result, (renamed: 1, failed: 0));
    free = false;
    await editing.undo();
    expect(editing.stage, RenameStage.done);
    expect(editing.result, (renamed: 1, failed: 0));
    free = true;
    await editing.undo();
    expect(editing.undone, isTrue);
  });

  late FakeLibrarySession session;
  late FakeFilePicker filePicker;

  setUp(() {
    session = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });
  tearDown(() async {
    await session.close();
    await session.dispose();
  });

  Finder key(String name) => find.byKey(Key(name));

  /// The rename of every note of a library, open from the selection's bar.
  Future<void> open(WidgetTester tester, Size size) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(session),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          windowControllerProvider.overrideWithValue(FakeWindowController()),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    for (final name in _names) {
      await session.createNote(parentPath: '', name: name);
    }
    await settle(tester);
    await tester.longPress(noteRow('bozza (1).md'));
    await settle(tester);
    await tester.tap(key('menu-select'));
    await settle(tester);
    await tester.tap(key('selection-select-all'));
    await settle(tester);
    // On a phone it may be behind the bar's More.
    if (key('selection-bar-rename').evaluate().isEmpty) {
      await tester.tap(key('selection-bar-more'));
      await settle(tester);
      await tester.tap(key('marked-menu-rename'));
    } else {
      await tester.tap(key('selection-bar-rename'));
    }
    await settle(tester);
  }

  /// The name the file at [index] is shown to get.
  String shown(WidgetTester tester, int index) => tester
      .widgetList<RichText>(
        find.descendant(
          of: key('rename-row-$index'),
          matching: find.byType(RichText),
        ),
      )
      .map((text) => text.text.toPlainText())
      .elementAt(1);

  Future<void> tap(WidgetTester tester, String name) async {
    await tester.ensureVisible(key(name));
    await tester.pump();
    await tester.tap(key(name));
    await settle(tester);
  }

  Future<void> choose(WidgetTester tester, String field, String value) async {
    await tap(tester, field);
    await tester.tap(key('$field-$value'));
    await settle(tester);
  }

  String said(WidgetTester tester) =>
      tester.widget<Text>(key('rename-said')).data!;

  /// Waits for the file at [index] to be shown as [name]: an expression is
  /// tried on an isolate of its own.
  Future<void> untilShown(WidgetTester tester, int index, String name) async {
    final limit = DateTime.now().add(const Duration(minutes: 1));
    while (shown(tester, index) != name && DateTime.now().isBefore(limit)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump();
    }
    expect(shown(tester, index), name);
  }

  /// Writes [name] as the example at [index].
  Future<void> example(WidgetTester tester, int index, String name) async {
    if (key('rename-example-$index').evaluate().isEmpty) {
      await tap(tester, 'rename-example-toggle-$index');
    }
    await tester.enterText(
      find.descendant(
        of: key('rename-example-$index'),
        matching: find.byType(TextFormField),
      ),
      name,
    );
    await settle(tester);
  }

  Future<Set<String>> paths() async => (await session.byPaths([
    ..._names.map((name) => '$name.md'),
    'Bozza.md',
    '2024-03-12 Riunione budget.md',
    '2024-05-21 Riunione chiusura trimestre.md',
  ])).keys.toSet();

  testWidgets('the names are shown as the rules give them, applied, and all '
      'given back', (tester) async {
    session.linksTo['riunione_12-03-2024_budget.md'] = {8, 9};
    await open(tester, _wide);
    expect(key('rename-dialog'), findsOne);
    expect(shown(tester, 1), '2024-03-12 Riunione budget');
    expect(shown(tester, 3), 'Visita 3 aprile');
    expect(said(tester), 'Links that will follow: 2');
    expect(find.text('Rename · 3'), findsOne);

    await tap(tester, 'rename-apply');
    expect(said(tester), 'Renamed: 3');
    expect(await paths(), {
      'Bozza.md',
      '2024-03-12 Riunione budget.md',
      '2024-05-21 Riunione chiusura trimestre.md',
      'Visita 3 aprile.md',
    });

    await tap(tester, 'rename-undo');
    expect(said(tester), 'The names are back as they were.');
    expect(await paths(), {for (final name in _names) '$name.md'});
    expect(key('rename-apply'), findsOne, reason: 'it can be done again');

    await tap(tester, 'rename-close');
    expect(key('rename-dialog'), findsNothing);
  });

  testWidgets('a file left out keeps its name, and one that is held is told '
      'of', (tester) async {
    session.failRenames.add('riunione_12-03-2024_budget.md');
    await open(tester, _wide);
    await tap(tester, 'rename-take-0');
    expect(find.text('Rename · 2'), findsOne);
    await tap(tester, 'rename-apply');
    expect(said(tester), contains('Renamed: 1'));
    expect(said(tester), contains('Could not finish that action: 1'));
    expect(await paths(), {
      'bozza (1).md',
      'riunione_12-03-2024_budget.md',
      '2024-05-21 Riunione chiusura trimestre.md',
      'Visita 3 aprile.md',
    });
    await tap(tester, 'rename-done');
    expect(find.textContaining('Selected:'), findsNothing);
  });

  testWidgets('it is stopped, and not left, while it runs', (tester) async {
    await open(tester, _wide);
    final gate = session.renameGate = Completer<void>();
    await tester.tap(key('rename-apply'));
    await tester.pump();
    expect(said(tester), '0 / 3');
    final close = tester.widget<IconButton>(key('rename-close'));
    expect(close.onPressed, isNull);
    await tester.tap(key('rename-stop'));
    await tester.pump();
    gate.complete();
    await settle(tester);
    expect(said(tester), 'Renamed: 1');
  });

  testWidgets('under "ask", one question for all the links', (tester) async {
    await session.setLinkUpdate(LinkUpdate.ask);
    // Two files named by one note, and one by that and another.
    session.linksTo.addAll({
      'riunione_12-03-2024_budget.md': {8},
      'bozza (1).md': {8, 9},
    });
    await open(tester, _wide);
    expect(said(tester), 'Links that will follow: 3');
    await tap(tester, 'rename-apply');
    expect(find.textContaining('link to what moved: 2'), findsOne);
    await tester.tap(find.text('Update'));
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(said(tester), 'Renamed: 3');
  });

  testWidgets('rules are added, changed, moved, turned off and taken out', (
    tester,
  ) async {
    await open(tester, _wide);
    await choose(tester, 'rename-recipe', 'empty');
    expect(said(tester), 'No name changes');
    expect(tester.widget<FilledButton>(key('rename-apply')).onPressed, isNull);

    await tap(tester, 'rename-add-find');
    await tester.enterText(key('rename-field-find'), 'riunione');
    await tester.enterText(key('rename-field-replace'), 'Verbale');
    await settle(tester);
    expect(shown(tester, 1), 'Verbale_12-03-2024_budget');

    await tap(tester, 'rename-field-regex');
    await tester.enterText(key('rename-field-find'), '(riun');
    await settle(tester);
    expect(key('rename-find-broken'), findsOne);
    expect(shown(tester, 1), 'riunione_12-03-2024_budget');
    // One that never ends is given up, and said.
    await tester.enterText(key('rename-field-find'), r'^(.+)+!$');
    await settle(tester);
    expect(key('rename-too-slow'), findsOne);
    expect(tester.widget<FilledButton>(key('rename-apply')).onPressed, isNull);
    await tester.enterText(key('rename-field-find'), r'^riunione_(\d+)');
    await tester.enterText(key('rename-field-replace'), r'$1');
    await untilShown(tester, 1, '12-03-2024_budget');
    expect(key('rename-too-slow'), findsNothing);

    await tap(tester, 'rename-field-regex');
    await tester.enterText(key('rename-field-find'), 'riunione');
    await tester.enterText(key('rename-field-replace'), 'riunione X');
    await tap(tester, 'rename-add-template');
    await tester.enterText(key('rename-field-template'), 'X {name}');
    await settle(tester);
    expect(shown(tester, 1), 'X riunione X_12-03-2024_budget');
    // The template first: what is found is then in its words too.
    await tester.enterText(key('rename-field-template'), 'riunione {name}');
    await tap(tester, 'rename-rule-up-1');
    expect(shown(tester, 1), 'riunione X riunione X_12-03-2024_budget');
    await tap(tester, 'rename-rule-on-0');
    expect(shown(tester, 1), 'riunione X_12-03-2024_budget');
    await tap(tester, 'rename-rule-remove-1');
    expect(shown(tester, 1), 'riunione_12-03-2024_budget');
  });

  testWidgets('two files of one name are told apart, or left', (tester) async {
    await open(tester, _wide);
    await choose(tester, 'rename-recipe', 'empty');
    await tap(tester, 'rename-add-template');
    await tester.enterText(key('rename-field-template'), 'Nota');
    await settle(tester);
    expect(
      [for (var row = 0; row < 4; row++) shown(tester, row)],
      ['Nota', 'Nota 2', 'Nota 3', 'Nota 4'],
    );
    expect(find.text('Name taken: numbered'), findsNWidgets(3));
    await choose(tester, 'rename-twins', 'leave');
    expect(find.text('Rename · 1'), findsOne);
    await tap(tester, 'rename-close');
    expect(find.text('Selected: 4'), findsOne, reason: 'nothing was done');
  });

  testWidgets('the rules are kept as a recipe, and taken from them', (
    tester,
  ) async {
    await open(tester, _wide);
    await choose(tester, 'rename-recipe', 'numbered');
    await tap(tester, 'rename-recipe-save');
    await tester.enterText(find.byType(TextField).last, 'Mia');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    final kept = await session.renameRecipes;
    expect(kept.single.name, 'Mia');
    expect(kept.single.rules, contains(isA<NumberRule>()));

    await choose(tester, 'rename-recipe', 'dateFirst');
    await choose(tester, 'rename-recipe', 'own-Mia');
    expect(shown(tester, 0), startsWith('01'));
    await tap(tester, 'rename-recipe-delete');
    expect(await session.renameRecipes, isEmpty);
    expect(shown(tester, 0), startsWith('01'), reason: 'the rules stay');
  });

  testWidgets('one name written by hand gives the rules for the others', (
    tester,
  ) async {
    await open(tester, _wide);
    await tester.tap(find.text('From an example'));
    await settle(tester);
    // The first is there to write on, and is left; the second says more.
    await example(tester, 1, '2024-03-12 Riunione budget');
    await tap(tester, 'rename-example-toggle-0');
    expect(key('rename-example-found'), findsOne);
    expect(shown(tester, 2), '2024-05-21 Riunione chiusura trimestre');

    await tap(tester, 'rename-example-edit');
    expect(key('rename-rule-0'), findsOne);
    expect(shown(tester, 1), '2024-03-12 Riunione budget');
  });

  testWidgets('a name no rule gives is its own file’s alone', (tester) async {
    await open(tester, _wide);
    await tester.tap(find.text('From an example'));
    await settle(tester);
    // Two names with no order or word in common.
    await tap(tester, 'rename-example-toggle-0');
    await example(tester, 1, 'budget 9');
    await example(tester, 2, 'trimestre 7 riunione');
    expect(key('rename-example-none'), findsOne);
    expect(find.text('Rename · 2'), findsOne);
    expect(shown(tester, 3), 'Visita 3 aprile');
  });

  testWidgets('on a phone it is a page: the names over the rules, one rule '
      'open at a time', (tester) async {
    await open(tester, _phone);
    expect(key('rename-dialog'), findsNothing);
    expect(shown(tester, 1), '2024-03-12 Riunione budget');
    expect(
      tester.getTopLeft(key('rename-rows')).dy,
      lessThan(tester.getTopLeft(key('rename-rules')).dy),
    );
    expect(key('rename-field-format'), findsNothing);
    await tap(tester, 'rename-rule-1');
    expect(key('rename-field-format'), findsOne);
    await choose(tester, 'rename-field-format', 'none');
    expect(shown(tester, 1), 'Riunione budget');
    await tap(tester, 'rename-apply');
    expect(said(tester), 'Renamed: 3');
    await tap(tester, 'rename-done');
    expect(key('rename-rows'), findsNothing);
  });
}
