// Settings → Index and search: the switch for the library's PDFs and EPUBs
// (#1510), off by default, with the progress of their reading under it; and
// the two ways of reading the notes into the index again (#493). While one
// runs its row is disabled, so a second tap cannot tear down and delete the
// index the first is opening.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/books_switch.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/ui/settings_index.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

void main() {
  Future<void> open(WidgetTester tester, FakeLibrarySession controller) async {
    await tester.pumpWidget(
      MaterialApp(home: SettingsIndexScreen(controller: controller)),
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

  testWidgets('a second tap during a rebuild does nothing', (tester) async {
    final session = FakeLibrarySession();
    await session.open(p.join('/fake', 'library'), create: false);
    final gate = Completer<void>();
    session.rebuildGate = gate;

    await tester.pumpWidget(
      MaterialApp(home: SettingsIndexScreen(controller: session)),
    );
    await tester.pumpAndSettle();

    final tile = find.descendant(
      of: find.byKey(SettingsKeys.rebuildIndex),
      matching: find.byType(SettingsRowFrame),
    );
    final height = tester.getSize(tile).height;
    await tester.tap(tile);
    await tester.pump();
    expect(session.indexRebuilds, 1);
    expect(
      tester.widget<SettingsRowFrame>(tile).onTap,
      isNull,
      reason: 'the row is disabled while the rebuild runs',
    );
    expect(
      tester.getSize(tile).height,
      height,
      reason: 'the row does not move the one under it',
    );

    await tester.tap(tile);
    await tester.pump();
    expect(session.indexRebuilds, 1, reason: 'the second tap did nothing');

    gate.complete();
    await tester.pumpAndSettle();
    expect(
      tester.widget<SettingsRowFrame>(tile).onTap,
      isNotNull,
      reason: 'the row works again once the rebuild is done',
    );
  });

  testWidgets('a second tap during a re-index does nothing', (tester) async {
    final session = FakeLibrarySession();
    await session.open(p.join('/fake', 'library'), create: false);
    final before = session.rescans;
    final gate = Completer<void>();
    session.rescanGate = gate;

    await tester.pumpWidget(
      MaterialApp(home: SettingsIndexScreen(controller: session)),
    );
    await tester.pumpAndSettle();

    final tile = find.descendant(
      of: find.byKey(SettingsKeys.reindex),
      matching: find.byType(SettingsRowFrame),
    );
    await tester.tap(tile);
    await tester.pump();
    expect(session.rescans, before + 1);
    expect(tester.widget<SettingsRowFrame>(tile).onTap, isNull);

    await tester.tap(tile);
    await tester.pump();
    expect(session.rescans, before + 1, reason: 'the second tap did nothing');

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.reindexDone), findsOneWidget);
    expect(tester.widget<SettingsRowFrame>(tile).onTap, isNotNull);
  });

  // The failure snackbar said the exception's own text, in English, whatever
  // the language: a rebuild that fails says what the re-scan says.
  testWidgets('a failed rebuild says so in the language, not the error', (
    tester,
  ) async {
    final session = FakeLibrarySession();
    await session.open(p.join('/fake', 'library'), create: false);
    session.rebuildError = const FileSystemException('index.db is locked');

    await tester.pumpWidget(
      MaterialApp(home: SettingsIndexScreen(controller: session)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(SettingsKeys.rebuildIndex));
    await tester.pumpAndSettle();

    expect(session.indexRebuilds, 1);
    expect(find.text(AppStrings.reindexFailed), findsOneWidget);
    expect(find.textContaining('index.db is locked'), findsNothing);
  });

  testWidgets('a rebuild goes on when its page is left: back on it the row '
      'is still at work, and how it ended is said', (tester) async {
    final session = FakeLibrarySession();
    await session.open(p.join('/fake', 'library'), create: false);
    final gate = session.rebuildGate = Completer<void>();
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigator, home: const Scaffold()),
    );
    Future<void> openPage() async {
      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => SettingsIndexScreen(controller: session),
        ),
      );
      // The spinner never settles.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await openPage();
    final row = find.byKey(SettingsKeys.rebuildIndex);
    await tester.tap(row);
    await tester.pump();
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(row, findsNothing);

    await openPage();
    await tester.tap(row);
    await tester.pump();
    expect(session.indexRebuilds, 1, reason: 'the row is still at work');
    navigator.currentState!.pop();
    await tester.pumpAndSettle();

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.reindexDone), findsOneWidget);
  });
}
