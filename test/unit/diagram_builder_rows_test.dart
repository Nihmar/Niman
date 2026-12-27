// The drafts that are a list of rows (#1585): a mind map, a Gantt chart and
// a timeline — how they are edited, read and written.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_signature.dart';
import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/draft_writer.dart';
import 'package:niman/src/diagrams/builder/gantt_draft.dart';
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';
import 'package:niman/src/diagrams/builder/rows_draft.dart';
import 'package:niman/src/diagrams/builder/sectioned_draft.dart';
import 'package:niman/src/diagrams/builder/timeline_draft.dart';
import 'package:niman/src/diagrams/gantt_dates.dart';

T _ok<T extends DiagramDraft>(String body) {
  final read = readDraft(body);
  if (read is! DraftOk) fail('refused: $read\n$body');
  return read.draft as T;
}

DraftUnsupported _refused(String body) {
  final read = readDraft(body);
  if (read is! DraftUnsupported) fail('accepted: $body');
  return read;
}

/// The texts every kind has to give back as they are.
const _awkward = [
  '',
  'plain',
  'Buy milk (2 litres)',
  '[x] {y} "z"',
  '50%% off; now',
  'a : b',
  ': b',
  '10:30',
  '::icon(x)',
  'title of it',
  'Section 2',
  'click here',
  'end',
  'C# & R&D &amp; #quot;',
  ' spaced ',
  '```',
  '- item',
  'àéî 日本',
];

/// Checks that [draft] written and read again is itself, and that its text
/// draws the same.
void _roundTrip(RowsDraft draft) {
  final text = writeDraft(draft);
  final again = _ok<RowsDraft>(text);
  expect(writeDraft(again), text);
  expect(
    [for (var i = 0; i < again.rows.length; i++) again.textAt(i)],
    [for (var i = 0; i < draft.rows.length; i++) draft.textAt(i)],
    reason: text,
  );
}

void main() {
  group('mind map', () {
    // r( a( b c ) d )
    final map = _ok<MindMapDraft>(
      'mindmap\n  r\n    a\n      b\n      c\n    d',
    );
    String shown(MindMapDraft map) =>
        [for (final topic in map.topics) '${'.' * topic.depth}${topic.label}']
            .join(' ');

    test('is read with its shapes, its names and its icons', () {
      const body =
          '%% why\nmindmap\n  root((Mind map))\n    a[Box]\n'
          '      ::icon(fa fa-book)\n    ("Rounded (yes)")\n'
          '    h{{Hex}}\n    c)Cloud(\n    b))Burst((\n      Bare text';
      final map = _ok<MindMapDraft>(body);
      expect(map.preamble, ['%% why']);
      expect(map.topics.map((t) => t.shape), [
        MindShape.circle,
        MindShape.box,
        MindShape.rounded,
        MindShape.hexagon,
        MindShape.cloud,
        MindShape.bang,
        MindShape.plain,
      ]);
      expect(map.topics.first.name, 'root');
      expect(map.topics[1].kept, ['::icon(fa fa-book)']);
      expect(
        shown(map),
        'Mind map .Box .Rounded (yes) .Hex .Cloud .Burst '
        '..Bare text',
      );
      expect(bodySignature(writeDraft(map)), bodySignature(body));
    });

    test('an icon lost is a change the check sees', () {
      const body = 'mindmap\n  r\n    ::icon(x)';
      expect(bodySignature('mindmap\n  r'), isNot(bodySignature(body)));
    });

    test('a class on the line of a topic, and a second root, are refused', () {
      final styled = _refused('mindmap\n  r\n    a:::urgent');
      expect((styled.line, styled.issue), (3, DraftIssue.styling));
      final second = _refused('mindmap\n  r\n  other');
      expect((second.line, second.issue), (3, DraftIssue.syntaxError));
    });

    test('topics are added under and beside', () {
      final (under, id) = map.addUnder(1);
      expect(shown(under), 'r .a ..b ..c .. .d');
      expect(under.topics[4].id, id);
      expect(shown(map.addAfter(2).$1), 'r .a ..b .. ..c .d');
      // Beside the root there is only what is under it.
      expect(shown(map.addAfter(0).$1), 'r .a ..b ..c .d .');
    });

    test('a level in and a level out take what is under them', () {
      expect(map.canIndent(1), isFalse);
      expect(shown(map.indent(4)), 'r .a ..b ..c ..d');
      expect(shown(map.indent(3)), 'r .a ..b ...c .d');
      // What followed it stays where it was.
      expect(shown(map.outdent(2)), 'r .a ..c .b .d');
      expect(map.canOutdent(1), isFalse);
      final deep = _ok<MindMapDraft>('mindmap\n r\n  x\n   a\n    b');
      expect(shown(deep.outdent(2)), 'r .x .a ..b');
    });

    test('a topic is moved whole, and never leaves another hanging', () {
      expect(shown(map.moveRow(1, 4)), 'r .d .a ..b ..c');
      expect(shown(map.moveRow(4, 1)), 'r .d .a ..b ..c');
      // Between a topic and the first under it, it goes under too.
      expect(shown(map.moveRow(4, 2)), 'r .a ..d ..b ..c');
      expect(shown(map.moveRow(2, 4)), 'r .a ..c .d ..b');
      // Into itself, or over the root, is no move.
      expect(map.moveRow(1, 2), same(map));
      expect(map.moveRow(0, 3), same(map));
      expect(shown(map.moveRow(4, 0)), 'r .d .a ..b ..c');
    });

    test('from the menu it passes the topic beside it', () {
      expect(shown(map.stepRow(1, after: true)), 'r .d .a ..b ..c');
      expect(shown(map.stepRow(4, after: false)), 'r .d .a ..b ..c');
      expect(shown(map.stepRow(3, after: false)), 'r .a ..c ..b .d');
      expect(map.stepRow(1, after: false), same(map));
      expect(map.stepRow(3, after: true), same(map));
      expect(map.stepRow(0, after: true), same(map));
    });

    test('a topic hangs from another, but not from one under it', () {
      final ids = [for (final topic in map.topics) topic.id];
      expect(shown(map.moveUnder(ids[1], ids[4])), 'r .d ..a ...b ...c');
      expect(map.canMoveUnder(ids[1], ids[2]), isFalse);
      expect(map.canMoveUnder(ids[2], ids[1]), isFalse);
      expect(map.canMoveUnder(ids[0], ids[1]), isFalse);
      expect(shown(map.moveUnder(ids[2], ids[0])), 'r .a ..c .d .b');
    });

    test('a topic goes with all under it, and the root stays', () {
      expect(shown(map.removeRow(1)), 'r .d');
      expect(map.removeRow(0), same(map));
    });

    test('any text and any shape come back', () {
      for (final shape in MindShape.values) {
        _roundTrip(
          MindMapDraft(
            topics: [
              for (final (i, text) in _awkward.indexed)
                MindTopicDraft(
                  id: 'n$i',
                  label: text,
                  depth: min(i, 3),
                  shape: shape,
                ),
            ],
          ),
        );
      }
    });

    test('every edit leaves a tree that is read back', () {
      final random = Random(1585);
      var now = map;
      for (var i = 0; i < 600; i++) {
        final at = random.nextInt(now.topics.length);
        final to = random.nextInt(now.topics.length);
        now = switch (random.nextInt(8)) {
          0 => now.addUnder(at).$1,
          1 => now.addAfter(at).$1,
          2 => now.indent(at),
          3 => now.outdent(at),
          4 => now.moveRow(at, to),
          5 => now.stepRow(at, after: random.nextBool()),
          6 => now.moveUnder(now.topics[at].id, now.topics[to].id),
          _ => now.topics.length > 12 ? now.removeRow(at) : now,
        };
        expect({for (final t in now.topics) t.id}, hasLength(now.rows.length));
        final again = _ok<MindMapDraft>(writeDraft(now));
        expect(shown(again), shown(now));
      }
    });
  });

  group('Gantt chart', () {
    const body =
        'gantt\n  title Trip\n  dateFormat YYYY-MM-DD\n'
        '  excludes weekends\n  section Planning\n'
        '  Choose the boat : done, a1, 2026-05-01, 8d\n'
        '  Book the rooms : after a1, 3d\n  section Going\n'
        '  Ferry out : crit, 1d\n  Back : milestone, 2026-06-01, 0d';
    GanttDraft chart([String text = body]) => _ok<GanttDraft>(text);
    String shown(SectionedDraft chart) => [
      for (final row in chart.rows)
        switch (row) {
          SectionRowDraft(:final name) => '[$name]',
          KeptRowDraft(:final line) => '<$line>',
          GanttTaskDraft(:final label, :final id, :final start, :final end) =>
            '$label(${[?id, ?start, end].join(',')})',
          _ => '?',
        },
    ].join(' ');
    String dates(GanttDraft chart) => [
      for (final task in chart.placed!)
        '${task.label} ${chart.format.write(task.start)}',
    ].join(', ');
    // a chain: A has a date, B and C wait for the one before.
    final chain = chart('gantt\nA : 2026-01-05, 2d\nB : 3d\nC : 1d');

    test('is read as written, and draws the same written again', () {
      final draft = chart();
      expect(draft.title, 'Trip');
      expect(draft.daysOff.weekends, isTrue);
      expect(
        shown(draft),
        '[Planning] Choose the boat(a1,2026-05-01,8d) '
        'Book the rooms(after a1,3d) [Going] Ferry out(1d) '
        'Back(2026-06-01,0d)',
      );
      expect(bodySignature(writeDraft(draft)), bodySignature(body));
    });

    test('what is not drawn is kept where it stands', () {
      const text =
          '---\nconfig: x\n---\ngantt\n%% why\ntodayMarker off\n'
          'axisFormat %d/%m\nA : a, 2026-01-05, 2d\nclick a href "x"\n'
          'excludes sunday, 2026-01-06';
      final draft = chart(text);
      expect(draft.preamble, hasLength(1));
      expect(
        shown(draft),
        '<%% why> <todayMarker off> A(a,2026-01-05,2d) <click a href "x">',
      );
      expect(draft.isOff(7), isTrue);
      expect(draft.isOff(6), isFalse);
      expect(draft.daysOff.dates, ['2026-01-06']);
      expect(bodySignature(writeDraft(draft)), bodySignature(text));
      // The check sees each of them.
      for (final gone in ['todayMarker off\n', 'sunday, ', '%% why\n']) {
        expect(
          bodySignature(text.replaceFirst(gone, '')),
          isNot(bodySignature(text)),
        );
      }
      expect(
        bodySignature('gantt\nA : a, 2026-01-05, 2d\nB : after a, 1d'),
        isNot(bodySignature('gantt\nA : a, 2026-01-05, 2d\nB : 1d')),
      );
    });

    test('a setting or an id said twice is refused by its line', () {
      final title = _refused('gantt\ntitle a\ntitle b\nA : 2026-01-05, 2d');
      expect((title.line, title.issue), (3, DraftIssue.repeatedDefinition));
      final id = _refused('gantt\nA : a, 2026-01-05, 2d\nB : a, after a, 2d');
      expect((id.line, id.issue), (3, DraftIssue.repeatedDefinition));
      final data = _refused('gantt\nA : 2026-01-05, 2d\nB : 1, 2, 3, 4');
      expect((data.line, data.issue), (3, DraftIssue.syntaxError));
    });

    test('a new task follows the one before, and the first has a date', () {
      final (more, key) = chain.addTask(chain.rows.first.key);
      expect(shown(more), 'A(2026-01-05,2d) (1d) B(3d) C(1d)');
      expect(more.placeOf(key)!.start, DateTime.utc(2026, 1, 7));
      final (first, _) = GanttDraft().addTask(null);
      expect(first.isComplete, isTrue);
      expect(first.tasks.single.start, isNotNull);
    });

    test('a task named by another gets an id, and what it needs for one', () {
      final keys = [for (final row in chain.rows) row.key];
      final next = chain.startAfter(keys[2], keys[0]);
      expect(shown(next), 'A(t1,2026-01-05,2d) B(3d) C(after t1,1d)');
      // B says whom it waits for before it can have an id.
      final until = chain.addTask(null).$1;
      final named = until.startAfter(until.rows.last.key, keys[1]);
      expect(
        shown(named),
        'A(t1,2026-01-05,2d) B(t2,after t1,3d) C(1d) (after t2,1d)',
      );
      expect(shown(next.startAfterPrevious(keys[2])), endsWith('C(1d)'));
      expect(
        shown(chain.lastUntil(keys[0], keys[2])),
        'A(2026-01-05,2d) B(3d) C(1d)',
      );
    });

    test('nobody waits for one that waits for them', () {
      final keys = [for (final row in chain.rows) row.key];
      expect(chain.canWait(keys[0], keys[2]), isFalse);
      expect(chain.canWait(keys[0], keys[0]), isFalse);
      expect(chain.canWait(keys[2], keys[0]), isTrue);
      expect(chain.canFollowPrevious(keys[0]), isFalse);
      expect(chain.startAfter(keys[0], keys[2]), same(chain));
    });

    test('a start and an end change their form and keep the day', () {
      final keys = [for (final row in chain.rows) row.key];
      final dated = chain.startOnDate(keys[1]);
      expect(shown(dated), contains('B(2026-01-07,3d)'));
      expect(dates(dated), dates(chain));
      final ended = dated.endOnDate(keys[1]);
      expect(shown(ended), contains('B(2026-01-07,2026-01-10)'));
      expect(shown(ended.lastAsNow(keys[1])), shown(dated));
    });

    test('a task removed leaves those that waited for it on their days', () {
      final draft = chart(
        'gantt\nA : a, 2026-01-05, 2d\nB : after a, 3d\nC : 2026-01-01, until a'
        '\nD : 1d',
      );
      final gone = draft.removeRow(0);
      expect(shown(gone), 'B(2026-01-07,3d) C(2026-01-01,2026-01-05) D(1d)');
      expect(shown(chain.removeRow(0)), 'B(2026-01-07,3d) C(1d)');
      expect(shown(chart().removeRow(0)), startsWith('Choose'));
    });

    test(
      'moving never leaves a task without a start, or waiting for itself',
      () {
        expect(
          shown(chain.moveRow(1, 0)),
          'B(2026-01-07,3d) A(2026-01-05,2d) C(1d)',
        );
        final loop = chart(
          'gantt\nX : 2026-01-05, 1d\nA : 1d\nB : b, 2026-01-05, 1d\n'
          'C : after b, 1d',
        );
        final keys = [for (final row in loop.rows) row.key];
        final tied = loop.startAfter(keys[2], keys[1]);
        final moved = tied.moveRow(2, 1);
        expect(moved.isComplete, isTrue, reason: shown(moved));
      },
    );

    test('a section moves with its tasks, past another', () {
      expect(shown(chart().moveRow(0, 4)), startsWith('[Going] Ferry out'));
      expect(shown(chart().stepRow(3, after: false)), startsWith('[Going]'));
      final (more, _) = chart().addSection(chart().rows[1].key);
      expect(shown(more), contains('3d) [] [Going]'));
    });

    test('days off are toggled, and Saturday with Sunday is weekends', () {
      final draft = chain.toggleWeekday(6).toggleWeekday(7);
      expect(draft.daysOff.weekends, isTrue);
      expect(writeDraft(draft), contains('  excludes weekends\n'));
      expect(
        writeDraft(draft.toggleWeekday(6)),
        contains('  excludes sunday\n'),
      );
    });

    test('a date is written in the format of the chart', () {
      final date = DateTime.utc(2026, 3, 9, 7, 5);
      for (final (format, text) in const [
        ('YYYY-MM-DD', '2026-03-09'),
        ('D/M/YY HH:mm', '9/3/26 07:05'),
        ('X', '1773039900'),
      ]) {
        final own = GanttDateFormat.of(format);
        expect(own.write(date), text);
        expect(own.read(own.write(date)), isNotNull);
      }
    });

    test('one that is not a date leaves the chart unfinished', () {
      final task = chain.tasks.first.withStart('soon');
      expect(chain.withTask(task).isComplete, isFalse);
      expect(chain.isDate('2026-02-31'), isFalse);
      expect(chain.isDate('2026-02-28'), isTrue);
    });

    test('any text comes back', () {
      _roundTrip(
        GanttDraft(
          title: 'a : b ;%%',
          rows: [
            for (final (i, text) in _awkward.indexed) ...[
              SectionRowDraft(key: 's$i', name: text),
              GanttTaskDraft(
                key: 't$i',
                label: text,
                start: '2026-01-05',
                end: '1d',
              ),
            ],
          ],
        ),
      );
    });

    test('every edit leaves a chart that is drawn and read back', () {
      final random = Random(1585);
      var now = chart();
      for (var i = 0; i < 1500; i++) {
        final at = random.nextInt(now.rows.length);
        final key = now.rows[at].key;
        final tasks = now.tasks;
        String any() => tasks[random.nextInt(tasks.length)].key;
        final next = switch (random.nextInt(12)) {
          0 => now.addTask(key).$1,
          1 => now.addSection(key).$1,
          2 => now.removeRow(at),
          3 => now.moveRow(at, random.nextInt(now.rows.length)),
          4 => now.stepRow(at, after: random.nextBool()),
          5 || 6 => now.startAfter(any(), any()),
          7 => now.startAfterPrevious(any()),
          8 => now.startOnDate(any()),
          9 => now.lastUntil(any(), any()),
          10 => now.lastAsNow(any()),
          _ => now.endOnDate(any()),
        } as GanttDraft;
        if (next.tasks.isEmpty || next.rows.length > 16) continue;
        now = next;
        expect({
          for (final row in now.rows) row.key,
        }, hasLength(now.rows.length));
        expect(now.isComplete, isTrue, reason: writeDraft(now));
        expect(shown(chart(writeDraft(now))), shown(now));
      }
    });
  });

  group('timeline', () {
    const body =
        'timeline\n  title Trips\n  2002 : Rome\n  section North\n'
        '  2010 : Oslo : Bergen\n    : Turku\n  2011\n'
        '  section South\n  10:30 : Bari\n  accTitle: x';
    final trips = _ok<TimelineDraft>(body);
    String shown(SectionedDraft draft) => [
      for (final row in draft.rows)
        switch (row) {
          SectionRowDraft(:final name) => '[$name]',
          EventDraft(:final label) => '.$label',
          KeptRowDraft(:final line) => '<$line>',
          _ => row.text!,
        },
    ].join(' ');

    test('is read as written, and draws the same written again', () {
      expect(
        shown(trips),
        '2002 .Rome [North] 2010 .Oslo .Bergen .Turku 2011 '
        '[South] 10:30 .Bari <accTitle: x>',
      );
      expect(trips.title, 'Trips');
      expect(bodySignature(writeDraft(trips)), bodySignature(body));
      final twice = _refused('timeline\ntitle a\ntitle b\n2002');
      expect((twice.line, twice.issue), (3, DraftIssue.repeatedDefinition));
    });

    test('periods and events are added where they belong', () {
      final oslo = trips.rows[4].key;
      expect(shown(trips.addEvent(oslo).$1), contains('.Oslo . .Bergen'));
      expect(shown(trips.addPeriod(oslo).$1), contains('.Turku  2011'));
      expect(trips.canAddEvent(trips.rows[2].key), isFalse);
      expect(trips.canAddEvent(null), isFalse);
      expect(shown(trips.addPeriod(null).$1), endsWith('<accTitle: x> '));
    });

    test('a period moves with its events, and an event stays in one', () {
      expect(
        shown(trips.stepRow(3, after: true)),
        contains('[North] 2011 2010 .Oslo .Bergen .Turku [South]'),
      );
      expect(shown(trips.moveRow(7, 4)), contains('[North] 2011 2010 .Oslo'));
      // Under the section's name there is no period to be in.
      expect(trips.moveRow(4, 3), same(trips));
      expect(shown(trips.moveRow(4, 1)), startsWith('2002 .Oslo .Rome'));
      expect(shown(trips.removeRow(3)), contains('[North] 2011 [South]'));
    });

    test('any text comes back', () {
      _roundTrip(
        TimelineDraft(
          title: 'section : x',
          rows: [
            for (final (i, text) in _awkward.indexed) ...[
              SectionRowDraft(key: 's$i', name: text),
              PeriodDraft(key: 'p$i', label: text),
              EventDraft(key: 'e$i', label: text),
              EventDraft(key: 'f$i', label: text),
            ],
          ],
        ),
      );
    });

    test('every edit leaves a timeline that is read back', () {
      final random = Random(1585);
      var now = trips;
      for (var i = 0; i < 1500; i++) {
        final at = random.nextInt(now.rows.length);
        final key = now.rows[at].key;
        final next = switch (random.nextInt(6)) {
          0 => now.addPeriod(key).$1,
          1 => now.canAddEvent(key) ? now.addEvent(key).$1 : now,
          2 => now.addSection(key).$1,
          3 => now.removeRow(at),
          4 => now.moveRow(at, random.nextInt(now.rows.length)),
          _ => now.stepRow(at, after: random.nextBool()),
        } as TimelineDraft;
        if (!next.isComplete || next.rows.length > 18) continue;
        now = next;
        expect(shown(_ok<TimelineDraft>(writeDraft(now))), shown(now));
      }
    });
  });
}
