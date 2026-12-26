// #1612: whiteboards are read into the link index, follow a rename or a
// move through their byte-preserving edits, and say what they mention.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkUpdate;
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_content_store.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/index_work.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/db/whiteboard_index_table.dart' show whiteboardRead;
import 'package:niman/src/db/whiteboard_link_index.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/links/heading_rename.dart';
import 'package:niman/src/links/mention_reader.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_links.dart';
import 'package:niman/src/whiteboard/whiteboard_mentions.dart';
import 'package:niman/src/whiteboard/whiteboard_targets.dart';
import 'package:path/path.dart' as p;

const _board = '''
{
  "nodes": [
    {"id":"g","type":"group","label":"Cast","x":0,"y":0,"width":600,"height":400,"background":"assets/bg.png"},
    {"id":"f","type":"file","file":"Notes/Other.md","subpath":"#Old heading","x":40,"y":40,"width":200,"height":120,"another-app":"kept"},
    {"id":"missing","type":"file","file":"Notes/Gone.md","x":300,"y":40,"width":200,"height":120},
    {"id":"t","type":"text","text":"See [[Other]] and [link](Notes/Other.md).","x":40,"y":200,"width":300,"height":100}
  ],
  "edges": []
}
''';

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late Indexer indexer;
  late LibraryConfigRepo config;
  late NoteOps ops;

  setUp(() async {
    root = await Directory.current.createTemp('niman_wb_links_');
    dbDir = await Directory.current.createTemp('niman_wb_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    addTearDown(db.close);
    indexer = Indexer(db);
    config = LibraryConfigRepo(root.path);
    ops = NoteOps(root: root.path, db: db, indexer: indexer, config: config);
    await config.update((c) => c.copyWith(linkUpdate: LinkUpdate.automatic));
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

  Future<List<String>> linksTo(String target) async {
    final rows = await db
        .customSelect(
          'SELECT f.path AS note, l.kind AS kind FROM note_links l '
          'JOIN notes f ON f.id = l.from_note '
          'JOIN notes t ON t.id = l.to_note WHERE t.path = ? '
          'ORDER BY f.path, l.kind',
          variables: [Variable<String>(target)],
        )
        .get();
    return [
      for (final row in rows)
        '${row.read<String>('note')} ${row.read<String>('kind')}',
    ];
  }

  Future<void> setUpBoard() async {
    write('Notes/Other.md', '# Other\n\n## Old heading\n\nBody\n');
    write('assets/bg.png');
    write('Board.canvas', _board);
    write('Notes/Other.canvas', '''
{
  "nodes": [
    {"id":"f","type":"file","file":"Notes/Other.md","x":0,"y":0,"width":10,"height":10}
  ],
  "edges": []
}
''');
    await indexer.fullScan(root.path);
  }

  test('indexes the file cards, group backgrounds and text links', () async {
    await setUpBoard();
    expect(await linksTo('Notes/Other.md'), [
      'Board.canvas canvasFile',
      'Board.canvas canvasMd',
      'Board.canvas canvasWiki',
      'Notes/Other.canvas canvasFile',
    ]);
    expect(await linksTo('assets/bg.png'), ['Board.canvas canvasBackground']);
    final waiting = await db
        .customSelect(
          'SELECT target, kind FROM dangling_links '
          'JOIN notes n ON n.id = dangling_links.note_id '
          "WHERE n.path = 'Board.canvas'",
        )
        .get();
    expect(
      waiting.map(
        (r) => '${r.read<String>('target')} ${r.read<String>('kind')}',
      ),
      contains('Notes/Gone.md canvasFile'),
    );
    // A whiteboard is not one of the attachment files of the files index.
    final files = await db
        .customSelect(
          'SELECT path FROM notes WHERE ${IndexDatabase.filesWhere} '
          "AND path LIKE '%.canvas'",
        )
        .get();
    expect(files, isEmpty);
  });

  test('a rename rewrites only the cards that pointed at it', () async {
    await setUpBoard();
    await ops.rename('Notes/Other.md', 'Renamed');
    await ops.linkQuestion;
    await ops.writer.indexed;
    final text = read('Board.canvas');
    final doc = WhiteboardDocument.parse(text);
    expect(doc.node('f')!.file, 'Notes/Renamed.md');
    expect(doc.node('f')!.subpath, '#Old heading');
    expect(doc.node('f')!.extra, {'another-app': 'kept'});
    expect(doc.node('missing')!.file, 'Notes/Gone.md');
    expect(doc.node('t')!.text, contains('Renamed'));
    expect(doc.node('t')!.text, contains('Notes/Renamed.md'));
    expect(doc.node('g')!.background, 'assets/bg.png');
    // Only the changed fields differ from the file as it was.
    expect(text, contains('"another-app":"kept"'));
    // The Links to this note edges followed it.
    expect(await linksTo('Notes/Renamed.md'), [
      'Board.canvas canvasFile',
      'Board.canvas canvasMd',
      'Board.canvas canvasWiki',
      'Notes/Other.canvas canvasFile',
    ]);
  });

  test('moving a folder follows the cards inside it', () async {
    await setUpBoard();
    await ops.rename('Notes', 'Archive');
    await ops.linkQuestion;
    await ops.writer.indexed;
    final doc = WhiteboardDocument.parse(read('Board.canvas'));
    expect(doc.node('f')!.file, 'Archive/Other.md');
    expect(doc.node('t')!.text, contains('Archive/Other.md'));
  });

  test('a renamed heading rewrites the card subpath and text link', () async {
    await setUpBoard();
    final before = File(p.join(root.path, 'Notes', 'Other.md'))
        .readAsStringSync();
    final after = before.replaceFirst('## Old heading', '## New heading');
    final plan = await ops.planHeadingLinks(
      'Notes/Other.md',
      outlineOfText(before),
      outlineOfText(after),
    );
    expect(plan, isNotNull);
    await File(p.join(root.path, 'Notes', 'Other.md')).writeAsString(after);
    await plan!.apply();
    await ops.writer.indexed;
    final doc = WhiteboardDocument.parse(read('Board.canvas'));
    expect(doc.node('f')!.subpath, '#New heading');
  });

  test('Links to this note reads the whiteboard group and text', () async {
    await setUpBoard();
    final reader = MentionReader(
      db,
      LinkResolver(db),
      readWhiteboard: (path) async => whiteboardSpotsOf(read(path)),
    );
    final mention = await reader.mentionIn('Board.canvas', 'Notes/Other.md');
    expect(mention.context, contains('Cast'));
    expect(mention.context, isNotEmpty);

    // The text card alone names it too: a board whose first mention is text.
    final onlyText = p.join(root.path, 'Text.canvas');
    File(onlyText).writeAsStringSync('''
{"nodes":[
 {"id":"t","type":"text","text":"What if [[Other]] put it out?","x":0,"y":0,"width":200,"height":80}
],"edges":[]}
''');
    await indexer.fullScan(root.path);
    final textMention = await reader.mentionIn('Text.canvas', 'Notes/Other.md');
    expect(textMention.context, contains('What if'));
  });

  test('saving a whiteboard reads its changed links again', () async {
    await setUpBoard();
    final next = setNodeFields(_board, 't', {'text': 'Nothing links here.'});
    await ops.saveNote('Board.canvas', next, editSession: 1);
    await ops.writer.indexed;
    expect(await linksTo('Notes/Other.md'), [
      'Board.canvas canvasFile',
      'Notes/Other.canvas canvasFile',
    ]);
  });

  test('a card finds a file with a # or a % in its name', () async {
    write('Notes/C# tips 100%.md', '# Tips\n');
    write('Sharp.canvas', '''
{"nodes":[
 {"id":"f","type":"file","file":"Notes/C# tips 100%.md","x":0,"y":0,"width":10,"height":10}
],"edges":[]}
''');
    await indexer.fullScan(root.path);
    expect(await linksTo('Notes/C# tips 100%.md'), ['Sharp.canvas canvasFile']);
    expect(
      await resolveCanvasFiles([
        'Notes/C# tips 100%.md',
        'Notes/Gone.md',
        '',
      ], LinkResolver(db)),
      {'Notes/C# tips 100%.md': 'Notes/C# tips 100%.md'},
    );
    await ops.rename('Notes/C# tips 100%.md', 'C# tricks');
    await ops.linkQuestion;
    await ops.writer.indexed;
    final doc = WhiteboardDocument.parse(read('Sharp.canvas'));
    expect(doc.node('f')!.file, 'Notes/C# tricks.md');
  });

  group('where the path of a card is looked up', () {
    /// A whiteboard whose cards name [files], in order: `c0`, `c1`…
    String cards(List<String> files) => jsonEncode({
      'nodes': [
        for (final (i, file) in files.indexed)
          {
            'id': 'c$i',
            'type': 'file',
            'file': file,
            'x': i * 100,
            'y': 0,
            'width': 90,
            'height': 60,
          },
      ],
      'edges': <Object>[],
    });

    /// Who the file at [target] is named by, whatever the kind.
    Future<List<String>> namedBy(String target) async => [
      for (final link in await linksTo(target)) link.split(' ').first,
    ];

    String? cardFile(String board, String id) =>
        WhiteboardDocument.parse(read(board)).node(id)!.file;

    test('is the root of the library, before anything beside it', () async {
      write('notes/a.md', '# A\n');
      write('boards/notes/a.md', '# Another\n');
      write('boards/w.canvas', cards(['notes/a.md']));
      await indexer.fullScan(root.path);
      expect(await namedBy('notes/a.md'), ['boards/w.canvas']);
      expect(await namedBy('boards/notes/a.md'), isEmpty);
    });

    test('else the file nearest to the whiteboard that ends with it: a '
        'library that is a folder above the vault', () async {
      write('Old/notes/a.md', '# Old\n');
      write('Vault/notes/a.md', '# A\n');
      write('Vault/boards/w.canvas', cards(['notes/a.md', 'a.md']));
      await indexer.fullScan(root.path);
      expect(await namedBy('Vault/notes/a.md'), ['Vault/boards/w.canvas']);
      expect(await namedBy('Old/notes/a.md'), isEmpty);
      expect(
        await resolveCanvasFiles(
          ['notes/a.md'],
          LinkResolver(db),
          whiteboardPath: 'Old/w.canvas',
        ),
        {'notes/a.md': 'Old/notes/a.md'},
      );
    });

    test('else without the folders the library sits in: a library that is '
        'a folder inside the vault', () async {
      final sub = p.join(root.path, 'Vault', 'Sub');
      final inner = NoteOps(
        root: sub,
        db: db,
        indexer: indexer,
        config: LibraryConfigRepo(sub),
      );
      write('Vault/Sub/notes/a.md', '# A\n');
      write('Vault/Sub/notes/b.md', '# B\n');
      write('Vault/Sub/pictures/bg.png');
      write(
        'Vault/Sub/w.canvas',
        jsonEncode({
          'nodes': [
            for (final (id, file) in [
              ('one', 'Sub/notes/a.md'),
              ('two', 'Vault/Sub/notes/a.md'),
              ('blind', 'Elsewhere/notes/b.md'),
              ('outside', 'Vault/notes/b.md'),
            ])
              {
                'id': id,
                'type': 'file',
                'file': file,
                'x': 0,
                'y': 0,
                'width': 1,
                'height': 1,
              },
            {
              'id': 'g',
              'type': 'group',
              'background': 'Sub/pictures/bg.png',
              'x': 0,
              'y': 0,
              'width': 1,
              'height': 1,
            },
          ],
          'edges': <Object>[],
        }),
      );
      await indexer.fullScan(sub);
      expect(await namedBy('notes/a.md'), ['w.canvas']);
      expect(await linksTo('pictures/bg.png'), ['w.canvas canvasBackground']);
      // Never a blind strip: the first folder has to be the library's own.
      expect(await namedBy('notes/b.md'), isEmpty);

      // Trashed and restored, the card finds it again.
      await inner.delete('notes/a.md');
      final item = (await inner.trashItems()).single;
      await inner.restoreTrash(item.name);
      await inner.writer.indexed;
      expect(await namedBy('notes/a.md'), ['w.canvas']);

      // A rename writes the path from the root of the library.
      await inner.rename('notes/a.md', 'c');
      await inner.linkQuestion;
      await inner.writer.indexed;
      final doc = WhiteboardDocument.parse(read('Vault/Sub/w.canvas'));
      expect(doc.node('one')!.file, 'notes/c.md');
      expect(doc.node('two')!.file, 'notes/c.md');
      expect(doc.node('blind')!.file, 'Elsewhere/notes/b.md');
    });

    test('is a path: an alias is no answer', () async {
      write('notes/b.md', '---\naliases: [a]\n---\n# B\n');
      write('w.canvas', cards(['a.md']));
      await indexer.fullScan(root.path);
      expect(await namedBy('notes/b.md'), isEmpty);
    });

    test('a waiting card is never looked for beside its whiteboard', () async {
      write('boards/w.canvas', cards(['notes/a.md']));
      await indexer.fullScan(root.path);
      write('notes/a.md', '# A\n');
      write('boards/notes/a.md', '# Another\n');
      await indexer.applyEvents(root.path, [
        p.join(root.path, 'boards', 'notes'),
        p.join(root.path, 'notes'),
      ]);
      expect(await namedBy('notes/a.md'), ['boards/w.canvas']);
      expect(await namedBy('boards/notes/a.md'), isEmpty);
    });

    test('a file made at the very path takes the card from one that only '
        'ends with it', () async {
      write('Vault/notes/a.md', '# A\n');
      write('Vault/w.canvas', cards(['notes/a.md']));
      await indexer.fullScan(root.path);
      expect(await namedBy('Vault/notes/a.md'), ['Vault/w.canvas']);
      write('notes/a.md', '# The one\n');
      await indexer.applyEvents(root.path, [p.join(root.path, 'notes')]);
      expect(await namedBy('notes/a.md'), ['Vault/w.canvas']);
      expect(await namedBy('Vault/notes/a.md'), isEmpty);
      // And gives it back when it goes.
      await ops.delete('notes/a.md');
      await ops.writer.indexed;
      expect(await namedBy('Vault/notes/a.md'), ['Vault/w.canvas']);
    });

    test('a note restored from the trash finds its cards and the links in '
        'the texts again', () async {
      await setUpBoard();
      final before = await linksTo('Notes/Other.md');
      await ops.delete('Notes/Other.md');
      await ops.writer.indexed;
      final item = (await ops.trashItems()).single;
      await ops.restoreTrash(item.name);
      await ops.writer.indexed;
      expect(await linksTo('Notes/Other.md'), before);
    });

    test('a whole folder restored from the trash finds its cards', () async {
      await setUpBoard();
      await ops.delete('Notes');
      final item = (await ops.trashItems()).single;
      await ops.restoreTrash(item.name);
      await ops.writer.indexed;
      expect(
        await namedBy('Notes/Other.md'),
        containsAll(['Board.canvas', 'Notes/Other.canvas']),
      );
    });

    test(
      'a move leaves alone a card that named another file, or none',
      () async {
        write('a/x.md', '# One\n');
        write('Vault/a/x.md', '# Two\n');
        write('Vault/b/y.md', '# Y\n');
        write('Vault/w.canvas', cards(['a/x.md', 'x.md', 'Gone/b/y.md']));
        await indexer.fullScan(root.path);
        // `a/x.md` is the one at the root; `x.md` is the nearest.
        expect(await namedBy('a/x.md'), ['Vault/w.canvas']);
        expect(await namedBy('Vault/a/x.md'), ['Vault/w.canvas']);
        await ops.move('Vault/a/x.md', 'Vault/b');
        await ops.linkQuestion;
        await ops.writer.indexed;
        expect(cardFile('Vault/w.canvas', 'c0'), 'a/x.md');
        expect(cardFile('Vault/w.canvas', 'c1'), 'Vault/b/x.md');
        await ops.rename('Vault/b/y.md', 'z');
        await ops.linkQuestion;
        await ops.writer.indexed;
        expect(cardFile('Vault/w.canvas', 'c2'), 'Gone/b/y.md');
      },
    );
  });

  group('the queue of the whiteboards to read', () {
    Future<List<String>> waiting() async => [
      for (final row
          in await db
              .customSelect(
                'SELECT n.path AS path FROM whiteboard_index w '
                'JOIN notes n ON n.id = w.id '
                'WHERE w.state <> $whiteboardRead ORDER BY n.path',
              )
              .get())
        row.read<String>('path'),
    ];

    /// A whiteboard with one card, of [file].
    String card(String file) =>
        '{"nodes":[{"id":"f","type":"file","file":"$file",'
        '"x":0,"y":0,"width":10,"height":10}],"edges":[]}';

    test('keeps one that could not be read, and its links', () async {
      await setUpBoard();
      final before = await linksTo('Notes/Other.md');
      await db.customStatement('UPDATE whiteboard_index SET state = 0');
      // A folder where the file was: it cannot be read, as one that another
      // program holds.
      final file = File(p.join(root.path, 'Board.canvas'))..deleteSync();
      final folder = Directory(file.path)..createSync();
      await indexer.refreshWhiteboards(root.path);
      expect(await waiting(), ['Board.canvas']);
      expect(await linksTo('Notes/Other.md'), before);
      folder.deleteSync();
      write('Board.canvas', card('Notes/Other.md'));
      await indexer.refreshWhiteboards(root.path);
      expect(await waiting(), isEmpty);
      expect(await linksTo('Notes/Other.md'), [
        'Board.canvas canvasFile',
        'Notes/Other.canvas canvasFile',
      ]);
    });

    test('is done with a file that is no JSON Canvas', () async {
      write('Bad.canvas', '{"nodes": [');
      File(p.join(root.path, 'Bytes.canvas')).writeAsBytesSync([0xFF, 0x00]);
      await indexer.fullScan(root.path);
      expect(await waiting(), isEmpty);
    });

    test('is made on an index file from before it', () async {
      await setUpBoard();
      for (final trigger in ['add', 'drop', 'change']) {
        await db.customStatement('DROP TRIGGER whiteboard_index_$trigger');
      }
      await db.customStatement('DROP TABLE whiteboard_index');
      await db.customStatement("DELETE FROM note_links WHERE kind <> 'wiki'");
      // A write before the library has made the queue is no failure.
      final fresh = Indexer(db);
      write('New.md', '# New\n');
      await fresh.applyEvents(root.path, [p.join(root.path, 'New.md')]);
      await fresh.refreshWhiteboards(root.path);
      expect(await waiting(), isEmpty);
      expect(await linksTo('Notes/Other.md'), hasLength(4));
      write('Later.canvas', card('New.md'));
      await fresh.applyEvents(root.path, [p.join(root.path, 'Later.canvas')]);
      expect(await linksTo('New.md'), ['Later.canvas canvasFile']);
    });

    test('follows a whiteboard renamed, trashed and restored, and one that '
        'becomes a text', () async {
      await setUpBoard();
      await ops.rename('Board.canvas', 'Plan');
      await ops.writer.indexed;
      expect(
        await linksTo('Notes/Other.md'),
        contains('Plan.canvas canvasFile'),
      );
      expect(
        await linksTo('Notes/Other.md'),
        isNot(contains(startsWith('Board'))),
      );
      await ops.delete('Plan.canvas');
      expect(await linksTo('Notes/Other.md'), [
        'Notes/Other.canvas canvasFile',
      ]);
      await ops.restoreTrash((await ops.trashItems()).single.name);
      expect(
        await linksTo('Notes/Other.md'),
        contains('Plan.canvas canvasFile'),
      );
      File(p.join(root.path, 'Plan.canvas'))
          .renameSync(p.join(root.path, 'Plan.txt'));
      await indexer.applyEvents(root.path, [
        p.join(root.path, 'Plan.canvas'),
        p.join(root.path, 'Plan.txt'),
      ]);
      expect(await linksTo('Notes/Other.md'), [
        'Notes/Other.canvas canvasFile',
      ]);
      final rows = await db
          .customSelect('SELECT count(*) AS c FROM whiteboard_index')
          .getSingle();
      expect(rows.read<int>('c'), 1);
    });

    test(
      'a folder that moves keeps its whiteboards with their words',
      () async {
        write('a.md', '# A\n');
        write('In/w.canvas', card('a.md'));
        write('In/Deep/v.canvas', card('Gone.md'));
        await indexer.fullScan(root.path);
        await ops.rename('In', 'Out');
        await ops.writer.indexed;
        expect(await linksTo('a.md'), ['Out/w.canvas canvasFile']);
        expect(await waiting(), isEmpty);
        final fts = await db
            .customSelect(
              'SELECT n.path AS path FROM notes_fts f '
              'JOIN notes n ON n.id = f.rowid ORDER BY n.path',
            )
            .get();
        expect(
          [for (final row in fts) row.read<String>('path')],
          ['Out/Deep/v.canvas', 'Out/w.canvas', 'a.md'],
        );
      },
    );

    test('a folder that takes the name a card waits for answers it', () async {
      write('Old/a.md', '# A\n');
      write('w.canvas', card('New/a.md'));
      await indexer.fullScan(root.path);
      expect(await linksTo('New/a.md'), isEmpty);
      await ops.rename('Old', 'New');
      await ops.writer.indexed;
      expect(await linksTo('New/a.md'), ['w.canvas canvasFile']);
    });

    test('a note that moves where a card waits for it answers it', () async {
      write('b/other.md', '# O\n');
      write('x.md', '# X\n');
      write('w.canvas', card('b/x.md'));
      await indexer.fullScan(root.path);
      await ops.move('x.md', 'b');
      await ops.writer.indexed;
      expect(await linksTo('b/x.md'), ['w.canvas canvasFile']);
    });

    test('what names a whiteboard finds it again when it comes back', () async {
      write('Note.md', '![[Board.canvas]]\n');
      await setUpBoard();
      expect(await linksTo('Board.canvas'), ['Note.md wiki']);
      await ops.delete('Board.canvas');
      await ops.restoreTrash((await ops.trashItems()).single.name);
      expect(await linksTo('Board.canvas'), ['Note.md wiki']);
    });

    test('tells of the links it wrote', () async {
      write('a.md', '# A\n');
      write('w.canvas', card('a.md'));
      await indexer.fullScan(root.path);
      var told = 0;
      indexer.onChanged = (_) => told++;
      write('w.canvas', '{"nodes":[],"edges":[]}');
      await indexer.rescanFiles(root.path, [p.join(root.path, 'w.canvas')]);
      expect(told, greaterThan(0));
      expect(await linksTo('a.md'), isEmpty);
    });

    test('a save waits for its own whiteboard and no other', () async {
      write('a.md', '# A\n');
      for (var i = 0; i < 40; i++) {
        write('w$i.canvas', card('a.md'));
      }
      await indexer.fullScan(root.path);
      await db.customStatement('UPDATE whiteboard_index SET state = 0');
      await indexer.rescanFiles(root.path, [p.join(root.path, 'w3.canvas')]);
      expect(await waiting(), hasLength(39));
      await indexer.rescanFiles(root.path, [p.join(root.path, 'a.md')]);
      expect(await waiting(), hasLength(39));
      await indexer.refreshWhiteboards(root.path);
      expect(await waiting(), isEmpty);
    });

    test(
      'one that changes while it is read is not written, and waits',
      () async {
        write('a.md', '# A\n');
        write('b.md', '# B\n');
        write('w.canvas', card('a.md'));
        await indexer.fullScan(root.path);
        await db.customStatement('UPDATE whiteboard_index SET state = 0');
        final dao = NoteDao(db);
        final reader = WhiteboardLinkIndex(
          IndexContentStore(db, dao),
          dao,
          IndexWork(),
          read: (root, paths, [library = const {}]) async {
            final before = await readWhiteboardContents(root, paths, library);
            // Of the same size, and within the same second.
            write('w.canvas', card('b.md'));
            await db.customStatement(
              "UPDATE notes SET size = size WHERE path = 'w.canvas'",
            );
            return before;
          },
        );
        await db.customStatement('DELETE FROM note_links');
        expect(await reader.refresh(root.path), isFalse);
        expect(await linksTo('a.md'), isEmpty);
        expect(await waiting(), ['w.canvas']);
        await indexer.refreshWhiteboards(root.path);
        expect(await linksTo('b.md'), ['w.canvas canvasFile']);
        expect(await waiting(), isEmpty);
      },
    );

    test('a note saved in its place reads no whiteboard again', () async {
      await setUpBoard();
      await ops.saveNote('Notes/Other.md', '# Other\n\nMore\n', editSession: 1);
      await ops.writer.indexed;
      final states = await db
          .customSelect('SELECT id FROM whiteboard_index WHERE state = 0')
          .get();
      expect(states, isEmpty);
    });
  });

  test('a picture in the HTML of a text card is used, and follows', () async {
    write('assets/map.png');
    write(
      'w.canvas',
      jsonEncode({
        'nodes': [
          {
            'id': 't',
            'type': 'text',
            'text': '<img src="assets/map.png" width="20">',
            'x': 0,
            'y': 0,
            'width': 1,
            'height': 1,
          },
        ],
        'edges': <Object>[],
      }),
    );
    await indexer.fullScan(root.path);
    expect(await linksTo('assets/map.png'), ['w.canvas html']);
    await ops.rename('assets', 'pictures');
    await ops.linkQuestion;
    await ops.writer.indexed;
    expect(
      WhiteboardDocument.parse(read('w.canvas')).node('t')!.text,
      '<img src="pictures/map.png" width="20">',
    );
  });

  Map<String, Object> node(
    String id,
    String type,
    Map<String, Object> fields, {
    List<int> box = const [0, 0, 10, 10],
  }) => {
    'id': id,
    'type': type,
    ...fields,
    'x': box[0],
    'y': box[1],
    'width': box[2],
    'height': box[3],
  };

  String board(List<Map<String, Object>> nodes) =>
      jsonEncode({'nodes': nodes, 'edges': <Object>[]});

  test('a renamed heading is followed as in a note: the one the card named, '
      'by its level, in every form of link', () async {
    const before = '# Trip\n\n## Plan\n\n# Winter\n\n## Plan\n\nText ^b1\n';
    final after = before.replaceFirst(
      '# Winter\n\n## Plan',
      '# Winter\n\n## Route north',
    );
    const texts =
        '[[Trip#Winter#Plan|x]] [y](Trip.md#winter#plan) '
        '[y](Trip.md#Plan) [z][r]\n\n[r]: Trip.md#Winter#Plan "T"\n';
    write('Trip.md', before);
    write(
      'w.canvas',
      board([
        node('first', 'file', {'file': 'Trip.md', 'subpath': '#Plan'}),
        node('second', 'file', {'file': 'Trip.md', 'subpath': '#Winter#Plan'}),
        node('block', 'file', {'file': 'Trip.md', 'subpath': '#^b1'}),
        node('t', 'text', {'text': texts}),
      ]),
    );
    write('Same.md', texts);
    await indexer.fullScan(root.path);
    final plan = await ops.planHeadingLinks(
      'Trip.md',
      outlineOfText(before),
      outlineOfText(after),
    );
    write('Trip.md', after);
    await plan!.apply();
    await ops.writer.indexed;
    final doc = WhiteboardDocument.parse(read('w.canvas'));
    // The first heading of the name, which was not renamed.
    expect(doc.node('first')!.subpath, '#Plan');
    expect(doc.node('second')!.subpath, '#Winter#Route north');
    expect(doc.node('block')!.subpath, '#^b1');
    // The text card says what a note with the same text says.
    expect(doc.node('t')!.text, read('Same.md'));
    expect(read('Same.md'), isNot(texts));
  });

  test('the heading of a card takes a name no link could hold', () {
    final outline = outlineOfText('# Plan\n');
    expect(
      renamedHeadingFragment(
        'Plan',
        outline: outline,
        renames: headingRenames(outline, outlineOfText('# Route [north]\n')),
      ),
      'Route [north]',
    );
  });

  group('Links to this note of a whiteboard says', () {
    late MentionReader reader;
    setUp(() {
      reader = MentionReader(
        db,
        LinkResolver(db),
        readWhiteboard: ops.whiteboardSpots,
        root: root.path,
      );
    });

    Future<(String, String?, bool)> said(
      List<Map<String, Object>> nodes,
    ) async {
      write('a.md', '# A\n');
      write('w.canvas', board(nodes));
      await indexer.fullScan(root.path);
      final mention = await reader.mentionIn('w.canvas', 'a.md');
      return (mention.context, mention.anchor, mention.embed);
    }

    test('the inner group of the card, by its name', () async {
      expect(
        await said([
          node('g1', 'group', {'label': 'Outer'}, box: [0, 0, 900, 900]),
          node('g2', 'group', {'label': 'Inner'}, box: [0, 0, 500, 500]),
          node('g3', 'group', {'label': ' '}, box: [0, 0, 200, 200]),
          node('c', 'file', {'file': 'a.md'}, box: [10, 10, 50, 50]),
        ]),
        ('Inner', 'c', false),
      );
    });

    test('the name of the note for a card in no named group', () async {
      expect(
        await said([
          node('g', 'group', {}, box: [0, 0, 500, 500]),
          node('c', 'file', {'file': 'a.md'}, box: [10, 10, 50, 50]),
        ]),
        ('a', 'c', false),
      );
    });

    test('the text around the link, a reference one too', () async {
      expect(
        await said([
          node('g', 'group', {'label': 'Cast'}, box: [0, 0, 500, 500]),
          node('t', 'text', {
            'text': '# Head\n\n- What if [she][r] put it out?\n\n[r]: a.md\n',
          }),
        ]),
        ('What if [she][r] put it out?', 't', false),
      );
    });

    test('of several places its own card first, an embed last', () async {
      expect(
        await said([
          node('e', 'text', {'text': '![[a]]'}),
          node('t', 'text', {'text': 'See [[a]]'}),
          node('c1', 'file', {'file': 'a.md'}),
          node('c2', 'file', {'file': 'a.md'}),
        ]),
        ('a', 'c1', false),
      );
      write(
        'w.canvas',
        board([
          node('e', 'text', {'text': '![[a]]'}),
          node('t', 'text', {'text': 'See [[a]] again'}),
        ]),
      );
      await indexer.fullScan(root.path);
      final mention = await reader.mentionIn('w.canvas', 'a.md');
      expect((mention.context, mention.anchor), ('See [[a]] again', 't'));
    });
  });

  test('the links of a text card are those a note with its text has', () async {
    const text =
        'See [[a]] and `[[b]]`\r\n\r\n```\r\n[[b]]\r\n```\r\n'
        '[c][r]\r\n\r\n[r]: c.md';
    for (final name in ['a', 'b', 'c']) {
      write('$name.md', '# $name\n');
    }
    write('Same.md', text);
    write(
      'w.canvas',
      board([
        node('t', 'text', {'text': text}),
      ]),
    );
    await indexer.fullScan(root.path);
    expect(await linksTo('a.md'), ['Same.md wiki', 'w.canvas canvasWiki']);
    expect(await linksTo('b.md'), isEmpty);
    expect(await linksTo('c.md'), ['Same.md md', 'w.canvas canvasMd']);
  });

  test(
    'the search and the unlinked mentions, with a whiteboard about',
    () async {
      write('Celestia.md', '# Celestia\n');
      write('Diary.md', 'We saw Celestia.\n');
      write(
        'w.canvas',
        board([
          node('c', 'file', {'file': 'Celestia.md'}),
          node('g', 'group', {'label': 'Moons', 'background': 'bg.png'}),
          node('t', 'text', {'text': 'Celestia again'}),
        ]),
      );
      write(
        'only.canvas',
        board([
          node('g', 'group', {'label': 'Moons', 'background': 'bg.png'}),
        ]),
      );
      write('bg.png');
      await indexer.fullScan(root.path);
      final search = SearchRepo(db, root: root.path);
      addTearDown(search.close);
      Future<List<String>> found(String query) async => [
        for (final hit in await search.search(parseQuery(query), id: null))
          hit.path,
      ];
      // A background is a use of the picture, no link.
      expect(await found('has:link'), ['w.canvas']);
      expect(await found('linksto:Celestia'), ['w.canvas']);
      expect(await found('linksto:bg.png'), isEmpty);
    },
  );
}
