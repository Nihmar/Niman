// The tree and its right-click menu are drawn for the surface (#296): a
// pointer's theme (Windows, Linux) gets short rows and a tight menu, a
// touch theme keeps the phone's thumb-sized ones.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/shell_row_menu.dart';
import 'package:niman/src/ui/tree.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession session;

  setUp(() => session = FakeLibrarySession());
  tearDown(() async {
    await session.close();
    await session.dispose();
  });

  Future<Set<String>> pumpTree(
    WidgetTester tester,
    VisualDensity density, {
    Set<String> expanded = const <String>{},
    List<String>? selected,
    bool seed = true,
  }) async {
    final toggled = <String>{};
    if (seed) {
      await session.open('/lib', create: false);
      await session.createFolder(parentPath: '', name: 'Docs');
      await session.createNote(parentPath: '', name: 'nota', content: 'x');
    }
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(visualDensity: density),
        home: Scaffold(
          body: NoteTree(
            controller: session,
            selectedPath: null,
            expanded: expanded,
            onToggle: toggled.add,
            onSelect: (note) => selected?.add(note.path),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return toggled;
  }

  /// The row holding [name]: the tree's own `InkWell` around it.
  Rect rowOf(WidgetTester tester, String name) => tester.getRect(
    find.ancestor(of: find.text(name), matching: find.byType(InkWell)).first,
  );

  testWidgets('a pointer gets short rows and names near the edge', (
    tester,
  ) async {
    final toggled = await pumpTree(tester, VisualDensity.compact);
    expect(rowOf(tester, 'nota.md').height, 28);
    // Inset, chevron slot, icon slot.
    expect(tester.getTopLeft(find.text('nota.md')).dx, 4 + 18 + 20);
    // The folder's name lines up with the note's.
    expect(tester.getTopLeft(find.text('Docs')).dx, 4 + 18 + 20);

    // The narrowed chevron still takes the click.
    await tester.tap(find.byIcon(Icons.chevron_right));
    expect(toggled, {'Docs'});
  });

  testWidgets('a touch screen keeps the thumb-sized rows', (tester) async {
    await pumpTree(tester, VisualDensity.standard);
    expect(rowOf(tester, 'nota.md').height, 40);
    expect(tester.getTopLeft(find.text('nota.md')).dx, 48 + 24);
    expect(tester.getTopLeft(find.text('Docs')).dx, 48 + 24);
    // The chevron keeps its thumb-sized target.
    expect(
      tester.getSize(find.widgetWithIcon(IconButton, Icons.chevron_right)),
      const Size(48, 40),
    );
  });

  for (final density in [VisualDensity.compact, VisualDensity.standard]) {
    testWidgets('icons of siblings stand in one column ($density)', (
      tester,
    ) async {
      await pumpTree(tester, density);
      final folder = find.byIcon(Icons.folder_outlined);
      final note = find.byIcon(Icons.description_outlined);
      expect(tester.getCenter(folder).dx, tester.getCenter(note).dx);
      expect(
        tester.getCenter(folder).dx,
        greaterThan(tester.getCenter(find.byIcon(Icons.chevron_right)).dx),
      );
    });
  }

  testWidgets("a folder's icon says whether it is open", (tester) async {
    await pumpTree(tester, VisualDensity.compact);
    expect(find.byIcon(Icons.folder_outlined), findsOne);
    expect(find.byIcon(Icons.folder_open_outlined), findsNothing);

    await pumpTree(
      tester,
      VisualDensity.compact,
      expanded: {'Docs'},
      seed: false,
    );
    expect(find.byIcon(Icons.folder_outlined), findsNothing);
    expect(find.byIcon(Icons.folder_open_outlined), findsOne);
  });

  testWidgets("a tap on a folder's icon is a tap on its row", (tester) async {
    final selected = <String>[];
    final toggled = await pumpTree(
      tester,
      VisualDensity.compact,
      selected: selected,
    );
    await tester.tap(find.text('Docs'));
    await tester.pumpAndSettle();
    final byName = [...selected];
    selected.clear();

    await tester.tap(find.byIcon(Icons.folder_outlined));
    await tester.pumpAndSettle();
    expect(selected, byName);
    expect(selected, ['Docs']);
    expect(toggled, isEmpty);
  });

  Future<void> openMenu(WidgetTester tester, VisualDensity density) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(visualDensity: density),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  showTreeBackgroundMenuAt(context, position: Offset.zero),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  double itemHeight(WidgetTester tester) =>
      tester.getSize(find.byKey(const Key('tree-menu-new-note'))).height;

  testWidgets("a pointer's menu is tight", (tester) async {
    await openMenu(tester, VisualDensity.compact);
    expect(itemHeight(tester), 32);
  });

  testWidgets("a touch screen's menu keeps its items", (tester) async {
    await openMenu(tester, VisualDensity.standard);
    expect(itemHeight(tester), kMinInteractiveDimension);
  });
}
