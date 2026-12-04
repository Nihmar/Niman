// Issue #41: the file the app started with is taken once; later launches
// each bring the window forward, and the files among them are opened.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/launch_args.dart';
import 'package:niman/src/core/launch_requests.dart';
import 'package:niman/src/core/shortcuts.dart';

void main() {
  test('the starting file is taken once', () {
    final requests = LaunchRequests(file: '/a.md');
    expect(requests.consumeFile(), '/a.md');
    expect(requests.consumeFile(), isNull);
  });

  test('every later launch arrives; only files are files', () async {
    final later = Stream.fromIterable(const [
      LaunchArgs(openPath: '/b.md'),
      LaunchArgs(action: ShortcutAction.quickNote),
      LaunchArgs(),
    ]);
    final requests = LaunchRequests(later: later);
    final files = <String>[];
    var arrivals = 0;
    requests.files.listen(files.add);
    requests.arrivals.listen((_) => arrivals++);
    await pumpEventQueue();
    expect(files, ['/b.md']);
    expect(arrivals, 3);
  });

  test('a drop asks through the same requests (#75)', () async {
    final requests = LaunchRequests();
    final files = <String>[];
    final folders = <String>[];
    requests.files.listen(files.add);
    requests.folders.listen(folders.add);
    requests
      ..openFile('/c.md')
      ..openFolder('/d');
    await pumpEventQueue();
    expect(files, ['/c.md']);
    expect(folders, ['/d']);
    await requests.dispose();
  });

  test('a book the app started with is not a text file to open (#281)', () {
    final requests = LaunchRequests(file: '/a/Dune.EPUB');
    expect(requests.consumeFile(), isNull);
    expect(requests.consumeBook()?.path, '/a/Dune.EPUB');
    expect(requests.consumeBook(), isNull);
  });

  test('a later launch’s book is one to read, its note a file to open '
      '(#281)', () async {
    final later = Stream.fromIterable(const [
      LaunchArgs(openPath: '/b/Dune.epub'),
      LaunchArgs(openPath: '/b/notes.md'),
    ]);
    final requests = LaunchRequests(later: later);
    final files = <String>[];
    final books = <LaunchedBook>[];
    requests.files.listen(files.add);
    requests.books.listen(books.add);
    await pumpEventQueue();
    expect(books.map((book) => book.path), ['/b/Dune.epub']);
    expect(files, ['/b/notes.md']);
    await requests.dispose();
  });

  test('a comic is a book to read, whatever its archive and its case '
      '(#1420)', () {
    for (final name in ['a.cbz', 'a.CBR', 'a.cb7', 'a.Cbt']) {
      expect(isReadableBook('/c/$name'), isTrue, reason: name);
      expect(isEpubFile('/c/$name'), isFalse, reason: 'not an EPUB: $name');
    }
    expect(isReadableBook('/c/Dune.epub'), isTrue);
    for (final name in ['a.md', 'a.zip', 'a.rar', 'a.cbz.bak', 'cbz']) {
      expect(isReadableBook('/c/$name'), isFalse, reason: name);
    }
  });

  test('a comic the app started with is not a text file to open (#1420)', () {
    final requests = LaunchRequests(file: '/a/Saga.CBZ');
    expect(requests.consumeFile(), isNull);
    expect(requests.consumeBook()?.path, '/a/Saga.CBZ');
    expect(requests.consumeBook(), isNull);
  });

  test('a comic, a launch’s or a drop’s, is one to read, never a file '
      '(#1420)', () async {
    final later = Stream.fromIterable(const [
      LaunchArgs(openPath: '/b/Saga.cbr'),
      LaunchArgs(openPath: '/b/notes.md'),
    ]);
    final requests = LaunchRequests(later: later);
    final files = <String>[];
    final books = <LaunchedBook>[];
    requests.files.listen(files.add);
    requests.books.listen(books.add);
    await pumpEventQueue();
    requests.openFile('/d/Akira.cb7');
    await pumpEventQueue();
    expect(books.map((book) => book.path), ['/b/Saga.cbr', '/d/Akira.cb7']);
    expect(files, ['/b/notes.md']);
    await requests.dispose();
  });

  test('a book kept is the one the app started with, once (#281)', () {
    final requests = LaunchRequests()
      ..keepBook((path: '/c/Dune.epub', name: 'Dune.epub', consume: true));
    expect(requests.consumeBook(), (
      path: '/c/Dune.epub',
      name: 'Dune.epub',
      consume: true,
    ));
    expect(requests.consumeBook(), isNull);
  });
}
