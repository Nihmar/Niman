// What the screens still do on the UI isolate, on files larger than anybody
// is expected to have: a list of ten thousand items, a `done.txt` of twenty
// thousand tasks. Work that is on the UI isolate is a frame that waits for it,
// so each case is held to a part of one (the second performance audit,
// docs/records/performance-audit.md).
//
// Every run prints the median of its rounds and asserts a backstop twenty
// times the bar, which only an algorithm gone wrong reaches; the bar itself is
// asserted by a run that asks for it: `NIMAN_PERF=1 flutter test
// test/perf/ui_isolate_work_perf_test.dart`.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter/painting.dart' show TextStyle;
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/calendar/calendar_event_draft.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/capture/paste/clipboard_html.dart';
import 'package:niman/src/capture/paste/paste_markdown.dart';
import 'package:niman/src/core/recurrence/recurrence_dates.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/editor/markdown_format.dart';
import 'package:niman/src/flashcards/review_store.dart';
import 'package:niman/src/kanban/board_parser.dart';
import 'package:niman/src/kanban/card_edits.dart';
import 'package:niman/src/library/trash_manifest.dart';
import 'package:niman/src/links/heading_rename.dart';
import 'package:niman/src/links/link_moves.dart';
import 'package:niman/src/links/rewrite.dart';
import 'package:niman/src/markdown/note_framing.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/preview/code_highlight.dart';
import 'package:niman/src/preview/svg/svg_drawing.dart';
import 'package:niman/src/preview/svg/svg_slices.dart';
import 'package:niman/src/preview/svg/svg_source.dart';
import 'package:niman/src/sync/state_file_merge.dart';
import 'package:niman/src/todo/calendar_reminders.dart';
import 'package:niman/src/todo/todo_column_counts.dart';
import 'package:niman/src/todo/todo_filter.dart';
import 'package:niman/src/todo/todo_list_model.dart';
import 'package:niman/src/todo/todo_store.dart';
import 'package:niman/src/ui/kinds/audio_chat.dart';
import 'package:niman/src/ui/kinds/list_parser.dart';
import 'package:niman/src/ui/note_save_pipeline.dart';
import 'package:path/path.dart' as p;

import 'stall_meter.dart';

final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

/// Runs [work] a few times and holds the median to [barMs].
void _held(String what, int barMs, void Function() work) {
  final rounds = <int>[];
  for (var round = 0; round < 9; round++) {
    final clock = Stopwatch()..start();
    work();
    rounds.add(clock.elapsedMicroseconds);
  }
  rounds.sort();
  final median = rounds[rounds.length ~/ 2] / 1000;
  final held = _referenceHost ? barMs : barMs * 20;
  print('$what: $median ms (held to $held)');
  expect(median, lessThan(held), reason: what);
}

/// Runs [work] a few times and holds to [barMs] the median of the longest
/// time it kept the UI isolate at once.
Future<void> _heldStall(
  String what,
  int barMs,
  Future<void> Function() work,
) async {
  final rounds = <int>[];
  for (var round = 0; round < 7; round++) {
    rounds.add(await longestStallOf(work));
  }
  rounds.sort();
  final median = rounds[rounds.length ~/ 2] / 1000;
  final held = _referenceHost ? barMs : barMs * 20;
  print('$what: the UI isolate held for $median ms (held to $held)');
  expect(median, lessThan(held), reason: what);
}

String _openTask(int i) =>
    '(${'ABC'[i % 3]}) 2025-01-0${1 + i % 9} Write chapter $i '
    '+Novel${i % 20} @desk due:2027-0${1 + i % 9}-15 #tag${i % 50}\n';

String _doneTask(int i) =>
    'x 2025-0${1 + i % 9}-10 2025-01-0${1 + i % 9} Call about item $i '
    '+House @phone due:2025-0${1 + i % 9}-15\n';

String _calendarDay(int i) {
  final day = DateTime.utc(2017, 1, 1 + i);
  final weekday = const [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ][day.weekday - 1];
  return '${formatIsoDate(day)} w01 $weekday  '
      '9-10 Meeting $i +Work @office rem:08:30. 14 Dentist. 18 Dinner.';
}

void main() {
  test('a list of ten thousand items is read at every tap on a box', () {
    final list = StringBuffer();
    for (var i = 0; i < 10000; i++) {
      list.write('${'  ' * (i % 3)}- [ ] item number $i to buy\n');
    }
    final text = list.toString();
    expect(parseListItems(text), hasLength(10000));
    _held('list of 10,000 items', 30, () => parseListItems(text));
  });

  test('a note of two thousand recordings is read at every message', () {
    final chat = StringBuffer();
    for (var i = 0; i < 2000; i++) {
      chat.write(
        '![[attachments/recording $i.m4a]]\n\nWhat was said in $i.\n\n',
      );
    }
    final text = chat.toString();
    expect(parseAudioChat(text), hasLength(4000));
    _held('chat of 2,000 recordings', 40, () => parseAudioChat(text));
  });

  test('a board of two thousand cards is read at every edit of it', () {
    final board = StringBuffer('---\ntype: kanban\n---\n');
    for (var column = 0; column < 5; column++) {
      board.write('## Column $column\n\n');
      for (var i = 0; i < 400; i++) {
        board.write(
          '- [ ] Card $i on [[Some note]] and **more** #work due:2026-12-30\n'
          '  A line under it with [a link](https://example.org).\n',
        );
      }
      board.write('\n');
    }
    final text = board.toString();
    expect(parseKanban(text).columns, hasLength(5));
    // Once to make the edit, once to draw what it made.
    _held('a card of 2,000 checked', 16, () {
      parseKanban(toggleCard(text, 2, 200));
    });
  });

  group('twenty thousand tasks done and five thousand open', () {
    late Directory root;
    late TodoStore store;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('niman_todo_perf_');
      store = TodoStore(root: root.path);
      await File(p.join(root.path, todoFileName))
          .writeAsString([for (var i = 0; i < 5000; i++) _openTask(i)].join());
      await File(p.join(root.path, doneFileName))
          .writeAsString([for (var i = 0; i < 20000; i++) _doneTask(i)].join());
    });

    tearDown(() => root.delete(recursive: true));

    test('are read off the UI isolate', () async {
      late TodoSnapshot read;
      await _heldStall('todo files read', 16, () async {
        read = await store.migrateCompleted();
      });
      expect(read.todo, hasLength(5000));
      expect(read.done, hasLength(20000));
    });

    test('a task is checked off the UI isolate', () async {
      final today = DateTime(2026, 12, 26);
      await _heldStall('a task checked', 16, () => store.checkAt(0, today));
    });

    test('are ordered and counted in a part of a frame', () async {
      final read = await store.load();
      final today = DateTime(2026, 12, 26);
      _held(
        'the list of 25,000 tasks',
        40,
        () => TodoListModel.derive(read, const TodoFilter(), today).items({}),
      );
      _held(
        'the column of 5,000 tasks',
        16,
        () => TodoColumnCounts.of(read, today),
      );
    });
  });

  test('ten years of a calendar are read off the UI isolate', () async {
    final root = await Directory.systemTemp.createTemp('niman_calendar_perf_');
    addTearDown(() => root.delete(recursive: true));
    await File(p.join(root.path, calendarFileName)).writeAsString(
      [for (var i = 0; i < 3650; i++) _calendarDay(i)].join('\n'),
    );
    final store = CalendarStore(root: root.path);
    late CalendarSnapshot read;
    await _heldStall('ten years of a calendar read', 16, () async {
      read = await store.load();
    });
    expect(read.eventsFor(DateTime(2020, 5, 5)), hasLength(3));
    final now = DateTime(2026, 12, 26);
    expect(calendarWantedReminders(read, now), hasLength(4));
    _held('its reminders', 16, () => calendarWantedReminders(read, now));
    await _heldStall('an event added to it', 16, () async {
      read = await store.addEvent(
        DateTime(2020, 5, 5),
        const CalendarEventDraft(text: 'One more'),
      );
    });
  });

  test('a slice of a novel is joined and encoded at every save', () {
    final novel = SourceBuffer.fromText(
      [for (var i = 0; i < 9000; i++) 'Paragraph $i ${'of the novel, ' * 30}']
          .join('\n'),
    );
    var written = 0;
    _held('a slice of a save', 4, () {
      final slice = novel.takeSlice(
        0,
        NoteSavePipeline.kSaveSliceLines,
        NoteSavePipeline.kSaveSliceChars,
      );
      written = NoteFraming.plain.encode(slice.text).length;
    });
    expect(written, greaterThan(500000));
  });

  test('a folder of twenty thousand notes is read for its grid', () async {
    final dir = await Directory.systemTemp.createTemp('niman_folder_perf_');
    addTearDown(() => dir.delete(recursive: true));
    final db = IndexDatabase(
      NativeDatabase.createInBackground(File(p.join(dir.path, 'index.db'))),
    );
    addTearDown(db.close);
    await db.customStatement(
      'WITH RECURSIVE n(i) AS '
      '(SELECT 0 UNION ALL SELECT i + 1 FROM n WHERE i < 19999) '
      'INSERT INTO notes (path, parent, name, name_key, is_dir, size, '
      "modified, created) SELECT 'Big/Note ' || i || '.md', 1, "
      "'Note ' || i || '.md', 'note ' || i || '.md', 0, 100, "
      '1577836800 + i, 1577836800 FROM n',
    );
    final dao = NoteDao(db);
    await _heldStall('the notes of a folder', 12, () async {
      expect(await dao.children(1), hasLength(20000));
    });
    await _heldStall('the paths under a folder', 12, () async {
      expect(await dao.filePathsUnder('Big'), hasLength(20000));
    });
  });

  test('a note goes to a trash of twenty thousand', () async {
    final root = await Directory.systemTemp.createTemp('niman_trash_perf_');
    addTearDown(() => root.delete(recursive: true));
    final trash = await Directory(p.join(root.path, '.trash')).create();
    for (var i = 0; i < 20000; i++) {
      File(p.join(trash.path, 'Note $i.md')).createSync();
    }
    await File(p.join(trash.path, TrashManifest.fileName)).writeAsString(
      jsonEncode({
        for (var i = 0; i < 20000; i++)
          'Note $i.md': {
            'originalPath': 'Folder ${i % 100}/Note $i.md',
            'deletedAt': 1577836800000 + i,
          },
      }),
    );
    await Directory(p.join(root.path, 'Elsewhere')).create();
    await File(p.join(root.path, 'Elsewhere', 'New.md')).create();
    final manifest = TrashManifest(root.path);
    await _heldStall(
      'the manifest of a delete',
      16,
      () => manifest.take(['Elsewhere/New.md']),
    );
    final (manifest: kept, :held) = await manifest.state();
    expect(kept, hasLength(20001));
    expect(held, hasLength(20002));
    expect(kept['New.md']!.originalPath, 'Elsewhere/New.md');
  });

  test('the reviews of two devices are merged at a sync', () async {
    final dir = await Directory.systemTemp.createTemp('niman_merge_perf_');
    addTearDown(() => dir.delete(recursive: true));
    String reviews(int side) => const JsonEncoder.withIndent('  ').convert({
      for (var deck = 0; deck < 100; deck++)
        'Decks/Deck $deck.md': {
          for (var card = 0; card < 100; card++)
            'card $card of $deck': {
              'due': '2026-10-${10 + card % 18}T10:00:00Z',
              'stability': 3.4 + card + side,
              'difficulty': 5.1,
              'reps': card % 7,
              'last': '2026-09-1${side}T10:00:00Z',
            },
        },
    });
    final local = File(p.join(dir.path, 'local.json'));
    final remote = File(p.join(dir.path, 'remote.json'));
    await local.writeAsString(reviews(1));
    await remote.writeAsString(reviews(2));
    final base = reviews(0);
    await _heldStall('the merge of ten thousand reviews', 8, () async {
      final merged = await mergeStateFiles(
        ReviewStore.filePath,
        base: base,
        local: local.path,
        remote: remote.path,
      );
      expect(merged.text, isNotNull);
    });
  });

  test('a novel is tidied and its links rewritten', () async {
    final novel = [
      for (var i = 0; i < 10000; i++)
        if (i % 40 == 0)
          '## Chapter $i'
        else if (i.isEven)
          ''
        else
          '* The *novel*, with [[Anna]] in it, ${'then more of them ' * 6}',
    ].join('\n');
    await _heldStall('the tidy of a novel', 8, () async {
      expect(await tidiedOffUi(novel, null), isNot(novel));
    });
    final moves = LinkMoves({'Anna.md': 'Maria.md'});
    await _heldStall('the links of a novel to a renamed note', 8, () async {
      final moved = await movedLinksRewritten(
        novel,
        from: 'Novel.md',
        at: null,
        moves: moves,
        renamedFrom: 'Anna',
        renamedTo: 'Maria',
        resolved: null,
      );
      expect(moved, contains('[[Maria]]'));
    });
    await _heldStall('the links of a novel to a renamed heading', 8, () async {
      final next = await headingLinksRewritten(
        novel,
        outline: const [],
        renames: const [],
        resolved: const {},
        self: true,
      );
      expect(next, isNull);
    });
  });

  test('the code on the screen is coloured again at every key', () {
    final fences = [
      for (var fence = 0; fence < 4; fence++)
        [
          for (var i = 0; i < 50; i++)
            'const value$i = compute($fence, "text $i", x => x * $i); // $i',
        ].join('\n'),
    ];
    const palette = {'root': TextStyle()};
    var typed = 0;
    _held('the colours of four fences', 6, () {
      typed++;
      for (final (i, code) in fences.indexed) {
        const CodeHighlighter(
          language: 'javascript',
          theme: palette,
        ).lines(i == 0 ? '$code\n// ${'x' * typed}' : code);
      }
    });
  });

  test('a map of forty thousand paths is drawn', () async {
    final random = Random(7);
    final map = StringBuffer(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 2000 2000">',
    );
    for (var i = 0; i < 40000; i++) {
      final colour = random.nextInt(0xffffff).toRadixString(16).padLeft(6, '0');
      map.write(
        '<path fill="#$colour" d="M${random.nextInt(1900)} '
        '${random.nextInt(1900)}l${random.nextInt(40)} ${random.nextInt(40)}'
        'l${random.nextInt(40)} ${random.nextInt(40)}l3 20z"/>',
      );
    }
    map.write('</svg>');
    final source = map.toString();
    expect(
      svgSlices(preparedSvgDocument(source)).length,
      greaterThan(8),
      reason: 'it is drawn a part at a time',
    );
    // The harness draws the pixels on this isolate too, which the app does on
    // the raster thread: small, they are little of what is measured.
    await _heldStall('the drawing of 40,000 paths', 30, () async {
      final image = await drawSvg(utf8.encode(source), svgFitting(200, 200));
      image.dispose();
    });
  });

  test('a whole web page is pasted as Markdown', () async {
    final clip = ClipboardHtml(
      File(
        p.join('test', 'fixtures', 'readability', 'wikipedia', 'source.html'),
      ).readAsStringSync(),
      source: Uri.parse('https://en.wikipedia.org/wiki/Mozilla'),
    );
    await _heldStall('the paste of a Wikipedia page', 8, () async {
      final choice = await chosenPaste(clip: clip, plain: 'Mozilla');
      expect(choice!.markdown, isTrue);
    });
  });
}
