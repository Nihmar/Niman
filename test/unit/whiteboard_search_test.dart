// #1614: the words and the tags of a whiteboard's cards are in the index, a
// search finds them on their card, and never the JSON around them.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_content_store.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/search/note_scan.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/replace_scope.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/tag_rename.dart';
import 'package:niman/src/search/tag_repo.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

Map<String, Object?> _node(
  String id,
  String type,
  Map<String, Object?> fields, {
  int y = 0,
}) => {
  'id': id,
  'type': type,
  'x': 0,
  'y': y,
  'width': 200,
  'height': 100,
  ...fields,
};

String _board(
  List<Map<String, Object?>> nodes, [
  List<Map<String, Object?>> edges = const [],
]) => jsonEncode({'nodes': nodes, 'edges': edges});

final String _trip = _board(
  [
    _node('rope', 'text', {'text': 'A long rope #gear/climb'}, y: 400),
    _node('boots', 'text', {
      'text': 'Boots for the glacier, and a rope',
      'color': '#ff0000',
    }, y: 200),
    _node('cast', 'group', {'label': 'Equipment'}),
    _node('site', 'link', {'url': 'https://example.com/lodge'}, y: 600),
  ],
  [
    {'id': 'e', 'fromNode': 'boots', 'toNode': 'rope', 'label': 'fastened'},
    {'id': 'gone', 'fromNode': 'boots', 'toNode': 'none', 'label': 'nowhere'},
  ],
);

void main() {
  // An index beside the first is a rebuilt one, on a file of its own.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory root;
  late IndexDatabase db;
  late Indexer indexer;
  late SearchRepo search;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('niman_wb_search_');
    addTearDown(() => root.delete(recursive: true));
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    indexer = Indexer(db);
    search = SearchRepo(db, root: root.path);
    addTearDown(search.close);
  });

  File file(String rel) => File(p.join(root.path, p.joinAll(rel.split('/'))));

  void write(String rel, String text) => file(rel)
    ..createSync(recursive: true)
    ..writeAsStringSync(text);

  Future<List<SearchHit>> hits(String query) =>
      search.search(parseQuery(query), id: null);

  Future<List<String>> found(String query) async => [
    for (final hit in await hits(query)) hit.path,
  ];

  Future<PassageSet?> passages(String query, List<String> words) async =>
      await search.passages((await hits(query)).single, [
        for (final word in words) PassageNeedle(word),
      ]);

  Future<bool> complete() =>
      IndexContentStore(db, NoteDao(db)).contentIndexComplete();

  Future<void> changed(String rel) =>
      indexer.applyEvents(root.path, [file(rel).path]);

  test('finds what is written on a card, a group and an arrow, and no '
      'JSON', () async {
    write('Trip.canvas', _trip);
    write('Diary.md', 'Boots.\n');
    await indexer.fullScan(root.path);
    expect(await found('glacier'), ['Trip.canvas']);
    expect(await found('equipment'), ['Trip.canvas']);
    expect(await found('fastened'), ['Trip.canvas']);
    expect(await found('trip'), ['Trip.canvas']);
    expect(await found('boots'), unorderedEquals(['Trip.canvas', 'Diary.md']));
    for (final json in ['width', 'nodes', 'fromNode', 'ff0000', 'nowhere']) {
      expect(await found(json), isEmpty, reason: json);
    }
    expect((await hits('glacier')).single.title, 'Trip');
  });

  test('a hit says the words of its card, and which card it is', () async {
    write('Trip.canvas', _trip);
    await indexer.fullScan(root.path);
    // Both cards have the rope; the boots are read first.
    final rope = (await passages('rope', ['rope']))!;
    expect(rope.place, 'boots');
    expect(rope.best, 'Boots for the glacier, and a <mark>rope</mark>');
    expect(rope.passages, hasLength(2));
    expect((rope.count, rope.atLeast), (2, false));
    // The card with both of the words, though read after.
    expect((await passages('long rope', ['long', 'rope']))!.place, 'rope');
    expect((await passages('equipment', ['equipment']))!.place, 'cast');
    // The label of an arrow opens the card it leaves.
    expect((await passages('fastened', ['fastened']))!.place, 'boots');
    // The name of the file is on no card.
    expect(await passages('trip', ['trip']), isNull);
  });

  test('Contains reads the cards, not the file', () async {
    write('Trip.canvas', _trip);
    write('Diary.md', 'A widthless note.\n');
    await indexer.fullScan(root.path);
    Future<List<SearchHit>> inside(String text, [String? within]) =>
        search.searchContains(
          text,
          id: search.begin(),
          within: within == null ? null : parseQuery(within),
        );
    final hit = (await inside('laci')).single;
    expect((hit.path, hit.title), ('Trip.canvas', 'Trip'));
    expect(hit.snippet, contains('g<mark>laci</mark>er'));
    expect([for (final hit in await inside('width')) hit.path], ['Diary.md']);
    expect(
      [for (final hit in await inside('rope', '#gear/climb')) hit.path],
      ['Trip.canvas'],
    );
  });

  test('a tag in a card is a tag, a colour is none', () async {
    write('Trip.canvas', _trip);
    write('Diary.md', '---\nstatus: open\n---\n#gear/climb\n');
    await indexer.fullScan(root.path);
    final tags = TagRepo(db);
    expect(
      {for (final tag in await tags.tagCounts()) tag.name: tag.count},
      {'gear/climb': 2},
    );
    expect(
      await found('#gear/climb'),
      unorderedEquals(['Diary.md', 'Trip.canvas']),
    );
    // A board over the tag writes a property: a whiteboard has none.
    final board = await tags.notesWithTagField('gear/climb', 'status');
    expect([for (final row in board.notes) row.note.path], ['Diary.md']);
    expect(board.total, 1);
  });

  test('follows the file: changed, broken, mended and gone', () async {
    write('Trip.canvas', _trip);
    await indexer.fullScan(root.path);
    write(
      'Trip.canvas',
      _board([
        _node('a', 'text', {'text': 'Only an anorak #warm'}),
      ]),
    );
    await changed('Trip.canvas');
    expect(await found('glacier'), isEmpty);
    expect(await found('anorak'), ['Trip.canvas']);
    write('Trip.canvas', '{"nodes": [ anorak');
    await changed('Trip.canvas');
    expect(await found('anorak'), isEmpty);
    expect(await TagRepo(db).tagCounts(), isEmpty);
    write('Trip.canvas', _trip);
    await changed('Trip.canvas');
    expect(await found('glacier'), ['Trip.canvas']);
    file('Trip.canvas').deleteSync();
    await changed('Trip.canvas');
    expect(await found('glacier'), isEmpty);
    expect(await complete(), isTrue);
  });

  test('a rebuilt index gives the same answers, and is complete', () async {
    write('Trip.canvas', _trip);
    write('Bad.canvas', '{"nodes": [');
    write('Diary.md', 'Boots.\n');
    await indexer.fullScan(root.path);
    expect(await complete(), isTrue);
    const queries = ['boots', 'rope', '#gear/climb', 'width'];
    final before = [for (final query in queries) await found(query)];
    final again = IndexDatabase(NativeDatabase.memory());
    addTearDown(again.close);
    await Indexer(again).fullScan(root.path);
    final rebuilt = SearchRepo(again, root: root.path);
    addTearDown(rebuilt.close);
    expect([
      for (final query in queries)
        [
          for (final hit in await rebuilt.search(parseQuery(query), id: null))
            hit.path,
        ],
    ], before);
    // A note without its row is still missed, whatever the whiteboards have.
    await db.customStatement(
      'DELETE FROM notes_fts WHERE rowid = '
      "(SELECT id FROM notes WHERE path = 'Diary.md')",
    );
    expect(await complete(), isFalse);
  });

  test('a whiteboard read for its links alone is read again', () async {
    write('Trip.canvas', _trip);
    await indexer.fullScan(root.path);
    // As the version before left it: read, state 1, with no words.
    await db.customStatement('DELETE FROM notes_fts');
    await db.customStatement('DELETE FROM note_tags');
    await db.customStatement('UPDATE whiteboard_index SET state = 1');
    await indexer.refreshWhiteboards(root.path);
    expect(await found('glacier'), ['Trip.canvas']);
    expect(await found('#gear/climb'), ['Trip.canvas']);
  });

  test('its words are stemmed, and again when the languages change', () async {
    write(
      'Casa.canvas',
      _board([
        _node('a', 'text', {'text': 'Le montagne innevate'}),
      ]),
    );
    await indexer.fullScan(root.path);
    final stemmed = SearchRepo(
      db,
      root: root.path,
      stemLanguages: () => {StemLanguage.italian},
    );
    addTearDown(stemmed.close);
    Future<List<SearchHit>> mountain() =>
        stemmed.search(parseQuery('montagna'), id: null);
    expect(await mountain(), isEmpty);
    expect(await indexer.setStemLanguages({StemLanguage.italian}), isTrue);
    await indexer.restemNotes(root.path);
    final hit = (await mountain()).single;
    final passages = await stemmed.passages(hit, [
      const PassageNeedle('montagna'),
    ]);
    expect(passages!.forms, ['montagne']);
    expect(passages.place, 'a');
  });

  test('a replace leaves the whiteboards alone', () async {
    write('Trip.canvas', _trip);
    write('Diary.md', 'A rope.\n');
    await indexer.fullScan(root.path);
    final paths = <String>[];
    for (final source in [
      IndexNoteSource(db),
      await replaceScopeSource(db, parseQuery('rope'), words: true),
      await replaceScopeSource(db, parseQuery('rope'), words: false),
    ]) {
      paths.addAll([for (final row in await source.page('', 10)) row.path]);
    }
    expect(paths, ['Diary.md', 'Diary.md', 'Diary.md']);
  });

  test('renaming a tag changes the texts of the cards alone', () {
    const text = '''
{ "nodes":[
  {"id":"a","type":"text","text":"#fade in, #fade/out",
   "color":"#fade00","x":0,"y":0,"width":9,"height":9},
  {"id":"g","type":"group","label":"#fade","x":0,"y":0,"width":9,"height":9}
 ], "edges":[] }
''';
    expect(
      renameTagInWhiteboard(text, 'fade', 'cut'),
      text.replaceFirst('#fade in, #fade/out', '#cut in, #cut/out'),
    );
    expect(renameTagInWhiteboard(text, 'fade00', 'cut'), isNull);
    expect(renameTagInWhiteboard('{"nodes": [#fade', 'fade', 'cut'), isNull);
  });
}
