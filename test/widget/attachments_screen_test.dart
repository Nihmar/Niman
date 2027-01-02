// #1580: the attachment manager over the shell — a window on a desktop, a page
// on a phone — with its filters, order, name box and two views; what is done
// to one file and to several goes through the tree's own actions.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/attachments/duplicates/duplicate_group.dart';
import 'package:niman/src/attachments/duplicates/duplicate_report.dart';
import 'package:niman/src/attachments/duplicates/duplicate_stop.dart';
import 'package:niman/src/attachments/duplicates/merge_report.dart';
import 'package:niman/src/attachments/library_attachments.dart';
import 'package:niman/src/attachments/thumbnails/attachment_thumbnails.dart';
import 'package:niman/src/attachments/unused/attachment_mention.dart';
import 'package:niman/src/attachments/unused/attachment_mentions.dart';
import 'package:niman/src/attachments/unused/outside_uses.dart';
import 'package:niman/src/attachments/unused/unused_files.dart';
import 'package:niman/src/attachments/unused/unused_verdict.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/library/indexing_status.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/attachments/attachment_row.dart';
import 'package:niman/src/ui/attachments/attachment_tile.dart';
import 'package:niman/src/ui/attachments/attachments_screen.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/shell_harness.dart';

/// What tells the unused files, as a test has it.
final class _Unused implements UnusedFiles {
  new(this._db);

  final IndexDatabase Function() _db;

  /// The files used by something that is no note.
  Set<String> elsewhere = {};

  /// The files a text names, and those a check finds used.
  Map<String, AttachmentMention> named = {};
  Set<String> usedNow = {};
  bool complete = true;

  /// How often it was asked, and the paths of each check.
  int asked = 0;
  final List<List<String>> checks = [];

  @override
  Future<OutsideFiles> outside() async {
    asked++;
    final files = await AttachmentQueries(_db()).byPaths(elsewhere);
    return (
      ids: {for (final file in files.values) file.id},
      complete: complete,
    );
  }

  @override
  Future<MentionsFound> mentions(List<Attachment> files) async => (
    byPath: {for (final file in files) file.path: ?named[file.path]},
    complete: complete,
  );

  @override
  Future<UnusedVerdict> check(List<String> paths) async {
    checks.add(paths);
    final files = await AttachmentQueries(_db()).byPaths(paths);
    final free = [
      for (final file in files.values)
        if (!usedNow.contains(file.path)) file,
    ];
    return UnusedVerdict(
      unused: [
        for (final file in free)
          if (!named.containsKey(file.path)) file,
      ],
      used: usedNow.toList(),
      mentioned: {for (final file in free) file.path: ?named[file.path]},
      complete: complete,
    );
  }

  @override
  Future<bool> stillNamed(String path, {required String instead}) async =>
      false;

  @override
  void dispose() {}
}

const _desktop = Size(1400, 900);
const _phone = Size(390, 844);

/// The pointer's density is a desktop's.
final _linux = TargetPlatformVariant.only(TargetPlatform.linux);

void main() {
  late FakeLibrarySession session;
  late FakeFilePicker filePicker;
  late IndexDatabase db;
  late StreamController<void> changes;
  late _Unused unused;
  late FindDuplicates search;

  Finder key(String name) => find.byKey(Key(name));
  Finder row(String path) => key('attachment-$path');

  setUp(() {
    session = FakeLibrarySession();
    filePicker = useFakeFilePicker();
    db = IndexDatabase(NativeDatabase.memory());
    changes = StreamController<void>.broadcast();
    unused = _Unused(() => db);
    search = ({onProgress, stop}) async => DuplicateReport(groups: const []);
  });
  tearDown(() async {
    session.attachments?.dispose();
    await session.close();
    await session.dispose();
    await changes.close();
    await db.close();
  });

  Future<int> index(String path, {int size = 1, int modified = 0}) => db
      .into(db.notes)
      .insert(
        NotesCompanion.insert(
          path: path,
          parent: 0,
          name: path.split('/').last,
          nameKey: nameSortKey(path.split('/').last),
          isDir: false,
          size: size,
          modified: DateTime.fromMillisecondsSinceEpoch(modified * 1000),
          created: DateTime.fromMillisecondsSinceEpoch(0),
        ),
      );

  Future<void> link(int note, int file) => db
      .into(db.noteLinks)
      .insert(
        NoteLinksCompanion.insert(fromNote: note, toNote: file, kind: 'wiki'),
      );

  /// The app over a library of two notes and five files.
  Future<void> boot(WidgetTester tester, Size size) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(session),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    session.attachments = LibraryAttachments(
      root: session.root!,
      index: (index: db, beside: (write) => write(), changes: changes.stream),
      unused: unused,
      findDuplicates: ({onProgress, stop}) =>
          search(onProgress: onProgress, stop: stop),
      thumbnails: AttachmentThumbnails(
        root: session.root!,
        cacheDirectory: () async => throw const FileSystemException('none'),
      ),
    );
    await session.createFolder(parentPath: '', name: 'assets');
    await session.createFolder(parentPath: '', name: 'Travel');
    final harbour = await index('Harbour.md');
    final islands = await index('Travel/Islands.md');
    await session.seedFile('Harbour.md');
    await session.seedFile('Travel/Islands.md');
    final files = [
      ('assets/ferry.jpg', 4100000, 5),
      ('assets/march.wav', 18200000, 1),
      ('Lease.pdf', 9600000, 2),
      ('assets/fonts.zip', 720000, 3),
      ('assets/old.png', 640000, 4),
    ];
    for (final (path, bytes, modified) in files) {
      final id = await index(path, size: bytes, modified: modified);
      await session.seedFile(path);
      if (path == 'assets/ferry.jpg') {
        await link(harbour, id);
        await link(islands, id);
      }
      if (path == 'assets/march.wav') await link(harbour, id);
    }
    await settle(tester);
  }

  /// The index follows what the session did to its files, as the indexer has
  /// it do.
  Future<void> follow(WidgetTester tester) async {
    for (final note in await db.select(db.notes).get()) {
      if (await session.find(note.path) != null) continue;
      await (db.delete(db.notes)..where((t) => t.id.equals(note.id))).go();
    }
    changes.add(null);
    await settle(tester);
  }

  Future<void> openOnDesktop(WidgetTester tester) async {
    await boot(tester, _desktop);
    await tester.tap(key('rail-library'));
    await settle(tester);
    await tester.tap(key('library-menu-attachments'));
    await settle(tester);
  }

  Future<void> openOnPhone(WidgetTester tester) async {
    await boot(tester, _phone);
    await tester.tap(key('tab-more'));
    await settle(tester);
    await tester.tap(key('more-attachments'));
    await settle(tester);
  }

  /// The files on screen, from the top; rows only.
  List<String> rows(WidgetTester tester) => [
    for (final row in tester.widgetList<AttachmentRow>(
      find.byType(AttachmentRow),
    ))
      row.file.path,
  ];

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await settle(tester);
  }

  /// Lets what was asked end and its notice come, and not go.
  Future<void> notice(WidgetTester tester) async {
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapWith(
    WidgetTester tester,
    LogicalKeyboardKey held,
    Finder what,
  ) async {
    await tester.sendKeyDownEvent(held);
    await tester.tap(what);
    await tester.sendKeyUpEvent(held);
    await settle(tester);
  }

  testWidgets(
    'is a window on a desktop: every file that is no note, the largest first',
    variant: _linux,
    (tester) async {
      await openOnDesktop(tester);
      expect(key('attachments-window'), findsOne);
      expect(rows(tester), [
        'assets/march.wav',
        'Lease.pdf',
        'assets/ferry.jpg',
        'assets/fonts.zip',
        'assets/old.png',
      ]);
      expect(find.text('5 files, 33.3 MB'), findsOne);
      expect(find.text('Used in 2 notes'), findsOne);
      expect(find.text('18.2 MB'), findsOne);
      expect(find.text('720 KB'), findsOne);
      // The book no note names is not called unused: it is read.
      expect(find.text('Not used'), findsNWidgets(2));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
      expect(key('attachments-window'), findsNothing);
    },
  );

  testWidgets(
    'filters by kind and by name, and says the total of what is '
    'listed',
    variant: _linux,
    (tester) async {
      await openOnDesktop(tester);
      await tap(tester, key('attachments-filter-images'));
      expect(rows(tester), ['assets/ferry.jpg', 'assets/old.png']);
      expect(find.text('2 files, 4.7 MB'), findsOne);

      await tap(tester, key('attachments-filter-audio'));
      expect(rows(tester), ['assets/march.wav']);
      await tap(tester, key('attachments-filter-documents'));
      expect(rows(tester), ['Lease.pdf']);
      await tap(tester, key('attachments-filter-other'));
      expect(rows(tester), ['assets/fonts.zip']);

      await tap(tester, key('attachments-filter-all'));
      await tester.enterText(key('attachments-name'), 'FER');
      await tester.pump(const Duration(milliseconds: 250));
      await settle(tester);
      expect(rows(tester), ['assets/ferry.jpg']);
      await tester.enterText(key('attachments-name'), 'nothing');
      await tester.pump(const Duration(milliseconds: 250));
      await settle(tester);
      expect(key('attachments-empty'), findsOne);
      await tap(tester, key('attachments-name-clear'));
      expect(rows(tester), hasLength(5));
    },
  );

  testWidgets('orders by size, date and name', variant: _linux, (tester) async {
    await openOnDesktop(tester);
    await tap(tester, key('attachments-sort'));
    await tap(tester, key('attachments-sort-modified'));
    expect(rows(tester).first, 'assets/ferry.jpg');
    expect(rows(tester).last, 'assets/march.wav');
    await tap(tester, key('attachments-sort'));
    await tap(tester, key('attachments-sort-name'));
    expect(rows(tester).first, 'assets/ferry.jpg');
    expect(rows(tester).last, 'assets/old.png');
  });

  testWidgets(
    'shows a grid too, and the device remembers it',
    variant: _linux,
    (tester) async {
      await openOnDesktop(tester);
      // The tree behind the window has the pair too.
      await tap(
        tester,
        find.descendant(
          of: key('attachments-window'),
          matching: key('view-grid-toggle'),
        ),
      );
      expect(find.byType(AttachmentTile), findsNWidgets(5));
      expect(find.byType(AttachmentRow), findsNothing);
      expect(find.text('2 notes'), findsOne);
      expect(await session.attachmentsView, TreeView.grid);

      await tap(tester, key('floating-window-close'));
      await tap(tester, key('rail-library'));
      await tap(tester, key('library-menu-attachments'));
      expect(find.byType(AttachmentTile), findsNWidgets(5));
    },
  );

  testWidgets(
    'the uses open the notes, and a note opens under the closed '
    'window',
    variant: _linux,
    (tester) async {
      await openOnDesktop(tester);
      await tap(tester, key('attachment-uses-assets/ferry.jpg'));
      expect(key('attachment-use-Harbour.md'), findsOne);
      expect(find.text('Travel/Islands'), findsOne);
      await tap(tester, key('attachment-use-Harbour.md'));
      expect(find.byType(AttachmentsScreen), findsNothing);
      expect(find.text('Harbour'), findsWidgets);
    },
  );

  testWidgets("a file's menu has what the issue lists", variant: _linux, (
    tester,
  ) async {
    await openOnDesktop(tester);
    await tester.tap(row('assets/ferry.jpg'), buttons: kSecondaryButton);
    await settle(tester);
    for (final action in [
      'open',
      'uses',
      'rename',
      'move',
      'copyLink',
      'reveal',
      'select',
      'delete',
    ]) {
      expect(key('attachment-menu-$action'), findsOne, reason: action);
    }
    await tap(tester, key('attachment-menu-rename'));
    await tester.enterText(dialogField(), 'boat.jpg');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(await session.find('assets/ferry.jpg'), isNull);
  });

  testWidgets('a name that is taken is refused, in words', variant: _linux, (
    tester,
  ) async {
    await openOnDesktop(tester);
    await session.seedFile('assets/boat.jpg');
    await tap(tester, key('attachment-more-assets/ferry.jpg'));
    await tap(tester, key('attachment-menu-rename'));
    await tester.enterText(dialogField(), 'boat.jpg');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await notice(tester);
    expect(find.byType(SnackBar), findsOne);
    expect(await session.find('assets/ferry.jpg'), isNotNull);
  });

  testWidgets(
    'several files are selected with Ctrl and Shift, counted with '
    'what they take, and deleted with one Undo',
    variant: _linux,
    (tester) async {
      await openOnDesktop(tester);
      final before = tester.getRect(row('assets/old.png'));
      await tapWith(
        tester,
        LogicalKeyboardKey.controlLeft,
        row('assets/ferry.jpg'),
      );
      expect(find.text('Selected: 1 · 4.1 MB'), findsOne);
      await tapWith(
        tester,
        LogicalKeyboardKey.shiftLeft,
        row('assets/old.png'),
      );
      expect(find.text('Selected: 3 · 5.5 MB'), findsOne);
      // The bar is over the foot: no row moved for it.
      expect(tester.getRect(row('assets/old.png')), before);

      await tester.tap(key('attachments-selected-delete'));
      await notice(tester);
      expect(key('attachments-selection'), findsNothing);
      expect(await session.find('assets/ferry.jpg'), isNull);
      final undo = tester
          .widget<SnackBarAction>(find.byType(SnackBarAction))
          .onPressed;
      await follow(tester);
      expect(rows(tester), ['assets/march.wav', 'Lease.pdf']);
      undo();
      await settle(tester);
      expect(await session.find('assets/ferry.jpg'), isNotNull);
      expect(await session.find('assets/fonts.zip'), isNotNull);
      expect(await session.find('assets/old.png'), isNotNull);
    },
  );

  testWidgets(
    'Ctrl+A takes what is listed, Esc ends the selection and then '
    'the window',
    variant: _linux,
    (tester) async {
      await openOnDesktop(tester);
      await tap(tester, key('attachments-filter-images'));
      await tapWith(
        tester,
        LogicalKeyboardKey.controlLeft,
        row('assets/old.png'),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settle(tester);
      expect(find.text('Selected: 2 · 4.7 MB'), findsOne);

      // Another filter keeps what it lists of them, here none.
      await tap(tester, key('attachments-filter-audio'));
      expect(key('attachments-selection'), findsNothing);
      await tapWith(
        tester,
        LogicalKeyboardKey.controlLeft,
        row('assets/march.wav'),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
      expect(key('attachments-selection'), findsNothing);
      expect(key('attachments-window'), findsOne);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
      expect(key('attachments-window'), findsNothing);
    },
  );

  testWidgets('follows the index: a file changed elsewhere is read again', (
    tester,
  ) async {
    await openOnDesktop(tester);
    await (db.update(db.notes)..where((t) => t.path.equals('assets/old.png')))
        .write(const NotesCompanion(size: Value(50000000)));
    changes.add(null);
    await settle(tester);
    expect(rows(tester).first, 'assets/old.png');
  }, variant: _linux);

  group('the unused files', () {
    Future<void> openUnused(WidgetTester tester) async {
      await openOnDesktop(tester);
      await tap(tester, key('attachments-filter-unused'));
    }

    testWidgets(
      'are those nothing uses, counted on their chip; a book never '
      'is, and one the tasks use says so',
      variant: _linux,
      (tester) async {
        unused.elsewhere = {'assets/fonts.zip'};
        await openOnDesktop(tester);
        expect(find.text('Unused 1'), findsOne);
        expect(find.text('Used outside the notes'), findsOne);
        expect(find.text('Not used'), findsOne);

        await tap(tester, key('attachments-filter-unused'));
        expect(rows(tester), ['assets/old.png']);
        expect(find.text('No use found'), findsOne);
        expect(find.text('1 unused file, 640 KB'), findsOne);
        expect(key('attachments-unused-foot'), findsOne);
        expect(key('attachments-check-first'), findsNothing);
      },
    );

    testWidgets('that a text names are apart, with the note, which opens', (
      tester,
    ) async {
      unused.named = {
        'assets/fonts.zip': const AttachmentMention.inText('Travel/Islands.md'),
      };
      await openUnused(tester);
      expect(rows(tester), ['assets/old.png', 'assets/fonts.zip']);
      expect(
        tester.getTopLeft(key('attachments-check-first')).dy,
        greaterThan(tester.getTopLeft(row('assets/old.png')).dy),
      );
      expect(find.text('Named in Travel/Islands'), findsOne);
      await tap(tester, key('attachment-named-assets/fonts.zip'));
      expect(find.byType(AttachmentsScreen), findsNothing);
      expect(find.text('Islands'), findsWidgets);
    }, variant: _linux);

    testWidgets(
      'are not told while the library is being read, and are as '
      'soon as it was',
      variant: _linux,
      (tester) async {
        IndexingStatus.contentOwed.value = true;
        addTearDown(() => IndexingStatus.contentOwed.value = false);
        await openUnused(tester);
        expect(find.text('Unused'), findsOne);
        expect(rows(tester), isEmpty);
        expect(find.text(AppStrings.attachmentsUnusedWait), findsOne);
        expect(unused.asked, 0);

        IndexingStatus.contentOwed.value = false;
        await settle(tester);
        expect(rows(tester), hasLength(2));
        expect(find.text('Unused 2'), findsOne);
      },
    );

    testWidgets('are not told when something could not be read', (
      tester,
    ) async {
      unused.complete = false;
      await openUnused(tester);
      expect(rows(tester), isEmpty);
      expect(find.text(AppStrings.attachmentsUnusedUnread), findsOne);
    }, variant: _linux);

    testWidgets(
      'go to the trash together with one Undo, once looked at '
      'again',
      variant: _linux,
      (tester) async {
        await openUnused(tester);
        await tapWith(
          tester,
          LogicalKeyboardKey.controlLeft,
          row('assets/fonts.zip'),
        );
        await tap(tester, key('attachments-select-all'));
        expect(find.text('Selected: 2 · 1.4 MB'), findsOne);
        final walked = session.rescanGate = Completer<void>();
        await tester.tap(key('attachments-selected-delete'));
        await notice(tester);
        // The library is walked first: a note may have changed unseen.
        expect(key('attachments-checking'), findsOne);
        expect(unused.checks, isEmpty);
        walked.complete();
        await notice(tester);
        expect(key('attachments-checking'), findsNothing);
        expect(unused.checks, [
          unorderedEquals(['assets/fonts.zip', 'assets/old.png']),
        ]);
        expect(await session.find('assets/fonts.zip'), isNull);
        expect(await session.find('assets/old.png'), isNull);
        final undo = tester
            .widget<SnackBarAction>(find.byType(SnackBarAction))
            .onPressed;
        await follow(tester);
        expect(find.text(AppStrings.attachmentsUnusedNone), findsOne);
        undo();
        await settle(tester);
        expect(await session.find('assets/fonts.zip'), isNotNull);
        expect(await session.find('assets/old.png'), isNotNull);
      },
    );

    testWidgets(
      'that got a use since, or that a text turns out to name, are '
      'kept and counted',
      variant: _linux,
      (tester) async {
        await index('assets/third.bin', size: 10);
        await openUnused(tester);
        await tapWith(
          tester,
          LogicalKeyboardKey.controlLeft,
          row('assets/fonts.zip'),
        );
        await tap(tester, key('attachments-select-all'));
        unused
          ..usedNow = {'assets/fonts.zip'}
          ..named = {'assets/third.bin': const AttachmentMention.inTrash()};
        await tester.tap(key('attachments-selected-delete'));
        await notice(tester);
        expect(await session.find('assets/old.png'), isNull);
        expect(await session.find('assets/fonts.zip'), isNotNull);
        expect(find.textContaining(AppStrings.attachmentsKept(2)), findsOne);
      },
    );

    testWidgets(
      'to check first are left out of Select all, and go when '
      'chosen themselves',
      variant: _linux,
      (tester) async {
        unused.named = {'assets/fonts.zip': const AttachmentMention.inTrash()};
        await openUnused(tester);
        expect(find.text('Named in a note in the trash'), findsOne);
        await tapWith(
          tester,
          LogicalKeyboardKey.controlLeft,
          row('assets/old.png'),
        );
        await tap(tester, key('attachments-select-all'));
        expect(find.text('Selected: 1 · 640 KB'), findsOne);
        await tap(tester, row('assets/fonts.zip'));
        await tester.tap(key('attachments-selected-delete'));
        await notice(tester);
        expect(await session.find('assets/fonts.zip'), isNull);
        expect(await session.find('assets/old.png'), isNull);
      },
    );

    testWidgets(
      'deleted from its menu, one a text turns out to name is told of first',
      variant: _linux,
      (tester) async {
        await openUnused(tester);
        expect(key('attachments-check-first'), findsNothing);
        unused.named = {
          'assets/old.png': const AttachmentMention.inText('Harbour.md'),
        };
        await tap(tester, key('attachment-more-assets/old.png'));
        await tester.tap(key('attachment-menu-delete'));
        await notice(tester);
        expect(find.text(AppStrings.attachmentsKept(1)), findsOne);
        expect(await session.find('assets/old.png'), isNotNull);
        expect(key('attachments-check-first'), findsOne);
        await settle(tester);

        await tap(tester, key('attachment-more-assets/old.png'));
        await tester.tap(key('attachment-menu-delete'));
        await notice(tester);
        expect(await session.find('assets/old.png'), isNull);
      },
    );

    testWidgets('stay when the check could not be made whole', (tester) async {
      await openUnused(tester);
      unused.complete = false;
      await tap(tester, key('attachment-more-assets/old.png'));
      await tester.tap(key('attachment-menu-delete'));
      await notice(tester);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(AppStrings.attachmentsUnusedUnread),
        ),
        findsOne,
      );
      expect(await session.find('assets/old.png'), isNotNull);
    }, variant: _linux);

    testWidgets(
      'are lost with the trash off, once one question said how '
      'many',
      variant: _linux,
      (tester) async {
        await openUnused(tester);
        await session.setTrashEnabled(enabled: false);
        await tapWith(
          tester,
          LogicalKeyboardKey.controlLeft,
          row('assets/old.png'),
        );
        await tap(tester, key('attachments-select-all'));
        await tap(tester, key('attachments-selected-delete'));
        expect(find.text('Delete 2 files for good (1.4 MB)?'), findsOne);
        await tap(tester, find.text(AppStrings.actionCancel));
        expect(await session.find('assets/old.png'), isNotNull);

        await tap(tester, key('attachments-selected-delete'));
        unused.usedNow = {'assets/fonts.zip'};
        await tester.tap(key('attachments-delete-confirm'));
        await notice(tester);
        expect(await session.find('assets/old.png'), isNull);
        // Used by the time the question was answered.
        expect(await session.find('assets/fonts.zip'), isNotNull);
        expect(find.byType(SnackBarAction), findsNothing);
      },
    );
  });

  group('the duplicates', () {
    /// The three old pictures, one of them in two notes, as a search has them.
    Future<DuplicateReport> threeAlike({int unread = 0}) async {
      final files = await AttachmentQueries(db)
          .byPaths(['assets/ferry.jpg', 'Travel/ferry 2.jpg', 'ferry 3.jpg']);
      return DuplicateReport(
        groups: [DuplicateGroup(files.values)],
        unread: unread,
      );
    }

    Future<void> openDuplicates(WidgetTester tester) async {
      await openOnDesktop(tester);
      for (final path in ['Travel/ferry 2.jpg', 'ferry 3.jpg']) {
        await index(path, size: 4100000, modified: 9);
        await session.seedFile(path);
      }
      await tap(tester, key('attachments-filter-duplicates'));
    }

    testWidgets(
      'are looked for by hand, with the files read so far and a '
      'Stop',
      variant: _linux,
      (tester) async {
        final found = Completer<DuplicateReport>();
        late void Function(int, int) progress;
        late DuplicateStop asked;
        search = ({onProgress, stop}) {
          progress = onProgress!;
          asked = stop!;
          return found.future;
        };
        await openDuplicates(tester);
        expect(find.text('Duplicates'), findsOne);
        expect(find.text(AppStrings.attachmentsDuplicatesHint), findsOne);
        // The groups have an order and a shape of their own.
        expect(
          tester
              .widget<PopupMenuButton<Object?>>(
                find.byWidgetPredicate(
                  (widget) =>
                      widget is PopupMenuButton &&
                      widget.key == const Key('attachments-sort'),
                ),
              )
              .enabled,
          isFalse,
        );

        await tester.tap(key('duplicates-find'));
        await tester.pump();
        progress(12, 60);
        await tester.pump();
        expect(find.text('Reading 12 of 60 files'), findsOne);
        expect(find.text(AppStrings.attachmentsDuplicatesHint), findsOne);
        await tester.tap(key('duplicates-stop'));
        expect(asked.isAsked, isTrue);
        found.complete(await threeAlike(unread: 2));
        await settle(tester);
        expect(find.text('Duplicates 1'), findsOne);
        expect(find.text('1 group, 8.2 MB to gain'), findsOne);
        expect(find.text('3 identical files, 4.1 MB each'), findsOne);
        expect(find.text('Frees 8.2 MB'), findsOne);
        expect(find.text(AppStrings.attachmentsUnread(2)), findsOne);
      },
    );

    testWidgets('may be none, or not be found', (tester) async {
      await openDuplicates(tester);
      await tap(tester, key('duplicates-find'));
      expect(find.text(AppStrings.attachmentsDuplicatesNone), findsOne);
      expect(find.text('Duplicates 0'), findsOne);

      search = ({onProgress, stop}) async => throw StateError('gone');
      await tap(tester, key('duplicates-find'));
      expect(find.text(AppStrings.shellActionFailed), findsOne);
    }, variant: _linux);

    testWidgets(
      'become one file: the most used unless another is picked; '
      'the group goes, and one Undo has it all back',
      variant: _linux,
      (tester) async {
        search = ({onProgress, stop}) => threeAlike();
        await openDuplicates(tester);
        await tap(tester, key('duplicates-find'));
        String kept() => tester
            .widget<RadioGroup<String>>(find.byType(RadioGroup<String>))
            .groupValue!;
        expect(kept(), 'assets/ferry.jpg');
        await tap(tester, key('duplicate-file-ferry 3.jpg'));
        expect(kept(), 'ferry 3.jpg');
        // A note comes to use another of them: it is first, and not the pick.
        final second = (await AttachmentQueries(
          db,
        ).byPaths(['Travel/ferry 2.jpg'])).values.single.id;
        for (final name in ['One.md', 'Two.md', 'Three.md']) {
          await session.seedFile(name);
          await link(await index(name), second);
        }
        await follow(tester);
        expect(key('duplicate-Travel/ferry 2.jpg'), findsOne);
        expect(kept(), 'ferry 3.jpg');

        var undone = 0;
        session.mergeReport = MergeReport(
          trashed: const ['assets/ferry.jpg', 'Travel/ferry 2.jpg'],
          rewritten: const ['Harbour.md'],
          undo: () async {
            undone++;
            return const MergeUndone(
              restored: ['assets/ferry.jpg'],
              lost: ['Travel/ferry 2.jpg'],
            );
          },
        );
        await tester.tap(key('duplicate-keep-Travel/ferry 2.jpg'));
        await notice(tester);
        expect(session.merges.single.$2, 'ferry 3.jpg');
        expect(session.merges.single.$1, hasLength(3));
        expect(session.rescans, 1);
        expect(find.text('Moved to trash: 2'), findsOne);
        final undo = tester
            .widget<SnackBarAction>(find.byType(SnackBarAction))
            .onPressed;

        await session.delete('assets/ferry.jpg');
        await session.delete('Travel/ferry 2.jpg');
        await follow(tester);
        expect(find.byType(RadioGroup<String>), findsNothing);
        expect(find.text('Duplicates 0'), findsOne);

        undo();
        await notice(tester);
        expect(undone, 1);
        expect(find.text(AppStrings.attachmentsUndoLeft(1)), findsOne);
      },
    );

    testWidgets('that something still names stay, and it is said why', (
      tester,
    ) async {
      search = ({onProgress, stop}) => threeAlike();
      await openDuplicates(tester);
      await tap(tester, key('duplicates-find'));
      session.mergeReport = MergeReport(
        stayed: const {
          'ferry 3.jpg': MergeStay.linkNotRewritten,
          'Travel/ferry 2.jpg': MergeStay.stillNamed,
        },
      );
      await tap(tester, key('duplicate-keep-assets/ferry.jpg'));
      expect(key('attachments-stayed'), findsOne);
      expect(find.text(AppStrings.attachmentStayLink), findsOne);
      expect(find.text(AppStrings.attachmentStayNamed), findsOne);
      expect(find.byType(SnackBar), findsNothing);
      await tap(tester, find.text(AppStrings.actionOk));
      expect(key('duplicate-assets/ferry.jpg'), findsOne);
    }, variant: _linux);

    testWidgets('are lost with the trash off, once asked', (tester) async {
      search = ({onProgress, stop}) => threeAlike();
      await openDuplicates(tester);
      await session.setTrashEnabled(enabled: false);
      await tap(tester, key('duplicates-find'));
      await tap(tester, key('duplicate-keep-assets/ferry.jpg'));
      expect(find.text('Delete 2 files for good (8.2 MB)?'), findsOne);
      await tap(tester, find.text(AppStrings.actionCancel));
      expect(session.merges, isEmpty);

      await tap(tester, key('duplicate-keep-assets/ferry.jpg'));
      await tester.tap(key('attachments-delete-confirm'));
      await notice(tester);
      expect(session.merges, hasLength(1));
      expect(find.byType(SnackBarAction), findsNothing);
    }, variant: _linux);

    testWidgets('are searched by name, the picked one still picked', (
      tester,
    ) async {
      search = ({onProgress, stop}) => threeAlike();
      await openDuplicates(tester);
      await tap(tester, key('duplicates-find'));
      await tester.enterText(key('attachments-name'), 'march');
      await tester.pump(const Duration(milliseconds: 250));
      await settle(tester);
      expect(key('duplicate-assets/ferry.jpg'), findsNothing);
      await tester.enterText(key('attachments-name'), 'ferry 3');
      await tester.pump(const Duration(milliseconds: 250));
      await settle(tester);
      expect(key('duplicate-assets/ferry.jpg'), findsOne);
    }, variant: _linux);
  });

  group('on a phone', () {
    testWidgets('has the unused and the duplicates before the kinds, and '
        'room for a group', (tester) async {
      await openOnPhone(tester);
      double at(String filter) =>
          tester.getTopLeft(key('attachments-filter-$filter')).dx;
      expect(at('unused'), lessThan(at('duplicates')));
      expect(at('duplicates'), lessThan(at('images')));
      final files = await AttachmentQueries(db)
          .byPaths(['assets/ferry.jpg', 'assets/old.png']);
      search = ({onProgress, stop}) async =>
          DuplicateReport(groups: [DuplicateGroup(files.values)]);
      await tap(tester, key('attachments-filter-duplicates'));
      await tap(tester, key('duplicates-find'));
      expect(key('duplicate-assets/ferry.jpg'), findsOne);
      expect(tester.takeException(), isNull);
      await tap(tester, key('attachments-filter-unused'));
      expect(rows(tester), ['assets/fonts.zip', 'assets/old.png']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('opens the note that names a file from its menu', (
      tester,
    ) async {
      unused.named = {
        'assets/fonts.zip': const AttachmentMention.inText('Travel/Islands.md'),
      };
      await openOnPhone(tester);
      await tap(tester, key('attachments-filter-unused'));
      await tester.longPress(row('assets/fonts.zip'));
      await settle(tester);
      expect(
        find.descendant(
          of: key('attachment-menu-uses'),
          matching: find.text('Named in Travel/Islands'),
        ),
        findsOne,
      );
      await tap(tester, key('attachment-menu-uses'));
      expect(find.byType(AttachmentsScreen), findsNothing);
      expect(
        tester.widget<NoteView>(find.byType(NoteView)).path,
        endsWith('Travel/Islands.md'),
      );
    });

    testWidgets('is a page, opened from More', (tester) async {
      await openOnPhone(tester);
      expect(find.byType(AttachmentsScreen), findsOne);
      expect(key('attachments-window'), findsNothing);
      expect(find.text('5 files, 33.3 MB'), findsOne);
      // The uses are under the name, in the folder's place.
      expect(find.text('Used in 2 notes'), findsOne);
      expect(find.text('assets'), findsNothing);
      expect(tester.takeException(), isNull);

      await tap(tester, key('attachments-view'));
      expect(find.byType(AttachmentTile), findsWidgets);
      final (first, second) = (
        tester.getRect(row('assets/march.wav')),
        tester.getRect(row('Lease.pdf')),
      );
      expect(second.top, first.top);
      expect(
        tester.getRect(row('assets/ferry.jpg')).top,
        greaterThan(first.top),
      );
    });

    testWidgets('the menu is held for, Select starts and Back ends it', (
      tester,
    ) async {
      await openOnPhone(tester);
      await tester.longPress(row('assets/old.png'));
      await settle(tester);
      await tap(tester, key('attachment-menu-select'));
      expect(find.text('Selected: 1 · 640 KB'), findsOne);
      await tap(tester, row('assets/fonts.zip'));
      expect(find.text('Selected: 2 · 1.4 MB'), findsOne);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(key('attachments-selection'), findsNothing);
      expect(find.byType(AttachmentsScreen), findsOne);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(AttachmentsScreen), findsNothing);
    });

    testWidgets('the name box comes in the title’s place and goes', (
      tester,
    ) async {
      await openOnPhone(tester);
      await tap(tester, key('attachments-search'));
      await tester.enterText(key('attachments-name'), 'lease');
      await tester.pump(const Duration(milliseconds: 250));
      await settle(tester);
      expect(rows(tester), ['Lease.pdf']);
      await tap(tester, key('attachments-name-clear'));
      expect(key('attachments-name'), findsNothing);
      expect(rows(tester), hasLength(5));
    });

    testWidgets('fits large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openOnPhone(tester);
      expect(tester.takeException(), isNull);
      await tap(tester, key('attachments-view'));
      expect(find.byType(AttachmentTile), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('opens from the settings, beside the attachments folder', (
    tester,
  ) async {
    await boot(tester, _desktop);
    await tap(tester, key('rail-settings'));
    await tap(tester, key('settings-area-folders'));
    final manage = find.byKey(SettingsKeys.attachmentsManage);
    await tester.ensureVisible(manage);
    await settle(tester);
    await tap(tester, manage);
    expect(find.byType(AttachmentsScreen), findsOne);
    expect(rows(tester), hasLength(5));
    // Opening a file takes the settings down with the manager.
    await tap(tester, row('assets/ferry.jpg'));
    expect(find.byType(AttachmentsScreen), findsNothing);
    expect(key('settings-window'), findsNothing);
  }, variant: _linux);
}
