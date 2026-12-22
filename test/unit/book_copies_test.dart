// Copies of the library's books put in a folder: what their names become
// where one is taken, and what a book that cannot be copied leaves.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/book/book_copies.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late String folder;

  String book(String name, String text) {
    final file = File(p.join(root.path, name))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(text);
    return file.path;
  }

  Map<String, String> copies() => {
    for (final entry in Directory(folder).listSync())
      p.basename(entry.path): (entry as File).readAsStringSync(),
  };

  setUp(() {
    root = Directory.systemTemp.createTempSync('niman_copies_');
    addTearDown(() => root.deleteSync(recursive: true));
    folder = p.join(root.path, 'out');
    Directory(folder).createSync();
  });

  test('each keeps its name, and nothing is written over', () async {
    final first = book(p.join('a', 'Dune.epub'), 'one');
    final second = book(p.join('b', 'Dune.epub'), 'two');
    final other = book(p.join('a', 'Emma.v1.pdf'), 'emma');
    File(p.join(folder, 'Emma.v1.pdf')).writeAsStringSync('was here');
    final made = await copyBooksInto([first, second, other], folder);
    expect(
      [for (final path in made) p.basename(path!)],
      ['Dune.epub', 'Dune_1.epub', 'Emma.v1_1.pdf'],
    );
    expect(copies(), {
      'Dune.epub': 'one',
      'Dune_1.epub': 'two',
      'Emma.v1.pdf': 'was here',
      'Emma.v1_1.pdf': 'emma',
    });
  });

  test('a copy into the folder of the book is another file', () async {
    final path = book(p.join('out', 'Dune.epub'), 'one');
    await copyBooksInto([path], folder);
    expect(copies(), {'Dune.epub': 'one', 'Dune_1.epub': 'one'});
  });

  test('one that is gone leaves nothing, and the others are made', () async {
    final gone = p.join(root.path, 'a', 'Gone.epub');
    final there = book(p.join('a', 'Emma.pdf'), 'emma');
    final made = await copyBooksInto([gone, there], folder);
    expect(made, [null, p.join(folder, 'Emma.pdf')]);
    expect(copies(), {'Emma.pdf': 'emma'});
  });

  test('a folder that is gone makes none', () async {
    final path = book(p.join('a', 'Dune.epub'), 'one');
    expect(await copyBooksInto([path], p.join(root.path, 'no')), [null]);
  });

  test('the bytes are read up to a size', () async {
    final path = book('Dune.epub', 'four');
    expect(await bytesToSave(path, atMost: 4), hasLength(4));
    expect(await bytesToSave(path, atMost: 3), isNull);
  });
}
