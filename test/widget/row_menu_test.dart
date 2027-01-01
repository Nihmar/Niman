// The tree row's long-press sheet: what it says it acts on, and the
// order its entries come in.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });

  tearDown(() async {
    await controller.close();
    await controller.dispose();
  });

  Future<void> pumpLibrary(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [librarySessionProvider.overrideWithValue(controller)],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
  }

  /// The vertical position of a menu row, laid out whether or not the
  /// sheet has scrolled it into view.
  double top(WidgetTester tester, String key) =>
      tester.getTopLeft(find.byKey(Key(key))).dy;

  testWidgets('the sheet names the row it was opened from', (tester) async {
    await pumpLibrary(tester);
    await controller.createFolder(parentPath: '', name: 'Books');
    await controller.createNote(parentPath: 'Books', name: 'Nested');
    await settle(tester);
    await tester.tap(noteRow('Books', offstage: true));
    await settle(tester);

    await tester.longPress(noteRow('Nested.md', offstage: true));
    await settle(tester);

    final header = find.byKey(const Key('row-menu-header'));
    expect(header, findsOneWidget);
    expect(
      find.descendant(of: header, matching: find.text('Nested.md')),
      findsOneWidget,
    );
    // The folder it sits in, so a long press one row off is visible as
    // such instead of looking exactly like one that landed right.
    expect(
      find.descendant(of: header, matching: find.text('Books')),
      findsOneWidget,
    );
  });

  testWidgets('a note at the library root says so', (tester) async {
    await pumpLibrary(tester);
    await controller.createNote(parentPath: '', name: 'Loose');
    await settle(tester);

    await tester.longPress(noteRow('Loose.md'));
    await settle(tester);

    expect(
      find.descendant(
        of: find.byKey(const Key('row-menu-header')),
        matching: find.text('Library root'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('on a note, creating is demoted and deleting is last', (
    tester,
  ) async {
    await pumpLibrary(tester);
    await controller.createNote(parentPath: '', name: 'Note');
    await settle(tester);

    await tester.longPress(noteRow('Note.md'));
    await settle(tester);

    // What the menu is opened for most in one row at its head, then what the
    // note is, what the file is and what to make beside it — "here" on a
    // note only ever meant "in the folder it happens to be in" — and the
    // destructive one alone at the bottom.
    for (final key in ['menu-select', 'menu-pin', 'menu-move']) {
      expect(top(tester, key), top(tester, 'menu-rename'), reason: key);
    }
    expect(
      top(tester, 'menu-rename'),
      lessThan(top(tester, 'menu-quick-note')),
    );
    expect(
      top(tester, 'menu-quick-note'),
      lessThan(top(tester, 'menu-new-note')),
    );
    // Delete does not wait for a scroll: it stands under the rows.
    expect(
      tester.getRect(find.byKey(const Key('menu-delete'))).bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(BottomSheet)).bottom),
    );
    // Duplicate is a note's, beside the other file actions (#1100).
    expect(top(tester, 'menu-move'), lessThan(top(tester, 'menu-duplicate')));

    // And it says which folder it means.
    expect(find.text('New note in the same folder'), findsOneWidget);
    expect(find.text('New note here'), findsNothing);
    // The kinds a folder chooses are a folder's: on a note they are not
    // offered, so no "here" is silently the note's own folder (#997).
    expect(find.byKey(const Key('menu-new-audio-note')), findsNothing);
    expect(find.byKey(const Key('menu-new-slides')), findsNothing);
    expect(find.byKey(const Key('menu-new-flashcards')), findsNothing);
    expect(find.byKey(const Key('menu-new-kanban')), findsNothing);
  });

  testWidgets(
    'a book, a web page, a note and a folder offer Convert, a picture '
    'and a PDF do not (#1548)',
    (tester) async {
      await pumpLibrary(tester);
      await controller.seedFile('Dune.epub');
      await controller.seedFile('Page.html');
      await controller.seedFile('Old.HTM');
      await controller.seedFile('photo.png');
      await controller.seedFile('paper.pdf');
      await controller.createFolder(parentPath: '', name: 'Box');
      await controller.createNote(parentPath: '', name: 'Note');
      await settle(tester);

      for (final name in [
        'Dune.epub',
        'Page.html',
        'Old.HTM',
        'Note.md',
        'Box',
      ]) {
        await tester.longPress(noteRow(name));
        await settle(tester);
        expect(
          find.byKey(const Key('menu-convert')),
          findsOneWidget,
          reason: name,
        );
        expect(find.text(AppStrings.convertCommand), findsOneWidget);
        // Among what the file is, before what to make beside it.
        if (name == 'Dune.epub') {
          expect(
            top(tester, 'menu-convert'),
            lessThan(top(tester, 'menu-new-note')),
          );
        }
        await tester.tapAt(Offset.zero);
        await settle(tester);
      }
      for (final name in ['photo.png', 'paper.pdf']) {
        await tester.longPress(noteRow(name));
        await settle(tester);
        expect(
          find.byKey(const Key('menu-convert')),
          findsNothing,
          reason: name,
        );
        await tester.tapAt(Offset.zero);
        await settle(tester);
      }
    },
  );

  testWidgets('on a folder, creating comes first', (tester) async {
    await pumpLibrary(tester);
    await controller.createFolder(parentPath: '', name: 'Books');
    await settle(tester);

    await tester.longPress(noteRow('Books'));
    await settle(tester);

    // Here "here" means inside this folder, which is most of why the
    // menu is opened at all.
    expect(top(tester, 'menu-new-note'), top(tester, 'menu-rename'));
    expect(
      top(tester, 'menu-new-folder'),
      lessThan(top(tester, 'menu-search-folder')),
    );
    // Here "here" is the folder itself, and says so.
    expect(find.text('New note here'), findsOneWidget);
    // The kinds whose folder is the choice, made inside it (#997).
    expect(find.text('New voice note here'), findsOneWidget);
    expect(find.text('New slides here'), findsOneWidget);
    expect(find.text('New flashcards here'), findsOneWidget);
    expect(find.text('New Kanban board here'), findsOneWidget);
    expect(
      top(tester, 'menu-new-audio-note'),
      lessThan(top(tester, 'menu-new-folder')),
    );
    expect(
      top(tester, 'menu-new-slides'),
      lessThan(top(tester, 'menu-new-folder')),
    );
    expect(
      top(tester, 'menu-new-flashcards'),
      lessThan(top(tester, 'menu-new-folder')),
    );
    // A folder has no quick note, no widget pin and no history.
    expect(find.byKey(const Key('menu-quick-note')), findsNothing);
    expect(find.byKey(const Key('menu-history')), findsNothing);
    // And nothing to duplicate: the action copies one file (#1100).
    expect(find.byKey(const Key('menu-duplicate')), findsNothing);
    // But it shows in the file manager as a note does (#1449).
    expect(find.byKey(const Key('menu-open-file-manager')), findsOneWidget);
    // And opens in the file manager itself (#1453).
    expect(find.byKey(const Key('menu-open-default-app')), findsOneWidget);
  });

  testWidgets('Copy path is on a note and a folder, the wikilink on a note '
      '(#1451)', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpLibrary(tester);
    await controller.createFolder(parentPath: '', name: 'Books');
    await controller.createNote(parentPath: 'Books', name: 'Nested');
    await settle(tester);
    await tester.tap(noteRow('Books', offstage: true));
    await settle(tester);

    await tester.longPress(noteRow('Nested.md', offstage: true));
    await settle(tester);
    expect(find.byKey(const Key('menu-copy-path')), findsOneWidget);
    expect(find.byKey(const Key('menu-copy-wikilink')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('menu-copy-wikilink')));
    await tester.tap(find.byKey(const Key('menu-copy-wikilink')));
    await settle(tester);

    await tester.longPress(noteRow('Books', offstage: true));
    await settle(tester);
    expect(find.byKey(const Key('menu-copy-wikilink')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('menu-copy-path')));
    await tester.tap(find.byKey(const Key('menu-copy-path')));
    await settle(tester);
    expect(copied, ['[[Nested]]', 'Books']);
  });

  testWidgets('Duplicate copies the note beside itself', (tester) async {
    await pumpLibrary(tester);
    await controller.createNote(
      parentPath: '',
      name: 'Note',
      content: '# body\n',
    );
    await settle(tester);

    await tester.longPress(noteRow('Note.md'));
    await settle(tester);

    final duplicate = find.byKey(const Key('menu-duplicate'));
    await tester.ensureVisible(duplicate);
    await settle(tester);
    await tester.tap(duplicate);
    await settle(tester);

    expect(controller.contentOf('Note_1.md'), '# body\n');
    expect(noteRow('Note_1.md'), findsOneWidget);
    expect(
      controller.contentOf('Note.md'),
      '# body\n',
      reason: 'the original is untouched',
    );
  });

  testWidgets('deleting is marked as the destructive one', (tester) async {
    await pumpLibrary(tester);
    await controller.createNote(parentPath: '', name: 'Note');
    await settle(tester);

    await tester.longPress(noteRow('Note.md'));
    await settle(tester);

    final tile = tester.widget<ListTile>(find.byKey(const Key('menu-delete')));
    final scheme = Theme.of(
      tester.element(find.byKey(const Key('menu-delete'))),
    ).colorScheme;
    expect(tile.textColor, scheme.error);
    expect(tile.iconColor, scheme.error);
    // And nothing else is.
    final rename = tester.widget<ListTile>(
      find.byKey(const Key('menu-quick-note')),
    );
    expect(rename.textColor, isNull);
  });
}
