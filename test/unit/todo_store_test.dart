// T-TD-02 AC: todo store — move semantics (order preserved, untouched
// lines byte-identical), line-ending preservation, and serialized
// concurrent ops, all against a temp library root.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/todo/task_line_edit.dart';
import 'package:niman/src/todo/task_link.dart' show TaskFile;
import 'package:niman/src/todo/todo_store.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late TodoStore store;

  /// The raw bytes of [name] in the temp root.
  String readRaw(String name) {
    return File(p.join(root.path, name)).readAsStringSync();
  }

  /// Writes [content] bytes to [name] in the temp root.
  void writeRaw(String name, String content) {
    File(p.join(root.path, name)).writeAsStringSync(content);
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('niman_todo_');
    store = TodoStore(root: root.path);
  });

  tearDown(() async {
    if (root.existsSync()) {
      await root.delete(recursive: true);
    }
  });

  group('load', () {
    test('missing files load as empty', () async {
      final snapshot = await store.load();
      expect(snapshot.todo, isEmpty);
      expect(snapshot.done, isEmpty);
    });

    test('parses every line with its line index', () async {
      writeRaw('todo.txt', '(A) 2026-01-02 first\nsecond +p\n');
      writeRaw('done.txt', 'x 2026-09-06 2026-01-02 old\n');
      final snapshot = await store.load();
      expect(snapshot.todo, hasLength(2));
      expect(snapshot.todo[0].lineIndex, 0);
      expect(snapshot.todo[0].task.priority, 'A');
      expect(snapshot.todo[1].task.projects, ['p']);
      expect(snapshot.done.single.task.completed, isTrue);
      expect(snapshot.done.single.lineIndex, 0);
    });

    test('blank lines load as entries (the UI filters them)', () async {
      writeRaw('todo.txt', 'a\n\nb\n');
      final snapshot = await store.load();
      expect(snapshot.todo, hasLength(3));
      expect(snapshot.todo[1].task.description, isEmpty);
      expect(snapshot.todo[1].lineIndex, 1);
    });
  });

  group('a leading frontmatter block', () {
    // Pinning todo.txt wrote a YAML block into it, and its three lines
    // showed in the Todo tab as three tasks (user, 2026-09-09).
    test('is not made of tasks', () async {
      writeRaw('todo.txt', '---\npinned: true\n---\n\nreal task\n');
      final snapshot = await store.load();

      expect(snapshot.todo.map((e) => e.task.description), ['', 'real task']);
    });

    test('leaves the line indices pointing at the real lines', () async {
      writeRaw('todo.txt', '---\npinned: true\n---\nfirst\nsecond\n');
      final snapshot = await store.load();

      expect(snapshot.todo.map((e) => e.lineIndex), [3, 4]);
      // And an edit addressed by that index rewrites the right line,
      // leaving the block where it was.
      await store.updateTodoAt(3, 'edited');
      expect(readRaw('todo.txt'), '---\npinned: true\n---\nedited\nsecond\n');
    });

    test('a ... fence closes it too', () async {
      writeRaw('todo.txt', '---\ntitle: mine\n...\ntask\n');
      final snapshot = await store.load();
      expect(snapshot.todo.map((e) => e.task.description), ['task']);
    });

    test('an unclosed --- is a task, not a block', () async {
      writeRaw('todo.txt', '---\nnever closed\n');
      final snapshot = await store.load();
      expect(snapshot.todo, hasLength(2));
    });

    test('a --- further down is a task', () async {
      writeRaw('todo.txt', 'first\n---\nsecond\n');
      final snapshot = await store.load();
      expect(snapshot.todo.map((e) => e.task.description), [
        'first',
        '---',
        'second',
      ]);
    });

    test('done.txt gets the same treatment', () async {
      writeRaw('done.txt', '---\npinned: true\n---\nx 2026-09-06 old\n');
      final snapshot = await store.load();
      expect(snapshot.done, hasLength(1));
      expect(snapshot.done.single.lineIndex, 3);
    });

    test('archiving completed lines steps over it', () async {
      writeRaw('todo.txt', '---\npinned: true\n---\nx 2026-09-06 done\nopen\n');
      await store.migrateCompleted();

      expect(readRaw('todo.txt'), '---\npinned: true\n---\nopen\n');
      expect(readRaw('done.txt'), 'x 2026-09-06 done');
    });
  });

  group('add', () {
    test('first add creates both files', () async {
      await store.add('Buy milk +errands');
      expect(readRaw('todo.txt'), 'Buy milk +errands');
      expect(File(p.join(root.path, 'done.txt')).existsSync(), isTrue);
      expect(readRaw('done.txt'), isEmpty);
    });

    test('appends preserve order', () async {
      await store.add('first');
      await store.add('second');
      await store.add('third');
      expect(readRaw('todo.txt'), 'first\nsecond\nthird');
    });

    test('append preserves the dominant CRLF ending', () async {
      writeRaw('todo.txt', 'a\r\nb\r\n');
      await store.add('c');
      expect(readRaw('todo.txt'), 'a\r\nb\r\nc\r\n');
    });

    test('append preserves a missing trailing newline', () async {
      writeRaw('todo.txt', 'a\nb');
      await store.add('c');
      expect(readRaw('todo.txt'), 'a\nb\nc');
    });

    test('a multiline add is rejected', () async {
      await expectLater(store.add('a\nb'), throwsArgumentError);
    });
  });

  group('check / uncheck', () {
    test('checking moves the line to the end of done.txt', () async {
      writeRaw('todo.txt', '(A) 2026-01-02 first\nsecond +p\n(B) third\n');
      writeRaw('done.txt', 'x 2026-09-01 old\n');
      final snapshot = await store.checkAt(1, DateTime(2026, 9, 7, 15, 30));
      // Untouched todo lines byte-identical, order preserved.
      expect(readRaw('todo.txt'), '(A) 2026-01-02 first\n(B) third\n');
      expect(readRaw('done.txt'), 'x 2026-09-01 old\nx 2026-09-07 second +p\n');
      expect(snapshot.todo, hasLength(2));
      expect(snapshot.done, hasLength(2));
      expect(snapshot.done[1].task.completionDate, DateTime(2026, 9, 7));
    });

    test('checking keeps priority and creation date', () async {
      writeRaw('todo.txt', '(A) 2026-01-02 first\n');
      await store.checkAt(0, DateTime(2026, 9, 7));
      // done.txt is created without a trailing newline (like a first add).
      expect(readRaw('done.txt'), 'x (A) 2026-09-07 2026-01-02 first');
      expect(readRaw('todo.txt'), isEmpty);
    });

    test('checking a recurring task also appends its next copy', () async {
      writeRaw(
        'todo.txt',
        'first\n2026-10-01 water rec:1w due:2026-10-20 +home\nlast\n',
      );
      writeRaw('done.txt', 'x 2026-09-01 old\n');
      final snapshot = await store.checkAt(1, DateTime(2026, 10, 26, 9));
      expect(
        readRaw('todo.txt'),
        'first\nlast\n2026-10-26 water rec:1w due:2026-11-02 +home\n',
      );
      expect(
        readRaw('done.txt'),
        'x 2026-09-01 old\n'
        'x 2026-10-26 2026-10-01 water rec:1w due:2026-10-20 +home\n',
      );
      expect(snapshot.todo, hasLength(3));
      expect(snapshot.todo.last.task.due, DateTime(2026, 11, 2));
    });

    test('a recurring task with no done.txt yet creates it', () async {
      writeRaw('todo.txt', 'water rec:1d');
      await store.checkAt(0, DateTime(2026, 10, 26));
      expect(readRaw('todo.txt'), 'water rec:1d due:2026-10-27');
      expect(readRaw('done.txt'), 'x 2026-10-26 water rec:1d');
    });

    test('unchecking appends the reopened line to todo.txt', () async {
      writeRaw('todo.txt', 'open\n');
      writeRaw(
        'done.txt',
        'x 2026-09-06 2026-01-02 first\nx 2026-09-05 second\n',
      );
      await store.uncheckAt(0);
      // Untouched done lines byte-identical.
      expect(readRaw('done.txt'), 'x 2026-09-05 second\n');
      expect(readRaw('todo.txt'), 'open\n2026-01-02 first\n');
    });

    test('unchecking keeps priority', () async {
      writeRaw('done.txt', 'x (A) 2026-09-07 2026-01-02 first\n');
      await store.uncheckAt(0);
      expect(readRaw('todo.txt'), '(A) 2026-01-02 first');
    });

    test('out-of-range moves throw', () async {
      writeRaw('todo.txt', 'only\n');
      await expectLater(
        store.checkAt(5, DateTime(2026, 9, 7)),
        throwsRangeError,
      );
      await expectLater(store.uncheckAt(0), throwsRangeError);
    });
  });

  group('edit / delete', () {
    test('edit replaces one line; the rest stay byte-identical', () async {
      writeRaw('todo.txt', 'first\nsecond\nthird\n');
      await store.updateTodoAt(1, 'SECOND +p');
      expect(readRaw('todo.txt'), 'first\nSECOND +p\nthird\n');
    });

    test('edit in the done view replaces one line', () async {
      writeRaw('done.txt', 'x 2026-09-06 first\nx 2026-09-05 second\n');
      await store.updateDoneAt(0, 'x 2026-09-06 FIRST');
      expect(readRaw('done.txt'), 'x 2026-09-06 FIRST\nx 2026-09-05 second\n');
    });

    test('a multiline edit is rejected', () async {
      writeRaw('todo.txt', 'first\n');
      await expectLater(store.updateTodoAt(0, 'a\nb'), throwsArgumentError);
    });

    test('delete removes the line; the rest stay byte-identical', () async {
      writeRaw('todo.txt', 'first\nsecond\nthird\n');
      writeRaw('done.txt', 'x 2026-09-06 old\n');
      final before = readRaw('done.txt');
      await store.deleteTodoAt(0);
      expect(readRaw('todo.txt'), 'second\nthird\n');
      // The other file is untouched (not even rewritten).
      expect(readRaw('done.txt'), before);
    });

    test('insertAt puts a deleted line back where it was', () async {
      writeRaw('todo.txt', 'first\nsecond\nthird\n');
      await store.deleteTodoAt(1);
      await store.insertAt(1, 'second', done: false);
      expect(readRaw('todo.txt'), 'first\nsecond\nthird\n');
      // A file that got shorter meanwhile takes it at its end.
      await store.insertAt(9, 'fourth', done: false);
      expect(readRaw('todo.txt'), 'first\nsecond\nthird\nfourth\n');
      await store.insertAt(0, 'x 2026-09-06 old', done: true);
      expect(readRaw('done.txt').trim(), 'x 2026-09-06 old');
    });

    test('delete from the done view removes the line', () async {
      writeRaw('done.txt', 'x 2026-09-06 first\nx 2026-09-05 second\n');
      await store.deleteDoneAt(1);
      expect(readRaw('done.txt'), 'x 2026-09-06 first\n');
    });
  });

  group('replaceLines', () {
    TaskLineEdit todoEdit(int at, String from, String to) =>
        TaskLineEdit(file: TaskFile.todo, lineIndex: at, from: from, to: to);

    test('replaces the named lines; every other byte stays', () async {
      writeRaw('todo.txt', 'first  \n(A) call [[Old]]  +p\n\tthird\n');
      writeRaw('done.txt', 'x 2026-09-06 see [[Old]]\nx keep\n');
      await store.replaceLines([
        todoEdit(1, '(A) call [[Old]]  +p', '(A) call [[New]]  +p'),
        const TaskLineEdit(
          file: TaskFile.done,
          lineIndex: 0,
          from: 'x 2026-09-06 see [[Old]]',
          to: 'x 2026-09-06 see [[New]]',
        ),
      ]);
      expect(readRaw('todo.txt'), 'first  \n(A) call [[New]]  +p\n\tthird\n');
      expect(readRaw('done.txt'), 'x 2026-09-06 see [[New]]\nx keep\n');
    });

    test('a file with no match is not written', () async {
      writeRaw('todo.txt', 'one\n');
      writeRaw('done.txt', 'x two [[Old]]\n');
      final stamp = File(p.join(root.path, 'todo.txt')).lastModifiedSync();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await store.replaceLines([
        const TaskLineEdit(
          file: TaskFile.done,
          lineIndex: 0,
          from: 'x two [[Old]]',
          to: 'x two [[New]]',
        ),
      ]);
      expect(readRaw('done.txt'), 'x two [[New]]\n');
      expect(File(p.join(root.path, 'todo.txt')).lastModifiedSync(), stamp);
    });

    test(
      'keeps CRLF and the lack of a final newline; a BOM is read past',
      () async {
        File(p.join(root.path, 'todo.txt')).writeAsBytesSync([
          0xEF, 0xBB, 0xBF, // The store reads past it, as for every op.
          ...utf8.encode('a [[Old]]\r\nb\r\nc [[Old]]'),
        ]);
        await store.replaceLines([
          todoEdit(2, 'c [[Old]]', 'c [[New]]'),
          todoEdit(0, 'a [[Old]]', 'a [[New]]'),
        ]);
        expect(readRaw('todo.txt'), 'a [[New]]\r\nb\r\nc [[New]]');
      },
    );

    test('finds a line another tool moved', () async {
      // Planned at line 1; two lines were added above since.
      writeRaw('todo.txt', 'x\ny\nfirst\nsecond [[Old]]\n');
      await store.replaceLines([
        todoEdit(1, 'second [[Old]]', 'second [[New]]'),
      ]);
      expect(readRaw('todo.txt'), 'x\ny\nfirst\nsecond [[New]]\n');
    });

    test('skips a line another tool edited or removed', () async {
      writeRaw('todo.txt', 'edited [[Old]] +w\nother\n');
      await store.replaceLines([
        todoEdit(0, 'edited [[Old]]', 'edited [[New]]'),
        todoEdit(1, 'gone [[Old]]', 'gone [[New]]'),
      ]);
      expect(readRaw('todo.txt'), 'edited [[Old]] +w\nother\n');
    });

    test('two identical lines are replaced once each', () async {
      writeRaw('todo.txt', 'dup [[Old]]\nmid\ndup [[Old]]\n');
      await store.replaceLines([
        todoEdit(2, 'dup [[Old]]', 'dup [[New]]'),
        todoEdit(0, 'dup [[Old]]', 'dup [[New]]'),
      ]);
      expect(readRaw('todo.txt'), 'dup [[New]]\nmid\ndup [[New]]\n');
    });

    test('one edit replaces one of two identical lines', () async {
      writeRaw('todo.txt', 'dup [[Old]]\ndup [[Old]]\n');
      await store.replaceLines([todoEdit(1, 'dup [[Old]]', 'dup [[New]]')]);
      expect(readRaw('todo.txt'), 'dup [[Old]]\ndup [[New]]\n');
    });

    test('lines under a frontmatter block keep their file index', () async {
      writeRaw('todo.txt', '---\ntitle: t\n---\nlink [[Old]]\n');
      await store.replaceLines([todoEdit(3, 'link [[Old]]', 'link [[New]]')]);
      expect(readRaw('todo.txt'), '---\ntitle: t\n---\nlink [[New]]\n');
    });
  });

  group('migrateCompleted', () {
    test('moves x lines to done.txt preserving order', () async {
      writeRaw(
        'todo.txt',
        'open a\nx 2026-09-06 2026-01-02 stray one\nopen b\n'
            'x 2026-09-05 stray two\n',
      );
      writeRaw('done.txt', 'x 2026-09-01 old\n');
      final snapshot = await store.migrateCompleted();
      expect(readRaw('todo.txt'), 'open a\nopen b\n');
      expect(
        readRaw('done.txt'),
        'x 2026-09-01 old\n'
        'x 2026-09-06 2026-01-02 stray one\n'
        'x 2026-09-05 stray two\n',
      );
      expect(
        [for (final entry in snapshot.todo) entry.task.description],
        ['open a', 'open b'],
      );
      expect(snapshot.done, hasLength(3));
    });

    test('is idempotent: the second run writes nothing', () async {
      writeRaw('todo.txt', 'open a\nx 2026-09-06 stray\n');
      await store.migrateCompleted();
      final todoBefore = readRaw('todo.txt');
      final doneBefore = readRaw('done.txt');
      await store.migrateCompleted();
      expect(readRaw('todo.txt'), todoBefore);
      expect(readRaw('done.txt'), doneBefore);
    });

    test('creates nothing when there is nothing to archive', () async {
      final snapshot = await store.migrateCompleted();
      expect(snapshot.todo, isEmpty);
      expect(snapshot.done, isEmpty);
      expect(File(p.join(root.path, 'todo.txt')).existsSync(), isFalse);
      expect(File(p.join(root.path, 'done.txt')).existsSync(), isFalse);
    });

    test('creates a missing done.txt when lines move', () async {
      writeRaw('todo.txt', 'open\nx 2026-09-06 stray\n');
      await store.migrateCompleted();
      expect(readRaw('todo.txt'), 'open\n');
      // A created file carries no trailing newline (like a first add).
      expect(readRaw('done.txt'), 'x 2026-09-06 stray');
    });

    test('leaves open lines in done.txt alone', () async {
      writeRaw('todo.txt', 'open\n');
      writeRaw('done.txt', 'not actually done\n');
      await store.migrateCompleted();
      expect(readRaw('todo.txt'), 'open\n');
      expect(readRaw('done.txt'), 'not actually done\n');
    });
  });

  group('probe', () {
    test('missing files probe as absent', () async {
      final probes = await store.probe();
      expect(probes.todo.exists, isFalse);
      expect(probes.todo.size, -1);
      expect(probes.todo.modified, isNull);
      expect(probes.done.exists, isFalse);
    });

    test('reports size and mtime; moves after a write', () async {
      writeRaw('todo.txt', 'a\n');
      final before = await store.probe();
      expect(before.todo.exists, isTrue);
      expect(before.todo.size, 'a\n'.length);
      expect(before.todo.modified, isNotNull);
      await store.add('b');
      final after = await store.probe();
      expect(after == before, isFalse);
      expect(after.todo.size, 'a\nb\n'.length);
      // A repeated probe with no writes is stable.
      expect(await store.probe() == after, isTrue);
    });
  });

  group('addLines / removeLines (Move to tasks, #1152)', () {
    test('appends to both files, creating the missing ones', () async {
      final snapshot = await store.addLines(
        todo: ['2026-10-23 a [[N]]', '2026-10-23 b [[N]]'],
        done: ['x 2026-10-23 2026-10-23 c [[N]]'],
      );
      expect(readRaw('todo.txt'), '2026-10-23 a [[N]]\n2026-10-23 b [[N]]');
      expect(readRaw('done.txt'), 'x 2026-10-23 2026-10-23 c [[N]]');
      expect(snapshot.todo, hasLength(2));
      expect(snapshot.done.single.task.completed, isTrue);
    });

    test('keeps the lines already there and their line ending', () async {
      writeRaw('todo.txt', 'old\r\nolder\r\n');
      await store.addLines(todo: ['new'], done: const []);
      expect(readRaw('todo.txt'), 'old\r\nolder\r\nnew\r\n');
    });

    test('a line of two lines is refused before anything is written', () async {
      writeRaw('todo.txt', 'old');
      await expectLater(
        store.addLines(todo: ['fine', 'bad\nline'], done: const []),
        throwsArgumentError,
      );
      expect(readRaw('todo.txt'), 'old');
    });

    test('removeLines takes the last equal line of each file', () async {
      writeRaw('todo.txt', 'same\nmid\nsame\n');
      writeRaw('done.txt', 'x 2026-10-23 gone\nx 2026-10-23 kept\n');
      await store.removeLines(todo: ['same'], done: ['x 2026-10-23 gone']);
      expect(readRaw('todo.txt'), 'same\nmid\n');
      expect(readRaw('done.txt'), 'x 2026-10-23 kept\n');
    });

    test('removeLines skips a line another tool changed', () async {
      writeRaw('todo.txt', 'edited by hand\n');
      final snapshot = await store.removeLines(
        todo: ['the line it was'],
        done: const [],
      );
      expect(readRaw('todo.txt'), 'edited by hand\n');
      expect(snapshot.todo, hasLength(1));
    });
  });

  group('serialization', () {
    test('concurrent adds land in call order', () async {
      final futures = <Future<TodoSnapshot>>[
        for (var i = 0; i < 10; i++) store.add('task $i'),
      ];
      final last = await Future.wait(futures);
      expect(
        readRaw('todo.txt'),
        [for (var i = 0; i < 10; i++) 'task $i'].join('\n'),
      );
      expect(last.last.todo, hasLength(10));
    });

    test('interleaved ops stay consistent', () async {
      await store.add('a');
      await store.add('b');
      await store.add('c');
      // Fired together: the check must see all three adds, in order.
      final results = await Future.wait([
        store.checkAt(0, DateTime(2026, 9, 7)),
        store.add('d'),
      ]);
      expect(readRaw('todo.txt'), 'b\nc\nd');
      expect(readRaw('done.txt'), 'x 2026-09-07 a');
      expect(results[0].done.single.task.description, 'a');
    });

    test('a failing op does not break the chain', () async {
      await store.add('kept');
      await expectLater(
        store.checkAt(9, DateTime(2026, 9, 7)),
        throwsRangeError,
      );
      await store.add('after');
      expect(readRaw('todo.txt'), 'kept\nafter');
    });
  });
}
