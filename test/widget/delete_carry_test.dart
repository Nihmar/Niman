// #717: deleting a PDF or book offers to take its own notes — companions
// and the OCR sidecar — along, and the trash Undo brings them back
// together; nothing to carry, no question. The same from a book's own page
// in the Books, with what is being written there.
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/ui/shelf/book/local_book_page.dart';
import 'package:niman/src/ui/shelf/shelf_library_page.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/fake_library_session.dart';
import '../fakes/phone_nav.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });

  Widget buildApp() => ProviderScope(
    overrides: [librarySessionProvider.overrideWithValue(controller)],
    child: const NimanApp(),
  );

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);
  }

  /// The sidecar of [owner] at the root, as recognition writes it.
  Future<void> seedSidecar(String owner) => controller.seedFile(
    '${owner.substring(0, owner.length - '.pdf'.length)}.ocr.md',
    content: '---\nocr: "[[$owner]]"\n---\n\n## p. 1\n\nRecognized.\n',
  );

  /// The companion of [owner] at the root.
  Future<void> seedCompanion(String owner) => controller.seedFile(
    '$owner - Annotation.md',
    content: '---\nannotates: "[[$owner]]"\n---\n\n## p. 3\n\nA note.\n',
  );

  /// Deletes the root row [name] through its long-press menu, the phone's
  /// way.
  Future<void> deleteRow(WidgetTester tester, String name) async {
    await tester.longPress(noteRow(name, offstage: true));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('menu-delete')),
      100,
      scrollable: find.ancestor(
        of: find.byKey(const Key('menu-delete')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.byKey(const Key('menu-delete')));
    await settle(tester);
  }

  /// Confirms with the notes (the question's own action when there is one,
  /// the plain Delete button otherwise).
  Future<void> confirmDelete(WidgetTester tester) async {
    final carry = find.byKey(const Key('delete-carry-yes'));
    await tester.tap(
      carry.evaluate().isNotEmpty
          ? carry
          : find.widgetWithText(TextButton, AppStrings.actionDelete),
    );
    await settle(tester);
  }

  testWidgets('deleting a PDF carries its notes, and Undo brings them back', (
    tester,
  ) async {
    await open(tester);
    await controller.seedFile('Dune.pdf');
    await seedCompanion('Dune.pdf');
    await seedSidecar('Dune.pdf');
    await settle(tester);

    await deleteRow(tester, 'Dune.pdf');
    // One question, the count on its action, taking the notes emphasised
    // the first time.
    expect(find.text(AppStrings.deleteFileOnly), findsOne);
    expect(find.text(AppStrings.deleteNotesToo(2)), findsOne);
    expect(
      tester.widget(find.byKey(const Key('delete-carry-yes'))),
      isA<FilledButton>(),
    );

    await confirmDelete(tester);
    expect(noteRow('Dune.pdf', offstage: true), findsNothing);
    expect(noteRow('Dune.pdf - Annotation.md', offstage: true), findsNothing);
    expect(noteRow('Dune.ocr.md', offstage: true), findsNothing);
    expect(await controller.ops!.trashItems(), hasLength(3));

    await tester.tap(find.text(AppStrings.actionUndo));
    await settle(tester);
    expect(noteRow('Dune.pdf', offstage: true), findsOne);
    expect(noteRow('Dune.pdf - Annotation.md', offstage: true), findsOne);
    expect(noteRow('Dune.ocr.md', offstage: true), findsOne);
    expect(await controller.ops!.trashItems(), isEmpty);
  });

  // #775: a note that will not go must not leave the file and the notes
  // before it in the trash with no way back.
  testWidgets('a note that fails to delete still leaves an Undo', (
    tester,
  ) async {
    await open(tester);
    await controller.seedFile('Dune.pdf');
    await seedCompanion('Dune.pdf');
    await seedSidecar('Dune.pdf');
    await settle(tester);
    controller.failDeletes.add('Dune.ocr.md');

    await deleteRow(tester, 'Dune.pdf');
    await confirmDelete(tester);
    expect(noteRow('Dune.pdf', offstage: true), findsNothing);
    expect(noteRow('Dune.pdf - Annotation.md', offstage: true), findsNothing);
    expect(noteRow('Dune.ocr.md', offstage: true), findsOne);
    expect(await controller.ops!.trashItems(), hasLength(2));

    await tester.tap(find.text(AppStrings.actionUndo));
    await settle(tester);
    expect(noteRow('Dune.pdf', offstage: true), findsOne);
    expect(noteRow('Dune.pdf - Annotation.md', offstage: true), findsOne);
    expect(await controller.ops!.trashItems(), isEmpty);
    // The failure is still said, after the notice with its Undo.
    expect(find.text(AppStrings.shellActionFailed), findsOne);
  });

  testWidgets('choosing the file alone leaves the notes', (tester) async {
    await open(tester);
    await controller.seedFile('Dune.pdf');
    await seedCompanion('Dune.pdf');
    await settle(tester);

    await deleteRow(tester, 'Dune.pdf');
    await tester.tap(find.byKey(const Key('delete-carry-no')));
    await settle(tester);

    expect(noteRow('Dune.pdf', offstage: true), findsNothing);
    expect(noteRow('Dune.pdf - Annotation.md', offstage: true), findsOne);
    expect(await controller.ops!.trashItems(), hasLength(1));
  });

  testWidgets('cancelling the question deletes nothing', (tester) async {
    await open(tester);
    await controller.seedFile('Dune.pdf');
    await seedCompanion('Dune.pdf');
    await settle(tester);

    await deleteRow(tester, 'Dune.pdf');
    await tester.tap(find.widgetWithText(TextButton, AppStrings.actionCancel));
    await settle(tester);

    expect(noteRow('Dune.pdf', offstage: true), findsOne);
    expect(noteRow('Dune.pdf - Annotation.md', offstage: true), findsOne);
    expect(await controller.ops!.trashItems(), isEmpty);
  });

  testWidgets('the last choice is the one emphasised next time', (
    tester,
  ) async {
    await open(tester);
    await controller.seedFile('Dune.pdf');
    await seedCompanion('Dune.pdf');
    await settle(tester);

    await deleteRow(tester, 'Dune.pdf');
    await tester.tap(find.byKey(const Key('delete-carry-no')));
    await settle(tester);
    expect(await controller.ops!.deleteCarriesNotes, isFalse);

    await controller.seedFile('Emma.pdf');
    await seedCompanion('Emma.pdf');
    await settle(tester);
    await deleteRow(tester, 'Emma.pdf');
    // Remembered: leaving the notes is the emphasised one now.
    expect(
      tester.widget(find.byKey(const Key('delete-carry-no'))),
      isA<FilledButton>(),
    );
    expect(
      tester.widget(find.byKey(const Key('delete-carry-yes'))),
      isA<TextButton>(),
    );
    await tester.tap(find.byKey(const Key('delete-carry-no')));
    await settle(tester);
    expect(noteRow('Emma.pdf', offstage: true), findsNothing);
    expect(noteRow('Emma.pdf - Annotation.md', offstage: true), findsOne);
  });

  testWidgets('a note with no notes of its own still deletes without asking', (
    tester,
  ) async {
    await open(tester);
    await controller.seedFile('Plain.md');
    await settle(tester);

    await deleteRow(tester, 'Plain.md');
    expect(find.byType(AlertDialog), findsNothing);
    expect(noteRow('Plain.md', offstage: true), findsNothing);
  });

  testWidgets("a folder carries its files' companions from outside", (
    tester,
  ) async {
    await open(tester);
    await controller.createFolder(parentPath: '', name: 'Books');
    await controller.seedFile('Books/Dune.pdf');
    await controller.seedFile(
      'Books/Dune.ocr.md',
      content: '---\nocr: "[[Dune.pdf]]"\n---\n\nRecognized.\n',
    );
    await controller.seedFile(
      'Dune notes.md',
      content: '---\nannotates: "[[Books/Dune.pdf]]"\n---\n',
    );
    await settle(tester);

    await deleteRow(tester, 'Books');
    // The sidecar inside is not a choice: it goes with the folder.
    expect(find.text(AppStrings.deleteNotesToo(1)), findsOne);
    // A folder is not "only the file" (#775).
    expect(find.text(AppStrings.deleteFileOnly), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('delete-carry-no')),
        matching: find.text(AppStrings.actionDelete),
      ),
      findsOne,
    );
    await confirmDelete(tester);

    expect(noteRow('Books', offstage: true), findsNothing);
    expect(noteRow('Dune notes.md', offstage: true), findsNothing);
    expect(await controller.ops!.trashItems(), hasLength(2));

    await tester.tap(find.text(AppStrings.actionUndo));
    await settle(tester);
    expect(noteRow('Books', offstage: true), findsOne);
    expect(noteRow('Dune notes.md', offstage: true), findsOne);
  });

  testWidgets('a note that only what is not saved yet makes is asked about', (
    tester,
  ) async {
    await open(tester);
    await controller.seedFile('Dune.pdf');
    await settle(tester);
    ProviderScope.containerOf(tester.element(find.byType(NimanApp)))
        .read(unsavedTrackerProvider)
        .register(
          _Owed(
            p.join(controller.root!, 'Dune.pdf'),
            () => seedCompanion('Dune.pdf'),
          ),
        );

    await deleteRow(tester, 'Dune.pdf');
    expect(find.text(AppStrings.deleteNotesToo(1)), findsOne);
    await confirmDelete(tester);
    expect(await controller.ops!.trashItems(), hasLength(2));
  });

  testWidgets('deleting for good asks once, notes on the same question', (
    tester,
  ) async {
    await open(tester);
    await controller.ops!.setTrashEnabled(enabled: false);
    await controller.seedFile('Dune.pdf');
    await seedSidecar('Dune.pdf');
    await settle(tester);

    await deleteRow(tester, 'Dune.pdf');
    expect(find.text(AppStrings.deleteForeverConfirm('Dune.pdf')), findsOne);
    expect(find.text(AppStrings.deleteNotesToo(1)), findsOne);
    await confirmDelete(tester);

    expect(noteRow('Dune.pdf', offstage: true), findsNothing);
    expect(noteRow('Dune.ocr.md', offstage: true), findsNothing);
  });

  group("from a book's page", () {
    const book = 'Zeno.epub';
    final note = p.url.join(
      defaultAnnotationsFolder,
      'Zeno - ${AppStrings.annotationNoteSuffix}.md',
    );
    final page = find.byType(LocalBookPage);
    final review = find.byKey(const Key('local-book-review'));
    final question = find.byKey(const Key('delete-carry-yes'));

    /// Turns both event loops until [done]; what is awaited is awaited, not
    /// a time.
    Future<void> until(WidgetTester tester, bool Function() done) async {
      final deadline = DateTime.now().add(const Duration(minutes: 1));
      while (!done()) {
        if (DateTime.now().isAfter(deadline)) fail('it never came');
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    /// The library's files that are not in its trash.
    Set<String> there() => {
      for (final path in [book, note])
        if (controller.contentOf(path) != null) path,
    };

    /// The page of a book in the Books, in a window of [size].
    Future<void> openPage(WidgetTester tester, Size size) async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      setSurfaceSize(tester, size);
      final dir = Directory.systemTemp.createTempSync('niman_page_delete_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final db = IndexDatabase(NativeDatabase.memory());
      addTearDown(() => tester.runAsync(db.close));
      final stat = writeTestEpub(
        p.join(dir.path, book),
        chapters: [(path: 'c1.xhtml', body: '<p>Text.</p>')],
        title: 'Zeno',
      ).statSync();
      await tester.runAsync(
        () => db
            .into(db.notes)
            .insert(
              NotesCompanion.insert(
                path: book,
                parent: 0,
                name: book,
                nameKey: nameSortKey(book),
                isDir: false,
                size: stat.size,
                modified: stat.modified,
                created: stat.modified,
              ),
            ),
      );
      final shelf = controller.shelf = LibraryShelf(
        root: dir.path,
        db: db,
        indexChanges: const Stream.empty(),
      );
      addTearDown(shelf.dispose);
      await tester.pumpWidget(buildApp());
      await tester.pump();
      await openLibrary(
        tester,
        filePicker,
        parent: p.dirname(dir.path),
        name: p.basename(dir.path),
      );
      await controller.seedFile(book);
      await settle(tester);
      if (size.width > size.height) {
        await tester.tap(find.byKey(const Key('rail-shelf')));
      } else {
        await openPlace(tester, 'shelf');
      }
      final tile = find.byKey(const Key('shelf-book-$book'));
      await until(tester, () => tile.evaluate().isNotEmpty);
      await tester.tap(tile);
      await until(
        tester,
        () =>
            review.evaluate().isNotEmpty &&
            (tester.widget<TextField>(review).enabled ?? false),
      );
      await tester.pumpAndSettle();
    }

    Future<void> pressDelete(WidgetTester tester) async {
      final menu = find.byKey(const Key('local-book-menu'));
      if (menu.evaluate().isEmpty) {
        await tester.tap(find.byKey(const Key('local-book-delete')));
        return;
      }
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('local-book-menu-delete')));
    }

    for (final size in const [Size(1400, 900), Size(400, 850)]) {
      final wide = '${size.width.round()} wide';

      testWidgets('a review just typed is saved, asked about and brought back, '
          '$wide', (tester) async {
        await openPage(tester, size);
        await tester.enterText(review, 'He quits smoking.');
        await pressDelete(tester);
        await until(tester, () => question.evaluate().isNotEmpty);
        expect(await controller.readNote(note), contains('He quits smoking.'));

        // Turned back: the page is as it was, and the review with it.
        await tester.tap(find.text(AppStrings.actionCancel));
        await tester.pumpAndSettle();
        expect(page, findsOne);
        expect(
          tester.widget<TextField>(review).controller!.text,
          'He quits smoking.',
        );
        expect(there(), {book, note});

        await tester.ensureVisible(review);
        await tester.enterText(review, 'He never quits.');
        await pressDelete(tester);
        await until(tester, () => question.evaluate().isNotEmpty);
        await tester.tap(question);
        await until(tester, () => page.evaluate().isEmpty);
        await tester.pumpAndSettle();
        expect(find.byType(ShelfLibraryPage), findsOne);
        expect(there(), isEmpty);

        // Undo is in reach where the page was opened from, and what the page
        // still had to write has not made the note again.
        await tester.tap(find.text(AppStrings.actionUndo));
        await until(tester, () => there().length == 2);
        await tester.pumpAndSettle();
        expect(there(), {book, note});
        expect(await controller.readNote(note), contains('He never quits.'));
      });
    }

    testWidgets('one with nothing written goes unasked', (tester) async {
      await openPage(tester, const Size(1400, 900));
      await pressDelete(tester);
      await until(tester, () => page.evaluate().isEmpty);
      expect(question, findsNothing);
      expect(there(), isEmpty);
      expect(find.text(AppStrings.movedToTrash), findsOne);
    });

    testWidgets('stays, and says why, with the trash off', (tester) async {
      await openPage(tester, const Size(1400, 900));
      await controller.ops!.setTrashEnabled(enabled: false);
      await pressDelete(tester);
      await until(
        tester,
        () => find.text(AppStrings.shelfTrashOff).evaluate().isNotEmpty,
      );
      expect(page, findsOne);
      expect(there(), {book});
    });

    testWidgets('stays when the book will not go, its review with it', (
      tester,
    ) async {
      await openPage(tester, const Size(1400, 900));
      controller.failDeletes.add(book);
      await pressDelete(tester);
      await until(
        tester,
        () => find.text(AppStrings.shellActionFailed).evaluate().isNotEmpty,
      );
      expect(page, findsOne);
      // The page writes again.
      await tester.enterText(review, 'Still here.');
      FocusManager.instance.primaryFocus!.unfocus();
      await until(
        tester,
        () => controller.contentOf(note)?.contains('Still here.') ?? false,
      );
    });
  });
}

/// Text owed to the file at [path] until it is written.
final class _Owed implements UnsavedNote {
  new(this.path, this._write);

  final Future<void> Function() _write;

  @override
  final String path;

  @override
  bool unsaved = true;

  @override
  String get text => '';

  @override
  Future<void> save() async {
    await _write();
    unsaved = false;
  }
}
