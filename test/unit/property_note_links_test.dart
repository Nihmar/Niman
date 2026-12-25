// #1588: a note linked to from a property. `place: "[[Port Cinder]]"` is an
// edge of the index as a link in the text is, whichever way it is written:
// a rename or a move rewrites it in its own form, *Links to this note* and the
// search count it, and a dead one waits for the note it names. The words of a
// note are a column beside them, by the editor's own count.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/editor/word_count_index.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/links/link_spot_slices.dart';
import 'package:niman/src/links/mention_reader.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/note_dead_links.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late Indexer indexer;
  late NoteOps ops;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('niman_prop_links_');
    dbDir = await Directory.systemTemp.createTemp('niman_prop_links_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    addTearDown(db.close);
    indexer = Indexer(db);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: indexer,
      config: LibraryConfigRepo(root.path),
    );
  });

  tearDown(() async {
    await ops.writer.indexed;
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  File file(String rel) => File(p.join(root.path, p.joinAll(rel.split('/'))));

  void write(String rel, [String text = 'x']) {
    file(rel).parent.createSync(recursive: true);
    file(rel).writeAsStringSync(text);
  }

  String read(String rel) => file(rel).readAsStringSync();

  /// Who links to the note at [path], and what the row says.
  Future<Map<String, String>> linksTo(String path) async {
    final reader = MentionReader(
      db,
      LinkResolver(db),
      readSpots: (path, from) async =>
          linkSpotSliceOfFile(file(path).path, from),
    );
    return {
      for (final r in (await reader.referrersOf(path)).items)
        r.path: (await reader.mentionIn(r.path, path)).context,
    };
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
    test('has an edge for each way to write one, named by its field', () async {
      write('World/Port Cinder.md');
      write('Quoted.md', '---\nplace: "[[Port Cinder]]"\n---\n');
      write('Single.md', "---\nplace: '[[Port Cinder|the port]]'\n---\n");
      write('Bare.md', '---\nplace: [[Port Cinder]]\n---\n');
      write(
        'List.md',
        '---\nPlaces:\n  - "[[Nowhere]]"\n  - [[Port Cinder]]\n---\n',
      );
      write('Flow.md', '---\nplaces: ["[[Port Cinder]]", x]\n---\n');
      write('Nested.md', '---\nwhere:\n  now: "[[World/Port Cinder]]"\n---\n');
      write('Md.md', '---\nplace: "[port](World/Port%20Cinder.md)"\n---\n');
      write(
        'Text.md',
        '---\nplace: Port Cinder\nup: World/Port Cinder.md\n---\n',
      );
      write('Name.md', '---\ntitle: "[[Port Cinder]]"\n---\n');
      await indexer.fullScan(root.path);

      expect(await linksTo('World/Port Cinder.md'), {
        'Bare.md': 'place: [[Port Cinder]]',
        'Flow.md': 'places: [[Port Cinder]]',
        'List.md': 'Places: [[Port Cinder]]',
        'Md.md': 'place: [port](World/Port%20Cinder.md)',
        'Nested.md': 'where.now: [[World/Port Cinder]]',
        'Quoted.md': 'place: [[Port Cinder]]',
        'Single.md': 'place: [[Port Cinder|the port]]',
      });
    });

    test('the search counts it as a link', () async {
      write('Ilde.md');
      write('Scene.md', '---\npov: "[[Ilde]]"\n---\n');
      await indexer.fullScan(root.path);
      final search = SearchRepo(db, root: root.path);
      addTearDown(search.close);
      for (final query in ['has:link', 'linksto:Ilde']) {
        final hits = await search.search(parseQuery(query), id: null);
        expect([for (final hit in hits) hit.path], ['Scene.md'], reason: query);
      }
    });

    test('a dead one is a dead link until its note is made', () async {
      write('Scene.md', '---\npov: "[[Ilde]]"\nday: "[[2026.12.23]]"\n---\n');
      await indexer.fullScan(root.path);
      final waiting = await db.select(db.danglingLinks).get();
      expect(waiting.map((d) => d.target).toSet(), {'Ilde', '2026.12.23'});

      write('Ilde.md');
      write('2026.12.23.md');
      await indexer.applyEvents(root.path, [
        file('Ilde.md').path,
        file('2026.12.23.md').path,
      ]);
      expect(await linksTo('Ilde.md'), {'Scene.md': 'pov: [[Ilde]]'});
      expect(await linksTo('2026.12.23.md'), {
        'Scene.md': 'day: [[2026.12.23]]',
      });
    });

    test('a slice further down that starts with `---` has no fields', () {
      write('Long.md', '${'word ' * 20}\n\n---\npov: "[[Ilde]]"\n---\n');
      final path = file('Long.md').path;
      final first = linkSpotSliceOfFile(path, spotCursorStart, sliceBytes: 110);
      expect(first.next, isNotNull);
      final rest = linkSpotSliceOfFile(path, first.next!);
      expect([
        for (final s in rest.spots) s.context,
      ], isNot(contains('pov: [[Ilde]]')));
    });
  });

  group('a rename', () {
    test('rewrites it in the form it has, and nothing else', () async {
      write('World/Port Cinder.md');
      write(
        'Scene.md',
        '---\n'
            '# where it is set\n'
            'place: "[[Port Cinder]]"   # the port\n'
            "seen: '[[World/Port Cinder#Docks|docks]]'\n"
            'bare: [[Port Cinder]]\n'
            'all:\n'
            '  - [[Port Cinder]]\n'
            '  - "[[Other]]"\n'
            'md: "[port](World/Port%20Cinder.md#docks)"\n'
            'plain: Port Cinder\n'
            '---\n'
            'Text.\n',
      );
      await indexer.fullScan(root.path);

      await rename('World/Port Cinder.md', "Port d'Ash");

      expect(
        read('Scene.md'),
        '---\n'
        '# where it is set\n'
        'place: "[[Port d\'Ash]]"   # the port\n'
        "seen: '[[World/Port d''Ash#Docks|docks]]'\n"
        "bare: [[Port d'Ash]]\n"
        'all:\n'
        "  - [[Port d'Ash]]\n"
        '  - "[[Other]]"\n'
        'md: "[port](World/Port%20d\'Ash.md#docks)"\n'
        'plain: Port Cinder\n'
        '---\n'
        'Text.\n',
      );
      expect((await linksTo("World/Port d'Ash.md")).keys, ['Scene.md']);
    });

    test('gives quotes to one that needs them now', () async {
      write('Ilde.md');
      write('Scene.md', '---\npov: [[Ilde]]\n---\n');
      await indexer.fullScan(root.path);
      await rename('Ilde.md', 'Ilde, the keeper');
      expect(read('Scene.md'), '---\npov: "[[Ilde, the keeper]]"\n---\n');
    });

    test('follows the note it named, not one of the same name', () async {
      write('A/Ilde.md');
      write('B/Ilde.md');
      write('Scene.md', '---\na: "[[A/Ilde]]"\nb: "[[B/Ilde]]"\n---\n');
      await indexer.fullScan(root.path);
      await rename('A/Ilde.md', 'Marn');
      expect(read('Scene.md'), '---\na: "[[A/Marn]]"\nb: "[[B/Ilde]]"\n---\n');
    });

    test('of a heading is followed by the field that names it', () async {
      const before = '# Ports\n\n## Cinder\n';
      const after = '# Ports\n\n## Ash\n';
      write('Ports.md', before);
      write(
        'Scene.md',
        '---\n'
            "place: '[[Ports#Cinder|the port]]'\n"
            'bare: [[Ports#Cinder]]\n'
            'md: "[c](Ports.md#cinder)"\n'
            'other: "[[Other#Cinder]]"\n'
            '---\n'
            'See [[Ports#Cinder]].\n',
      );
      await indexer.fullScan(root.path);
      await ops.saveNote('Ports.md', after);
      final plan = await ops.planHeadingLinks(
        'Ports.md',
        outlineOfText(before),
        outlineOfText(after),
      );
      await plan!.apply();
      await ops.writer.indexed;
      expect(
        read('Scene.md'),
        '---\n'
        "place: '[[Ports#Ash|the port]]'\n"
        'bare: [[Ports#Ash]]\n'
        'md: "[c](Ports.md#ash)"\n'
        'other: "[[Other#Cinder]]"\n'
        '---\n'
        'See [[Ports#Ash]].\n',
      );
    });
  });

  test('a move of the note, and of its folder, is followed', () async {
    write('World/Port.md');
    write(
      'Notes/Scene.md',
      '---\na: "[[World/Port]]"\nb: "[p](../World/Port.md)"\n---\n',
    );
    await indexer.fullScan(root.path);

    await move('World/Port.md', 'Notes');
    expect(
      read('Notes/Scene.md'),
      '---\na: "[[Notes/Port]]"\nb: "[p](Port.md)"\n---\n',
    );

    await rename('Notes', 'Book');
    expect(
      read('Book/Scene.md'),
      '---\na: "[[Book/Port]]"\nb: "[p](Port.md)"\n---\n',
    );
    expect((await linksTo('Book/Port.md')).keys, ['Book/Scene.md']);
  });

  test('the open note asks about the links of its properties too', () async {
    final links = await openNoteLinks(
      buffer: SourceBuffer.fromText(
        '---\npov: "[[Ilde]]"\ncover: a.jpg\n---\n[[Text]]\n',
      ),
      kept: () => null,
    );
    expect(
      [for (final link in links!) link.toString().isNotEmpty],
      [true, true],
    );
  });

  test('a note has its boxes still to tick (#1529)', () async {
    write(
      'List.md',
      '---\nx: "- [ ] no"\n---\n- [ ] one\n- [x] done\n  1. [ ] two\n\n'
          '> - [ ] three\n\n```\n- [ ] in code\n```\n\nand - [ ] not one\n',
    );
    write('map.png');
    await indexer.fullScan(root.path);
    expect((await ops.find('List.md'))!.openTasks, 3);
    expect((await ops.find('map.png'))!.openTasks, isNull);

    await ops.saveNote('List.md', '- [x] one\n');
    await ops.writer.indexed;
    expect((await ops.find('List.md'))!.openTasks, 0);
  });

  test('a note has its words, as the editor counts them', () async {
    const text =
        '---\ngoal: 100\nnote: not counted\n---\n'
        '## The dead lamp\n\n- [ ] one two\n\n| a | b |\n|---|---|\n\n---\n';
    write('Scene.md', text);
    write('map.png');
    await indexer.fullScan(root.path);

    final count = WordCount.of(SourceBuffer.fromText(text)).words;
    expect(count, 7);
    expect((await ops.find('Scene.md'))!.words, count);
    expect((await ops.find('map.png'))!.words, isNull);

    await ops.saveNote('Scene.md', 'three short words\n');
    await ops.writer.indexed;
    expect((await ops.find('Scene.md'))!.words, 3);
  });
}
