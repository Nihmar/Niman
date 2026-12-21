// A library with no note and no folder invites to fill it where its notes
// would be: the pane with no note open on a wide window, beside a tree that
// says there are none, and the Files page on a phone. Only once the index
// is settled, and only while there is nothing: a library with notes, none
// of them open, keeps the launcher.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/db/index_scan.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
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

  Future<void> pump(
    WidgetTester tester, {
    required Size size,
    bool wide = true,
  }) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          if (wide)
            windowControllerProvider.overrideWithValue(
              FakeWindowController(customTitleBar: true),
            ),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
  }

  final invitation = find.byKey(const Key('empty-library'));
  final write = find.byKey(const Key('empty-library-write'));
  final folder = find.byKey(const Key('empty-library-import-folder'));
  final notion = find.byKey(const Key('empty-library-import-notion'));
  final launcher = find.byKey(const Key('launcher-new-note'));

  group('a wide window', () {
    Future<void> pumpWide(WidgetTester tester) =>
        pump(tester, size: const Size(1400, 900));

    testWidgets('invites in the pane, beside a tree that says there is '
        'nothing', (tester) async {
      await pumpWide(tester);
      expect(invitation, findsOne);
      expect(launcher, findsNothing);
      expect(find.text(AppStrings.treeEmpty), findsOne);
      expect(find.text(AppStrings.emptyLibraryTitle), findsOne);
      expect(find.text(AppStrings.emptyLibraryBody), findsOne);
      for (final button in [write, folder, notion]) {
        expect(button, findsOne);
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      }
      // The first is filled, the others tonal.
      final first = tester.widget<FilledButton>(write);
      final second = tester.widget<FilledButton>(folder);
      final scheme = Theme.of(tester.element(write)).colorScheme;
      expect(first.style?.backgroundColor, isNull);
      expect(second.style?.backgroundColor?.resolve({}), isNot(scheme.primary));
    }, variant: desktopDensity);

    testWidgets('the first note is the New note flow', (tester) async {
      await pumpWide(tester);
      await tester.tap(write);
      await settle(tester);
      // Named in place, in the tree, as the tree's own New note is.
      final field = find.descendant(
        of: find.byKey(const Key('tree-create-row')),
        matching: find.byType(TextField),
      );
      expect(field, findsOne);
      await tester.enterText(field, 'first');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      expect(controller.workspace.activePath, 'first.md');
      expect(invitation, findsNothing);
    }, variant: desktopDensity);

    testWidgets('a Notion export is asked for as a .zip', (tester) async {
      await pumpWide(tester);
      await tester.tap(notion);
      await settle(tester);
      expect(filePicker.offeredExtensions, ['zip']);
      expect(invitation, findsOne, reason: 'nothing picked, nothing changed');
    }, variant: desktopDensity);

    testWidgets('goes as soon as the first note exists, and the launcher '
        'is the pane again', (tester) async {
      await pumpWide(tester);
      expect(invitation, findsOne);
      await controller.createNote(parentPath: '', name: 'alpha');
      await settle(tester);
      expect(invitation, findsNothing);
      expect(launcher, findsOne);
      expect(find.text(AppStrings.treeEmpty), findsNothing);
    }, variant: desktopDensity);

    testWidgets('is not shown while the library is still being read', (
      tester,
    ) async {
      controller.indexing = const IndexProgress(file: 'a.md', done: 1, of: 9);
      await pumpWide(tester);
      expect(invitation, findsNothing);
      expect(launcher, findsOne, reason: 'the pane is as it always was');

      controller
        ..indexing = null
        ..notify();
      await settle(tester);
      expect(invitation, findsOne);
    }, variant: desktopDensity);

    testWidgets('scrolls where the window is low, and does not overflow at '
        'twice the text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(tester, size: const Size(1400, 380));
      expect(tester.takeException(), isNull);
      expect(invitation, findsOne);
      await tester.dragUntilVisible(
        notion,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -80),
      );
      expect(tester.takeException(), isNull);
      expect(notion.hitTestable(), findsOne);
    }, variant: desktopDensity);
  });

  testWidgets('a library with notes, none open, keeps its launcher', (
    tester,
  ) async {
    await pump(tester, size: const Size(1400, 900));
    await controller.createNote(parentPath: '', name: 'alpha');
    await settle(tester);
    expect(invitation, findsNothing);
    expect(launcher, findsOne);
  }, variant: desktopDensity);

  group('a phone', () {
    Future<void> pumpPhone(WidgetTester tester) =>
        pump(tester, size: const Size(400, 800), wide: false);

    testWidgets("holds the invitation in the Files page, in the tree's place", (
      tester,
    ) async {
      await pumpPhone(tester);
      expect(invitation, findsOne);
      expect(find.text(AppStrings.treeEmpty), findsNothing);
      for (final button in [write, folder, notion]) {
        expect(button.hitTestable(), findsOne);
      }
      await controller.createNote(parentPath: '', name: 'alpha');
      await settle(tester);
      expect(invitation, findsNothing);
      expect(find.text('alpha.md'), findsOne);
    });

    testWidgets('does not overflow at twice the text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpPhone(tester);
      expect(tester.takeException(), isNull);
      await tester.dragUntilVisible(
        notion,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -80),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
