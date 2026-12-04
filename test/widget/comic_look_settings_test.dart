// Settings → Appearance → Comic appearance (#1420): the sheet the comic's look
// button opens, reached from Settings too, at library scope (there is no
// comic to set), on the same values; and found by the settings search.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/ui/settings.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession controller;

  setUp(() async {
    controller = FakeLibrarySession();
    await controller.open('/fake/library', create: true);
  });

  tearDown(() async {
    await controller.close();
    await controller.dispose();
    ComicLooks.reset();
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

  testWidgets('the row opens the sheet, with no scope to pick, and says '
      'what was picked', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('settings-area-appearance')));
    await tester.pumpAndSettle();
    final row = find.byKey(SettingsKeys.comicLook);
    expect(
      find.descendant(of: row, matching: find.text(AppStrings.comicLookTitle)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: row,
        matching: find.text(
          '${AppStrings.comicModePages} · ${AppStrings.comicDirectionLtr}',
        ),
      ),
      findsOneWidget,
    );

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('comic-look-sheet')), findsOneWidget);
    expect(find.byKey(const Key('comic-look-scope')), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('comic-look-direction')),
        matching: find.text(AppStrings.comicDirectionRtl),
      ),
    );
    await tester.pumpAndSettle();
    expect((await controller.comicLook).direction, ComicDirection.rightToLeft);

    // The sheet closed, the row reads the new direction.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('comic-look-sheet')), findsNothing);
    expect(
      find.descendant(
        of: row,
        matching: find.text(
          '${AppStrings.comicModePages} · ${AppStrings.comicDirectionRtl}',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a stream reads as the stream alone', (tester) async {
    await controller.setComicLook(const ComicLook(mode: ComicMode.stream));
    await pump(tester);
    await tester.tap(find.byKey(const Key('settings-area-appearance')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(SettingsKeys.comicLook),
        matching: find.text(AppStrings.comicModeStream),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the settings search finds it, and lands on its row', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(
      find.byKey(const Key('settings-search-field')),
      'comic',
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text(AppStrings.comicLookTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.comicLookTitle));
    await tester.pumpAndSettle();
    expect(find.byKey(SettingsKeys.comicLook), findsOneWidget);
  });
}
