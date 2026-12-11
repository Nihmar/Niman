// Where a downloaded book came from (#1521): `.niman/books.json`, an entry
// per file that follows it when it moves, goes when the library sees it
// leave, and is merged book by book by the sync.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/download/book_origin.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/state_merge.dart';
import 'package:path/path.dart' as p;

BookOrigin _origin(
  String entry, {
  String catalog = 'c1',
  String at = '2026-12-11T10:00:00Z',
}) => BookOrigin(
  catalogId: catalog,
  entryId: entry,
  url: 'https://books.example.org/get/$entry.epub',
  at: DateTime.parse(at),
);

String _json(Map<String, Object?> m) => jsonEncode(m);

Map<String, Object?> _parsed(String? text) =>
    (jsonDecode(text!) as Map).cast<String, Object?>();

void main() {
  group('the origins of a library', () {
    late Directory root;
    late BookOrigins origins;

    setUp(() {
      root = Directory.systemTemp.createTempSync('niman_book_origins_');
      origins = BookOrigins(root.path);
    });
    tearDown(() => root.deleteSync(recursive: true));

    File kept() => File(p.join(root.path, BookOrigins.filePath));

    test('none are kept in a library that took nothing', () async {
      expect(await origins.originOf('Libri/a.epub'), isNull);
      expect(await origins.originsOf(['Libri/a.epub']), isEmpty);
      expect(kept().existsSync(), isFalse);
    });

    test('keep the catalog, the entry, the address and the time', () async {
      await origins.record('Libri/Italo Svevo/Senilita.epub', _origin('urn:1'));
      expect(_parsed(kept().readAsStringSync()), {
        'Libri/Italo Svevo/Senilita.epub': {
          'catalog': 'c1',
          'entry': 'urn:1',
          'url': 'https://books.example.org/get/urn:1.epub',
          'at': '2026-12-11T10:00:00.000Z',
        },
      });
      expect(
        await origins.originOf('Libri/Italo Svevo/Senilita.epub'),
        _origin('urn:1'),
      );
    });

    test('are read for a page of paths with one read', () async {
      await origins.record('a.epub', _origin('1'));
      await origins.record('b.epub', _origin('2', catalog: 'c2'));
      final read = await origins.originsOf(['a.epub', 'b.epub', 'c.epub']);
      expect(read.keys, ['a.epub', 'b.epub']);
      expect(read['b.epub']!.catalogId, 'c2');
    });

    test('lose none of the entries recorded at once', () async {
      await Future.wait([
        for (var i = 0; i < 20; i++) origins.record('b$i.epub', _origin('$i')),
      ]);
      expect(_parsed(kept().readAsStringSync()), hasLength(20));
    });

    test(
      'a file taken again keeps the later origin, and unknown fields',
      () async {
        await origins.record('a.epub', _origin('1'));
        final text = _parsed(kept().readAsStringSync());
        (text['a.epub']! as Map)['future'] = 'kept';
        kept().writeAsStringSync(jsonEncode(text));
        await origins.record('a.epub', _origin('2', catalog: 'c2'));
        final entry = _parsed(kept().readAsStringSync())['a.epub']! as Map;
        expect(entry['catalog'], 'c2');
        expect(entry['entry'], '2');
        expect(entry['future'], 'kept');
      },
    );

    test('a file moved takes its entry along, a folder all of its', () async {
      await origins.record('Libri/a.epub', _origin('1'));
      await origins.record('Libri/Autore/b.epub', _origin('2'));
      await origins.record('Altro/c.epub', _origin('3'));
      await origins.moved('Libri/a.epub', 'Letti/a.epub');
      await origins.moved('Libri/Autore', 'Letti/Autore');
      expect(_parsed(kept().readAsStringSync()).keys, {
        'Letti/a.epub',
        'Letti/Autore/b.epub',
        'Altro/c.epub',
      });
      await origins.moved('Letti', 'Libri');
      expect(_parsed(kept().readAsStringSync()).keys, {
        'Libri/a.epub',
        'Libri/Autore/b.epub',
        'Altro/c.epub',
      });
    });

    test('a move of what has no entry writes nothing', () async {
      await origins.moved('a.epub', 'b.epub');
      expect(kept().existsSync(), isFalse);
    });

    test(
      'are dropped with the file the library saw leave, or its folder',
      () async {
        await origins.record('Libri/a.epub', _origin('1'));
        await origins.record('Libri/Autore/b.epub', _origin('2'));
        await origins.record('Altro/c.epub', _origin('3'));
        await origins.removed(['Libri/a.epub']);
        expect(_parsed(kept().readAsStringSync()).keys, {
          'Libri/Autore/b.epub',
          'Altro/c.epub',
        });
        await origins.removed(['Libri']);
        expect(_parsed(kept().readAsStringSync()).keys, {'Altro/c.epub'});
      },
    );

    test(
      'an entry for a file never seen leave stays, as the sync brought it',
      () async {
        await origins.record('Libri/a.epub', _origin('1'));
        // Nothing is on disk for it: only an observed deletion drops it.
        await origins.record('Libri/b.epub', _origin('2'));
        expect(_parsed(kept().readAsStringSync()), hasLength(2));
      },
    );

    test('tell when this app changed them', () async {
      final seen = <String>[];
      final sub = BookOrigins.changes.listen(seen.add);
      await origins.record('a.epub', _origin('1'));
      await origins.moved('a.epub', 'b.epub');
      await origins.removed(['b.epub']);
      await origins.removed(['nothing.epub']);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(seen, [root.path, root.path, root.path]);
    });

    test('an entry this build cannot read is no origin, and is kept', () async {
      Directory(p.dirname(kept().path)).createSync(recursive: true);
      kept().writeAsStringSync(
        _json({
          'a.epub': {'catalog': 'c1'},
          'b.epub': 'text',
        }),
      );
      expect(await origins.originOf('a.epub'), isNull);
      expect(await origins.originOf('b.epub'), isNull);
      await origins.record('c.epub', _origin('1'));
      expect(_parsed(kept().readAsStringSync()).keys, {
        'a.epub',
        'b.epub',
        'c.epub',
      });
    });
  });

  test('the sync carries the file to every device', () {
    expect(libraryStateFiles, contains(BookOrigins.filePath));
    expect(jsonStateFiles, contains(BookOrigins.filePath));
    expect(isSyncablePath('.niman/books.json'), isTrue);
  });

  group('merged book by book', () {
    Map<String, Object?> entry(String id, String at) => {
      'catalog': 'c1',
      'entry': id,
      'url': 'https://books.example.org/$id',
      'at': at,
    };

    test('books taken on different sides both land', () {
      final merged = mergeBooksJson(
        base: _json({}),
        local: _json({'a.epub': entry('1', '2026-12-11T10:00:00Z')}),
        remote: _json({'b.epub': entry('2', '2026-12-11T09:00:00Z')}),
      );
      expect(_parsed(merged), {
        'a.epub': entry('1', '2026-12-11T10:00:00Z'),
        'b.epub': entry('2', '2026-12-11T09:00:00Z'),
      });
    });

    test('a book taken on both sides keeps the later taking', () {
      for (final (local, remote, kept) in [
        ('2026-12-11T10:00:00Z', '2026-12-11T11:00:00Z', 'remote'),
        ('2026-12-11T12:00:00Z', '2026-12-11T11:00:00Z', 'local'),
      ]) {
        final merged = mergeBooksJson(
          base: _json({'a.epub': entry('0', '2026-12-10T10:00:00Z')}),
          local: _json({'a.epub': entry('local', local)}),
          remote: _json({'a.epub': entry('remote', remote)}),
        );
        expect((_parsed(merged)['a.epub']! as Map)['entry'], kept);
      }
    });

    test('a book one side moved away, and one it dropped, stay gone', () {
      final base = _json({
        'a.epub': entry('1', '2026-12-11T10:00:00Z'),
        'b.epub': entry('2', '2026-12-11T10:00:00Z'),
      });
      final merged = mergeBooksJson(
        base: base,
        local: _json({
          'moved/a.epub': entry('1', '2026-12-11T10:00:00Z'),
          'b.epub': entry('2', '2026-12-11T10:00:00Z'),
        }),
        remote: _json({'a.epub': entry('1', '2026-12-11T10:00:00Z')}),
      );
      expect(_parsed(merged).keys, {'moved/a.epub'});
    });

    test('a side that is not a JSON object cannot be merged', () {
      expect(mergeBooksJson(base: null, local: '{', remote: _json({})), isNull);
      expect(
        mergeBooksJson(base: null, local: _json({}), remote: '[]'),
        isNull,
      );
    });
  });
}
