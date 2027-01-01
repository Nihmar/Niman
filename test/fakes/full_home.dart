// A library with something in every Home tile (#535): notes, some pinned,
// tasks with dates, events and a goal of today, tags, decks to study, a book
// begun, a week with something done, actions of every length. What a tile looks
// like at a size is only worth asking of a tile that is full.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/activity/activity_goals.dart';
import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/calendar/calendar_source.dart';
import 'package:niman/src/home/home_action.dart';
import 'package:niman/src/home/home_file.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:path/path.dart' as p;

import 'fake_calendar_source.dart';
import 'fake_library_activity.dart';
import 'fake_library_session.dart';
import 'fake_sync_service.dart';
import 'fake_tag_source.dart';
import 'fake_todo_source.dart';
import 'shell_harness.dart';

/// The Home's screen, open on a full library.
final class FullHome {
  new _(this.session, this._sync, this._layout);

  /// The library.
  final FakeLibrarySession session;

  final FakeSyncService _sync;
  HomeLayout _layout;

  static const List<HomeAction> _actions = [
    HomeAction(id: 'note', label: '', kind: HomeActionKind.newNote),
    HomeAction(id: 'journal', label: '', kind: HomeActionKind.journal),
    HomeAction(id: 'task', label: '', kind: HomeActionKind.addTask),
    HomeAction(
      id: 'long',
      label: 'Weekly review of the projects',
      kind: HomeActionKind.newNote,
    ),
  ];

  /// One tile of [kind] at a size of the phone's, null for none.
  static HomeTile tile(HomeTileKind kind, {int? columns, int? rows}) {
    final size = kind.defaultSize;
    return HomeTile(
      id: kind.name,
      kind: kind,
      cell: (x: 0, y: kind.index * 4, w: size.w, h: size.h),
      at: kind.index,
      query: kind == HomeTileKind.search ? 'plan' : '',
      title: kind == HomeTileKind.search ? 'Plans for the summer' : '',
      actions: kind == HomeTileKind.actions ? _actions : const [],
      phoneColumns: columns,
      phoneRows: rows,
    );
  }

  /// Every kind of tile, each at [columns] and [rows].
  static HomeLayout every({int? columns, int? rows}) => HomeLayout([
    for (final kind in HomeTileKind.values)
      tile(kind, columns: columns, rows: rows),
  ]);

  /// Opens the Home of a full library in the shell, on a window of [size],
  /// showing [layout], its text at [scale]. With [entry] today's journal
  /// entry is written.
  static Future<FullHome> open(
    WidgetTester tester, {
    required Size size,
    required HomeLayout layout,
    bool entry = false,
    double scale = 1,
  }) async {
    final root = Directory.systemTemp.createTempSync('niman_full_home_');
    final sync = FakeSyncService();
    final now = DateTime.now();
    final activity = FakeLibraryActivity(
      choice: const ActivityChoice().recording(
        ActivityKind.values.toSet(),
        now,
      ),
      goals: const ActivityGoals(books: 20, minutes: 30),
      recorded: {
        DateTime(now.year, now.month, now.day): const ActivityTotals({
          ActivityNumber.read: 190,
        }),
      },
    );
    final session = FakeLibrarySession()
      ..syncService = sync
      ..libraryHome = layout
      ..activity = activity
      ..tagSourceOverride = FakeTagSource(
        tags: {
          for (final (i, tag) in const [
            'work',
            'reading-list-for-the-winter-holidays',
            'home',
            'ideas',
            'travel',
            'recipes',
          ].indexed)
            tag: [for (var n = 0; n <= i; n++) '$tag$n.md'],
        },
      )
      ..searchHits = [
        for (final title in const ['Plans', 'A plan for the garden'])
          SearchHit(noteId: 0, path: '$title.md', title: title, snippet: ''),
      ];
    addTearDown(() async {
      await session.close();
      await session.dispose();
      root.deleteSync(recursive: true);
    });
    setSurfaceSize(tester, size);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await session.open(root.path, create: true);
    await _write(tester, session, root.path, entry: entry);
    final today = DateTime.now();
    // Of another year whenever this runs, which the date then says: the
    // longest a due date gets.
    final lastYear = '${today.year - 1}-12-30';
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(session),
          todoSourceFactoryProvider.overrideWithValue(
            (_) => FakeTodoSource(
              todo: [
                '(A) Send the quote to the printer +alpha due:$lastYear',
                'Call the plumber about the boiler due:${_iso(today)}',
                'Renew the domain',
                for (var i = 1; i < 12; i++) 'Something else to do, part $i',
              ],
            ),
          ),
          calendarSourceFactoryProvider.overrideWithValue(
            (_) => FakeCalendarSource(
              exists: true,
              lines: [
                '${today.year}  The year of the move to the new house +home',
                '${_iso(today)} w42  Writing week',
                '${_iso(today)} w42 Mon  9-9:30 Standup with the team rec:1w.',
                '${_iso(today)} w42 Mon  14:30-15:30 Thesis chapter 3 +thesis.',
                '${_iso(today)} w42 Mon  16-17 Dentist.',
                '${_iso(today)} w42 Mon  18-19 Swimming.',
              ],
            ),
          ),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await settle(tester);
    final home = FullHome._(session, sync, layout);
    final wide = find.byKey(const Key('rail-home'));
    await tester.tap(
      wide.evaluate().isEmpty ? find.byKey(const Key('tab-home')) : wide,
    );
    await home._loaded(tester);
    return home;
  }

  static String _iso(DateTime day) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  static Future<void> _write(
    WidgetTester tester,
    FakeLibrarySession session,
    String root, {
    required bool entry,
  }) async {
    final deck = StringBuffer('---\ntype: flashcard\n---\n\n| Q | A |\n')
      ..writeln('|---|---|');
    for (var i = 0; i < 12; i++) {
      deck.writeln('| q$i | a$i |');
    }
    final notes = {
      'A plan for the garden': '---\npinned: true\n---\n',
      'Ricetta della torta di mele della nonna': '---\npinned: true\n---\n',
      'Plans': '',
      'Meeting notes': '',
      for (var i = 1; i < 10; i++) 'Note number $i': '',
      'Spanish verbs of the first group': '$deck',
      'Capitals': '$deck',
    };
    for (final MapEntry(key: name, value: text) in notes.entries) {
      // The decks and the previews are read from disk, the rest from rows.
      File(p.join(root, '$name.md')).writeAsStringSync(text);
      await session.createNote(parentPath: '', name: name, content: text);
    }
    if (entry) {
      final journal = await session.journal;
      final path = journal.entryPath(journal.today(DateTime.now()));
      const text =
          'Up early, the garden under snow. Wrote until ten, then '
          'the meeting about the new house: the plans are nearly there.\n\n'
          'In the evening a long walk along the river with the dog.\n';
      final folder = p.posix.dirname(path);
      final _ = await session.ensureFolder(folder);
      await session.createNote(
        parentPath: folder,
        name: p.posix.basenameWithoutExtension(path),
        content: text,
      );
      File(p.join(root, path))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(text);
    }
    final day = _iso(DateTime.now());
    File(p.join(root, 'done.txt')).writeAsStringSync(
      [for (var i = 0; i < 9; i++) 'x $day $day Done thing $i\n'].join(),
    );
    await tester.runAsync(() async {
      for (final (name, progress) in [
        ('The Count of Monte Cristo', 0.42),
        ('Dune', 0.07),
      ]) {
        File(p.join(root, '$name.pdf')).writeAsBytesSync([0]);
        await ReadingPositions(root)
            .write('$name.pdf', const PdfLocation(page: 3), progress: progress);
      }
      ReadingProgress.written.value++;
    });
  }

  /// Shows [layout], as a sync that brings another Home does.
  Future<void> show(WidgetTester tester, HomeLayout layout) async {
    session.libraryHome = _layout = layout;
    _sync.emitChanges({HomeFile.filePath});
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
  }

  /// Pumps until the tiles that read the disk have said what is there.
  Future<void> _loaded(WidgetTester tester) async {
    await settle(tester);
    bool shown(HomeTileKind kind, Finder text) =>
        !_layout.tiles.any((t) => t.kind == kind && t.shown) ||
        text.evaluate().isNotEmpty;
    for (var i = 0; i < 400; i++) {
      if (shown(
            HomeTileKind.study,
            find.byKey(const Key('home-study-first')),
          ) &&
          shown(HomeTileKind.continueReading, find.text('Dune')) &&
          shown(
            HomeTileKind.activity,
            find.byKey(const Key('home-activity-tasks')),
          ) &&
          (find.byKey(const Key('home-journal-open')).evaluate().isNotEmpty ||
              shown(
                HomeTileKind.journalToday,
                find.byKey(const Key('home-journal-write')),
              ))) {
        break;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await settle(tester);
  }
}
