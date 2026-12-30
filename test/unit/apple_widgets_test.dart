// #1495: what the app hands the Apple widgets — the files, the index that
// names the libraries, and the refresh that builds the payloads for the kinds
// that are placed.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:niman/src/flashcards/deck_summary.dart';
import 'package:niman/src/todo/parser.dart';
import 'package:niman/src/todo/todo_store.dart';
import 'package:niman/src/widget/apple_widgets.dart';
import 'package:niman/src/widget/apple_widgets_refresh.dart';

import '../fakes/fake_library_session.dart';

final class _MemoryStore implements AppleWidgetStore {
  new() : kinds = const <String>{};

  Set<String> kinds;
  final Map<String, String> files = {};
  int publishes = 0;

  @override
  Future<Set<String>> placed() async => kinds;

  @override
  Future<bool> publish(Map<String, String> next) async {
    publishes++;
    files.addAll(next);
    return true;
  }

  @override
  Future<String?> read(String path) async => files[path];
}

Map<String, Object?> json(String? text) =>
    jsonDecode(text!) as Map<String, Object?>;

final class _FailingStore extends _MemoryStore {
  bool works = false;

  @override
  Future<bool> publish(Map<String, String> next) async =>
      works && await super.publish(next);
}

void main() {
  group('appleLibraryDir', () {
    test('is a short name of the path, the same each time', () {
      final dir = appleLibraryDir('/Users/me/Notes');
      expect(dir, matches(RegExp(r'^lib-[0-9a-f]{8}$')));
      expect(appleLibraryDir('/Users/me/Notes'), dir);
      expect(appleLibraryDir('/Users/me/Other'), isNot(dir));
    });

    test('a note file is named by its path alone', () {
      expect(appleNoteFile('Lists/Todo.md'), appleNoteFile('Lists/Todo.md'));
      expect(appleNoteFile('Lists/Todo.md'), isNot(appleNoteFile('Todo.md')));
      expect(appleNoteFile('a.md'), matches(RegExp(r'^n-[0-9a-f]{8}\.json$')));
    });
  });

  group('AppleWidgetPublisher', () {
    late _MemoryStore store;
    late AppleWidgetPublisher publisher;

    setUp(() {
      store = _MemoryStore();
      publisher = AppleWidgetPublisher(store: store);
    });

    test(
      'writes the payloads under the library folder, and the index',
      () async {
        await publisher.publish(
          library: '/n/Work',
          name: 'Work',
          language: 'it',
          todo: '{"rows":[]}',
          study: '{"total":0}',
        );
        final dir = appleLibraryDir('/n/Work');
        expect(store.files['$dir/todo.json'], '{"rows":[]}');
        expect(store.files['$dir/study.json'], '{"total":0}');
        final index = json(store.files['index.json']);
        expect(index['language'], 'it');
        expect(index['libraries'], [
          {'path': '/n/Work', 'name': 'Work', 'dir': dir, 'current': true},
        ]);
      },
    );

    test('a payload left out is a file left as it was', () async {
      await publisher.publish(
        library: '/n/Work',
        name: 'Work',
        todo: '{"a":1}',
      );
      await publisher.publish(
        library: '/n/Work',
        name: 'Work',
        study: '{"b":2}',
      );
      final dir = appleLibraryDir('/n/Work');
      expect(store.files['$dir/todo.json'], '{"a":1}');
      expect(store.files['$dir/study.json'], '{"b":2}');
    });

    test('a second library takes the lead, the first is kept', () async {
      await publisher.publish(
        library: '/n/Work',
        name: 'Work',
        language: 'de',
        todo: '{}',
      );
      await publisher.publish(library: '/n/Home', name: 'Home', todo: '{}');
      final index = json(store.files['index.json']);
      final libraries = index['libraries']! as List<Object?>;
      expect(
        [for (final l in libraries) (l! as Map)['name']],
        ['Home', 'Work'],
      );
      expect(
        [for (final l in libraries) (l! as Map)['current']],
        [true, false],
      );
      // The language stays the last one the app said.
      expect(index['language'], 'de');
    });

    test('the notes to choose from are listed with their payloads', () async {
      await publisher.publish(
        library: '/n/Work',
        name: 'Work',
        notes: [
          (path: 'Lists/Todo.md', title: 'Todo', payload: '{"kind":"list"}'),
          (path: 'Plan.md', title: 'Plan', payload: '{"kind":"note"}'),
        ],
      );
      final dir = appleLibraryDir('/n/Work');
      final listed =
          json(store.files['$dir/notes.json'])['notes']! as List<Object?>;
      expect([for (final n in listed) (n! as Map)['title']], ['Todo', 'Plan']);
      final first = listed.first! as Map;
      expect(first['path'], 'Lists/Todo.md');
      expect(store.files['$dir/${first['file']}'], '{"kind":"list"}');
    });

    test('a library that was encrypted leaves nothing in the files', () async {
      Future<void> publish() => publisher.publish(
        library: '/n/Work',
        name: 'Work',
        todo: '{"rows":["secret"]}',
        study: '{"total":"secret"}',
        notes: [(path: 'Plan.md', title: 'secret', payload: '{"a":"secret"}')],
      );
      await publish();
      expect(store.files.values.join(), contains('secret'));
      DeviceFolders.sealedLibrary = '/n/Work';
      addTearDown(() => DeviceFolders.sealedLibrary = null);
      await publish();
      expect(store.files.values.join(), isNot(contains('secret')));
      expect(json(store.files['index.json'])['libraries'], hasLength(1));
    });

    test('two publishes at once both land, the index holding both', () async {
      await Future.wait([
        publisher.publish(library: '/n/Work', name: 'Work', todo: '{}'),
        publisher.publish(library: '/n/Home', name: 'Home', todo: '{}'),
      ]);
      final libraries =
          json(store.files['index.json'])['libraries']! as List<Object?>;
      expect(libraries, hasLength(2));
    });

    test('an index that does not parse is written again', () async {
      store.files['index.json'] = 'not json';
      await publisher.publish(library: '/n/Work', name: 'Work', todo: '{}');
      expect(
        json(store.files['index.json'])['libraries']! as List<Object?>,
        hasLength(1),
      );
    });

    test(
      'a file that would be written as it is is left, and so is the draw',
      () async {
        await publisher.publish(
          library: '/n/Work',
          name: 'Work',
          todo: '{"a":1}',
        );
        expect(store.publishes, 1);
        await publisher.publish(
          library: '/n/Work',
          name: 'Work',
          todo: '{"a":1}',
        );
        expect(store.publishes, 1);
        await publisher.publish(
          library: '/n/Work',
          name: 'Work',
          todo: '{"a":2}',
        );
        expect(store.publishes, 2);
      },
    );

    test('a write that failed is tried again', () async {
      final failing = _FailingStore();
      final again = AppleWidgetPublisher(store: failing);
      await again.publish(library: '/n/Work', name: 'Work', todo: '{}');
      failing.works = true;
      await again.publish(library: '/n/Work', name: 'Work', todo: '{}');
      expect(failing.files, isNotEmpty);
    });

    test('a library is named by its folder', () {
      expect(AppleWidgetPublisher.nameOf('/n/Work'), 'Work');
      expect(AppleWidgetPublisher.nameOf('/n/Work/'), 'Work');
    });
  });

  group('the store', () {
    test('is none where there are no widgets', () async {
      final store = createAppleWidgetStore(isApple: false);
      expect(store, isA<NoAppleWidgetStore>());
      expect(await store.placed(), isEmpty);
      expect(await store.publish({'a': 'b'}), isFalse);
      expect(await store.read('a'), isNull);
    });

    test('is the plugin on the Apple platforms', () {
      expect(
        createAppleWidgetStore(isApple: true),
        isA<PlatformAppleWidgetStore>(),
      );
    });
  });

  group('AppleWidgetRefresh', () {
    late FakeLibrarySession session;
    late _MemoryStore store;

    TodoSnapshot snapshot(List<String> lines) => TodoSnapshot(
      todo: [
        for (var i = 0; i < lines.length; i++)
          TodoEntry(lineIndex: i, task: parseTodoLine(lines[i])),
      ],
      done: const [],
    );

    final reads = <String>[];

    AppleWidgetRefresh refresh({
      TodoSnapshot? todos,
      List<DeckSummary>? decks,
      List<String> notes = const [],
    }) => AppleWidgetRefresh(
      session: session,
      todos: () => todos,
      decks: () async => decks,
      publisher: AppleWidgetPublisher(store: store),
      notes: () async => notes,
      readNote: (root, path) async {
        reads.add(path);
        return path == 'gone.md' ? null : '# $path\n\nText\n';
      },
    );

    setUp(() async {
      reads.clear();
      session = FakeLibrarySession();
      store = _MemoryStore();
      await session.open('/n/Work', create: false);
    });

    test('with no widget placed nothing is written', () async {
      await refresh(todos: snapshot(['buy milk'])).request();
      expect(store.publishes, 0);
    });

    test('a platform with no widgets asks nothing', () async {
      final none = AppleWidgetRefresh(
        session: session,
        todos: () => null,
        decks: () async => null,
        publisher: AppleWidgetPublisher(store: const NoAppleWidgetStore()),
      );
      expect(none.active, isFalse);
      await none.request();
    });

    test('the todo widget gets the todo payload of the open library', () async {
      store.kinds = {appleTodoWidgetKind};
      await refresh(todos: snapshot(['buy milk @shop', 'call'])).request();
      final dir = appleLibraryDir('/n/Work');
      final payload = json(store.files['$dir/todo.json']);
      expect(payload['library'], '/n/Work');
      expect(payload['total'], 2);
      expect(store.files.containsKey('$dir/study.json'), isFalse);
      expect(store.files.containsKey('$dir/notes.json'), isFalse);
    });

    test('a todo list not loaded yet publishes nothing', () async {
      store.kinds = {appleTodoWidgetKind};
      await refresh().request();
      expect(store.publishes, 0);
    });

    test('the Study widget gets the decks to study today', () async {
      store.kinds = {appleStudyWidgetKind};
      await refresh(
        decks: const [
          DeckSummary(
            path: 'Decks/Spanish.md',
            name: 'Spanish',
            category: [],
            tags: [],
            total: 10,
            due: 3,
            fresh: 5,
            newAvailable: 2,
          ),
        ],
      ).request();
      final payload = json(
        store.files['${appleLibraryDir('/n/Work')}/study.json'],
      );
      expect(payload['total'], 5);
      expect(
        [
          for (final r in payload['rows']! as List<Object?>)
            (r! as Map)['kind'],
        ],
        ['group', 'deck'],
      );
    });

    test(
      'the Note widget gets the notes to choose from, a gone one too',
      () async {
        store.kinds = {appleNoteWidgetKind};
        await refresh(notes: ['Plan.md', 'gone.md']).request();
        final dir = appleLibraryDir('/n/Work');
        final listed =
            json(store.files['$dir/notes.json'])['notes']! as List<Object?>;
        expect(listed, hasLength(2));
        final byTitle = {
          for (final n in listed)
            (n! as Map)['title']: json(
              store.files['$dir/${(n as Map)['file']}'],
            ),
        };
        expect(byTitle['Plan']!['kind'], 'note');
        expect(byTitle['gone']!['kind'], 'missing');
      },
    );

    group('the notes of the Note widget', () {
      Future<void> configured(String dir, List<String> files) async {
        store.files[appleConfiguredNotesFile] = jsonEncode({
          'notes': [for (final f in files) '$dir/$f'],
        });
      }

      test('a note a widget is set to stays published when the picker '
          'no longer offers it', () async {
        store.kinds = {appleNoteWidgetKind};
        final dir = appleLibraryDir('/n/Work');
        // What was published when the widget was set to Old.md.
        store.files['$dir/notes.json'] = jsonEncode({
          'notes': [
            {'path': 'Old.md', 'title': 'Old', 'file': appleNoteFile('Old.md')},
          ],
        });
        await configured(dir, [appleNoteFile('Old.md')]);
        await refresh(notes: ['Plan.md']).request();
        final listed =
            json(store.files['$dir/notes.json'])['notes']! as List<Object?>;
        expect(
          [for (final n in listed) (n! as Map)['path']],
          ['Plan.md', 'Old.md'],
        );
        expect(
          json(store.files['$dir/${appleNoteFile('Old.md')}'])['kind'],
          'note',
        );
      });

      test('a configured note that is also offered is listed once', () async {
        store.kinds = {appleNoteWidgetKind};
        final dir = appleLibraryDir('/n/Work');
        store.files['$dir/notes.json'] = jsonEncode({
          'notes': [
            {
              'path': 'Plan.md',
              'title': 'Plan',
              'file': appleNoteFile('Plan.md'),
            },
          ],
        });
        await configured(dir, [appleNoteFile('Plan.md')]);
        await refresh(notes: ['Plan.md']).request();
        final listed =
            json(store.files['$dir/notes.json'])['notes']! as List<Object?>;
        expect(listed, hasLength(1));
      });

      test('a configuration of another library, or one nobody can read, '
          'adds nothing', () async {
        store.kinds = {appleNoteWidgetKind};
        await configured(appleLibraryDir('/n/Other'), ['n-00000000.json']);
        await refresh(notes: ['Plan.md']).request();
        store.files[appleConfiguredNotesFile] = 'not json';
        await refresh(notes: ['Plan.md', 'Other.md']).request();
        final listed =
            json(
                  store.files['${appleLibraryDir('/n/Work')}/notes.json'],
                )['notes']!
                as List<Object?>;
        expect(
          [for (final n in listed) (n! as Map)['path']],
          ['Plan.md', 'Other.md'],
        );
      });

      test('a note that did not change is not read again', () async {
        store.kinds = {appleNoteWidgetKind};
        await session.saveNote('Plan.md', '# Plan\n');
        await session.saveNote('Other.md', '# Other\n');
        final r = refresh(notes: ['Plan.md', 'Other.md']);
        await r.request();
        expect(reads, ['Plan.md', 'Other.md']);
        reads.clear();
        await r.request();
        expect(reads, isEmpty);
        // One of them changes on disk: that one alone is read again.
        session.setNoteMetrics('Plan.md', modified: DateTime.utc(2030));
        await r.request();
        expect(reads, ['Plan.md']);
      });

      test('a note that is gone is looked for again each time', () async {
        store.kinds = {appleNoteWidgetKind};
        final r = refresh(notes: ['gone.md']);
        await r.request();
        await r.request();
        expect(reads, ['gone.md', 'gone.md']);
      });
    });

    test(
      'requests that pile up while one runs make it run once more',
      () async {
        store.kinds = {appleTodoWidgetKind};
        final r = refresh(todos: snapshot(['one']));
        await Future.wait([r.request(), r.request(), r.request()]);
        expect(store.publishes, inInclusiveRange(1, 2));
      },
    );

    test('without an open library nothing is written', () async {
      store.kinds = {appleTodoWidgetKind};
      await session.close();
      await refresh(todos: snapshot(['one'])).request();
      expect(store.publishes, 0);
    });
  });
}
