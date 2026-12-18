// A line over a place's column names the place and carries the view
// pair and the sort control at its right — what is left of the footer the
// column had, New, the sync and the trash being on the rail. It is as tall as
// the panes' tab row beside it (#1134), so the rules under them line up.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/column_header.dart';
import 'package:niman/src/ui/note_tab_bar.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });

  Future<void> pumpShell(WidgetTester tester, {bool ownBar = false}) async {
    setSurfaceSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          windowControllerProvider.overrideWithValue(
            FakeWindowController(customTitleBar: ownBar),
          ),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    await controller.createFolder(parentPath: '', name: 'Inbox');
    await controller.createNote(parentPath: 'Inbox', name: 'idea');
    await controller.createNote(parentPath: '', name: 'alpha');
    await settle(tester);
  }

  final header = find.byKey(const Key('tree-header'));

  testWidgets('it names the place, the tools at its right', (tester) async {
    await pumpShell(tester);
    expect(header, findsOne);
    expect(
      tester.widget<Text>(find.byKey(const Key('tree-header-title'))).data,
      AppStrings.tabFiles,
    );
    final title = tester.getRect(find.byKey(const Key('tree-header-title')));
    final view = tester.getRect(find.byKey(const Key('view-list-toggle')));
    final sort = tester.getRect(find.byKey(const Key('toggle-sort')));
    expect(view.left, greaterThanOrEqualTo(title.right));
    expect(sort.left, greaterThanOrEqualTo(view.right));
    expect(sort.right, lessThanOrEqualTo(tester.getRect(header).right));
    // Nothing of the old footer is left at the foot.
    expect(find.byKey(const Key('tree-footer')), findsNothing);
    expect(find.byKey(const Key('new-item-menu')), findsNothing);
    expect(find.byKey(const Key('open-trash')), findsNothing);
  });

  testWidgets("a title bar of the app's own keeps it", (tester) async {
    await pumpShell(tester, ownBar: true);
    expect(header, findsOne);
    expect(tester.getSize(header).height, NoteTabBar.rowHeight(touch: false));
  }, variant: desktopDensity);

  testWidgets("its rule meets the tab row's", (tester) async {
    await pumpShell(tester);
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
    final row = find.byKey(const Key('pane-tab-row'));
    expect(tester.getRect(header).bottom, tester.getRect(row).bottom);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a large text scale cuts the title, not the row', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Material(
            child: Column(
              children: [
                SizedBox(
                  width: 160,
                  child: ColumnHeader(
                    name: 'tree',
                    title: 'A place with a long name',
                    height: 56,
                    tools: SizedBox(width: 96, height: 40),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(const Key('tree-header'))).height, 56);
  });
}
