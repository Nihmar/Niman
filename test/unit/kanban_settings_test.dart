// #1489: a board keeps a card limit per column and its collapsed columns in
// its own frontmatter, keyed by the column's heading; the edits touch those
// two entries and no other byte, and a column renamed or deleted takes its
// settings along.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/kanban/board_parser.dart';
import 'package:niman/src/kanban/card_edits.dart';
import 'package:niman/src/kanban/column_edits.dart';
import 'package:niman/src/kanban/kanban_settings.dart';
import 'package:niman/src/kanban/settings_edits.dart';

import '../fakes/kanban_samples.dart';

void main() {
  group('readKanbanSettings', () {
    test('a board with no settings has none', () {
      final settings = readKanbanSettings(issueBoard);
      expect(settings.limits, isEmpty);
      expect(settings.collapsed, isEmpty);
    });

    test('reads the flow form the board writes', () {
      final settings = readKanbanSettings(
        '---\n'
        'type: kanban\n'
        'limits: {Doing: 3, "To do": 8}\n'
        'collapsed: [Done]\n'
        '---\n'
        '## Doing\n',
      );
      expect(settings.limitOf('Doing'), 3);
      expect(settings.limitOf('To do'), 8);
      expect(settings.isCollapsed('Done'), isTrue);
      expect(settings.isCollapsed('Doing'), isFalse);
    });

    test('reads the block form written by hand', () {
      final settings = readKanbanSettings(
        '---\n'
        'type: kanban\n'
        'limits:\n'
        '  Doing: 3\n'
        'collapsed:\n'
        '  - Done\n'
        '  - Review\n'
        '---\n',
      );
      expect(settings.limitOf('Doing'), 3);
      expect(settings.collapsed, {'Done', 'Review'});
    });

    test('a limit that is not a whole number above zero is no limit', () {
      final settings = readKanbanSettings(
        '---\n'
        'limits: {A: 0, B: -2, C: lots, D: 2.5, E: 4}\n'
        '---\n',
      );
      expect(settings.limits, {'E': 4});
    });

    test('a block that does not parse holds no settings', () {
      expect(
        readKanbanSettings('---\nlimits: {Doing: \n---\n').limits,
        isEmpty,
      );
    });

    test('the parsed board carries them', () {
      final board = parseKanban(
        '---\ntype: kanban\nlimits: {Doing: 1}\ncollapsed: [Done]\n---\n'
        '## Doing\n- [ ] a\n- [ ] b\n\n## Done\n',
      );
      expect(board.settings.limitOf('Doing'), 1);
      expect(board.settings.isOver('Doing', 2), isTrue);
      expect(board.settings.isOver('Doing', 1), isFalse);
      expect(board.settings.isCollapsed('Done'), isTrue);
    });
  });

  group('limit and collapse edits', () {
    test('setting a limit adds one line to the frontmatter', () {
      final out = setColumnLimit(issueBoard, 'Doing', 3);
      expect(
        out,
        issueBoard.replaceFirst(
          'type: kanban\n',
          'type: kanban\nlimits: {Doing: 3}\n',
        ),
      );
      expect(readKanbanSettings(out).limitOf('Doing'), 3);
    });

    test('a second limit joins the first, a changed one replaces it', () {
      var text = setColumnLimit(issueBoard, 'Doing', 3);
      text = setColumnLimit(text, 'To do', 8);
      expect(readKanbanSettings(text).limits, {'Doing': 3, 'To do': 8});
      text = setColumnLimit(text, 'Doing', 5);
      expect(readKanbanSettings(text).limits, {'Doing': 5, 'To do': 8});
      expect('limits'.allMatches(text).length, 1);
    });

    test('taking the last limit away takes the line away', () {
      final withLimit = setColumnLimit(issueBoard, 'Doing', 3);
      expect(setColumnLimit(withLimit, 'Doing', null), issueBoard);
    });

    test('an edit that changes nothing hands back the same string', () {
      expect(
        identical(setColumnLimit(issueBoard, 'Doing', null), issueBoard),
        isTrue,
      );
      final limited = setColumnLimit(issueBoard, 'Doing', 3);
      expect(identical(setColumnLimit(limited, 'Doing', 3), limited), isTrue);
      expect(
        identical(
          setColumnCollapsed(issueBoard, 'Done', collapsed: false),
          issueBoard,
        ),
        isTrue,
      );
    });

    test('collapsing writes a list and expanding takes it away', () {
      final out = setColumnCollapsed(issueBoard, 'Done', collapsed: true);
      expect(
        out,
        issueBoard.replaceFirst(
          'type: kanban\n',
          'type: kanban\ncollapsed: [Done]\n',
        ),
      );
      expect(setColumnCollapsed(out, 'Done', collapsed: false), issueBoard);
    });

    test('a name that needs quoting is quoted and reads back', () {
      for (final name in ['Q&A: now', 'a, b', '2026', 'yes', '#x', "it's"]) {
        final text = setColumnCollapsed(
          setColumnLimit(issueBoard, name, 2),
          name,
          collapsed: true,
        );
        final settings = readKanbanSettings(text);
        expect(settings.limitOf(name), 2, reason: name);
        expect(settings.isCollapsed(name), isTrue, reason: name);
      }
    });

    test('every other line keeps its bytes, CRLF included', () {
      final crlf = issueBoard.replaceAll('\n', '\r\n');
      final out = setColumnLimit(crlf, 'Doing', 3);
      expect(
        out,
        crlf.replaceFirst(
          'type: kanban\r\n',
          'type: kanban\r\nlimits: {Doing: 3}\r\n',
        ),
      );
    });

    test('the Obsidian settings footer stays untouched', () {
      final out = setColumnCollapsed(obsidianBoard, 'Done', collapsed: true);
      expect(
        out.substring(out.indexOf('%% kanban')),
        obsidianBoard.substring(obsidianBoard.indexOf('%% kanban')),
      );
      expect(parseKanban(out).columns.map((c) => c.name).toList(), [
        'To do',
        'Doing',
        'Done',
      ]);
    });

    test('the board edits are byte-stable with settings in the note', () {
      final text = setColumnLimit(issueBoard, 'To do', 1);
      final moved = moveCard(
        text,
        fromColumn: 0,
        fromCard: 0,
        toColumn: 1,
        toIndex: 0,
      );
      expect(
        moved.startsWith(text.substring(0, text.indexOf('## To do'))),
        isTrue,
      );
      expect(readKanbanSettings(moved).limitOf('To do'), 1);
    });
  });

  group('hand-written entries the board does not understand', () {
    const written =
        '---\n'
        'type: kanban\n'
        'limits: {Done: 0, Backlog: none, "To do": 8, Doing: 3}\n'
        'collapsed: [Review, 7]\n'
        '---\n'
        '## To do\n';

    test('are kept when another column gets a limit', () {
      expect(
        setColumnLimit(written, 'Doing', 5),
        written.replaceFirst('Doing: 3', 'Doing: 5'),
      );
    });

    test('are kept when a limit is added or taken away', () {
      expect(
        setColumnLimit(written, 'Later', 2),
        written.replaceFirst('Doing: 3}', 'Doing: 3, Later: 2}'),
      );
      expect(
        setColumnLimit(written, 'To do', null),
        written.replaceFirst(' "To do": 8,', ''),
      );
    });

    test('are kept as written when a block mapping is rewritten', () {
      const block =
          '---\n'
          'limits:\n'
          '  Done: 0\n'
          '  Doing: 3\n'
          '---\n';
      expect(
        setColumnLimit(block, 'Doing', 4),
        '---\nlimits: {Done: 0, Doing: 4}\n---\n',
      );
    });

    test('stay when the collapsed list changes', () {
      final out = setColumnCollapsed(written, 'Done', collapsed: true);
      expect(out, written.replaceFirst('[Review, 7]', '[Review, 7, Done]'));
      expect(
        setColumnCollapsed(out, 'Review', collapsed: false),
        written.replaceFirst('[Review, 7]', '[7, Done]'),
      );
    });

    test('stay when a column is renamed or deleted', () {
      expect(
        renameColumnSettings(written, 'Doing', 'In progress'),
        written.replaceFirst('Doing: 3', 'In progress: 3'),
      );
      expect(
        dropColumnSettings(written, 'Doing'),
        written.replaceFirst(', Doing: 3', ''),
      );
    });

    test('are not read as limits', () {
      expect(readKanbanSettings(written).limits, {'To do': 8, 'Doing': 3});
    });
  });

  group('a column renamed or deleted', () {
    test('a renamed column keeps its limit and its collapse', () {
      var text = setColumnLimit(issueBoard, 'Doing', 3);
      text = setColumnCollapsed(text, 'Doing', collapsed: true);
      final out = renameColumn(text, 1, 'In progress');
      final settings = readKanbanSettings(out);
      expect(settings.limits, {'In progress': 3});
      expect(settings.collapsed, {'In progress'});
      expect(out, contains('## In progress\n'));
    });

    test('renaming a column with no settings writes none', () {
      final out = renameColumn(issueBoard, 1, 'In progress');
      expect(out, issueBoard.replaceFirst('## Doing', '## In progress'));
    });

    test('a deleted column takes its settings with it', () {
      var text = setColumnLimit(issueBoard, 'Doing', 3);
      text = setColumnLimit(text, 'Done', 9);
      text = setColumnCollapsed(text, 'Doing', collapsed: true);
      final out = deleteColumn(text, 1);
      final settings = readKanbanSettings(out);
      expect(settings.limits, {'Done': 9});
      expect(settings.collapsed, isEmpty);
      expect(out, isNot(contains('collapsed')));
    });

    test('settings for a column the board lacks are kept', () {
      final text = setColumnLimit(issueBoard, 'Gone', 4);
      final out = renameColumn(text, 0, 'Backlog');
      expect(readKanbanSettings(out).limitOf('Gone'), 4);
    });
  });
}
