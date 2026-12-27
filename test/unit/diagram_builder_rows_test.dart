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
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';
import 'package:niman/src/diagrams/builder/rows_draft.dart';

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
}
