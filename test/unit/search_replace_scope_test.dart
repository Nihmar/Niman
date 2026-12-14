// #1502: a replace goes through the notes the search named — the filters of
// the query narrow it, whatever the mode reads the notes with.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/replace.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late IndexDatabase db;
  late ReplaceRunner replace;

  File file(String rel) => File(p.join(root.path, rel));

  Future<List<String>> previewPaths(
    String query,
    String term, {
    ReplaceMode mode = ReplaceMode.words,
  }) async {
    final notes = await replace.previewMatches(
      term,
      caseSensitive: false,
      mode: mode,
      scope: parseQuery(query),
    );
    return [for (final note in notes) note.path]..sort();
  }

  setUp(() async {
    root = await Directory.current.createTemp('niman_replace_scope_');
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await file('a.md').writeAsString('---\ntags: [work]\n---\ncat catalog\n');
    await file('b.md').writeAsString('a cat here\n');
    await file('c.md').writeAsString('---\ntags: [other]\n---\nthe cat sat\n');
    await Directory(p.join(root.path, 'sub')).create();
    await file('sub/x.md').writeAsString('---\ntags: [work]\n---\ndeep cat\n');
    await Indexer(db).fullScan(root.path);
    replace = ReplaceRunner(db, root.path);
  });

  tearDown(() async {
    await root.delete(recursive: true);
  });

  test('whole words: the notes the filters and the words name', () async {
    expect(await previewPaths('#work cat', 'cat'), ['a.md', 'sub/x.md']);
    expect(await previewPaths('in:sub cat', 'cat'), ['sub/x.md']);
    expect(await previewPaths('cat -catalog', 'cat'), [
      'b.md',
      'c.md',
      'sub/x.md',
    ]);
    expect(await previewPaths('-#work cat', 'cat'), ['b.md', 'c.md']);
  });

  test(
    'a query with nothing to narrow it is the replace it always was',
    () async {
      expect(await previewPaths('cat', 'cat'), [
        'a.md',
        'b.md',
        'c.md',
        'sub/x.md',
      ]);
    },
  );

  test('contains: only the notes the filters name are read', () async {
    expect(await previewPaths('#work at', 'at', mode: ReplaceMode.contains), [
      'a.md',
      'sub/x.md',
    ]);
    expect(await previewPaths('#other at', 'at', mode: ReplaceMode.contains), [
      'c.md',
    ]);
    expect(
      await previewPaths('at -catalog', 'at', mode: ReplaceMode.contains),
      ['b.md', 'c.md', 'sub/x.md'],
    );
  });

  test('the replace rewrites those notes and no others', () async {
    final report = await replace.replaceAll(
      term: 'cat',
      replacement: 'dog',
      caseSensitive: false,
      scope: parseQuery('#work cat'),
    );

    expect(report.notesChanged, 2);
    expect(await file('a.md').readAsString(), contains('dog catalog'));
    expect(await file('sub/x.md').readAsString(), contains('deep dog'));
    expect(await file('b.md').readAsString(), 'a cat here\n');
    expect(await file('c.md').readAsString(), contains('the cat sat'));
  });

  test('contains: the replace is narrowed the same way', () async {
    final report = await replace.replaceAll(
      term: 'at',
      replacement: 'og',
      caseSensitive: false,
      mode: ReplaceMode.contains,
      scope: parseQuery('in:sub at'),
    );

    expect(report.notesChanged, 1);
    expect(await file('sub/x.md').readAsString(), contains('deep cog'));
    expect(await file('b.md').readAsString(), 'a cat here\n');
  });

  test('one note of the scope: the note, whatever the query says', () async {
    final notes = await replace.previewMatches(
      'cat',
      caseSensitive: false,
      onlyPath: 'b.md',
      scope: parseQuery('#work cat'),
    );
    expect([for (final note in notes) note.path], ['b.md']);
  });
}
