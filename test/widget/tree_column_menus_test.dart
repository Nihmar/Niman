// The create menu on the rail and the sort menu on the column's header, with
// a pointer (#747, #785): the dense menu padding the tree's row menu has, a
// sort button with a name, and the sort order's check said to a screen
// reader.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/ui/new_shell_items.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/rail/rail_actions.dart';
import 'package:niman/src/ui/rail/shell_rail.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/tree_sort_toggle.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession session;

  setUp(() => session = FakeLibrarySession());
  tearDown(() async {
    await session.close();
    await session.dispose();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        // Pointer-dense, as a desktop's theme is, menus included.
        theme: pointerMenuTheme(
          ThemeData(visualDensity: VisualDensity.compact),
        ),
        home: Scaffold(
          body: Row(
            children: [
              ShellRail(
                destinations: shellDestinations(),
                current: ShellTab.files,
                onDestinationSelected: (_) {},
                actions: RailActions(
                  newItems: (context) => newShellItemEntries(
                    context,
                    session.librarySettings.features.value,
                  ),
                  onNewItem: (_) {},
                  onOpenTrash: () {},
                  onLibraryMenu: (_) {},
                ),
              ),
              Align(
                alignment: Alignment.topLeft,
                child: TreeSortToggle(sort: TreeSort.nameAsc, onSort: (_) {}),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The room between the open menu's edge and its first row, [first].
  double topPadding(WidgetTester tester, Finder first) {
    final menu = find
        .ancestor(of: first, matching: find.byType(Material))
        .first;
    return tester.getTopLeft(first).dy - tester.getTopLeft(menu).dy;
  }

  testWidgets('both menus keep the dense 4 px padding', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('rail-new')));
    await tester.pumpAndSettle();
    expect(
      topPadding(tester, find.byKey(const Key('journal-today-action'))),
      pointerDenseMenuPadding.top,
    );
    await tester.tapAt(const Offset(780, 880));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('toggle-sort')));
    await tester.pumpAndSettle();
    expect(
      topPadding(tester, find.byKey(const Key('sort-name'))),
      pointerDenseMenuPadding.top,
    );
  });

  testWidgets('the sort button is named, and says which order is on', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);

    final sort = find.byKey(const Key('toggle-sort'));
    // Not Flutter's generic "Show menu": the tooltip, which is also what a
    // screen reader is told the button is.
    expect(
      find.descendant(of: sort, matching: find.byTooltip('Sort')),
      findsOne,
    );
    expect(find.byTooltip('Show menu'), findsNothing);

    await tester.tap(sort);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byKey(const Key('sort-name'))),
      isSemantics(hasCheckedState: true, isChecked: true),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('sort-modified'))),
      isSemantics(hasCheckedState: true, isChecked: false),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('sort-ascending'))),
      isSemantics(hasCheckedState: true, isChecked: true),
    );
    semantics.dispose();
  });
}
