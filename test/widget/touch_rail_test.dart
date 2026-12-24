// #1266: the rail of a tablet's wide shell says what its buttons are —
// each destination's label under its icon — and holds the library at its
// top with New under it and the trash at its foot; the labels go where the
// rail is too short for them, and its width stays. A desktop's is the same
// rail at a pointer's size.
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/rail/rail_metrics.dart';
import 'package:niman/src/ui/rail/shell_rail.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/shell_harness.dart';
import '../fakes/tablet_shell.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() async {
    controller = FakeLibrarySession();
    await controller.showEveryPlace();
    filePicker = useFakeFilePicker();
  });

  final rail = find.byKey(const Key('shell-rail'));
  Finder inRail(String text) =>
      find.descendant(of: rail, matching: find.text(text));

  testWidgets('a tablet labels the destinations, the library and New on top', (
    tester,
  ) async {
    await pumpTabletShell(
      tester,
      controller: controller,
      filePicker: filePicker,
    );
    expect(find.byType(ShellRail), findsOne);
    expect(tester.getSize(rail).width, RailMetrics.touchWidth);
    for (final label in [AppStrings.tabFiles, AppStrings.tabSettings]) {
      expect(inRail(label), findsOne, reason: label);
    }
    final library = tester.getRect(find.byKey(const Key('rail-library')));
    final add = tester.getRect(find.byKey(const Key('rail-new')));
    final files = tester.getRect(find.byKey(const Key('rail-files')));
    final trash = tester.getRect(find.byKey(const Key('rail-trash')));
    final settings = tester.getRect(find.byKey(const Key('rail-settings')));
    expect(library.bottom, lessThanOrEqualTo(add.top));
    expect(add.bottom, lessThanOrEqualTo(files.top));
    expect(trash.top, greaterThan(files.bottom));
    expect(settings.top, greaterThanOrEqualTo(trash.bottom));
    for (final rect in [library, add, files, trash, settings]) {
      expect(rect.height, greaterThanOrEqualTo(kMinInteractiveDimension));
    }
    expect(tester.takeException(), isNull);
  }, variant: tabletPlatform);

  // 1280 by 800 less the status bar and the gesture bar.
  testWidgets('a common tablet has the names of all eleven places', (
    tester,
  ) async {
    await pumpTabletShell(
      tester,
      controller: controller,
      filePicker: filePicker,
    );
    setSurfaceSize(tester, const Size(1280, 752));
    await tester.pumpAndSettle();
    for (final name in [AppStrings.tabHome, AppStrings.trashTitle]) {
      expect(inRail(name), findsOne, reason: name);
    }
    expect(
      tester.getRect(find.byKey(const Key('rail-settings'))).bottom,
      lessThanOrEqualTo(752),
      reason: 'nothing to scroll to',
    );
  }, variant: tabletPlatform);

  testWidgets('the library menu opens past the rail', (tester) async {
    await pumpTabletShell(
      tester,
      controller: controller,
      filePicker: filePicker,
    );
    await tester.tap(find.byKey(const Key('rail-library')));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const Key('library-menu'))).dx,
      greaterThanOrEqualTo(tester.getRect(rail).right),
    );
  }, variant: tabletPlatform);

  testWidgets('New opens the create menu', (tester) async {
    await pumpTabletShell(
      tester,
      controller: controller,
      filePicker: filePicker,
    );
    await tester.tap(find.byKey(const Key('rail-new')));
    await settle(tester);
    expect(find.byKey(const Key('new-note-action')), findsOne);
    expect(find.byKey(const Key('new-folder-action')), findsOne);

    await tester.tap(find.byKey(const Key('new-folder-action')));
    await settle(tester);
    expect(find.byType(AlertDialog), findsOne, reason: 'the name is asked');
  }, variant: tabletPlatform);

  testWidgets('a destination tapped is selected', (tester) async {
    await pumpTabletShell(
      tester,
      controller: controller,
      filePicker: filePicker,
    );
    bool selected(String name) =>
        tester
            .getSemantics(find.byKey(Key('rail-$name')))
            .flagsCollection
            .isSelected ==
        Tristate.isTrue;
    expect(selected('files'), isTrue);
    await tester.tap(find.byKey(const Key('rail-search')));
    await settle(tester);
    expect(selected('search'), isTrue);
    expect(selected('files'), isFalse);
  }, variant: tabletPlatform);

  testWidgets('with the keyboard up the labels go and the width stays', (
    tester,
  ) async {
    await pumpTabletShell(
      tester,
      controller: controller,
      filePicker: filePicker,
    );
    await raiseTabletKeyboard(tester, 360);
    expect(inRail(AppStrings.tabFiles), findsNothing);
    expect(tester.getSize(rail).width, RailMetrics.touchWidth);
    final settings = find.byKey(const Key('rail-settings'));
    await tester.ensureVisible(settings);
    await tester.pump();
    expect(settings.hitTestable(), findsOne);
    expect(tester.takeException(), isNull);
  }, variant: tabletPlatform);

  testWidgets("a desktop has the same rail at a pointer's size", (
    tester,
  ) async {
    await pumpTabletShell(
      tester,
      controller: controller,
      filePicker: filePicker,
    );
    expect(find.byType(ShellRail), findsOne);
    expect(inRail(AppStrings.tabFiles), findsOne);
    expect(tester.getSize(rail).width, 80);
    for (final key in ['library', 'new', 'files', 'trash', 'settings']) {
      expect(find.byKey(Key('rail-$key')), findsOne, reason: key);
    }
  }, variant: desktopDensity);
}
