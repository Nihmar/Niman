// Which catalog entries are in the library (#1521): a snapshot read
// synchronously, made on a background isolate from books.json and the files
// that are still there. Waits are for the notification, never for a time.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/download/book_origin.dart';
import 'package:niman/src/opds/download/book_origin_index.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:path/path.dart' as p;

BookOrigin _origin(String entry, {String catalog = 'c1', int minute = 0}) =>
    BookOrigin(
      catalogId: catalog,
      entryId: entry,
      url: 'https://books.example.org/$entry',
      at: DateTime.utc(2026, 12, 11, 10, minute),
    );

void main() {
  late Directory root;
  late BookOrigins origins;
  late BookOriginIndex index;
  late StreamController<Set<String>> sync;

  setUp(() {
    root = Directory.systemTemp.createTempSync('niman_origin_index_');
    origins = BookOrigins(root.path);
    sync = StreamController<Set<String>>.broadcast();
    index = BookOriginIndex(root: root.path, syncChanges: sync.stream);
  });
  tearDown(() async {
    index.dispose();
    await sync.close();
    root.deleteSync(recursive: true);
  });

  File book(String path) => File(p.joinAll([root.path, ...path.split('/')]))
    ..parent.createSync(recursive: true)
    ..writeAsStringSync('x');

  /// Completes the next time the index tells its listeners.
  Future<void> nextChange() {
    final done = Completer<void>();
    void listener() {
      if (!done.isCompleted) done.complete();
    }

    index.addListener(listener);
    return done.future
        .timeout(const Duration(seconds: 120))
        .whenComplete(() => index.removeListener(listener));
  }

  test(
    'knows nothing before it is loaded, and nothing of an empty library',
    () async {
      expect(index.isLoaded, isFalse);
      expect(index.find('c1', 'a'), isNull);
      await index.refresh();
      expect(index.isLoaded, isTrue);
      expect(index.find('c1', 'a'), isNull);
    },
  );

  test('answers per catalog and entry, with the path and the origin', () async {
    book('Libri/A/a.epub');
    book('Libri/B/b.epub');
    await origins.record('Libri/A/a.epub', _origin('a'));
    await origins.record('Libri/B/b.epub', _origin('b', catalog: 'c2'));
    await index.refresh();
    expect(index.pathOf('c1', 'a'), 'Libri/A/a.epub');
    expect(index.pathOf('c2', 'b'), 'Libri/B/b.epub');
    expect(index.pathOf('c2', 'a'), isNull, reason: 'another catalog');
    expect(index.find('c1', 'a')!.origin, _origin('a'));
  });

  test('leaves out an entry whose file is not there', () async {
    book('Libri/a.epub');
    await origins.record('Libri/a.epub', _origin('a'));
    await origins.record('Libri/gone.epub', _origin('gone'));
    await index.refresh();
    expect(index.pathOf('c1', 'a'), 'Libri/a.epub');
    expect(index.find('c1', 'gone'), isNull);
  });

  test(
    'answers with the later taking of an entry, when it was taken twice',
    () async {
      book('Libri/a.epub');
      book('Libri/a.pdf');
      await origins.record('Libri/a.epub', _origin('a'));
      await origins.record('Libri/a.pdf', _origin('a', minute: 5));
      await index.refresh();
      expect(index.pathOf('c1', 'a'), 'Libri/a.pdf');
    },
  );

  test('tells when the answer changes, and only then', () async {
    book('Libri/a.epub');
    await origins.record('Libri/a.epub', _origin('a'));
    var told = 0;
    index.addListener(() => told++);
    await index.refresh();
    expect(told, 1);
    await index.refresh();
    expect(told, 1, reason: 'the same answer');
  });

  test('follows what this app records, moves and drops by itself', () async {
    book('Libri/a.epub');
    var change = nextChange();
    await origins.record('Libri/a.epub', _origin('a'));
    await change;
    expect(index.pathOf('c1', 'a'), 'Libri/a.epub');

    File(p.join(root.path, 'Libri', 'a.epub'))
        .renameSync(p.join(root.path, 'Libri', 'b.epub'));
    change = nextChange();
    await origins.moved('Libri/a.epub', 'Libri/b.epub');
    await change;
    expect(index.pathOf('c1', 'a'), 'Libri/b.epub');

    change = nextChange();
    await origins.removed(['Libri/b.epub']);
    await change;
    expect(index.find('c1', 'a'), isNull);
  });

  test('follows the books.json the sync brought, and then the book', () async {
    await index.refresh();
    // The sync wrote books.json: the entry names a file that is not there yet.
    Directory(p.join(root.path, '.niman')).createSync();
    File(p.join(root.path, BookOrigins.filePath)).writeAsStringSync(
      '{"Libri/a.epub":{"catalog":"c1","entry":"a","url":"u",'
      '"at":"2026-12-11T10:00:00Z"}}',
    );
    sync.add({BookOrigins.filePath});
    // No change to tell: the snapshot is the same, so wait on the refresh.
    await index.refresh();
    expect(index.find('c1', 'a'), isNull);
    // The file arrives.
    book('Libri/a.epub');
    final change = nextChange();
    sync.add({'Libri/a.epub'});
    await change;
    expect(index.pathOf('c1', 'a'), 'Libri/a.epub');
  });

  test(
    'refreshes called together are served, and the last one is seen',
    () async {
      book('Libri/a.epub');
      await origins.record('Libri/a.epub', _origin('a'));
      await Future.wait([index.refresh(), index.refresh(), index.refresh()]);
      expect(index.pathOf('c1', 'a'), 'Libri/a.epub');
    },
  );

  test('ignores an entry it cannot read', () async {
    Directory(p.join(root.path, '.niman')).createSync();
    File(p.join(root.path, BookOrigins.filePath))
        .writeAsStringSync('{"a.epub":{"catalog":"c1"},"b.epub":"text"}');
    book('a.epub');
    book('b.epub');
    await index.refresh();
    expect(index.find('c1', 'a'), isNull);
  });

  test('a disposed index is quiet', () async {
    index.dispose();
    await index.refresh();
    expect(index.isLoaded, isFalse);
  });
}
