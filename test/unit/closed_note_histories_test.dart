// The undo histories of closed notes, kept for the session (#1406): handed
// back only for the text they end at, carried by a rename, dropped by a
// delete, and bounded over all the notes together.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/closed_note_histories.dart';
import 'package:niman/src/markdown/edit/edit_history.dart';
import 'package:niman/src/markdown/note_fingerprint.dart';
import 'package:niman/src/markdown/source_buffer.dart';

const _here = NoteFingerprint(10, 111);
const _other = NoteFingerprint(10, 222);

/// A history with one step: [text] typed into an empty note.
EditHistory _typed(String text) {
  return EditHistory()..record(EditRecord(start: 0, inserted: text));
}

Future<NoteFingerprint?> _known(NoteFingerprint? print) =>
    Future<NoteFingerprint?>.value(print);

void main() {
  late ClosedNoteHistories store;

  setUp(() => store = ClosedNoteHistories());

  test('a history comes back for the file it ended at, and works', () async {
    final history = _typed('hello');
    store.park('/lib', 'a.md', history, _known(_here));
    expect(store.has('/lib', 'a.md'), isTrue);

    final back = await store.take('/lib', 'a.md', _here);

    expect(back, same(history));
    expect(store.has('/lib', 'a.md'), isFalse, reason: 'the note has it now');
    final buffer = SourceBuffer.fromText('hello');
    expect(back!.undo(buffer), isNotNull);
    expect(buffer.text, '');
  });

  test('a changed file drops the history, and so does reading it', () async {
    store.park('/lib', 'a.md', _typed('hello'), _known(_here));

    expect(await store.take('/lib', 'a.md', _other), isNull);
    expect(store.has('/lib', 'a.md'), isFalse);
    expect(store.units, 0);
  });

  test('a file that could not be read gets no history', () async {
    store.park('/lib', 'a.md', _typed('hello'), _known(_here));
    expect(await store.take('/lib', 'a.md', null), isNull);
  });

  test('another note, or another library, has its own', () async {
    store.park('/lib', 'a.md', _typed('a'), _known(_here));
    expect(await store.take('/lib', 'b.md', _here), isNull);
    expect(await store.take('/other', 'a.md', _here), isNull);
    expect(store.has('/lib', 'a.md'), isTrue);
  });

  test('a history with nothing to undo is not kept', () {
    store.park('/lib', 'a.md', EditHistory(), _known(_here));
    expect(store.length, 0);
  });

  test('the step being typed ends where the note closed', () async {
    final history = EditHistory()
      ..record(const EditRecord(start: 0, inserted: 'ab'));
    store.park('/lib', 'a.md', history, _known(_here));
    final back = await store.take('/lib', 'a.md', _here);
    // Typing on at the same place after the reopen is a thought of its own.
    back!.record(const EditRecord(start: 2, inserted: 'c'));
    expect(back.length, 2);
  });

  test('a file that never landed takes its history with it', () async {
    store.park('/lib', 'a.md', _typed('hello'), _known(null));
    await pumpEventQueue();
    expect(store.has('/lib', 'a.md'), isFalse);

    store.park(
      '/lib',
      'b.md',
      _typed('hello'),
      Future<NoteFingerprint?>.error(StateError('write failed')),
    );
    await pumpEventQueue();
    expect(store.has('/lib', 'b.md'), isFalse);
  });

  test('a reopen waits for the save that was still landing', () async {
    final landed = Future<NoteFingerprint?>.delayed(
      const Duration(milliseconds: 20),
      () => _here,
    );
    final history = _typed('hello');
    store.park('/lib', 'a.md', history, landed);
    expect(await store.take('/lib', 'a.md', _here), same(history));
  });

  group('a rename or a move', () {
    test('carries the history of a note to its new name', () async {
      final history = _typed('hello');
      store
        ..park('/lib', 'a.md', history, _known(_here))
        ..moved('/lib', 'a.md', 'sub/b.md');

      expect(store.has('/lib', 'a.md'), isFalse);
      expect(await store.take('/lib', 'sub/b.md', _here), same(history));
    });

    test('carries every note under a folder', () async {
      final one = _typed('one');
      final two = _typed('two');
      final other = _typed('other');
      store
        ..park('/lib', 'dir/one.md', one, _known(_here))
        ..park('/lib', 'dir/deep/two.md', two, _known(_here))
        ..park('/lib', 'dirty.md', other, _known(_here))
        ..moved('/lib', 'dir', 'moved');

      expect(await store.take('/lib', 'moved/one.md', _here), same(one));
      expect(await store.take('/lib', 'moved/deep/two.md', _here), same(two));
      expect(store.has('/lib', 'dirty.md'), isTrue, reason: 'not under it');
    });

    test('leaves another library alone', () {
      store
        ..park('/lib', 'a.md', _typed('a'), _known(_here))
        ..moved('/other', 'a.md', 'b.md');
      expect(store.has('/lib', 'a.md'), isTrue);
    });
  });

  group('a delete', () {
    test('drops the history of the note', () {
      store
        ..park('/lib', 'a.md', _typed('a'), _known(_here))
        ..deleted('/lib', 'a.md');
      expect(store.length, 0);
      expect(store.units, 0);
    });

    test('drops every note under a folder, and only those', () {
      store
        ..park('/lib', 'dir/a.md', _typed('a'), _known(_here))
        ..park('/lib', 'dir/x/b.md', _typed('b'), _known(_here))
        ..park('/lib', 'dirty.md', _typed('c'), _known(_here))
        ..deleted('/lib', 'dir');
      expect(store.has('/lib', 'dirty.md'), isTrue);
      expect(store.length, 1);
    });
  });

  group('the total budget', () {
    test('puts the oldest closed note out first', () {
      // Each history holds 10 code units; room for two of them.
      store = ClosedNoteHistories(capUnits: 25)
        ..park('/lib', 'a.md', _typed('0123456789'), _known(_here))
        ..park('/lib', 'b.md', _typed('0123456789'), _known(_here));
      expect(store.length, 2);

      store.park('/lib', 'c.md', _typed('0123456789'), _known(_here));

      expect(store.has('/lib', 'a.md'), isFalse);
      expect(store.has('/lib', 'b.md'), isTrue);
      expect(store.has('/lib', 'c.md'), isTrue);
      expect(store.units, 20);
    });

    test('counts a note closed again as the newest', () {
      store = ClosedNoteHistories(capUnits: 25)
        ..park('/lib', 'a.md', _typed('0123456789'), _known(_here))
        ..park('/lib', 'b.md', _typed('0123456789'), _known(_here))
        ..park('/lib', 'a.md', _typed('0123456789'), _known(_here))
        ..park('/lib', 'c.md', _typed('0123456789'), _known(_here));

      expect(store.has('/lib', 'b.md'), isFalse);
      expect(store.has('/lib', 'a.md'), isTrue);
      expect(store.units, 20);
    });

    test('is the sum of what each history measures', () async {
      final history = _typed('hello');
      store.park('/lib', 'a.md', history, _known(_here));
      expect(store.units, history.units);
      await store.take('/lib', 'a.md', _here);
      expect(store.units, 0);
    });

    test('a history stays within the one a note is held to', () {
      // The note's own bound is the history's: the store adds only the cap.
      final history = EditHistory(limit: 2);
      for (var i = 0; i < 5; i++) {
        history.record(const EditRecord(start: 0, inserted: 'x'), alone: true);
      }
      store.park('/lib', 'a.md', history, _known(_here));
      expect(store.units, history.units);
      expect(history.length, 2);
    });
  });
}
