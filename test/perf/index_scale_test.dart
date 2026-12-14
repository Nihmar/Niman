// T-M6-01: what a million notes cost, measured where the app pays it.
//
// Startup opens the *persisted* index and never walks the disk (design.md,
// Performance strategy), so what decides whether a million-note library is
// usable is what SQLite does with a million rows — not what the
// filesystem does with a million files. That is why the index here is
// built directly, without writing a note: a real million-note library is
// hours of filesystem work and gigabytes of it (`tool/make_fixture.dart`
// writes one; `fixture_10k_test.dart` walks one).
//
// The assertions are machine-speed signal, not benchmarks: they are wide
// enough to pass on a busy laptop and narrow enough to fail on a query
// that reads the whole table. The numbers themselves are printed, and
// those are what a perf round reads. The bar is three times as wide unless
// the run asks for the design's ceilings (`NIMAN_PERF=1`, #329), so a
// shared runner fails only on a regression.
//
// Default scale is a twentieth of the gate so the suite keeps running
// this every time without holding the machine up — `flutter test` runs
// files in parallel, and the ten-thousand-note scan next door is timing
// itself on the same disk. `NIMAN_SCALE=1000000` is the gate itself.
//
// The disk-reconcile test at the end follows the same shape, one env var
// up: `NIMAN_FIXTURE_DIR=<library>` points it at the library
// `tool/make_fixture.dart` writes (a million notes, half an hour of
// filesystem work) and makes the number the gate; without it the test
// writes a small library of its own.
@Timeout(Duration(minutes: 10))
library;

import 'dart:io';

import 'package:drift/drift.dart' show Value, Variable, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/tag_repo.dart';
import 'package:path/path.dart' as p;

/// Notes in the synthetic library; `NIMAN_SCALE=1000000` is the gate.
final int scale =
    int.tryParse(Platform.environment['NIMAN_SCALE'] ?? '') ?? 50000;

/// Notes per folder; the folder count follows from the scale.
const int perFolder = 1000;

/// Notes the disk-reconcile fixture holds when the run did not point at
/// the one `tool/make_fixture.dart` writes.
const int _diskNotes = 2000;

/// Whether this run holds the design's ceilings. Every number is printed on
/// every run; what a run asserts is the design's bar on a run that asked for
/// it, and a backstop three times as wide otherwise (AGENTS.md, #329).
final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

/// The bar [ceiling] is held to, per [_referenceHost].
double _bar(double ceiling) => _referenceHost ? ceiling : ceiling * 3;

String _folderName(int f) => 'f${f.toString().padLeft(4, '0')}';

String _noteName(int f, int n) =>
    '${_folderName(f)}_${n.toString().padLeft(4, '0')}';

void main() {
  // The index file is opened by the builder and again by the controller,
  // which is what a restart does.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tmp;
  late Directory root;
  late Directory scanRoot;
  late File indexFile;
  late IndexDatabase db;
  late NoteDao dao;
  late SearchRepo search;
  late TagRepo tags;
  late int folders;

  /// Fills the index with [scale] notes over folders of [perFolder], plus
  /// the FTS, tag, stem and link rows a real scan would have written.
  Future<void> build() async {
    folders = (scale / perFolder).ceil();
    final clock = Stopwatch()..start();
    var id = 0;
    final folderIds = <int, int>{};
    await db.batch((batch) {
      for (var f = 0; f < folders; f++) {
        folderIds[f] = ++id;
        batch.insert(
          db.notes,
          NotesCompanion.insert(
            id: Value(id),
            path: _folderName(f),
            parent: 0,
            name: _folderName(f),
            nameKey: nameSortKey(_folderName(f)),
            isDir: true,
            size: 0,
            modified: DateTime(2026),
            created: DateTime(2026),
          ),
        );
      }
    });
    // One transaction per folder rather than one for the lot: a
    // million-row transaction is a journal the size of the database.
    for (var f = 0; f < folders; f++) {
      final rows = <NotesCompanion>[];
      final fts = <List<Object?>>[];
      final stems = <NoteStemsCompanion>[];
      final noteTags = <NoteTagsCompanion>[];
      final links = <NoteLinksCompanion>[];
      for (var n = 0; n < perFolder && f * perFolder + n < scale; n++) {
        final name = _noteName(f, n);
        final noteId = ++id;
        rows.add(
          NotesCompanion.insert(
            id: Value(noteId),
            path: '${_folderName(f)}/$name.md',
            parent: folderIds[f]!,
            name: '$name.md',
            nameKey: nameSortKey('$name.md'),
            isDir: false,
            size: 200,
            modified: DateTime(2026),
            created: DateTime(2026),
            title: Value('$name title'),
          ),
        );
        // Every note carries the word "seed" and exactly one note carries
        // its own number, so the two ends of a search — a word in every
        // note and a word in one — are both measurable.
        final body =
            'Body of $name with seed ${f * perFolder + n} and a link to '
            '[[${_noteName((f + 1) % folders, 0)}]].';
        fts.add([noteId, '$name title', body]);
        stems.add(
          NoteStemsCompanion.insert(stem: name, noteId: noteId, source: 'file'),
        );
        noteTags.add(
          NoteTagsCompanion.insert(
            tag: n.isEven ? 'fixture' : 'odd',
            noteId: noteId,
            isFrontmatter: true,
          ),
        );
        // Every note links to the first note of the next folder, so one
        // note has a folder's worth of backlinks.
        links.add(
          NoteLinksCompanion.insert(
            fromNote: noteId,
            toNote: folderIds[(f + 1) % folders]! + 1,
            kind: 'wiki',
          ),
        );
      }
      await db.batch((batch) {
        batch
          ..insertAll(db.notes, rows)
          ..insertAll(db.noteStems, stems)
          ..insertAll(db.noteTags, noteTags)
          ..insertAll(db.noteLinks, links);
      });
      await db.transaction(() async {
        for (final row in fts) {
          await db.customStatement(
            'INSERT INTO notes_fts(rowid, title, body) VALUES (?, ?, ?)',
            row,
          );
        }
      });
    }
    await db.batch((batch) {
      batch.insertAll(db.tags, [
        TagsCompanion.insert(name: 'fixture'),
        TagsCompanion.insert(name: 'odd'),
      ]);
    });
    // What the query planner has after a real scan: the indexer runs no
    // ANALYZE, but SQLite's own stats are what make the plans comparable
    // between a built index and a scanned one.
    await db.customStatement('ANALYZE');
    _say('built $scale notes in ${clock.elapsedMilliseconds} ms');
  }

  setUpAll(() async {
    tmp = await Directory.current.createTemp('niman_scale_');
    root = Directory(p.join(tmp.path, 'library'))..createSync();
    // The library on disk is a stub: this measures the index, and the
    // walk is `fixture_10k_test.dart`'s job.
    File(p.join(root.path, 'a.md')).writeAsStringSync('a');
    indexFile = File(p.join(tmp.path, 'index.db'));
    db = IndexDatabase(NativeDatabase(indexFile));
    dao = NoteDao(db);
    search = SearchRepo(db, root: root.path);
    tags = TagRepo(db);
    await build();
    _say('index file: ${(indexFile.lengthSync() / (1024 * 1024)).round()} MB');
    // The library the disk-reconcile test walks: the fixture a perf round
    // made, or a small one written here.
    final fixture = Platform.environment['NIMAN_FIXTURE_DIR'];
    if (fixture != null && Directory(fixture).existsSync()) {
      scanRoot = Directory(fixture);
      _say('disk fixture: ${scanRoot.path}');
    } else {
      scanRoot = Directory(p.join(tmp.path, 'scan'));
      await _writeScanFixture(scanRoot, _diskNotes);
      _say('disk fixture: wrote $_diskNotes notes under ${scanRoot.path}');
    }
  });

  tearDownAll(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  /// Runs [work], printing and returning how long it took.
  Future<int> timed(String what, Future<void> Function() work) async {
    final clock = Stopwatch()..start();
    await work();
    final ms = clock.elapsedMilliseconds;
    _say('$what: $ms ms');
    return ms;
  }

  test('a library opens from its index without touching the disk', () async {
    final controller = LibraryController(
      () async => AppDatabase(NativeDatabase(File(p.join(tmp.path, 'app.db')))),
      indexDbFactory: (_) async => IndexDatabase(NativeDatabase(indexFile)),
      rescanInterval: const Duration(hours: 1),
      resumeReconcileDelay: const Duration(hours: 1),
    );
    final rssBefore = ProcessInfo.currentRss;
    final open = await timed(
      'open to ready',
      () => controller.open(root.path, create: false),
    );
    expect(controller.phase, LibraryPhase.ready);
    // The shell's first frame asks for the top of the tree; that read is
    // part of what the user waits for.
    final firstFrame = await timed(
      'first tree read',
      () => controller.tree.children(0),
    );

    // What the open holds in memory: the tree pages, the index is not
    // loaded, so a million notes must cost what fifty thousand do (#1144).
    final held = ProcessInfo.currentRss - rssBefore;
    _say('rss delta, open to the first tree read: ${_mb(held)} MB');

    expect(open, lessThan(_bar(5000)), reason: 'open took $open ms');
    expect(
      firstFrame,
      lessThan(_bar(2000)),
      reason: 'tree read took $firstFrame ms',
    );
    expect(
      held,
      lessThan(_bar(_openRssCeiling.toDouble())),
      reason: 'the open held ${_mb(held)} MB',
    );
    await controller.close();
    await controller.dispose();
  });

  test('the reads behind the tree stay off the whole table', () async {
    final middle = folders ~/ 2;
    final top = await timed('top level', () => dao.topLevel());
    final folder = await dao.find(_folderName(middle));
    final children = await timed(
      'children of a folder',
      () => dao.children(folder!.id),
    );
    final find = await timed(
      'find by path',
      () => dao.find('${_folderName(middle)}/${_noteName(middle, 7)}.md'),
    );
    final tree = await timed(
      'tree with one folder open',
      () => dao.tree([_folderName(middle)]),
    );
    final dirs = await timed('every folder', () => dao.folders());

    expect(top, lessThan(_bar(1000)), reason: 'top level took $top ms');
    expect(
      children,
      lessThan(_bar(1000)),
      reason: 'children took $children ms',
    );
    expect(find, lessThan(_bar(500)), reason: 'find took $find ms');
    expect(tree, lessThan(_bar(1500)), reason: 'tree took $tree ms');
    expect(dirs, lessThan(_bar(1500)), reason: 'folders took $dirs ms');
  });

  test('search answers from FTS, and a rare word is instant', () async {
    final rare = await timed('word search, one hit', () async {
      final hits = await search.search(
        parseQuery('${scale ~/ 2}'),
        id: search.begin(),
        limit: 50,
      );
      expect(hits, isNotEmpty);
    });
    // The other end: a word in every note. bm25 has to rank every match,
    // so this is the ceiling rather than the common case.
    final common = await timed('word search, every note', () async {
      await search.search(parseQuery('seed'), id: search.begin(), limit: 50);
    });

    expect(rare, lessThan(_bar(1000)), reason: 'rare word took $rare ms');
    expect(common, lessThan(_bar(5000)), reason: 'common word took $common ms');
  });

  test('the tag list is bounded, however many notes carry the tag', () async {
    final counts = await timed('tag counts', () => tags.tagCounts());
    late List<Note> notes;
    final open = await timed('notes of a tag', () async {
      notes = await tags.notesWithTag('fixture');
    });

    expect(counts, lessThan(_bar(3000)), reason: 'tag counts took $counts ms');
    expect(open, lessThan(_bar(1500)), reason: 'notes of a tag took $open ms');
    // Half the library carries it; what opening it costs does not grow
    // with the library.
    expect(notes, hasLength(tagNotesLimit));
  });

  // #535: the Home reads these whenever it shows. Both walk an index from
  // one end and stop, so a million notes cost what a hundred do.
  test(
    'the recent and random notes of the Home seek instead of scanning',
    () async {
      late List<Note> recent;
      final recentMs = await timed('recently modified', () async {
        recent = await dao.recentlyModified(excludeFolder: _folderName(0));
      });
      final randomMs = await timed('random note', () => dao.randomNote());

      expect(recent, hasLength(8));
      expect(
        recentMs,
        lessThan(_bar(500)),
        reason: 'recently modified took $recentMs ms',
      );
      expect(
        randomMs,
        lessThan(_bar(500)),
        reason: 'random note took $randomMs ms',
      );
    },
  );

  // Deliberately not a gate: this measures the one read that did not stay
  // bounded, so the number is on the record. Before #302 the
  // reconciliation loaded every row into a map and the whole walk into a
  // list: 9 s and about a gigabyte at a million notes on 2026-09-10. The
  // scan now mirrors a directory at a time, and the RSS delta here is what
  // says so — constant in the library, unlike the old one.
  test('a full scan holds a directory, not the library', () async {
    final scanFile = File(p.join(tmp.path, 'scan-index.db'));
    final scanDb = IndexDatabase(NativeDatabase(scanFile));
    addTearDown(scanDb.close);
    final scanTree = Indexer(scanDb);

    final before = ProcessInfo.currentRss;
    final first = await timed(
      'a first full scan of the disk fixture',
      () => scanTree.fullScan(scanRoot.path),
    );
    final firstRss = ProcessInfo.currentRss - before;

    var fires = 0;
    scanTree.onChanged = (change) => fires++;
    final beforeRescan = ProcessInfo.currentRss;
    final rescan = await timed(
      'a rescan of the unchanged library',
      () => scanTree.fullScan(scanRoot.path),
    );
    final rescanRss = ProcessInfo.currentRss - beforeRescan;

    final rows = await scanDb
        .customSelect('SELECT count(*) AS c FROM notes')
        .getSingle();
    _say('rows indexed: ${rows.read<int>('c')}');
    _say(
      'rss delta: first scan '
      '${_mb(firstRss)} MB in $first ms, unchanged rescan '
      '${_mb(rescanRss)} MB in $rescan ms',
    );
    expect(fires, 0, reason: 'an unchanged rescan writes nothing');
    // A backstop, not the design's bar: the old reconciliation held every
    // row in Dart memory, a gigabyte at the gate; this must fail long
    // before that, on any runner, without failing on a big directory.
    expect(
      firstRss,
      lessThan(512 * 1024 * 1024),
      reason: 'the scan held ${_mb(firstRss)} MB',
    );
  });

  test('backlinks and subtree deletes seek instead of scanning', () async {
    final backlinks = await timed('backlinks of one note', () async {
      await db
          .customSelect(
            'SELECT from_note FROM note_links WHERE to_note = ?',
            variables: [const Variable<int>(2)],
          )
          .get();
    });
    final subtree = await timed(
      'read a folder subtree',
      () => dao.subtreeRows(_folderName(0)),
    );
    final deleted = await timed(
      'delete a folder subtree',
      () => dao.deleteSubtree(_folderName(folders - 1)),
    );

    expect(
      backlinks,
      lessThan(_bar(500)),
      reason: 'backlinks took $backlinks ms',
    );
    expect(
      subtree,
      lessThan(_bar(1500)),
      reason: 'subtree read took $subtree ms',
    );
    expect(deleted, lessThan(_bar(3000)), reason: 'delete took $deleted ms');
  });
}

/// Prints a measurement. The numbers are the point of this file, so they
/// go to the console rather than into an assertion message nobody sees.
// ignore: avoid_print
void _say(String line) => print(line);

/// [bytes] in whole mebibytes.
int _mb(int bytes) => (bytes / (1024 * 1024)).round();

/// The memory a library's open may add, to its first tree read, whatever
/// the library's size (#1144): the reference host reads 1 MB at fifty
/// thousand notes and 2 MB at a million, the tree paged and the index left
/// on disk. An open that brought the rows into Dart — a million notes are
/// hundreds of MB there — fails it many times over.
const int _openRssCeiling = 32 * 1024 * 1024;

/// Writes a small note library for the disk-reconcile test: folders of
/// fifty notes, each with a title, a tag and a unique word. Small on
/// purpose — the gate is `NIMAN_FIXTURE_DIR` aimed at
/// `tool/make_fixture.dart`'s million-note library.
Future<void> _writeScanFixture(Directory root, int notes) async {
  const perFolder = 50;
  for (var i = 0; i < notes; i++) {
    final folder = Directory(
      p.join(root.path, 'f${(i ~/ perFolder).toString().padLeft(3, '0')}'),
    )..createSync(recursive: true);
    File(p.join(folder.path, 'n${i.toString().padLeft(4, '0')}.md'))
        .writeAsStringSync(
          '---\ntitle: note $i\ntags: [fixture]\n---\n'
          'Body of note $i with seed $i.\n',
        );
  }
}
