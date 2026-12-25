// An open whiteboard and the file under it (#1608, #1613), which a sync, a
// rename and other programs change too: with the library's real writer, no
// edit of either side is written over, and what cannot be merged is told.
// The long lines of JSON are cut anywhere:
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/note_gone.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/ui/note_save_pipeline.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_notice.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_session.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:path/path.dart' as p;

const _start =
    '{\n\t"nodes":[\n'
    '\t\t{"id":"a","type":"text","text":"one","x":0,"y":0,"width":100,'
    '"height":60},\n'
    '\t\t{"id":"b","type":"file","file":"Old.md","x":200,"y":0,"width":100,'
    '"height":60}\n'
    '\t],\n\t"edges":[]\n}';

String _write(String text, String id, String words) =>
    setNodeFields(text, id, {'text': words});

void main() {
  late Directory root;
  late Directory dbDir;
  late NoteOps ops;
  late UnsavedTracker tracker;
  late File file;
  late List<WhiteboardNotice> notices;
  late List<int> editSessions;

  /// What the disk says to a write, when it does not take it.
  Exception? refusal;

  /// Holds the writes of the whiteboard, asked for and not yet in their turn.
  Completer<void>? held;

  final sessions = <WhiteboardSession>[];

  setUp(() async {
    root = await Directory.current.createTemp('niman_whiteboard_session_');
    dbDir = await Directory.current.createTemp('niman_whiteboard_session_db_');
    final db = IndexDatabase(
      NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))),
    );
    addTearDown(db.close);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: Indexer(db),
      config: LibraryConfigRepo(root.path),
    );
    await ops.createNote(parentPath: '', name: 'Old');
    await ops.saveNote('Board.canvas', _start);
    file = File(p.join(root.path, 'Board.canvas'));
    tracker = UnsavedTracker();
    notices = [];
    editSessions = [];
    refusal = null;
    held = null;
    // Windows deletes no file that is being read into the index.
    await ops.writer.indexed;
  });

  tearDown(() async {
    refusal = null;
    for (final session in sessions) {
      session.close();
    }
    sessions.clear();
    await tracker.saveAll();
    tracker.dispose();
    await ops.linkQuestion;
    await ops.writer.indexed;
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  /// The library's writers as the shell lends them.
  NoteServices services() {
    NoteStreamSaver streamed({required bool mustExist}) =>
        (path, content, {required editSession, references, expected}) async {
          editSessions.add(editSession);
          if (refusal case final error?) throw error;
          await held?.future;
          return await ops.saveNoteStream(
            p.relative(path, from: root.path),
            content,
            editSession: editSession,
            references: references,
            expected: expected,
            mustExist: mustExist,
          );
        };
    NoteSaver joined({required bool mustExist}) =>
        (path, content, {required editSession, expected}) async {
          editSessions.add(editSession);
          if (refusal case final error?) throw error;
          await held?.future;
          return await ops.saveNote(
            p.relative(path, from: root.path),
            content,
            editSession: editSession,
            expected: expected,
            mustExist: mustExist,
          );
        };
    return NoteServices(
      libraryRoot: root.path,
      unsavedTracker: tracker,
      saveNote: joined(mustExist: true),
      createNote: joined(mustExist: false),
      saveNoteStream: streamed(mustExist: true),
      createNoteStream: streamed(mustExist: false),
    );
  }

  Future<WhiteboardSession> open() async {
    final session = WhiteboardSession(
      path: file.path,
      services: services(),
      onNotice: notices.add,
    );
    sessions.add(session);
    await session.load(null);
    return session;
  }

  /// Another program, or a sync, writes the file.
  Future<void> outside(String Function(String text) change) async {
    await file.writeAsString(change(await file.readAsString()));
  }

  WhiteboardDocument onDisk() =>
      WhiteboardDocument.parse(file.readAsStringSync());

  /// The texts the history has of the whiteboard.
  Future<List<String>> versions() async => [
    for (final version in (await ops.noteHistory('Board.canvas')).versions)
      await ops.readNoteVersion('Board.canvas', version.number),
  ];

  test('a change of the file is shown when there is nothing to save', () async {
    final session = await open();
    session.edit(moveNode(session.text!, 'a', x: 10, y: 10));
    await session.saveNow();
    await outside((text) => _write(text, 'a', 'theirs'));

    tracker.notifyDiskChanged({file.path});
    await session.reload();

    expect(session.document!.node('a')!.text, 'theirs');
    expect(session.dirty, isFalse);
    expect(notices, isEmpty);
    // Of another file, it is not read again.
    final shown = session.document;
    tracker.notifyDiskChanged({p.join(root.path, 'Old.md')});
    await session.reload();
    expect(session.document, same(shown));

    // What is taken back is the step, and never what the other device did.
    session.undo();
    final card = session.document!.node('a')!;
    expect((card.x, card.text), (0, 'theirs'));
    session.redo();
    expect(session.document!.node('a')!.x, 10);
    expect(session.document!.node('a')!.text, 'theirs');
    expect(session.canRedo, isFalse);
  });

  test('every step goes on being taken back over a change of the '
      'file', () async {
    final session = await open();
    session
      ..edit(moveNode(session.text!, 'a', x: 10, y: 0))
      ..edit(_write(session.text!, 'a', 'mine'))
      ..edit(moveNode(session.text!, 'b', x: 300, y: 0));
    await session.saveNow();
    await outside(
      (text) => moveNode(_write(text, 'a', 'theirs'), 'b', x: 200, y: 50),
    );
    await session.reload();
    List<Object?> state() {
      final (a, b) = (
        session.document!.node('a')!,
        session.document!.node('b')!,
      );
      return [a.x, a.text, b.x, b.y];
    }

    // Twice more, so that a step made again is taken back again.
    for (var i = 0; i < 2; i++) {
      expect(state(), [10, 'theirs', 200, 50]);
      // The other device placed b, and wrote over the text: the step left is
      // the first one.
      session.undo();
      expect(state(), [0, 'theirs', 200, 50]);
      expect(session.canUndo, isFalse);
      session.redo();
    }
    await session.saveNow();
    expect(onDisk().node('a')!.x, 10);
  });

  test('a change of the file is merged with edits not saved yet', () async {
    final session = await open();
    session.edit(moveNode(session.text!, 'a', x: 10, y: 10));
    await outside((text) => _write(text, 'a', 'theirs'));

    tracker.notifyDiskChanged(const {});
    await session.reload();

    final card = session.document!.node('a')!;
    expect((card.text, card.x), ('theirs', 10));
    expect(session.dirty, isTrue);
    await session.saveNow();
    expect((onDisk().node('a')!.text, onDisk().node('a')!.x), ('theirs', 10));
    expect(notices, isEmpty);
  });

  test('a save finds the change nobody told of, and merges it', () async {
    final session = await open();
    await outside((text) => _write(text, 'a', 'theirs'));
    session.edit(moveNode(session.text!, 'b', x: 10, y: 10));
    await session.saveNow();

    expect(onDisk().node('a')!.text, 'theirs');
    expect(onDisk().node('b')!.x, 10);
    expect(session.text, file.readAsStringSync());
    expect(session.dirty, isFalse);
  });

  test('a text written on both sides is there twice, and said', () async {
    final session = await open();
    await outside((text) => _write(text, 'a', 'theirs'));
    session.edit(_write(session.text!, 'a', 'mine'));
    await session.saveNow();

    expect({for (final node in onDisk().nodes) ?node.text}, {'mine', 'theirs'});
    expect(session.document!.nodes, hasLength(3));
    expect(notices, [WhiteboardNotice.textKeptTwice]);
  });

  test('an edit made while a merge is written stays over it', () async {
    final session = await open();
    await outside((text) => _write(text, 'a', 'theirs'));
    session.edit(moveNode(session.text!, 'b', x: 10, y: 10));
    final saving = session.saveNow();
    session.edit(moveNode(session.text!, 'b', x: 20, y: 20));
    await saving;
    await session.saveNow();

    expect(onDisk().node('a')!.text, 'theirs');
    expect(onDisk().node('b')!.x, 20);
    expect(session.document!.node('b')!.x, 20);
  });

  test('a version that cannot be merged goes to the history', () async {
    final session = await open();
    session.edit(moveNode(session.text!, 'a', x: 10, y: 10));
    await file.writeAsString('{"nodes": broken');
    await session.reload();
    // The edits are still here to be saved.
    expect(session.document!.node('a')!.x, 10);
    await session.saveNow();

    expect(onDisk().node('a')!.x, 10);
    expect(notices, [WhiteboardNotice.otherVersionKept]);
    expect(await versions(), contains('{"nodes": broken'));
  });

  test('a file broken outside shows why, and comes back mended', () async {
    final session = await open();
    await file.writeAsString('{"nodes": broken');
    await session.reload();
    expect(session.document, isNull);
    expect(session.unread!.text, '{"nodes": broken');
    expect(session.dirty, isFalse);

    await file.writeAsString(_write(_start, 'a', 'mended'));
    await session.reload();
    expect(session.unread, isNull);
    expect(session.document!.node('a')!.text, 'mended');
    expect(session.canUndo, isFalse);
  });

  test('a save after a rename keeps the path the rename wrote', () async {
    final session = await open();
    // The whiteboard was not told yet that its file was rewritten.
    await ops.rename('Old.md', 'New', flushOpen: tracker.saveAll);
    await ops.linkQuestion;
    expect(onDisk().node('b')!.file, 'New.md');
    session.edit(moveNode(session.text!, 'a', x: 10, y: 10));
    await session.saveNow();

    expect(onDisk().node('b')!.file, 'New.md');
    expect(onDisk().node('a')!.x, 10);
    expect(session.document!.node('b')!.file, 'New.md');
    expect(notices, isEmpty);
  });

  test('a save on its way while a rename writes keeps its path', () async {
    final session = await open();
    // The save has the text and what the file was; the rename's write is
    // before it in the turn of the file.
    held = Completer<void>();
    session.edit(moveNode(session.text!, 'a', x: 10, y: 10));
    final saving = session.saveNow();
    await ops.rename('Old.md', 'New');
    await ops.linkQuestion;
    expect(onDisk().node('b')!.file, 'New.md');
    held!.complete();
    await saving;

    expect(onDisk().node('b')!.file, 'New.md');
    expect(onDisk().node('a')!.x, 10);
    expect(session.document!.node('b')!.file, 'New.md');
    expect(session.dirty, isFalse);
  });

  test('a file deleted outside is not brought back but by the user', () async {
    final session = await open();
    await ops.writer.indexed;
    await file.delete();
    session.edit(moveNode(session.text!, 'a', x: 10, y: 10));
    await expectLater(session.saveNow(), throwsA(isA<NoteGoneException>()));
    expect(file.existsSync(), isFalse);
    expect(notices, [WhiteboardNotice.fileGone]);
    expect(session.dirty, isTrue);
    expect(session.gone, isTrue);
    // What it holds stays on screen when the file is looked at.
    await session.reload();
    expect(session.document!.node('a')!.x, 10);

    final landed = Completer<void>();
    session.failure.addListener(() {
      if (session.failure.value == null && !landed.isCompleted) {
        landed.complete();
      }
    });
    session.retry();
    await landed.future;
    expect(session.gone, isFalse);
    expect(onDisk().node('a')!.x, 10);
  });

  test('a save that fails is said once, and nothing is lost', () async {
    final session = await open();
    refusal = const FileSystemException('disk full');
    session.edit(moveNode(session.text!, 'a', x: 10, y: 10));
    await expectLater(session.saveNow(), throwsA(isA<FileSystemException>()));
    await expectLater(session.saveNow(), throwsA(isA<FileSystemException>()));
    expect(notices, [WhiteboardNotice.saveFailed]);
    expect(session.dirty, isTrue);
    refusal = null;
    await session.saveNow();
    expect(onDisk().node('a')!.x, 10);
    expect(session.failure.value, isNull);
  });

  test('a whiteboard left with a failed save has it back', () async {
    final session = await open();
    refusal = const FileSystemException('disk full');
    session.edit(moveNode(session.text!, 'a', x: 10, y: 10));
    final failed = tracker.heldWriteFailures.first;
    session.close();
    await failed;
    expect(tracker.unsavedPaths, [file.path]);
    // Meanwhile a sync brought another edit.
    await outside((text) => _write(text, 'a', 'theirs'));
    refusal = null;

    final again = await open();
    final card = again.document!.node('a')!;
    expect((card.x, card.text), (10, 'theirs'));
    expect(again.dirty, isTrue);
    await again.saveNow();
    expect((onDisk().node('a')!.x, onDisk().node('a')!.text), (10, 'theirs'));
  });

  test('closing writes the last edit, merged with the disk', () async {
    final session = await open();
    await outside((text) => _write(text, 'a', 'theirs'));
    session
      ..edit(moveNode(session.text!, 'b', x: 10, y: 10))
      ..close();
    await tracker.saveAll();
    expect(onDisk().node('a')!.text, 'theirs');
    expect(onDisk().node('b')!.x, 10);
    expect(tracker.hasUnsaved, isFalse);
  });

  test('a restored version is shown over the edits, which undo gives '
      'back', () async {
    final session = await open();
    session.edit(moveNode(session.text!, 'a', x: 10, y: 10));
    await outside((_) => _write(_start, 'a', 'restored'));
    tracker
      ..restored(file.path)
      ..notifyDiskChanged({file.path});
    await session.reload();
    expect(session.document!.node('a')!.text, 'restored');
    expect(session.document!.node('a')!.x, 0);
    expect(session.dirty, isFalse);
    session.undo();
    expect(session.document!.node('a')!.x, 10);
    expect(session.dirty, isTrue);
  });

  test('a whiteboard being deleted is not written again', () async {
    final session = await open();
    session.edit(moveNode(session.text!, 'a', x: 10, y: 10));
    await tracker.saveUnder(file.path);
    session.edit(moveNode(session.text!, 'a', x: 20, y: 20));
    await tracker.discardUnder(file.path);
    await ops.writer.indexed;
    await file.delete();
    session.close();
    await tracker.saveAll();
    expect(file.existsSync(), isFalse);
  });

  test('the edits of a failed delete are saved', () async {
    final session = await open();
    session.edit(moveNode(session.text!, 'a', x: 20, y: 20));
    await tracker.discardUnder(file.path);
    expect(session.dirty, isFalse);
    tracker.restoreUnder(file.path);
    await tracker.saveAll();
    expect(onDisk().node('a')!.x, 20);
  });

  test('undone back to what the disk has, nothing is owed', () async {
    final session = await open();
    session.edit(moveNode(session.text!, 'a', x: 10, y: 10));
    expect(session.dirty, isTrue);
    session.undo();
    expect(session.dirty, isFalse);
    expect(tracker.hasUnsaved, isFalse);
  });

  test('each opened whiteboard is an edit session of its own', () async {
    for (var visit = 1; visit <= 2; visit++) {
      final session = await open();
      session.edit(moveNode(session.text!, 'a', x: visit * 10, y: 0));
      await session.saveNow();
      session.close();
    }
    expect(editSessions.toSet(), hasLength(2));
  });

  test('a file moved keeps what is on screen and is saved there', () async {
    final session = await open();
    session.edit(moveNode(session.text!, 'a', x: 10, y: 10));
    final to = p.join(root.path, 'Moved.canvas');
    await file.rename(to);
    session.moved(to);
    await session.saveNow();
    expect(session.canUndo, isTrue);
    expect(file.existsSync(), isFalse);
    expect(
      WhiteboardDocument.parse(File(to).readAsStringSync()).node('a')!.x,
      10,
    );
  });

  test('a byte order mark and the line endings survive a save', () async {
    final bytes = [
      0xEF,
      0xBB,
      0xBF,
      ...utf8.encode(_start.replaceAll('\n', '\r\n')),
    ];
    await file.writeAsBytes(bytes);
    final session = await open();
    session.edit(moveNode(session.text!, 'a', x: 10, y: 0));
    await session.saveNow();
    expect(
      utf8.decode(file.readAsBytesSync().sublist(3)),
      _start.replaceAll('\n', '\r\n').replaceFirst('"x":0', '"x":10'),
    );
    expect(file.readAsBytesSync().sublist(0, 3), bytes.sublist(0, 3));
  });
}
