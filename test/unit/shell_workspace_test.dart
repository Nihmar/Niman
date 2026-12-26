// The shell's own hand on the workspace (#23): what it does to the notes'
// tabs. A template's `open: preview` (#51), which is asked for before the
// note has a tab, and the library loading with a note the index no longer
// holds (#372).
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/closed_note_histories.dart';
import 'package:niman/src/markdown/edit/edit_history.dart';
import 'package:niman/src/markdown/note_fingerprint.dart';
import 'package:niman/src/reading/incognito_reading.dart';
import 'package:niman/src/ui/shell_workspace.dart';
import 'package:niman/src/workspace/note_memento.dart';
import 'package:niman/src/workspace/workspace.dart';

import '../fakes/fake_library_session.dart';

void main() {
  // #1083: a library closed or switched under the shell. Its views hand in
  // where each note was left as they go down, after the session has let go
  // of the library; the last write belongs to that library all the same.
  test(
    'the last write after a close reaches the library it belongs to',
    () async {
      final session = FakeLibrarySession();
      addTearDown(session.dispose);
      await session.open('/lib/one', create: false);
      final workspace = ShellWorkspace(session)..show('a.md');
      await pumpEventQueue();

      await session.close();
      workspace.remember('a.md', const NoteMemento(selectionExtent: 7));
      await pumpEventQueue();
      workspace.dispose();
      await pumpEventQueue();

      final kept = session.workspacesByRoot['/lib/one'];
      expect(kept?.tabs.single.memento.selectionExtent, 7);
      expect(session.workspacesByRoot.containsKey(null), isFalse);
    },
  );

  // #1406: what the app kept of a closed note's undo follows the note when it
  // is renamed or moved, and goes with it when it is deleted.
  group('the undo of a closed note follows its note', () {
    const root = '/lib/undo';
    late ShellWorkspace workspace;

    Future<void> keepUndoOf(String path) async {
      final history = EditHistory()
        ..record(const EditRecord(start: 0, inserted: 'x'));
      ClosedNoteHistories.shared.park(
        root,
        path,
        history,
        Future<NoteFingerprint?>.value(const NoteFingerprint(1, 1)),
      );
    }

    setUp(() async {
      ClosedNoteHistories.shared.clear();
      final session = FakeLibrarySession();
      addTearDown(session.dispose);
      await session.open(root, create: false);
      workspace = ShellWorkspace(session);
      addTearDown(workspace.dispose);
    });
    tearDown(ClosedNoteHistories.shared.clear);

    test('a rename carries it', () async {
      await keepUndoOf('a.md');
      workspace.moved('a.md', 'b.md');
      expect(ClosedNoteHistories.shared.has(root, 'a.md'), isFalse);
      expect(ClosedNoteHistories.shared.has(root, 'b.md'), isTrue);
    });

    test('a delete drops it', () async {
      await keepUndoOf('a.md');
      workspace.deleted('a.md');
      expect(ClosedNoteHistories.shared.has(root, 'a.md'), isFalse);
    });
  });

  group('a book read in incognito', () {
    const root = '/lib/incognito';
    const ReadingId book = (root: root, key: 'a.epub');
    late ShellWorkspace workspace;
    bool on([ReadingId id = book]) => IncognitoReading.shared.isOn(id);
    List<String> open() => [for (final t in workspace.value.tabs) t.path];

    Future<void> read({bool alongside = false}) async {
      final session = FakeLibrarySession();
      addTearDown(session.dispose);
      await session.open(root, create: false);
      workspace = ShellWorkspace(session)
        ..follow('a.epub', keepOnNone: true, alongside: alongside);
      // Opened, and at once in incognito, before the tab is there.
      IncognitoReading.shared.start(book);
      await pumpEventQueue();
    }

    test('is so until its tab is closed; the next note opens beside', () async {
      await read();
      addTearDown(workspace.dispose);
      workspace.follow('b.md', keepOnNone: true);
      await pumpEventQueue();
      expect(open(), ['a.epub', 'b.md']);
      workspace.show('c.md');
      expect(open(), ['a.epub', 'c.md']);
      expect(on(), isTrue);
      workspace.controller.update((w) => w.closePath('a.epub'));
      expect(on(), isFalse);
    });

    test('follows a rename', () async {
      await read();
      addTearDown(workspace.dispose);
      workspace.moved('a.epub', 'b.epub');
      expect(on(), isFalse);
      expect(on((root: root, key: 'b.epub')), isTrue);
    });

    test('ends when a phone goes back to its list', () async {
      await read(alongside: true);
      addTearDown(workspace.dispose);
      workspace.follow('b.md', keepOnNone: true, alongside: true);
      await pumpEventQueue();
      expect(on(), isTrue);
      workspace.putAway();
      expect(on(), isFalse);
      expect(open(), ['a.epub', 'b.md']);
    });

    test('ends with the library', () async {
      await read();
      workspace.dispose();
      expect(on(), isFalse);
    });
  });

  // #1082: a phone keeps every note it opened, and nothing closed them.
  group('the phone’s open notes are capped', () {
    Future<ShellWorkspace> opened(
      int count, {
      Set<String> dirty = const {},
      void Function(ShellWorkspace)? between,
    }) async {
      final workspace = ShellWorkspace(FakeLibrarySession());
      addTearDown(workspace.dispose);
      workspace.unsavedPaths = () => dirty;
      for (var i = 0; i < count; i++) {
        workspace.follow('n$i.md', alongside: true);
        await pumpEventQueue();
        between?.call(workspace);
      }
      return workspace;
    }

    test('a hundred opened leave thirty, the latest', () async {
      final workspace = await opened(100);
      final paths = workspace.value.tabs.map((t) => t.path).toList();
      expect(paths.length, ShellWorkspace.phoneCap);
      expect(paths, contains('n99.md'));
      expect(paths, isNot(contains('n0.md')));
      expect(workspace.value.activePath, 'n99.md');
    });

    test('a note with unsaved edits is never the one closed', () async {
      final workspace = await opened(100, dirty: {'n0.md', 'n1.md'});
      final paths = workspace.value.tabs.map((t) => t.path).toList();
      expect(paths, containsAll(['n0.md', 'n1.md']));
      expect(paths.length, ShellWorkspace.phoneCap);
    });

    test('the one closed keeps its place, and the least recent goes', () async {
      final workspace = ShellWorkspace(FakeLibrarySession());
      addTearDown(workspace.dispose);
      for (var i = 0; i < ShellWorkspace.phoneCap; i++) {
        workspace.follow('n$i.md', alongside: true);
        await pumpEventQueue();
      }
      workspace.remember('n0.md', const NoteMemento(selectionExtent: 9));
      await pumpEventQueue();
      // n0 is shown again: it is the most recent, so n1 is the one to go.
      workspace.follow('n0.md', alongside: true);
      await pumpEventQueue();
      workspace.follow('extra.md', alongside: true);
      await pumpEventQueue();
      final paths = workspace.value.tabs.map((t) => t.path).toList();
      expect(paths, contains('n0.md'));
      expect(paths, isNot(contains('n1.md')));

      workspace.remember('n1.md', const NoteMemento(selectionExtent: 4));
      await pumpEventQueue();
      workspace.follow('n1.md', alongside: true);
      await pumpEventQueue();
      expect(
        workspace.value.tabs
            .firstWhere((t) => t.path == 'n1.md')
            .memento
            .selectionExtent,
        4,
      );
    });

    test('a desktop’s tabs are not capped', () async {
      final workspace = ShellWorkspace(FakeLibrarySession());
      addTearDown(workspace.dispose);
      for (var i = 0; i < 40; i++) {
        workspace.show('n$i.md', newTab: true);
      }
      expect(workspace.value.tabs.length, 40);
    });
  });

  test('a preview asked for before the tab exists lands on it', () async {
    final workspace = ShellWorkspace(FakeLibrarySession());
    addTearDown(workspace.dispose);
    // The template flow files a note and asks for its preview in the same
    // turn, while the tab the follow makes is still one microtask away. The
    // cascade is the order made visible: the preview request queues behind
    // the follow that creates the tab.
    workspace
      ..follow('Notes/Filed.md', alongside: true)
      ..showPreviewWhenOpen('Notes/Filed.md');
    await pumpEventQueue();
    expect(workspace.value.tabs.single.path, 'Notes/Filed.md');
    expect(workspace.value.tabs.single.memento.preview, isTrue);
  });

  test('a preview asked for on an open note lands at once', () async {
    final workspace = ShellWorkspace(FakeLibrarySession());
    addTearDown(workspace.dispose);
    workspace.show('Notes/Open.md');
    await pumpEventQueue();
    workspace.showPreviewWhenOpen('Notes/Open.md');
    await pumpEventQueue();
    expect(workspace.value.tabs.single.memento.preview, isTrue);
  });

  test(
    'a preview asked for on a note that never arrives changes nothing',
    () async {
      final workspace = ShellWorkspace(FakeLibrarySession());
      addTearDown(workspace.dispose);
      workspace.show('Notes/Open.md');
      await pumpEventQueue();
      workspace.showPreviewWhenOpen('Notes/Elsewhere.md');
      await pumpEventQueue();
      expect(workspace.value.tabs.single.memento.preview, isNull);
    },
  );

  test(
    'a note gone before the library opened keeps its tab, flagged',
    () async {
      // The store still opens it, this session's tree never had it: no
      // `removals` event is coming, and the tab must not vanish for that.
      final session = FakeLibrarySession();
      addTearDown(session.dispose);
      await session.createNote(parentPath: '', name: 'here');
      session.workspace = Workspace.empty.open('gone.md').open('here.md');
      final workspace = ShellWorkspace(session);
      addTearDown(workspace.dispose);

      await workspace.load();

      expect(workspace.value.tabs.map((t) => t.path), ['gone.md', 'here.md']);
      expect(workspace.value.tabs.map((t) => t.missing), [true, false]);
    },
  );

  test('a removal of another note leaves the flag standing', () async {
    final session = FakeLibrarySession();
    addTearDown(session.dispose);
    await session.createNote(parentPath: '', name: 'here');
    session.workspace = Workspace.empty.open('gone.md').open('here.md');
    final workspace = ShellWorkspace(session);
    addTearDown(workspace.dispose);
    await workspace.load();

    // `here.md` is deleted outside the app now: its re-index reports that
    // removal alone, and `gone.md` is still gone.
    workspace.missing({'here.md'});

    expect(workspace.value.tabs.map((t) => t.missing), [true, true]);
  });

  test('a flagged note the index holds again loses its flag', () async {
    final session = FakeLibrarySession();
    addTearDown(session.dispose);
    session.workspace = Workspace.empty.open('back.md').open('gone.md');
    final workspace = ShellWorkspace(session);
    addTearDown(workspace.dispose);
    await workspace.load();
    expect(workspace.value.tabs.map((t) => t.missing), [true, true]);

    await session.createNote(parentPath: '', name: 'back');
    await workspace.indexChanged();

    expect(workspace.value.tabs.map((t) => t.missing), [false, true]);
  });

  test('a removal while the index is asked is not undone', () async {
    final session = FakeLibrarySession();
    addTearDown(session.dispose);
    session.workspace = Workspace.empty.open('back.md');
    final workspace = ShellWorkspace(session);
    addTearDown(workspace.dispose);
    await workspace.load();
    await session.createNote(parentPath: '', name: 'back');

    // The index is asked while the note is there, and the note goes again
    // before the answer lands: the answer is older than the removal.
    final asked = workspace.indexChanged();
    workspace.missing({'back.md'});
    await asked;

    expect(workspace.value.tabs.single.missing, isTrue);
  });

  // #1268: a link from a task opened behind the showing tab lands on its
  // heading when the tab first shows, and only then.
  group('a tab opened behind', () {
    Future<ShellWorkspace> showing(String path) async {
      final workspace = ShellWorkspace(FakeLibrarySession());
      addTearDown(workspace.dispose);
      workspace.show(path);
      await pumpEventQueue();
      return workspace;
    }

    test('keeps its anchor until its note loads', () async {
      final workspace = await showing('a.md');
      workspace.openBehind('b.md', anchor: 'Boiler');
      expect(workspace.value.activePath, 'a.md');
      expect(workspace.anchorBehind('b.md'), 'Boiler');
      workspace.noteLoaded('b.md', 10);
      expect(workspace.anchorBehind('b.md'), isNull);
    });

    test('a note already open keeps no anchor', () async {
      final workspace = await showing('a.md');
      workspace.openBehind('a.md', anchor: 'Boiler');
      expect(workspace.anchorBehind('a.md'), isNull);
    });

    test('its tab closed before it showed forgets the anchor', () async {
      final workspace = await showing('a.md');
      workspace.openBehind('b.md', anchor: 'Boiler');
      workspace.controller.update((w) => w.closePath('b.md'));
      workspace.mounted();
      expect(workspace.anchorBehind('b.md'), isNull);
    });
  });
}
