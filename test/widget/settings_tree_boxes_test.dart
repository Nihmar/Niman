// #1549: Settings → Appearance → Checkboxes always visible — a switch on the
// desktops only, off by default, found by the settings search, and kept.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/settings.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession controller;
  final linux = TargetPlatformVariant.only(TargetPlatform.linux);

  setUp(() async {
    controller = FakeLibrarySession();
    await controller.open('/fake/library', create: true);
  });

  tearDown(() async {
    await controller.close();
    await controller.dispose();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SettingsBody(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openAppearance(WidgetTester tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('settings-area-appearance')));
    await tester.pumpAndSettle();
  }

  testWidgets('a desktop switches it, and the library keeps it', (
    tester,
  ) async {
    var told = 0;
    final events = controller.events.listen((_) => told++);
    addTearDown(events.cancel);
    await openAppearance(tester);
    final row = find.byKey(SettingsKeys.treeBoxes);
    expect(
      find.descendant(of: row, matching: find.text(AppStrings.treeBoxesTitle)),
      findsOne,
    );
    final toggle = find.descendant(of: row, matching: find.byType(Switch));
    expect(tester.widget<Switch>(toggle).value, isFalse);
    expect(await controller.treeBoxes, isFalse);

    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(await controller.treeBoxes, isTrue);
    expect(tester.widget<Switch>(toggle).value, isTrue);
    expect(told, greaterThan(0), reason: 'the shell hears of it');
  }, variant: linux);

  testWidgets('a desktop reads it back as it was kept', (tester) async {
    await controller.setTreeBoxes(enabled: true);
    await openAppearance(tester);
    final toggle = find.descendant(
      of: find.byKey(SettingsKeys.treeBoxes),
      matching: find.byType(Switch),
    );
    expect(tester.widget<Switch>(toggle).value, isTrue);
  }, variant: linux);

  testWidgets('the settings search finds it, and lands on its row', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(
      find.byKey(const Key('settings-search-field')),
      'checkboxes',
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text(AppStrings.treeBoxesTitle), findsOne);
    await tester.tap(find.text(AppStrings.treeBoxesTitle));
    await tester.pumpAndSettle();
    expect(find.byKey(SettingsKeys.treeBoxes), findsOne);
  }, variant: linux);

  testWidgets('a phone and a tablet are not offered it', (tester) async {
    await openAppearance(tester);
    expect(find.byKey(SettingsKeys.treeBoxes), findsNothing);
  });

  testWidgets('nor does their settings search find it', (tester) async {
    await pump(tester);
    await tester.enterText(
      find.byKey(const Key('settings-search-field')),
      'checkboxes',
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text(AppStrings.treeBoxesTitle), findsNothing);
  });
}
