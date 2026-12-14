// The Search area of the settings (#1510): the switch for the library's PDFs
// and EPUBs, off by default, and the progress of their reading under it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/books_switch.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/ui/settings_book_search.dart';
import 'package:niman/src/ui/settings_keys.dart';

import '../fakes/fake_library_session.dart';

void main() {
  Future<void> open(WidgetTester tester, FakeLibrarySession controller) async {
    await tester.pumpWidget(
      MaterialApp(home: SettingsBookSearchScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the switch is off, and turning it on is a library setting', (
    tester,
  ) async {
    final controller = FakeLibrarySession();
    await open(tester, controller);
    final toggle = find.descendant(
      of: find.byKey(SettingsKeys.searchBooks),
      matching: find.byType(Switch),
    );
    expect(find.text('Search inside PDFs and books'), findsOneWidget);
    expect(tester.widget<Switch>(toggle).value, isFalse);
    // Nothing is read, so there is no progress to show.
    expect(find.byKey(SettingsKeys.searchBooksProgress), findsNothing);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(controller.searchBooks.value, BooksSwitch.on);
    expect(tester.widget<Switch>(toggle).value, isTrue);
  });

  testWidgets('a switch that arrives from another device redraws it', (
    tester,
  ) async {
    final controller = FakeLibrarySession();
    await open(tester, controller);
    controller.searchBooks.value = BooksSwitch.on;
    await tester.pumpAndSettle();
    final toggle = find.descendant(
      of: find.byKey(SettingsKeys.searchBooks),
      matching: find.byType(Switch),
    );
    expect(tester.widget<Switch>(toggle).value, isTrue);
  });

  testWidgets('the progress says how many were read, and how many could '
      'not be', (tester) async {
    final controller = FakeLibrarySession();
    controller.searchBooks.value = BooksSwitch.on;
    await open(tester, controller);
    final line = find.byKey(SettingsKeys.searchBooksProgress);
    expect(line, findsOneWidget);
    expect(find.text('Books read: 12 / 240'), findsNothing);

    controller.bookProgress.value = const BookCounts(
      waiting: 228,
      read: 11,
      noText: 1,
    );
    await tester.pump();
    expect(find.text('Books read: 12 / 240'), findsOneWidget);

    controller.bookProgress.value = const BookCounts(
      waiting: 200,
      read: 36,
      noText: 2,
      failed: 2,
    );
    await tester.pump();
    expect(
      find.text('Books read: 38 / 240 · Could not be read: 2'),
      findsOneWidget,
    );

    controller.bookProgress.value = const BookCounts();
    await tester.pump();
    expect(find.text('No PDFs or EPUBs in the library'), findsOneWidget);
  });
}
