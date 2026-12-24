// #1579: the index knows every use of a file. A picture written in HTML and a
// file named in a property are no links of the note's, but a rename or a move
// of the file has to find the note and carry them, and a file they name is
// not one nothing uses.
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkUpdate;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late Indexer indexer;
  late LibraryConfigRepo config;
  late NoteOps ops;

  setUp(() async {
    root = await Directory.current.createTemp('niman_uses_');
    dbDir = await Directory.current.createTemp('niman_uses_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    addTearDown(db.close);
    indexer = Indexer(db);
    config = LibraryConfigRepo(root.path);
    ops = NoteOps(root: root.path, db: db, indexer: indexer, config: config);
  });

  tearDown(() async {
    await ops.writer.indexed;
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  void write(String rel, [String text = 'x']) {
    final file = File(p.join(root.path, p.joinAll(rel.split('/'))));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(text);
  }

  String read(String rel) =>
      File(p.join(root.path, p.joinAll(rel.split('/')))).readAsStringSync();

  /// The uses of the file at [path]: `note kind`, in order.
  Future<List<String>> usesOf(String path) async {
    final rows = await db
        .customSelect(
          'SELECT f.path AS note, l.kind AS kind FROM note_links l '
          'JOIN notes f ON f.id = l.from_note '
          'JOIN notes t ON t.id = l.to_note '
          'WHERE t.path = ? ORDER BY f.path, l.kind',
          variables: [Variable<String>(path)],
        )
        .get();
    return [
      for (final row in rows)
        '${row.read<String>('note')} ${row.read<String>('kind')}',
    ];
  }

  Future<void> rename(String path, String name) async {
    await ops.rename(path, name);
    await ops.linkQuestion;
    await ops.writer.indexed;
  }

  Future<void> move(String path, String folder) async {
    await ops.move(path, folder);
    await ops.linkQuestion;
    await ops.writer.indexed;
  }

  group('the index', () {
    test('tells the ways a note uses a file apart', () async {
      write('assets/map.png');
      write('Text.md', '![[assets/map.png]] and ![m](assets/map.png)\n');
      write('Html.md', 'See <img src="assets/map.png" width="300"> here.\n');
      write('Block.md', '<p>\n<img src="assets/map.png">\n</p>\n');
      write('Prop.md', '---\ncover: assets/map.png\n---\nNothing here.\n');
      write('Linked.md', '---\nocr: "[[map.png]]"\n---\n');
      await indexer.fullScan(root.path);

      expect(await usesOf('assets/map.png'), [
        'Block.md html',
        'Html.md html',
        'Linked.md propWiki',
        'Prop.md prop',
        'Text.md md',
        'Text.md wiki',
      ]);
    });

    test('reads a path beside the note, then from the library', () async {
      write('assets/map.png');
      write('Trips/assets/map.png');
      write('Trips/Beside.md', '---\ncover: assets/map.png\n---\n');
      write('Other/Library.md', '---\ncover: assets/map.png\n---\n');
      write('Other/Html.md', '<img src="assets/map.png">\n');
      write('Other/Up.md', '---\ncover: ../Trips/assets/map.png\n---\n');
      await indexer.fullScan(root.path);

      expect(await usesOf('Trips/assets/map.png'), [
        'Other/Up.md prop',
        'Trips/Beside.md prop',
      ]);
      expect(await usesOf('assets/map.png'), [
        'Other/Html.md html',
        'Other/Library.md prop',
      ]);
    });

    test('a use is of a file: a note named in a property is none', () async {
      write('Port Cinder.md');
      write('Up.md');
      write(
        'Scene.md',
        '---\nplace: "[[Port Cinder]]"\nup: Up.md\n---\n<img src="Up.md">\n',
      );
      await indexer.fullScan(root.path);

      expect(await usesOf('Port Cinder.md'), isEmpty);
      expect(await usesOf('Up.md'), isEmpty);
    });

    test('is written by a save as by a scan', () async {
      write('map.png');
      await indexer.fullScan(root.path);
      await ops.createNote(
        parentPath: '',
        name: 'A',
        content: '---\ncover: map.png\n---\n<img src="map.png">\n',
      );
      await ops.writer.indexed;
      expect(await usesOf('map.png'), ['A.md html', 'A.md prop']);

      await ops.saveNote('A.md', 'no more\n');
      await ops.writer.indexed;
      expect(await usesOf('map.png'), isEmpty);
    });

    test('finds a file that comes after the note that names it', () async {
      write('A.md', '---\ncover: map.png\n---\n<img src="late.png">\n');
      await indexer.fullScan(root.path);
      expect(await usesOf('map.png'), isEmpty);

      write('map.png');
      write('late.png');
      await indexer.applyEvents(root.path, [
        p.join(root.path, 'map.png'),
        p.join(root.path, 'late.png'),
      ]);

      expect(await usesOf('map.png'), ['A.md prop']);
      expect(await usesOf('late.png'), ['A.md html']);
    });

    test('a note made later under that name is no use of it', () async {
      // `map.png.md` answers to the stem `map.png`, as a file of that name.
      write('A.md', '---\ncover: map.png\n---\n');
      await indexer.fullScan(root.path);
      write('map.png.md');
      await indexer.applyEvents(root.path, [p.join(root.path, 'map.png.md')]);

      expect(await usesOf('map.png.md'), isEmpty);
    });
  });

  group('what reads links', () {
    setUp(() async {
      write('map.png');
      write('Text.md', '![[map.png]]\n');
      write('Prop.md', '---\ncover: map.png\n---\n');
      write('Html.md', '<img src="map.png">\n');
      await indexer.fullScan(root.path);
    });

    test('*Links to this note* lists the links and embeds alone', () async {
      final file = (await ops.find('map.png'))!;
      final page = await indexer.dao.referrers.page(file.id, limit: 10);
      expect(page.items.map((r) => r.path), ['Text.md']);
    });

    test('and so do has:link and linksto:', () async {
      final search = SearchRepo(db, root: root.path);
      addTearDown(search.close);
      Future<List<String>> found(String query) async => [
        for (final hit in await search.search(parseQuery(query), id: null))
          hit.path,
      ];
      expect(await found('has:link'), ['Text.md']);
      expect(await found('linksto:map.png'), ['Text.md']);
    });
  });

  group('a rename', () {
    test('is followed by a picture only `cover:` uses', () async {
      write('assets/dune.jpg');
      write('Book.md', '---\ncover: assets/dune.jpg # the first\n---\nText.\n');
      await indexer.fullScan(root.path);

      await rename('assets/dune.jpg', 'arrakis.jpg');

      expect(
        read('Book.md'),
        '---\ncover: assets/arrakis.jpg # the first\n---\nText.\n',
      );
      expect(await usesOf('assets/arrakis.jpg'), ['Book.md prop']);
    });

    test('is followed by a picture only `<img src>` uses', () async {
      write('assets/map.png');
      write('Trip.md', 'See <img src="assets/map.png" width="300"> here.\n');
      await indexer.fullScan(root.path);

      await rename('assets/map.png', 'island map.png');

      expect(
        read('Trip.md'),
        'See <img src="assets/island%20map.png" width="300"> here.\n',
      );
      expect(await usesOf('assets/island map.png'), ['Trip.md html']);
    });

    test("is followed by a book's companion and its text at once", () async {
      write('Books/Dune.epub');
      write(
        'Annotations/Dune - Annotation.md',
        '---\nannotates: "[[Books/Dune.epub]]"\n---\n'
            '> quoted [[Books/Dune.epub#chapter=c1|p. 3]]\n',
      );
      await indexer.fullScan(root.path);

      await rename('Books/Dune.epub', 'Dune (1965).epub');

      expect(
        read('Annotations/Dune - Annotation.md'),
        '---\nannotates: "[[Books/Dune (1965).epub]]"\n---\n'
        '> quoted [[Books/Dune (1965).epub#chapter=c1|p. 3]]\n',
      );
    });

    test('follows the file a use named, not one of the same name', () async {
      write('A/scan.png');
      write('B/scan.png');
      write('A/scan.ocr.md', '---\nocr: "[[scan.png]]"\n---\n');
      write('B/scan.ocr.md', '---\nocr: "[[scan.png]]"\n---\n');
      write('C.md', '---\ncover: B/scan.png\n---\n<img src="A/scan.png">\n');
      await indexer.fullScan(root.path);

      await rename('A/scan.png', 'lease.png');

      expect(read('A/scan.ocr.md'), '---\nocr: "[[lease.png]]"\n---\n');
      expect(read('B/scan.ocr.md'), '---\nocr: "[[scan.png]]"\n---\n');
      expect(
        read('C.md'),
        '---\ncover: B/scan.png\n---\n<img src="A/lease.png">\n',
      );
    });

    test('of a note leaves the properties that name it as they are', () async {
      write('Port Cinder.md');
      const text = '---\nplace: "[[Port Cinder]]"\nup: Port Cinder.md\n---\n';
      write('Scene.md', '$text[[Port Cinder]]\n');
      await indexer.fullScan(root.path);

      await rename('Port Cinder.md', 'Port Ash');

      expect(read('Scene.md'), '$text[[Port Ash]]\n');
    });

    test('leaves them as written when links are never updated', () async {
      await config.update((c) => c.copyWith(linkUpdate: LinkUpdate.never));
      write('map.png');
      write('A.md', '---\ncover: map.png\n---\n');
      await indexer.fullScan(root.path);

      await rename('map.png', 'island.png');

      expect(read('A.md'), '---\ncover: map.png\n---\n');
      expect(await usesOf('island.png'), isEmpty, reason: 'it names nothing');
    });

    test('asks about them as about links', () async {
      await config.update((c) => c.copyWith(linkUpdate: LinkUpdate.ask));
      write('map.png');
      write('A.md', '---\ncover: map.png\n---\n');
      write('B.md', '<img src="map.png">\n');
      await indexer.fullScan(root.path);

      final asked = <int>[];
      await ops.rename(
        'map.png',
        'island.png',
        confirmLinks: (notes) async {
          asked.add(notes);
          return true;
        },
      );
      await ops.linkQuestion;

      expect(asked, [2]);
      expect(read('A.md'), '---\ncover: island.png\n---\n');
      expect(read('B.md'), '<img src="island.png">\n');
    });
  });

  group('a move', () {
    test('of the file is followed, a relative path staying one', () async {
      write('Trips/map.png');
      write('Pictures/other.png');
      write(
        'Trips/A.md',
        '---\ncover: map.png\nback: ./map.png\n---\n<img src="map.png">\n',
      );
      write('B.md', '---\ncover: Trips/map.png\n---\n');
      await indexer.fullScan(root.path);

      await move('Trips/map.png', 'Pictures');

      expect(
        read('Trips/A.md'),
        '---\ncover: ../Pictures/map.png\nback: ../Pictures/map.png\n---\n'
        '<img src="../Pictures/map.png">\n',
      );
      expect(read('B.md'), '---\ncover: Pictures/map.png\n---\n');
      expect(await usesOf('Pictures/map.png'), [
        'B.md prop',
        'Trips/A.md html',
        'Trips/A.md prop',
      ]);
    });

    test('of a folder carries every use of what is in it', () async {
      write('assets/map.png');
      write('assets/dune.jpg');
      write('A.md', '---\ncover: assets/dune.jpg\n---\n');
      write('B.md', '<img src="assets/map.png">\n');
      await indexer.fullScan(root.path);

      await rename('assets', 'media');

      expect(read('A.md'), '---\ncover: media/dune.jpg\n---\n');
      expect(read('B.md'), '<img src="media/map.png">\n');
      expect(await usesOf('media/dune.jpg'), ['A.md prop']);
      expect(await usesOf('media/map.png'), ['B.md html']);
    });

    test('of the note reads its uses from where it is now', () async {
      write('A/map.png');
      write('B/map.png');
      write('A/Trip.md', '---\ncover: map.png\n---\n<img src="map.png">\n');
      await indexer.fullScan(root.path);
      expect(await usesOf('A/map.png'), ['A/Trip.md html', 'A/Trip.md prop']);

      await move('A/Trip.md', 'B');

      expect(await usesOf('A/map.png'), isEmpty);
      expect(await usesOf('B/map.png'), ['B/Trip.md html', 'B/Trip.md prop']);
    });
  });

  // A file has no digest to be told by: moved, its row is another one, and a
  // note that names it by its name alone is right as it is, so it is not read
  // again.
  group('a file named by its name alone', () {
    const all = ['Html.md html', 'Md.md md', 'Prop.md prop', 'Wiki.md wiki'];

    setUp(() async {
      write('Old/map.png', 'the map');
      write('New/other.png');
      write('Html.md', '<img src="map.png">\n');
      write('Md.md', '![](map.png)\n');
      write('Prop.md', '---\ncover: map.png\n---\n');
      write('Wiki.md', '![[map.png]]\n');
      await indexer.fullScan(root.path);
      expect(await usesOf('Old/map.png'), all);
    });

    test('keeps its uses when it moves, and a rename follows them', () async {
      await move('Old/map.png', 'New');
      expect(read('Html.md'), '<img src="map.png">\n');
      expect(await usesOf('New/map.png'), all);

      await rename('New/map.png', 'plan.png');
      expect(read('Html.md'), '<img src="New/plan.png">\n');
      expect(read('Md.md'), '![](New/plan.png)\n');
      expect(read('Prop.md'), '---\ncover: New/plan.png\n---\n');
      expect(read('Wiki.md'), '![[plan.png]]\n');
      expect(await usesOf('New/plan.png'), all);
    });

    test('keeps them when another program moves it', () async {
      final file = File(p.join(root.path, 'Old', 'map.png'))
        ..renameSync(p.join(root.path, 'New', 'map.png'));
      await indexer.applyEvents(root.path, [
        file.path,
        p.join(root.path, 'New', 'map.png'),
      ]);
      expect(await usesOf('New/map.png'), all);

      File(p.join(root.path, 'New', 'map.png'))
          .renameSync(p.join(root.path, 'Old', 'map.png'));
      await indexer.fullScan(root.path);
      expect(await usesOf('Old/map.png'), all);
    });

    test('has them again when it is deleted and put back', () async {
      final path = p.join(root.path, 'Old', 'map.png');
      File(path).deleteSync();
      await indexer.applyEvents(root.path, [path]);
      expect(await db.select(db.noteLinks).get(), isEmpty);

      write('Old/map.png', 'the map');
      await indexer.applyEvents(root.path, [path]);
      expect(await usesOf('Old/map.png'), all);
    });

    test('has them once its namesake is gone', () async {
      write('New/map.png', 'another');
      write('Late.md', '![[map.png]]\n');
      await indexer.fullScan(root.path);
      expect(await usesOf('New/map.png'), isEmpty);
      expect(await usesOf('Old/map.png'), all, reason: 'two could be named');

      final path = p.join(root.path, 'Old', 'map.png');
      File(path).deleteSync();
      await indexer.applyEvents(root.path, [path]);
      expect(await usesOf('New/map.png'), [
        'Html.md html',
        'Late.md wiki',
        ...all.skip(1),
      ]);
    });

    test('is told from another of its name the note names too', () async {
      write('New/map.png', 'another');
      write('Two.md', '---\na: map.png\nb: /New/map.png\n---\n');
      write('map.png', 'at the root');
      await indexer.fullScan(root.path);
      expect(await usesOf('map.png'), ['Two.md prop']);

      final path = p.join(root.path, 'map.png');
      File(path).renameSync(p.join(root.path, 'Old', 'plan.png'));
      File(p.join(root.path, 'Old', 'map.png')).deleteSync();
      write('Last/map.png');
      File(p.join(root.path, 'New', 'map.png')).deleteSync();
      await indexer.fullScan(root.path);
      expect(await usesOf('Last/map.png'), [
        ...all.take(3),
        'Two.md prop',
        'Wiki.md wiki',
      ]);
    });

    test('costs a folder move nothing for the uses it has', () async {
      write('Trips/A.md', '![](map.png)\n');
      write('Trips/map.png');
      await indexer.fullScan(root.path);
      var reads = 0;
      indexer.onProgress = (_) => reads++;
      final from = Directory(p.join(root.path, 'Trips'))
        ..renameSync(p.join(root.path, 'Travel'));
      await indexer.relocateFolder(
        root.path,
        from.path,
        p.join(root.path, 'Travel'),
      );
      expect(reads, 0);
      expect(await usesOf('Travel/map.png'), ['Travel/A.md md']);
    });
  });

  group('a wikilink in a property', () {
    test('is the name its readers take it for', () async {
      write('scan.png');
      write('A/scan.png');
      write('A/Note.md', '---\nannotates: "[[scan.png]]"\n---\n');
      write('A/Path.md', '---\ncover: scan.png\n---\n');
      await indexer.fullScan(root.path);
      expect(await usesOf('scan.png'), ['A/Note.md propWiki']);
      expect(await usesOf('A/scan.png'), ['A/Path.md prop']);
      final companion = await LinkResolver(db).resolveQueries([
        CompanionNotes.queryOf('[[scan.png]]', from: 'A/Note.md'),
      ]);
      expect(
        (companion.values.single as ResolvedNote).note.path,
        'scan.png',
        reason: 'one rule for the index and for the companions',
      );

      await rename('scan.png', 'page.png');
      expect(read('A/Note.md'), '---\nannotates: "[[page.png]]"\n---\n');
      expect(read('A/Path.md'), '---\ncover: scan.png\n---\n');
    });

    test('of two files of the name is the one beside the note', () async {
      write('A/scan.png');
      write('B/scan.png');
      write('C/other.png');
      const text = '---\nocr: "[[scan.png]]"\n---\n![[scan.png]]\n';
      write('A/scan.ocr.md', text);
      write('B/scan.ocr.md', text);
      await indexer.fullScan(root.path);
      expect(await usesOf('A/scan.png'), [
        'A/scan.ocr.md propWiki',
        'A/scan.ocr.md wiki',
      ]);

      await move('A/scan.png', 'C');

      expect(
        read('A/scan.ocr.md'),
        '---\nocr: "[[C/scan.png]]"\n---\n![[C/scan.png]]\n',
        reason: 'the name alone would be the other one',
      );
      expect(read('B/scan.ocr.md'), text);
      expect(await usesOf('C/scan.png'), [
        'A/scan.ocr.md propWiki',
        'A/scan.ocr.md wiki',
      ]);

      await move('B/scan.ocr.md', 'C');
      expect(await usesOf('B/scan.png'), isEmpty);
    });
  });

  test('a note of the name of a file does not hide the file', () async {
    write('assets/map.png');
    write('assets/map.png.md');
    write(
      'A.md',
      '---\ncover: map.png\nocr: "[[map.png]]"\n---\n<img src="map.png">\n\n'
          '![[map.png]] [[map.png.md]]\n',
    );
    await indexer.fullScan(root.path);
    const all = ['A.md html', 'A.md prop', 'A.md propWiki', 'A.md wiki'];
    expect(await usesOf('assets/map.png'), all);
    expect(await usesOf('assets/map.png.md'), ['A.md wiki']);

    await rename('assets/map.png', 'plan.png');

    expect(
      read('A.md'),
      '---\ncover: assets/plan.png\nocr: "[[plan.png]]"\n---\n'
      '<img src="assets/plan.png">\n\n![[plan.png]] [[map.png.md]]\n',
    );
    expect(await usesOf('assets/plan.png'), all);
  });

  test('dates and numbers of a property wait for no file', () async {
    write('A.md', '---\ndate: 23.12.2026\nversion: 1.2.3\nsize: 1.5\n---\n');
    await indexer.fullScan(root.path);
    expect(await db.select(db.danglingLinks).get(), isEmpty);
  });

  test('the files of a library are read without its notes', () async {
    Future<String> plan(String sql) async => [
      for (final row in await db.customSelect('EXPLAIN QUERY PLAN $sql').get())
        row.read<String>('detail'),
    ].join('\n');

    const where = IndexDatabase.filesWhere;
    final page = await plan(
      'SELECT path, size FROM notes WHERE $where '
      'ORDER BY size DESC, name_key LIMIT 100',
    );
    expect(page, contains('notes_files'));
    expect(page, isNot(contains('TEMP B-TREE')));

    final total = await plan(
      'SELECT count(*), sum(size) FROM notes WHERE $where',
    );
    expect(total, contains('COVERING INDEX notes_files'));
  });

  test('an index file from before the whiteboards left the files gets the '
      'index of now, once', () async {
    write('Board.canvas', '{}');
    write('map.png');
    await indexer.fullScan(root.path);
    Future<String> sql() async =>
        (await db
                .customSelect(
                  "SELECT sql FROM sqlite_master WHERE name = 'notes_files'",
                )
                .getSingle())
            .read<String>('sql');
    final wanted = await sql();
    await db.customStatement('DROP INDEX notes_files');
    await db.customStatement(
      'CREATE INDEX notes_files ON notes '
      '(is_dir, size DESC, name_key, name) '
      "WHERE is_dir = 0 AND lower(substr(name, -3)) <> '.md'",
    );
    await db.ensureFilesIndex();
    expect(await sql(), wanted);
    expect(wanted, contains(IndexDatabase.filesWhere));

    final page = await db
        .customSelect(
          'EXPLAIN QUERY PLAN SELECT count(*), sum(size) FROM notes '
          'WHERE ${IndexDatabase.filesWhere}',
        )
        .getSingle();
    expect(page.read<String>('detail'), contains('COVERING INDEX notes_files'));
    final files = await db
        .customSelect(
          'SELECT path FROM notes WHERE ${IndexDatabase.filesWhere}',
        )
        .get();
    expect([for (final row in files) row.read<String>('path')], ['map.png']);

    // Asked again it writes nothing: the schema keeps its version.
    Future<int> version() async =>
        (await db.customSelect('PRAGMA schema_version').getSingle()).read<int>(
          'schema_version',
        );
    final before = await version();
    await db.ensureFilesIndex();
    expect(await version(), before);
  });
}
