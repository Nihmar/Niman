// #535: the Home's model — what `.niman/home.json` holds, how the grid
// settles after a merge, and how actions follow a rename.
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/home/home_action.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/home/home_phone_size.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/home/home_tile_move.dart';
import 'package:niman/src/sync/state_merge.dart';

HomeLayout _read(String json) => HomeLayout.fromJson(jsonDecode(json))!;

void main() {
  group('JSON', () {
    test('the defaults survive a round trip', () {
      final again = HomeLayout.fromJson(
        jsonDecode(jsonEncode(HomeLayout.defaults.toJson())),
      );
      expect(again, HomeLayout.defaults);
    });

    test('is null for something that is not an object', () {
      expect(HomeLayout.fromJson([1, 2]), isNull);
      expect(HomeLayout.fromJson('x'), isNull);
    });

    test('a tile of a kind this build does not know is kept, not shown', () {
      final layout = _read(
        '{"weather": {"kind": "weather", "grid": [0, 0, 1, 1], "city": "x"},'
        ' "recent": {"kind": "recent", "grid": [1, 0, 1, 2]}}',
      );
      expect(layout.column.map((t) => t.id), ['recent']);
      expect(layout.toJson()['weather'], {
        'grid': [0, 0, 1, 1],
        'phone': {'at': HomeTile.unplaced},
        'kind': 'weather',
        'city': 'x',
      });
    });

    test('an action keeps the keys it does not know, and its unknown kind', () {
      final layout = _read(
        '{"a": {"kind": "actions", "actions": [ '
        '{"id": "1", "label": "Deck", "do": "study", "deck": "Spanish"}, '
        '{"id": "2", "label": "Meeting", "do": "newNote", "colour": "red",'
        ' "template": "T/m.md", "name": {"fixed": "{{date}}"},'
        ' "fields": {"who": {"ask": true}, "p": {"fixed": "alpha"}},'
        ' "open": false}]}}',
      );
      final [study, meeting] = layout['a']!.actions;
      expect(study.kind, isNull);
      expect(study.toJson(), {
        'id': '1',
        'label': 'Deck',
        'do': 'study',
        'deck': 'Spanish',
      });
      expect(meeting.kind, HomeActionKind.newNote);
      expect(meeting.name, const FieldPreset.value('{{date}}'));
      expect(meeting.fields, {
        'who': const FieldPreset.ask(),
        'p': const FieldPreset.value('alpha'),
      });
      expect(meeting.open, isFalse);
      expect(meeting.toJson()['colour'], 'red');
    });

    test('a broken grid cell is the default size, settled at the foot', () {
      final layout = _read(
        '{"recent": {"kind": "recent", "grid": [0, 0, 1, 2]},'
        ' "pinned": {"kind": "pinned", "grid": "nonsense"}}',
      ).settled();
      expect(layout['pinned']!.cell, (x: 0, y: 2, w: 1, h: 1));
    });

    test('a cell off the grid is clamped onto it', () {
      final layout = _read('{"r": {"kind": "recent", "grid": [3, -2, 9, 0]}}');
      expect(layout['r']!.cell, (x: 0, y: 0, w: 4, h: 1));
    });
  });

  group('settled', () {
    HomeLayout grid(Map<String, HomeCell> cells) => HomeLayout([
      for (final (i, e) in cells.entries.indexed)
        HomeTile(id: e.key, kind: HomeTileKind.pinned, cell: e.value, at: i),
    ]);

    test(
      'two tiles a merge put on the same cells: the later one goes down',
      () {
        final layout = grid({
          'a': (x: 0, y: 0, w: 2, h: 1),
          'b': (x: 1, y: 0, w: 2, h: 1),
        }).settled();
        expect(layout['a']!.cell, (x: 0, y: 0, w: 2, h: 1));
        expect(layout['b']!.cell, (x: 1, y: 1, w: 2, h: 1));
      },
    );

    test('the tile just placed keeps its place, the other one moves', () {
      final layout = grid({
        'a': (x: 0, y: 0, w: 2, h: 1),
        'b': (x: 1, y: 0, w: 2, h: 1),
      }).settled(first: 'b');
      expect(layout['b']!.cell, (x: 1, y: 0, w: 2, h: 1));
      expect(layout['a']!.cell, (x: 0, y: 1, w: 2, h: 1));
    });

    test('a tile keeps the row it was put on, gap or not', () {
      final layout = grid({
        'a': (x: 0, y: 2, w: 1, h: 1),
        'b': (x: 1, y: 5, w: 1, h: 2),
      }).settled();
      expect(layout['a']!.cell.y, 2);
      expect(layout['b']!.cell.y, 5);
    });

    test('a move down past a tile puts that tile under it', () {
      final layout = grid({
        'a': (x: 0, y: 1, w: 2, h: 1),
        'b': (x: 0, y: 1, w: 2, h: 1),
      }).settled(first: 'a');
      expect(layout['a']!.cell.y, 1);
      expect(layout['b']!.cell.y, 2);
    });

    test('a hidden tile is neither moved nor in the way', () {
      final layout = const HomeLayout([
        HomeTile(
          id: 'h',
          kind: HomeTileKind.recent,
          cell: (x: 0, y: 0, w: 4, h: 4),
          at: 0,
          hidden: true,
        ),
        HomeTile(
          id: 'a',
          kind: HomeTileKind.pinned,
          cell: (x: 0, y: 3, w: 1, h: 1),
          at: 1,
        ),
      ]).settled();
      expect(layout['h']!.cell, (x: 0, y: 0, w: 4, h: 4));
      expect(layout['a']!.cell.y, 3, reason: 'not pushed by a hidden one');
    });
  });

  group('sizes on a phone', () {
    HomeTile tile(String phone, {String kind = 'recent', int h = 2}) => _read(
      '{"t": {"kind": "$kind", "grid": [0, 0, 1, $h], "phone": $phone}}',
    )['t']!;

    test('a tile nobody sized is written as before, byte for byte', () {
      const text =
          '{"recent":{"kind":"recent","grid":[1,1,1,2],"phone":{"at":3}},'
          '"a":{"kind":"actions","grid":[0,0,2,1],"phone":{"at":0},'
          '"actions":[{"id":"n","label":"","do":"newNote"}]}}';
      expect(jsonEncode(_read(text).toJson()), text);
      for (final t in HomeLayout.defaults.toJson().values) {
        expect((t! as Map)['phone'], {'at': isA<int>()});
      }
    });

    test('without one it is as wide as the page, as tall as its cell', () {
      expect(tile('{"at": 0}').phoneSize, (columns: 2, rows: 2));
      expect(tile('{"at": 0}', h: 4).phoneSize, (columns: 2, rows: 4));
      expect(tile('{"at": 0}', kind: 'actions').phoneSize, (
        columns: 2,
        rows: null,
      ), reason: 'as tall as its buttons');
      expect(tile('{"at": 0}', kind: 'journalCalendar', h: 1).phoneSize, (
        columns: 2,
        rows: 1,
      ), reason: 'the least is for a size chosen here');
    });

    test('a size is read, clamped, and written back', () {
      final sized = tile('{"at": 0, "w": 1, "h": 3}');
      expect(sized.phoneSize, (columns: 1, rows: 3));
      expect(sized.cell, (x: 0, y: 0, w: 1, h: 2));
      expect(sized.toJson()['phone'], {'at': 0, 'w': 1, 'h': 3});
      expect(tile('{"at": 0, "w": 9, "h": -4}').phoneSize, (
        columns: 2,
        rows: 1,
      ));
      expect(tile('{"at": 0, "w": 0, "h": 40}').phoneSize, (
        columns: 1,
        rows: 4,
      ));
      final broken = tile('{"at": 0, "w": "wide", "h": [2]}');
      expect(broken.phoneSize, (columns: 2, rows: 2));
      expect(tile('"nonsense"').phoneSize, (columns: 2, rows: 2));
    });

    test('a calendar is never half a phone wide, nor one row tall', () {
      expect(
        tile('{"at": 0, "w": 1, "h": 1}', kind: 'journalCalendar').phoneSize,
        (columns: 2, rows: 2),
      );
    });

    test('what a later build writes there is written back', () {
      final layout = _read(
        '{"t": {"kind": "recent", "grid": [0, 0, 1, 2],'
        ' "phone": {"at": 1, "tint": "red", "h": 3}}}',
      );
      final next = layout
          .put(layout['t']!.sizedOnPhone((columns: 1, rows: 3)))
          .hide('t')
          .show('t');
      expect(next['t']!.toJson()['phone'], {
        'at': 2,
        'w': 1,
        'h': 3,
        'tint': 'red',
      });
    });

    test('sizing writes only what changed, and nothing once put back', () {
      final start = tile('{"at": 0}');
      final narrow = start.sizedOnPhone((columns: 1, rows: 2));
      expect(narrow.toJson()['phone'], {'at': 0, 'w': 1});
      expect(narrow.cell, start.cell);
      final tall = narrow.sizedOnPhone((columns: 1, rows: 4));
      expect(tall.toJson()['phone'], {'at': 0, 'w': 1, 'h': 4});
      expect(tall.sizedOnPhone((columns: 2, rows: 2)).toJson(), start.toJson());
      // Said in the file, and not touched here: it stays said.
      final said = tile('{"at": 0, "w": 2, "h": 2}');
      expect(said.sizedOnPhone((columns: 2, rows: 2)).toJson(), said.toJson());
    });

    test('a tile not sized in height follows the grid, a sized one not', () {
      final narrow = tile('{"at": 0, "w": 1}');
      const taller = (x: 0, y: 0, w: 1, h: 4);
      expect(narrow.copyWith(cell: taller).phoneSize, (columns: 1, rows: 4));
      final sized = tile('{"at": 0, "h": 1}');
      expect(sized.copyWith(cell: taller).phoneSize, (columns: 2, rows: 1));
    });

    test('hiding, showing, reordering and settling keep a size', () {
      final sized = HomeLayout.defaults.put(
        HomeLayout.defaults['recent']!.sizedOnPhone((columns: 1, rows: 3)),
      );
      for (final next in [
        sized.hide('recent').show('recent'),
        sized.moved('recent', 0),
        sized.settled(first: 'recent'),
        sized.ordered(['pinned']),
        sized.renamed('Work', 'Job', isDir: true),
      ]) {
        expect(next['recent']!.phoneSize, (columns: 1, rows: 3));
      }
      expect(sized, isNot(HomeLayout.defaults));
      expect(sized.settled(), sized, reason: 'the grid has not moved');
    });

    test('an edit carries a size onto the Home the file holds (#691)', () {
      final sized = HomeLayout.defaults.put(
        HomeLayout.defaults['recent']!.sizedOnPhone((columns: 1, rows: 3)),
      );
      final kept = HomeLayout.defaults
          .hide('pinned')
          .withEdit(from: HomeLayout.defaults, to: sized);
      expect(kept['recent']!.phoneSize, (columns: 1, rows: 3));
      expect(kept['pinned']!.hidden, isTrue);
    });

    test('a size set here and a tile moved elsewhere merge, key by key', () {
      const base =
          '{"a": {"kind": "recent", "grid": [0, 0, 1, 2], "phone": {"at": 0}},'
          ' "b": {"kind": "pinned", "grid": [1, 0, 1, 1], "phone": {"at": 1}}}';
      final home = _read(base);
      final here = home.put(home['a']!.sizedOnPhone((columns: 1, rows: 2)));
      final there = home.put(
        home['b']!.copyWith(cell: (x: 3, y: 0, w: 1, h: 1)),
      );
      final merged = _read(
        mergeSettingsJson(
          base: base,
          local: jsonEncode(here.toJson()),
          remote: jsonEncode(there.toJson()),
          localNewer: false,
        )!,
      );
      expect(merged['a']!.phoneSize, (columns: 1, rows: 2));
      expect(merged['b']!.cell.x, 3);
    });

    test('a step that there is no room for is not one', () {
      Set<HomeTileMove> can(HomeTile tile) => {
        for (final move in HomeTileMove.values)
          if (tile.canSizeOnPhone(move)) move,
      };
      expect(can(tile('{"at": 0}')), {
        HomeTileMove.narrower,
        HomeTileMove.taller,
        HomeTileMove.shorter,
      });
      expect(can(tile('{"at": 0, "w": 1, "h": 1}')), {
        HomeTileMove.wider,
        HomeTileMove.taller,
      });
      expect(can(tile('{"at": 0, "h": 4}')), {
        HomeTileMove.narrower,
        HomeTileMove.shorter,
      });
      expect(can(tile('{"at": 0}', kind: 'journalCalendar')), {
        HomeTileMove.taller,
      });
      expect(can(tile('{"at": 0}', kind: 'actions')), {
        HomeTileMove.narrower,
        HomeTileMove.taller,
      });
      expect(can(tile('{"at": 0, "h": 2}', kind: 'actions')), {
        HomeTileMove.narrower,
        HomeTileMove.taller,
        HomeTileMove.shorter,
      });
    });
  });

  group('moved', () {
    List<String> ids(HomeLayout layout) => [
      for (final t in layout.column) t.id,
    ];

    test('puts a shown tile at a place of the column', () {
      expect(ids(HomeLayout.defaults.moved('pinned', 0)).first, 'pinned');
      expect(ids(HomeLayout.defaults.moved('actions', 99)).last, 'actions');
      expect(ids(HomeLayout.defaults.moved('actions', 1)).take(2), [
        'journalToday',
        'actions',
      ]);
    });

    test(
      'leaves the hidden ones among the others, and written as they were',
      () {
        final layout = HomeLayout.defaults.hide('tasksDue');
        final next = layout.moved('recent', 0);
        expect(ids(next).first, 'recent');
        expect(next['tasksDue']!.at, layout['tasksDue']!.at);
        expect(identical(layout.moved('tasksDue', 0), layout), isTrue);
      },
    );
  });

  group('add', () {
    test('shows again the hidden tile of a kind a Home holds once', () {
      final hidden = HomeLayout.defaults.put(
        HomeLayout.defaults['recent']!.copyWith(hidden: true),
      );
      final shown = hidden.add(HomeTileKind.recent);
      expect(shown.tiles, hasLength(hidden.tiles.length));
      expect(shown['recent']!.hidden, isFalse);
      expect(shown.column.last.id, 'recent');
    });

    test('is a no-op for a shown one of a kind a Home holds once', () {
      expect(HomeLayout.defaults.add(HomeTileKind.recent), HomeLayout.defaults);
    });

    test('adds another search tile under a fresh id, at the foot', () {
      final once = HomeLayout.defaults.add(
        HomeTileKind.search,
        random: Random(1),
      );
      final twice = once.add(HomeTileKind.search, random: Random(1));
      final searches = twice.tiles
          .where((t) => t.kind == HomeTileKind.search)
          .toList();
      expect(searches, hasLength(2));
      expect(searches[0].id, isNot(searches[1].id));
      expect(searches[0].id, startsWith('search-'));
      // At the foot: at or below every tile the default Home already has.
      for (final tile in once.tiles) {
        expect(
          searches[0].cell.y,
          greaterThanOrEqualTo(tile.cell.y),
          reason: 'below ${tile.id}',
        );
      }
    });
  });

  test('ordered renumbers the column, the rest after', () {
    final layout = HomeLayout.defaults.ordered(['pinned', 'recent']);
    expect(layout.column.map((t) => t.id), [
      'pinned',
      'recent',
      'actions',
      'journalToday',
      'tasksDue',
      'eventsToday',
      'continueReading',
    ]);
  });

  group('renamed', () {
    final layout = _read(
      '{"a": {"kind": "actions", "actions": [ '
      '{"id": "1", "label": "M", "do": "newNote",'
      ' "template": "Templates/Meeting.md", "folder": "Work/Meetings"}, '
      '{"id": "2", "label": "O", "do": "openNote", "path": "Work/Plan.md"}]}}',
    );

    test('a renamed template is followed', () {
      final next = layout.renamed(
        'Templates/Meeting.md',
        'Templates/Call.md',
        isDir: false,
      );
      expect(next['a']!.actions.first.template, 'Templates/Call.md');
    });

    test('a renamed folder carries the folder and what is under it', () {
      final next = layout.renamed('Work', 'Job', isDir: true);
      final [meeting, open] = next['a']!.actions;
      expect(meeting.folder, 'Job/Meetings');
      expect(open.path, 'Job/Plan.md');
    });

    test('a move that touches nothing returns the same layout', () {
      expect(
        identical(layout.renamed('Other', 'Else', isDir: true), layout),
        isTrue,
      );
    });
  });

  group('HomeAction', () {
    test('asks before a new note only when something is asked', () {
      const plain = HomeAction(
        id: 'a',
        label: '',
        kind: HomeActionKind.newNote,
        name: FieldPreset.value('Inbox'),
      );
      expect(plain.asks, isFalse);
      expect(plain.copyWith(name: const FieldPreset.ask()).asks, isTrue);
      expect(plain.copyWith(template: 'T/x.md').asks, isTrue);
      expect(
        const HomeAction(id: 'j', label: '', kind: HomeActionKind.journal).asks,
        isFalse,
      );
    });

    test('needs its template and its note, never its folder', () {
      const action = HomeAction(
        id: 'a',
        label: '',
        kind: HomeActionKind.newNote,
        template: 'T/x.md',
        folder: 'Inbox',
      );
      expect(action.requiredPaths, ['T/x.md']);
    });
  });
}
