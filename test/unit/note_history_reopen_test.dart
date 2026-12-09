// A closed note's undo comes back when the note is opened again with the text
// it ended at (#1406): the real loader, a real file, the keeper between the
// editor going and the editor coming.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/markdown/edit/closed_note_histories.dart';
import 'package:niman/src/markdown/edit/edit_history.dart';
import 'package:niman/src/markdown/note_fingerprint.dart';
import 'package:niman/src/markdown/note_framing.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/ui/note_disk.dart';
import 'package:niman/src/ui/note_history_keeper.dart';
import 'package:niman/src/ui/note_save_pipeline.dart';
import 'package:niman/src/ui/note_session.dart';
import 'package:niman/src/ui/note_text_cache.dart';
import 'package:path/path.dart' as p;

/// An editor over the note at [path] of the library at [root], as a note view
/// builds one.
final class _Editor {
  new(this.root, this.path, this.keeper) {
    late final NoteSession made;
    final text = NoteTextCache(() => made.surface?.buffer);
    saves = NoteSavePipeline(
      notePath: () => path,
      ready: () => made.ready,
      text: () => text.text,
      buffer: () => made.surface?.buffer,
      history: () => made.surface?.history,
      references: () => null,
      framing: () => NoteFraming.plain,
      saveNote: () => null,
      writeNote: () =>
          (target, content) => File(target).writeAsString(content),
      saveNoteStream: () => null,
      onSaved: (_, _) {},
      onSettled: () {},
    );
    made = NoteSession(
      disk: NoteDisk(readNote: () => null),
      saves: saves,
      text: text,
      newSurface: (buffer, caret) =>
          MarkdownSurfaceController(buffer, caret: caret)
            ..onChanged = (_) {
              // As the note view does for an edit, an undo among them.
              saves
                ..edited()
                ..cleanIfSaved();
            },
      takeOver: (_) => null,
      keeper: keeper,
      alive: () => true,
    );
    session = made;
  }

  final String root;
  final String path;
  final NoteHistoryKeeper keeper;
  late final NoteSavePipeline saves;
  late final NoteSession session;

  MarkdownSurfaceController get surface => session.surface!;

  Future<void> open() => session.open(path);

  /// Types [text] at the end, and saves, as the pipeline would.
  Future<void> type(String text) async {
    final end = surface.buffer.length;
    surface.replaceRange(end, end, text);
    saves.edited();
    await saves.close();
  }

  /// The editor goes: its history is kept, whatever the save was.
  void close({Future<void>? saved}) {
    keeper.park(path, session.surface?.history, saved ?? saves.close());
    saves.cancel();
    session.dispose();
  }
}

void main() {
  late Directory dir;
  late ClosedNoteHistories store;
  late NoteHistoryKeeper keeper;
  late String root;
  late List<Future<NoteFingerprint?>> hashing;

  String file(String name) => p.join(root, name);

  /// Waits for the file of a note just closed to have been read, so that what
  /// is done to the file next is after it, as it is in a session.
  Future<void> hashed() async {
    await pumpEventQueue();
    await Future.wait(hashing);
  }

  _Editor editor(String name) => _Editor(root, file(name), keeper);

  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_reopen_');
    root = dir.path;
    store = ClosedNoteHistories();
    hashing = [];
    keeper = NoteHistoryKeeper(
      store: () => store,
      root: () => root,
      fingerprintOf: (path) {
        final print = NoteFingerprint.ofFile(path);
        hashing.add(print);
        return print;
      },
    );
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('a note closed and opened again undoes past the reopen', () async {
    File(file('a.md')).writeAsStringSync('one');
    final first = editor('a.md');
    await first.open();
    await first.type(' two');
    first.surface.history.seal();
    await first.type(' three');
    expect(File(file('a.md')).readAsStringSync(), 'one two three');
    first.close();
    await hashed();

    final again = editor('a.md');
    await again.open();

    expect(again.surface.buffer.text, 'one two three');
    expect(again.surface.history.canUndo, isTrue);
    expect(again.saves.dirty, isFalse, reason: 'it is what the disk holds');
    again.surface.undo();
    expect(again.surface.buffer.text, isNot('one two three'));
    expect(again.saves.dirty, isTrue, reason: 'undone, it is no longer saved');
    // Past the reopen: all the way back to what the note was opened with.
    while (again.surface.history.canUndo) {
      again.surface.undo();
    }
    expect(again.surface.buffer.text, 'one');
    again.surface.redo();
    expect(again.surface.buffer.text, isNot('one'));
    again.saves.cancel();
    again.session.dispose();
  });

  test('undoing back to the saved text is the saved text', () async {
    File(file('a.md')).writeAsStringSync('one');
    final first = editor('a.md');
    await first.open();
    await first.type(' two');
    first.close();
    await hashed();

    final again = editor('a.md');
    await again.open();
    again.surface.undo();
    again.surface.redo();

    expect(again.surface.buffer.text, 'one two');
    expect(again.saves.dirty, isFalse, reason: 'back where the disk is');
    again.saves.cancel();
    again.session.dispose();
  });

  test('a note changed on disk meanwhile starts with no history', () async {
    File(file('a.md')).writeAsStringSync('one');
    final first = editor('a.md');
    await first.open();
    await first.type(' two');
    first.close();
    await hashed();
    File(file('a.md')).writeAsStringSync('one two, edited elsewhere');

    final again = editor('a.md');
    await again.open();

    expect(again.surface.buffer.text, 'one two, edited elsewhere');
    expect(again.surface.history.canUndo, isFalse);
    expect(store.has(root, 'a.md'), isFalse, reason: 'gone for good');
    again.saves.cancel();
    again.session.dispose();
  });

  test('a note rewritten with the same bytes keeps its history', () async {
    File(file('a.md')).writeAsStringSync('one');
    final first = editor('a.md');
    await first.open();
    await first.type(' two');
    first.close();
    await hashed();
    // A sync that touched the file without changing it.
    File(file('a.md')).writeAsStringSync('one two');

    final again = editor('a.md');
    await again.open();

    expect(again.surface.history.canUndo, isTrue);
    again.saves.cancel();
    again.session.dispose();
  });

  test('a rename carries the history to the note under its new name', () async {
    File(file('a.md')).writeAsStringSync('one');
    final first = editor('a.md');
    await first.open();
    await first.type(' two');
    first.close();
    await hashed();

    File(file('a.md')).renameSync(file('b.md'));
    store.moved(root, 'a.md', 'b.md');

    final again = editor('b.md');
    await again.open();
    expect(again.surface.history.canUndo, isTrue);
    again.surface.undo();
    expect(again.surface.buffer.text, 'one');
    again.saves.cancel();
    again.session.dispose();
  });

  test('a note deleted and made again starts with no history', () async {
    File(file('a.md')).writeAsStringSync('one');
    final first = editor('a.md');
    await first.open();
    await first.type(' two');
    first.close();

    File(file('a.md')).deleteSync();
    store.deleted(root, 'a.md');
    File(file('a.md')).writeAsStringSync('one two');

    final again = editor('a.md');
    await again.open();
    expect(again.surface.history.canUndo, isFalse);
    again.saves.cancel();
    again.session.dispose();
  });

  test(
    'a note closed with a save still on its way keeps its history',
    () async {
      File(file('a.md')).writeAsStringSync('one');
      final first = editor('a.md');
      await first.open();
      final end = first.surface.buffer.length;
      first.surface.replaceRange(end, end, ' two');
      first.saves.edited();
      // The editor goes with the text unsaved: its own close writes it.
      first.close();
      // Opened again at once, before the write has landed.
      final again = editor('a.md');
      await _until(() => File(file('a.md')).readAsStringSync() == 'one two');
      await again.open();

      expect(again.surface.buffer.text, 'one two');
      expect(again.surface.history.canUndo, isTrue);
      again.saves.cancel();
      again.session.dispose();
    },
  );

  test('a note whose last save failed has no history to give back', () async {
    File(file('a.md')).writeAsStringSync('one');
    final first = editor('a.md');
    await first.open();
    final end = first.surface.buffer.length;
    first.surface.replaceRange(end, end, ' two');
    first.close(saved: Future<void>.error(const FileSystemException('full')));
    await pumpEventQueue();
    expect(store.has(root, 'a.md'), isFalse);
  });

  /// Closes a clean note after another program wrote to its file.
  Future<void> closeChangedFromOutside() async {
    File(file('a.md')).writeAsStringSync('one');
    final first = editor('a.md');
    await first.open();
    await first.type(' two');
    // Nothing is owed to the file, and then another program writes to it.
    final stamp = await DiskStamp.ofAsync(file('a.md'));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    File(file('a.md')).writeAsStringSync('one two plus a line');

    keeper.park(
      file('a.md'),
      first.surface.history,
      Future<void>.value(),
      unchanged: stamp,
    );
    first.saves.cancel();
    first.session.dispose();
  }

  /// Whether the note [name], read as its file is now, is given a history
  /// back. It waits for the keeper's verdict on the file, as a reopen does:
  /// until that verdict lands the note is still in the store, so
  /// [ClosedNoteHistories.has] cannot tell a kept history from a pending one.
  Future<bool> givenBack(String name) async =>
      await store.take(root, name, await NoteFingerprint.ofFile(file(name))) !=
      null;

  test('a clean note changed from outside is not the buffer', () async {
    await closeChangedFromOutside();

    expect(await givenBack('a.md'), isFalse);
  });

  test('a clean note changed from outside is not the buffer, however late '
      'the file system answers', () async {
    // The verdict is a stat of the file, answered on another thread: on a
    // loaded machine it lands after any number of event-loop turns.
    await IOOverrides.runZoned(() async {
      await closeChangedFromOutside();

      expect(store.has(root, 'a.md'), isTrue, reason: 'the stat is pending');
      expect(await givenBack('a.md'), isFalse);
    }, stat: _lateStat);
  });

  group('a note with a library outside', () {
    test('keeps nothing, and gives nothing', () async {
      final outside = NoteHistoryKeeper(store: () => store, root: () => root);
      final history = EditHistory()
        ..record(const EditRecord(start: 0, inserted: 'x'));
      outside.park(
        p.join(Directory.systemTemp.path, 'elsewhere.md'),
        history,
        Future<void>.value(),
      );
      expect(store.length, 0);
    });
  });

  group('a long note', () {
    test('is let go with nothing of it read on the way out', () async {
      // The note is not read, hashed or joined as its editor goes: all the
      // keeper is given is the history and the save, and the file is asked
      // for its fingerprint — off the UI isolate — only once the save landed.
      final asked = <String>[];
      final saved = Completer<void>();
      final long = NoteHistoryKeeper(
        store: () => store,
        root: () => root,
        fingerprintOf: (path) async {
          asked.add(path);
          return const NoteFingerprint(1, 1);
        },
      );
      final history = EditHistory()
        ..record(const EditRecord(start: 0, inserted: 'x'));

      long.park(file('novel.md'), history, saved.future);

      expect(asked, isEmpty, reason: 'nothing is read as the editor goes');
      expect(store.has(root, 'novel.md'), isTrue);
      saved.complete();
      await pumpEventQueue();
      expect(asked, [file('novel.md')], reason: 'once, after the save');
    });

    test('is fingerprinted by its bytes, however they are read', () async {
      // 4 MB over many lines: the loader's hash of the bytes in hand and the
      // isolate's hash of the file read a chunk at a time are the same.
      final line = '${'word ' * 15}\n';
      final text = line * (4 * 1024 * 1024 ~/ line.length);
      File(file('novel.md')).writeAsStringSync(text);

      final streamed = await NoteFingerprint.ofFile(file('novel.md'));
      final whole = NoteFingerprint.ofBytes(
        File(file('novel.md')).readAsBytesSync(),
      );

      expect(streamed, whole);
      expect(streamed!.size, text.length);
      File(file('novel.md')).writeAsStringSync('${text}x');
      expect(await NoteFingerprint.ofFile(file('novel.md')), isNot(whole));
    });
  });
}

/// Waits, on the real clock, until [done] holds.
Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

/// A stat that answers late, as a busy machine's can.
Future<FileStat> _lateStat(String path) async {
  await Future<void>.delayed(const Duration(milliseconds: 50));
  return FileStat.statSync(path);
}
