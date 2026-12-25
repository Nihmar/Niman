// #1489: a card moved on a board over a tag is written into its own note the
// way a replace writes the notes it rewrites: an open note with edits the
// disk does not have is saved first, and the open editor takes what was
// written.

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_store.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

/// An open note with edits: saving it writes its buffer to the session, as an
/// editor's save does.
final class _OpenNote implements UnsavedNote {
  new(this.session, this.path, this.relative, this.buffer);

  final FakeLibrarySession session;
  final String relative;
  final List<String> order = [];
  bool dirty = true;
  bool fails = false;

  @override
  final String path;

  String buffer;

  @override
  bool get unsaved => dirty;

  @override
  String get text => buffer;

  @override
  Future<void> save() async {
    order.add('save');
    if (fails) throw StateError('disk full');
    await session.saveNote(relative, buffer);
    dirty = false;
  }
}

void main() {
  late FakeLibrarySession session;
  late UnsavedTracker tracker;
  late String root;

  setUp(() async {
    root = p.join(p.current, 'Work');
    session = FakeLibrarySession();
    await session.open(root, create: false);
    tracker = UnsavedTracker();
    addTearDown(tracker.dispose);
    await session.saveNote('Card.md', '---\nstatus: To do\n---\nBody\n');
    session.saves.clear();
  });

  SessionQueryStore store() => SessionQueryStore(session, tracker: tracker);

  test('a note nobody has open is rewritten in its field alone', () async {
    await store().setField('Card.md', 'status', 'Done');
    expect(session.saves.single.$2, '---\nstatus: Done\n---\nBody\n');
  });

  test('an edit saved while the card is moved is kept', () async {
    session.afterNextRead = () =>
        session.saveNote('Card.md', '---\nstatus: To do\n---\nBody, edited\n');
    await store().setField('Card.md', 'status', 'Done');
    expect(
      await session.readNote('Card.md'),
      '---\nstatus: Done\n---\nBody, edited\n',
    );
  });

  test('the history keeps what it replaces: a session of its own', () async {
    await store().setField('Card.md', 'status', 'Doing');
    await store().setField('Card.md', 'status', 'Done');
    final sessions = [for (final s in session.saves) s.$3];
    expect(sessions.every((s) => s != null), isTrue);
    expect(sessions.toSet(), hasLength(2));
  });

  test('an open note with edits is saved before it is moved', () async {
    final open = _OpenNote(
      session,
      p.join(root, 'Card.md'),
      'Card.md',
      '---\nstatus: To do\n---\nBody, and a line typed since\n',
    );
    tracker.register(open);
    await store().setField('Card.md', 'status', 'Done');
    // The typed line reached the disk, then the field changed over it.
    expect(session.saves.map((s) => s.$2).toList(), [
      '---\nstatus: To do\n---\nBody, and a line typed since\n',
      '---\nstatus: Done\n---\nBody, and a line typed since\n',
    ]);
    tracker.unregister(open);
  });

  test('the open editors are told the file changed, by its path', () async {
    final open = _OpenNote(
      session,
      p.join(root, 'Card.md'),
      'Card.md',
      '---\nstatus: To do\n---\nBody\n',
    )..dirty = false;
    tracker.register(open);
    final told = <Set<String>>[];
    final listen = tracker.diskChanges.listen(told.add);
    await store().setField('Card.md', 'status', 'Done');
    await listen.cancel();
    expect(told, [
      {p.join(root, 'Card.md')},
    ]);
    tracker.unregister(open);
  });

  test('a note that will not save stops the move before it writes', () async {
    final open = _OpenNote(
      session,
      p.join(root, 'Card.md'),
      'Card.md',
      '---\nstatus: To do\n---\nTyped\n',
    )..fails = true;
    tracker.register(open);
    await expectLater(
      store().setField('Card.md', 'status', 'Done'),
      throwsA(isA<SaveUnderFailed>()),
    );
    expect(session.saves, isEmpty);
    tracker.unregister(open);
  });

  test('a move that changes nothing writes nothing and tells nobody', () async {
    final told = <Set<String>>[];
    final listen = tracker.diskChanges.listen(told.add);
    await store().setField('Card.md', 'status', 'To do');
    await listen.cancel();
    expect(session.saves, isEmpty);
    expect(told, isEmpty);
  });
}
