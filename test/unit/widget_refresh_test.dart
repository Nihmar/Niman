// Open-todos refresh (issue 6): pushes follow the open library's
// snapshot, and only reach configured todo widgets.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/todo/parser.dart';
import 'package:niman/src/todo/todo_store.dart';
import 'package:niman/src/widget/widget_refresh.dart';
import 'package:niman/src/widget/widget_updater.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_widget_host_service.dart';
import '../fakes/fake_widget_pin_store.dart';
import '../fakes/fake_widget_placement_store.dart';

void main() {
  late FakeLibrarySession session;
  late List<(String, String?)> saves;

  WidgetUpdater recorder() {
    return WidgetUpdater(
      saveData: (id, data) async {
        saves.add((id, data));
        return true;
      },
      updateWidgets:
          ({required androidName, required qualifiedAndroidName}) async {
            return true;
          },
    );
  }

  TodoSnapshot snapshot(List<String> lines) {
    return TodoSnapshot(
      todo: <TodoEntry>[
        for (var i = 0; i < lines.length; i++)
          TodoEntry(lineIndex: i, task: parseTodoLine(lines[i])),
      ],
      done: const <TodoEntry>[],
    );
  }

  setUp(() {
    session = FakeLibrarySession();
    saves = [];
  });

  test('without an open library nothing pushes', () async {
    await refreshTodoWidgets(
      session: session,
      snapshot: snapshot(['task']),
      updater: recorder(),
    );
    expect(saves, isEmpty);
  });

  test('without widgets nothing pushes', () async {
    final root = p.join('/fake', 'Work');
    await session.open(root, create: false);
    await refreshTodoWidgets(
      session: session,
      snapshot: snapshot(['task']),
      updater: recorder(),
    );
    expect(saves, isEmpty);
  });

  test('a null snapshot pushes nothing', () async {
    final root = p.join('/fake', 'Work');
    await session.open(root, create: false);
    session.seedWidgetConfig(
      androidWidgetId: 7,
      provider: 'todo',
      libraryPath: root,
    );
    await refreshTodoWidgets(
      session: session,
      snapshot: null,
      updater: recorder(),
    );
    expect(saves, isEmpty);
  });

  test('a todo widget gets the sorted rows with its library', () async {
    final root = p.join('/fake', 'Work');
    await session.open(root, create: false);
    session.seedWidgetConfig(
      androidWidgetId: 7,
      provider: 'todo',
      libraryPath: root,
    );
    await refreshTodoWidgets(
      session: session,
      snapshot: snapshot(['undated', 'soon due:2026-09-08']),
      updater: recorder(),
    );

    expect(saves, hasLength(1));
    expect(saves.single.$1, 'todo_7');
    final payload = jsonDecode(saves.single.$2!) as Map<String, Object?>;
    expect(payload['library'], root);
    final items = payload['rows']! as List<Object?>;
    // Sections by due date, a header before its rows; the fixed date is
    // long past, so it stays overdue however late the test runs.
    expect(
      [
        for (final item in items.cast<Map<String, Object?>>())
          if (item['kind'] == 'section') item['section'] else item['text'],
      ],
      ['due.overdue', 'soon', 'due.none', 'undated'],
    );
    expect(payload['total'], 2);
    expect(payload['language'], isA<String>());
  });

  test('note widgets and other libraries are left alone', () async {
    final root = p.join('/fake', 'Work');
    final elsewhere = p.join('/fake', 'Personal');
    await session.open(root, create: false);
    session
      ..seedWidgetConfig(
        androidWidgetId: 7,
        provider: 'todo',
        libraryPath: elsewhere,
      )
      ..seedWidgetConfig(
        androidWidgetId: 8,
        provider: 'note',
        libraryPath: root,
        notePath: 'Todo.md',
      );
    await refreshTodoWidgets(
      session: session,
      snapshot: snapshot(['task']),
      updater: recorder(),
    );
    expect(saves, isEmpty);
  });

  test('an unknown placed instance adopts the open library', () async {
    final root = p.join('/fake', 'Work');
    await session.open(root, create: false);
    final host = FakeWidgetHostService()..todoIds = [7];
    await refreshTodoWidgets(
      session: session,
      snapshot: snapshot(['task']),
      updater: recorder(),
      host: host,
    );

    final adopted = await session.widgetConfigsFor(root);
    expect(adopted.map((c) => c.androidWidgetId), [7]);
    expect(saves.map((s) => s.$1), ['todo_7']);
  });

  test('a known instance keeps its library on adopt', () async {
    final root = p.join('/fake', 'Work');
    final elsewhere = p.join('/fake', 'Personal');
    await session.open(root, create: false);
    session.seedWidgetConfig(
      androidWidgetId: 7,
      provider: 'todo',
      libraryPath: elsewhere,
    );
    final host = FakeWidgetHostService()..todoIds = [7];
    await refreshTodoWidgets(
      session: session,
      snapshot: snapshot(['task']),
      updater: recorder(),
      host: host,
    );

    // Still pinned elsewhere, so the open library pushes nothing for it.
    expect(
      (await session.widgetConfigsFor(elsewhere)).map((c) => c.libraryPath),
      [elsewhere],
    );
    expect(await session.widgetConfigsFor(root), isEmpty);
    expect(saves, isEmpty);
  });

  group('note widgets', () {
    late FakeWidgetHostService host;
    late FakeWidgetPinStore pins;
    late Map<String, String?> files;

    setUp(() {
      host = FakeWidgetHostService();
      pins = FakeWidgetPinStore();
      files = {};
    });

    Future<void> refreshNotes() {
      return refreshNoteWidgets(
        session: session,
        updater: recorder(),
        host: host,
        pinStore: pins,
        readNote: (root, notePath) async => files[notePath],
      );
    }

    test('without widgets nothing pushes', () async {
      final root = p.join('/fake', 'Work');
      await session.open(root, create: false);
      files['Note.md'] = 'hello';
      await refreshNotes();
      expect(saves, isEmpty);
    });

    test('an unknown instance adopts the pin and pushes', () async {
      final root = p.join('/fake', 'Work');
      await session.open(root, create: false);
      host.noteIds = [7];
      pins.pin = (libraryPath: root, notePath: 'Note.md');
      files['Note.md'] = '# hi\n\nbody text\n';

      await refreshNotes();

      expect(pins.pin, isNull, reason: 'the pin is consumed');
      final adopted = await session.widgetConfigsFor(root);
      expect(adopted.map((c) => c.notePath), ['Note.md']);
      expect(saves.map((s) => s.$1), ['note_7']);
      final payload = jsonDecode(saves.single.$2!) as Map<String, Object?>;
      expect(payload['kind'], 'note');
      expect(payload['title'], 'Note');
      expect(payload['body'], '# hi\n\nbody text');
    });

    test('a list note pushes checklist rows', () async {
      final root = p.join('/fake', 'Work');
      await session.open(root, create: false);
      session.seedWidgetConfig(
        androidWidgetId: 7,
        provider: 'note',
        libraryPath: root,
        notePath: 'List.md',
      );
      files['List.md'] = '---\ntype: list\n---\n- [ ] milk\n- [x] eggs\n';

      await refreshNotes();

      final payload = jsonDecode(saves.single.$2!) as Map<String, Object?>;
      expect(payload['kind'], 'list');
      expect(payload['rows'], [
        {'text': 'milk', 'checked': false, 'line': 3, 'depth': 0},
        {'text': 'eggs', 'checked': true, 'line': 4, 'depth': 0},
      ]);
    });

    test('a deleted note pushes missing', () async {
      final root = p.join('/fake', 'Work');
      await session.open(root, create: false);
      session.seedWidgetConfig(
        androidWidgetId: 7,
        provider: 'note',
        libraryPath: root,
        notePath: 'Gone.md',
      );

      await refreshNotes();

      final payload = jsonDecode(saves.single.$2!) as Map<String, Object?>;
      expect(payload['kind'], 'missing');
      expect(payload['title'], 'Gone');
    });

    test("another library's pin is put back, not consumed", () async {
      final root = p.join('/fake', 'Work');
      final elsewhere = p.join('/fake', 'Personal');
      await session.open(root, create: false);
      host.noteIds = [7];
      pins.pin = (libraryPath: elsewhere, notePath: 'Note.md');
      ({String libraryPath, String notePath})? restored;
      await refreshNoteWidgets(
        session: session,
        updater: recorder(),
        host: host,
        pinStore: pins,
        restorePin: ({required libraryPath, required notePath}) async {
          restored = (libraryPath: libraryPath, notePath: notePath);
          return true;
        },
        readNote: (root, notePath) async => files[notePath],
      );

      expect(await session.widgetConfigsFor(root), isEmpty);
      expect(saves, isEmpty);
      expect(restored, (libraryPath: elsewhere, notePath: 'Note.md'));
    });
  });

  group('placement priority', () {
    late FakeWidgetHostService host;
    late FakeWidgetPlacementStore placement;

    setUp(() {
      host = FakeWidgetHostService();
      placement = FakeWidgetPlacementStore();
    });

    test('a todo choice beats the open library', () async {
      final root = p.join('/fake', 'Work');
      final elsewhere = p.join('/fake', 'Personal');
      await session.open(root, create: false);
      host.todoIds = [7];
      placement.todoConfigs[7] = (library: elsewhere);
      await refreshTodoWidgets(
        session: session,
        snapshot: snapshot(['task']),
        updater: recorder(),
        host: host,
        placement: placement,
      );

      expect(await session.widgetConfigsFor(root), isEmpty);
      expect(
        (await session.widgetConfigsFor(elsewhere)).map((c) => c.libraryPath),
        [elsewhere],
      );
      expect(saves, isEmpty);
    });

    test('a note choice beats the pin', () async {
      final root = p.join('/fake', 'Work');
      await session.open(root, create: false);
      host.noteIds = [7];
      placement.noteConfigs[7] = (library: root, note: 'Picked.md');
      final pins = FakeWidgetPinStore()
        ..pin = (libraryPath: root, notePath: 'Pinned.md');
      await refreshNoteWidgets(
        session: session,
        updater: recorder(),
        host: host,
        pinStore: pins,
        placement: placement,
        readNote: (root, notePath) async => 'body',
      );

      // The pin survives for the next unknown instance.
      expect(pins.pin, isNotNull);
      final adopted = await session.widgetConfigsFor(root);
      expect(adopted.map((c) => c.notePath), ['Picked.md']);
      expect(saves.map((s) => s.$1), ['note_7']);
    });
  });

  group('reconfiguring a placed widget (#1487)', () {
    test('a note widget takes the note its config screen chose', () async {
      final host = FakeWidgetHostService();
      final placement = FakeWidgetPlacementStore();
      final root = p.join('/fake', 'Work');
      await session.open(root, create: false);
      session.seedWidgetConfig(
        androidWidgetId: 7,
        provider: 'note',
        libraryPath: root,
        notePath: 'Old.md',
      );
      host.noteIds = [7];
      placement.noteConfigs[7] = (library: root, note: 'New.md');
      final read = <String>[];
      await refreshNoteWidgets(
        session: session,
        updater: recorder(),
        host: host,
        placement: placement,
        readNote: (root, notePath) async {
          read.add(notePath);
          return 'body';
        },
      );

      final configs = await session.widgetConfigsFor(root);
      expect(configs.map((c) => c.notePath), ['New.md']);
      // And it is the new note that is pushed.
      expect(read, ['New.md']);
    });

    test('a note widget with no new choice keeps its note', () async {
      final host = FakeWidgetHostService();
      final root = p.join('/fake', 'Work');
      await session.open(root, create: false);
      session.seedWidgetConfig(
        androidWidgetId: 7,
        provider: 'note',
        libraryPath: root,
        notePath: 'Old.md',
      );
      host.noteIds = [7];
      await refreshNoteWidgets(
        session: session,
        updater: recorder(),
        host: host,
        placement: FakeWidgetPlacementStore(),
        readNote: (root, notePath) async => 'body',
      );
      expect((await session.widgetConfigsFor(root)).map((c) => c.notePath), [
        'Old.md',
      ]);
    });

    test(
      'a todo widget moves to the library its config screen chose',
      () async {
        final host = FakeWidgetHostService();
        final placement = FakeWidgetPlacementStore();
        final root = p.join('/fake', 'Work');
        final elsewhere = p.join('/fake', 'Personal');
        await session.open(root, create: false);
        session.seedWidgetConfig(
          androidWidgetId: 7,
          provider: 'todo',
          libraryPath: root,
        );
        host.todoIds = [7];
        placement.todoConfigs[7] = (library: elsewhere);
        await refreshTodoWidgets(
          session: session,
          snapshot: snapshot(['task']),
          updater: recorder(),
          host: host,
          placement: placement,
        );

        expect(await session.widgetConfigsFor(root), isEmpty);
        expect(
          (await session.widgetConfigsFor(elsewhere))
              .map((c) => c.androidWidgetId),
          [7],
        );
      },
    );
  });

  group('a todo widget filter (#1488)', () {
    test('each widget gets the tasks of its own filter', () async {
      final host = FakeWidgetHostService();
      final root = p.join('/fake', 'Work');
      await session.open(root, create: false);
      for (final id in [7, 8, 9]) {
        session.seedWidgetConfig(
          androidWidgetId: id,
          provider: 'todo',
          libraryPath: root,
        );
      }
      host.todoIds = [7, 8, 9];
      final filters = {
        7: ['+a'],
        8: ['+b'],
        9: ['+a'],
      };
      await refreshTodoWidgets(
        session: session,
        snapshot: snapshot(['alpha +a', 'beta +b', 'gamma']),
        updater: recorder(),
        host: host,
        filterOf: (id) async => filters[id]!,
      );

      String rows(String key) => saves.firstWhere((s) => s.$1 == key).$2!;
      expect(rows('todo_7'), contains('alpha'));
      expect(rows('todo_7'), isNot(contains('beta')));
      expect(rows('todo_8'), contains('beta'));
      expect(rows('todo_8'), isNot(contains('alpha')));
      // The same filter, the same payload.
      expect(rows('todo_9'), rows('todo_7'));
    });
  });

  group('stale configs', () {
    late FakeWidgetHostService host;

    setUp(() {
      host = FakeWidgetHostService();
    });

    test('a removed todo widget leaves no config and no push', () async {
      final root = p.join('/fake', 'Work');
      await session.open(root, create: false);
      session
        ..seedWidgetConfig(
          androidWidgetId: 7,
          provider: 'todo',
          libraryPath: root,
        )
        ..seedWidgetConfig(
          androidWidgetId: 8,
          provider: 'todo',
          libraryPath: root,
        );
      host.todoIds = [7];
      await refreshTodoWidgets(
        session: session,
        snapshot: snapshot(['task']),
        updater: recorder(),
        host: host,
      );

      expect(saves.map((s) => s.$1), ['todo_7']);
      expect(
        (await session.widgetConfigsFor(root)).map((c) => c.androidWidgetId),
        [7],
      );
    });

    test('a removed note widget leaves no config and no push', () async {
      final root = p.join('/fake', 'Work');
      await session.open(root, create: false);
      session
        ..seedWidgetConfig(
          androidWidgetId: 7,
          provider: 'note',
          libraryPath: root,
          notePath: 'A.md',
        )
        ..seedWidgetConfig(
          androidWidgetId: 8,
          provider: 'note',
          libraryPath: root,
          notePath: 'B.md',
        );
      host.noteIds = [7];
      await refreshNoteWidgets(
        session: session,
        updater: recorder(),
        host: host,
        readNote: (root, notePath) async => 'body',
      );

      expect(saves.map((s) => s.$1), ['note_7']);
      expect(
        (await session.widgetConfigsFor(root)).map((c) => c.androidWidgetId),
        [7],
      );
    });

    test('pruning one provider leaves the other provider alone', () async {
      final root = p.join('/fake', 'Work');
      await session.open(root, create: false);
      session
        ..seedWidgetConfig(
          androidWidgetId: 7,
          provider: 'todo',
          libraryPath: root,
        )
        ..seedWidgetConfig(
          androidWidgetId: 8,
          provider: 'note',
          libraryPath: root,
          notePath: 'A.md',
        );
      host.todoIds = [7];
      await refreshTodoWidgets(
        session: session,
        snapshot: snapshot(['task']),
        updater: recorder(),
        host: host,
      );

      final remaining = [
        for (final c in await session.widgetConfigsFor(root)) c.androidWidgetId,
      ]..sort();
      expect(remaining, [7, 8]);
    });
  });
}
