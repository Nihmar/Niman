// #1612: whiteboards are read into the link index, follow a rename or a
// move through their byte-preserving edits, and say what they mention.
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkUpdate;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/links/mention_reader.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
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
      readNoteText: (path) async => read(path),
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
}
