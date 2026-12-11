// #1452: the tabs closed last, and the workspace bringing the last one back.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/workspace/closed_tabs.dart';
import 'package:niman/src/workspace/note_memento.dart';
import 'package:niman/src/workspace/workspace.dart';

Workspace _opened(List<String> paths) =>
    paths.fold(Workspace.empty, (w, path) => w.open(path));

List<String> _stack(Workspace w) => [
  for (final tab in w.closedTabs.entries) tab.path,
];

void main() {
  group('the stack', () {
    test('a closed tab goes on top, in the pane it was in', () {
      final w = _opened(['a.md', 'b.md']).close(0, 1);

      expect(w.closedTabs.last, const ClosedTab('b.md', 0));
    });

    test('a note is in it once: closed again, it moves to the top', () {
      var w = _opened(['a.md', 'b.md', 'c.md']);
      w = w.close(0, 1).close(0, 1); // b, then c
      w = w.reopenClosed().close(0, 1); // c is back, and closed again
      w = w.open('b.md').close(0, 0);

      expect(_stack(w).where((path) => path == 'c.md'), hasLength(1));
    });

    test('it keeps the last few, the oldest forgotten', () {
      var w = Workspace.empty;
      for (var i = 0; i < ClosedTabs.capacity + 5; i++) {
        w = w.open('n$i.md').close(0, 0);
      }

      expect(w.closedTabs.length, ClosedTabs.capacity);
      expect(w.closedTabs.last?.path, 'n${ClosedTabs.capacity + 4}.md');
      expect(_stack(w), isNot(contains('n0.md')));
    });

    test('a new tab, a moved tab and a phone cap are not closes', () {
      var w = Workspace.empty.open('a.md').newTab();
      w = w.close(0, 1); // the new tab
      expect(w.closedTabs.isEmpty, isTrue);

      final moved = _opened(['a.md', 'b.md']).moveTab(0, 1, 1);
      expect(moved.closedTabs.isEmpty, isTrue);

      final capped = _opened(['a.md', 'b.md'])
          .closePath('a.md', reopenable: false);
      expect(capped.closedTabs.isEmpty, isTrue);
      expect(
        capped.places['a.md'],
        isNull,
        reason: 'no memento here; the call still goes through keepPlaces',
      );
    });

    test('a note replaced in its tab, or deleted, is not on it', () {
      final replaced = _opened(['a.md']).replaceActive('b.md');
      expect(replaced.closedTabs.isEmpty, isTrue);

      final deleted = _opened(['a.md', 'b.md']).close(0, 1).deleted('b.md');
      expect(deleted.closedTabs.isEmpty, isTrue);
    });

    test('closing everything pushes every tab, both panes', () {
      final w = _opened(['a.md', 'b.md']).splitWith(0, 1, SplitAxis.right);
      final closed = w.closeAll();

      expect(closed.closedTabs.entries, [
        const ClosedTab('a.md', 0),
        const ClosedTab('b.md', 1),
      ]);
    });

    test('a rename follows the entry, a folder rename its notes', () {
      final w = _opened(['Docs/a.md', 'b.md']).close(0, 0).close(0, 0);
      final renamed = w.renamed('Docs', 'Notes');

      expect(_stack(renamed), ['Notes/a.md', 'b.md']);
    });

    test('a delete forgets the entries under it', () {
      final w = _opened(['Docs/a.md', 'b.md']).close(0, 0).close(0, 0);

      expect(_stack(w.deleted('Docs')), ['b.md']);
    });
  });

  group('reopening', () {
    test('the last closed tab comes back and shows', () {
      final w = _opened(['a.md', 'b.md', 'c.md']).close(0, 2).close(0, 1);

      final back = w.reopenClosed();

      expect(back.activePath, 'b.md');
      expect(back.tabs.map((t) => t.path), ['a.md', 'b.md']);
      expect(_stack(back), ['c.md'], reason: 'one step off the stack');
      expect(_stack(back.reopenClosed()), isEmpty);
    });

    test('where the note was left comes back with it', () {
      var w = _opened(['a.md', 'b.md']);
      w = w.withMemento('b.md', const NoteMemento(scrollLine: 40));
      w = w.close(0, 1);

      final back = w.reopenClosed();

      expect(back.panes[0].activeTab?.memento.scrollLine, 40);
    });

    test('a note gone from disk is skipped, and forgotten', () {
      final w = _opened(['a.md', 'b.md', 'c.md']).close(0, 2).close(0, 1);

      final back = w.reopenClosed(gone: {'b.md'});

      expect(back.activePath, 'c.md', reason: 'b is gone: the one before it');
      expect(back.tabs.map((t) => t.path), ['a.md', 'c.md']);
    });

    test(
      'nothing left that can come back leaves the tabs, drops the stack',
      () {
        final w = _opened(['a.md', 'b.md']).close(0, 1);

        final back = w.reopenClosed(gone: {'b.md'});

        expect(back.tabs.map((t) => t.path), ['a.md']);
        expect(back.closedTabs.isEmpty, isTrue);
      },
    );

    test('a note open again by another way is not opened twice', () {
      final w = _opened(['a.md', 'b.md']).close(0, 1).open('b.md');

      final back = w.reopenClosed();

      expect(back.tabs.map((t) => t.path), ['a.md', 'b.md']);
      expect(back.closedTabs.isEmpty, isTrue);
    });

    test('into the pane it was in, or the focused one when that is gone', () {
      var w = _opened(['a.md', 'b.md', 'c.md']);
      w = w.splitWith(0, 2, SplitAxis.right); // c in pane 1, focused
      w = w.close(1, 0); // c closed: the split collapses

      expect(w.panes, hasLength(1));
      final back = w.reopenClosed();
      expect(back.tabs.map((t) => t.path), ['a.md', 'b.md', 'c.md']);
      expect(back.activePath, 'c.md');

      final split = _opened(['a.md', 'b.md']).splitWith(0, 1, SplitAxis.right);
      final closed = split.close(0, 0);
      final reopened = closed.reopenClosed();
      expect(reopened.locate('a.md')?.pane, 0);
    });
  });

  group('the stored form', () {
    test('the stack survives a round trip', () {
      final w = _opened(['a.md', 'b.md']).close(0, 1).close(0, 0);

      final read = Workspace.fromJson(jsonDecode(jsonEncode(w.toJson())));

      expect(read.closedTabs, w.closedTabs);
    });

    test('a workspace without one reads as an empty stack', () {
      final json = _opened(['a.md']).toJson();

      expect(json.containsKey('closed'), isFalse);
      expect(Workspace.fromJson(json).closedTabs.isEmpty, isTrue);
    });

    test('malformed entries are dropped', () {
      final json = Map<String, Object?>.of(_opened(['a.md']).toJson())
        ..['closed'] = [
          {'path': 'x.md', 'pane': 1},
          {'path': '', 'pane': 0},
          'junk',
          {'path': 'y.md'},
        ];

      final read = Workspace.fromJson(json);

      expect(read.closedTabs.entries, [
        const ClosedTab('x.md', 1),
        const ClosedTab('y.md', 0),
      ]);
    });
  });
}
