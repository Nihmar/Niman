// The open note's ⋮ menu: its entries in groups, a divider between one and
// the next and none at an end, whatever the note leaves out.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/note_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// Opens [menu] and gives its entries' names, a list for each group.
Future<List<List<String>>> _groups(
  WidgetTester tester,
  NoteMenuButton menu,
) async {
  tester.view
    ..physicalSize = const Size(800, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Align(alignment: Alignment.topRight, child: menu),
    ),
  );
  await tester.tap(find.byKey(const Key('note-menu')));
  await tester.pumpAndSettle();
  final groups = <List<String>>[[]];
  for (final element in find.bySubtype<PopupMenuEntry<Object?>>().evaluate()) {
    switch (element.widget) {
      case PopupMenuDivider():
        groups.add([]);
      case PopupMenuItem<NoteMenuAction>(:final value?):
        groups.last.add(value.name);
    }
  }
  return groups;
}

void main() {
  testWidgets('a plain note’s entries are grouped by what they are for', (
    tester,
  ) async {
    expect(
      await _groups(
        tester,
        NoteMenuButton(
          onSelected: (_) {},
          tasks: true,
          readsAloud: true,
          makeFlashcards: true,
        ),
      ),
      [
        ['outline', 'tags', 'links', 'tasks', 'newTask'],
        ['readAloud', 'typewriter', 'cheatsheet'],
        ['format', 'makeFlashcards', 'convert'],
        ['history', 'keepVersion', 'rename', 'move'],
        ['delete'],
      ],
    );
  });

  testWidgets('a deck of slides on a phone leads with its own', (tester) async {
    expect(
      await _groups(
        tester,
        NoteMenuButton(
          onSelected: (_) {},
          slides: true,
          palette: true,
          kindToggle: (icon: Icons.edit_outlined, label: 'Edit'),
        ),
      ),
      [
        ['kindToggle', 'present', 'markdownPreview', 'exportSlides'],
        ['outline', 'tags', 'links'],
        ['palette'],
        ['convert'],
        ['history', 'keepVersion', 'rename', 'move'],
        ['delete'],
      ],
    );
  });

  testWidgets('a file that is no text keeps its own actions, and no divider '
      'for a group it has not', (tester) async {
    expect(
      await _groups(
        tester,
        NoteMenuButton(onSelected: (_) {}, textNote: false),
      ),
      [
        ['rename', 'move'],
        ['delete'],
      ],
    );
  });

  testWidgets('a whiteboard has its versions and none of a text’s entries', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topRight,
          child: NoteMenuButton(
            textNote: false,
            versions: true,
            readsAloud: true,
            onSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('note-menu')));
    await tester.pumpAndSettle();
    for (final name in ['history', 'keepVersion', 'rename', 'move', 'delete']) {
      expect(find.byKey(Key('note-menu-$name')), findsOne);
    }
    for (final name in ['readAloud', 'typewriter', 'format', 'convert']) {
      expect(find.byKey(Key('note-menu-$name')), findsNothing);
    }
  });

  testWidgets('Delete is the error colour in the note menu and a deck’s', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final deck in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topRight,
            child: NoteMenuButton(deck: deck, onSelected: (_) {}),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('note-menu')));
      await tester.pumpAndSettle();
      final item = find.byKey(const Key('note-menu-delete'));
      final scheme = Theme.of(tester.element(item)).colorScheme;
      final label = tester.widget<Text>(
        find.descendant(of: item, matching: find.text(AppStrings.actionDelete)),
      );
      final icon = tester.widget<Icon>(
        find.descendant(of: item, matching: find.byIcon(Icons.delete_outline)),
      );
      expect(label.style?.color, scheme.error, reason: 'deck: $deck');
      expect(icon.color, scheme.error, reason: 'deck: $deck');
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }
  });
}
