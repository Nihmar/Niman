// On a Mac: the library is watched through FSEvents.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/flashcards/review_state.dart';
import 'package:niman/src/flashcards/review_store.dart';
import 'package:niman/src/library/file_watcher.dart';
import 'package:niman/src/library/indexing_status.dart';
import 'package:niman/src/library/library_registry.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/opds/download/book_origin.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/sync/sync_secrets.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/workspace/workspace.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_sync_secret_store.dart';

void main() {
  // The tests deliberately open the shared on-disk database several times
  // (simulating an app restart); each open is a distinct executor.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tmp;
  late Directory root;

  setUp(() async {
    tmp = await Directory.current.createTemp('niman_state_');
    root = Directory(p.join(tmp.path, 'library'))..createSync();
    File(p.join(root.path, 'a.md')).writeAsStringSync('a');
  });

  tearDown(() async {
    await tmp.delete(recursive: true);
  });

  /// The app settings file, shared across controllers so a "fresh" one
  /// (simulating an app restart) sees the same settings.
  Future<AppDatabase> appDb() async =>
      AppDatabase(NativeDatabase(File(p.join(tmp.path, 'niman.db'))));

  /// One index file per library, named after its folder — the same rule
  /// the app applies with a digest (T-ML-03), spelled readably here.
  Future<IndexDatabase> indexDb(String libraryPath) async => IndexDatabase(
    NativeDatabase(File(p.join(tmp.path, '${p.basename(libraryPath)}.db'))),
  );

  /// A controller with a long periodic rescan and the given
  /// reconciliation delay.
  LibraryController makeController({
    Duration reconcileDelay = const Duration(seconds: 1),
  }) {
    return LibraryController(
      appDb,
      indexDbFactory: indexDb,
      rescanInterval: const Duration(hours: 1),
      resumeReconcileDelay: reconcileDelay,
    );
  }

  Future<List<String>> names(LibrarySession session) async {
    final kids = await session.tree.children(0);
    return kids.map((n) => n.name).toList();
  }

  /// Polls [probe] until it returns true or ~5 s elapse.
  Future<void> expectConverged(Future<bool> Function() probe) async {
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (!(await probe())) {
      if (DateTime.now().isAfter(deadline)) {
        fail('index did not converge in time');
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  test(
    'what the app wrote behind the ops is indexed without the watcher',
    () async {
      final silent = StreamController<WatchChange>();
      addTearDown(silent.close);
      final controller = LibraryController(
        appDb,
        indexDbFactory: indexDb,
        rescanInterval: const Duration(hours: 1),
        watchSource: (_) => silent.stream,
      );
      await controller.open(root.path, create: false);
      // A converted book: a folder built aside and moved in whole, as
      // `EpubConversion` does, and a note written on its own.
      final staging = Directory(p.join(tmp.path, 'staging'))..createSync();
      File(p.join(staging.path, 'index.md')).writeAsStringSync('# Book');
      Directory(p.join(staging.path, 'chapters')).createSync();
      File(p.join(staging.path, 'chapters', 'one.md'))
          .writeAsStringSync('# One');
      final book = p.join(root.path, 'Book');
      staging.renameSync(book);
      final single = p.join(root.path, 'single.md');
      File(single).writeAsStringSync('# Single');
      expect(await names(controller), ['a.md'], reason: 'nothing watched');

      await controller.wrote(root: root.path, files: [single], folders: [book]);
      expect(
        await names(controller),
        unorderedEquals(['a.md', 'Book', 'single.md']),
      );
      Future<List<String>> inside(int folder) async => [
        for (final kid in await controller.tree.children(folder)) kid.name,
      ];
      Future<int> idOf(int folder, String name) async =>
          (await controller.tree.children(folder))
              .firstWhere((kid) => kid.name == name)
              .id;
      final bookId = await idOf(0, 'Book');
      expect(await inside(bookId), unorderedEquals(['chapters', 'index.md']));
      expect(await inside(await idOf(bookId, 'chapters')), ['one.md']);
      await controller.close();
      await controller.dispose();
    },
  );

  test(
    'what was written into another library is not told to this one',
    () async {
      final silent = StreamController<WatchChange>();
      addTearDown(silent.close);
      final controller = LibraryController(
        appDb,
        indexDbFactory: indexDb,
        rescanInterval: const Duration(hours: 1),
        watchSource: (_) => silent.stream,
      );
      await controller.open(root.path, create: false);
      final stray = p.join(root.path, 'stray.md');
      File(stray).writeAsStringSync('# Stray');
      final changes = <Set<String>>[];
      final listening = controller.externalChanges.listen(changes.add);
      addTearDown(listening.cancel);

      // The library the file was written into is not the one open now (it
      // was switched while the flow awaited): the path must not reach this
      // one's watch, which would index it and tell the editors and the sync.
      await controller.wrote(root: p.join(tmp.path, 'other'), files: [stray]);
      expect(await names(controller), ['a.md']);
      expect(changes, isEmpty);

      await controller.wrote(root: root.path, files: [stray]);
      expect(await names(controller), unorderedEquals(['a.md', 'stray.md']));
      await controller.close();
      await controller.dispose();
    },
  );

  test('an open on an empty index is ready with its tree', () async {
    final controller = makeController();
    await controller.open(root.path, create: false);
    expect(controller.phase, LibraryPhase.ready);
    expect(await names(controller), ['a.md']);
    await controller.close();
    await controller.dispose();
  });

  test('the first index reports its progress once the library is ready '
      '(#1068)', () async {
    for (var i = 0; i < 300; i++) {
      File(p.join(root.path, 'n$i.md')).writeAsStringSync('note $i');
    }
    final controller = makeController();
    final seen = <int>[];
    var owed = false;
    final sub = controller.events.listen((_) {
      final progress = controller.indexProgress;
      if (progress != null) seen.add(progress.done);
      if (IndexingStatus.contentOwed.value) owed = true;
    });

    await controller.open(root.path, create: false);
    expect(controller.phase, LibraryPhase.ready);
    // The notes are read behind the tree: wait for the pass to end.
    await expectConverged(() async => seen.isNotEmpty);
    await expectConverged(() async => controller.indexProgress == null);

    expect(seen, isNotEmpty, reason: 'progress was reported during the pass');
    expect(owed, isTrue, reason: 'the screens were told the index is partial');
    expect(
      IndexingStatus.contentOwed.value,
      isFalse,
      reason: 'and told it is not',
    );
    await sub.cancel();
    await controller.close();
    await controller.dispose();
  });

  test('opening a known library does not wait for its scan (#1073)', () async {
    // Indexed once already, so the next open has an index to show.
    final first = makeController();
    await first.open(root.path, create: false);
    await first.rescanNow();
    await first.close();
    await first.dispose();
    File(p.join(root.path, 'b.md')).writeAsStringSync('b');

    // Every full scan starts with a statement the test holds, as a walk
    // that outlasts the wait does on a million notes.
    final release = Completer<void>();
    final held = Completer<void>();
    final second = LibraryController(
      appDb,
      indexDbFactory: (libraryPath) async => IndexDatabase(
        NativeDatabase(File(p.join(tmp.path, '${p.basename(libraryPath)}.db')))
            .interceptWith(_HoldScan(release.future, held)),
      ),
      rescanInterval: const Duration(hours: 1),
      resumeReconcileDelay: Duration.zero,
    );
    await second
        .open(root.path, create: false)
        .timeout(
          const Duration(seconds: 10),
          onTimeout: () => fail('open waited for the scan'),
        );
    expect(second.phase, LibraryPhase.ready);
    expect(await names(second), ['a.md']);

    // The reconciliation did start, behind the open.
    await held.future.timeout(const Duration(seconds: 10));
    release.complete();
    await expectConverged(() async => (await names(second)).contains('b.md'));
    await second.close();
    await second.dispose();
  });

  test(
    'a non-blocking open is ready from the last index, then reconciles',
    () async {
      // A previous session indexed the library and closed cleanly.
      final first = makeController();
      await first.open(root.path, create: false);
      await first.close();
      await first.dispose();

      // While it was closed, a note appeared on disk.
      File(p.join(root.path, 'b.md')).writeAsStringSync('b');

      // A non-blocking open becomes ready from the (stale) index without
      // waiting for the scan.
      final second = makeController();
      await second.open(root.path, create: false);
      expect(second.phase, LibraryPhase.ready);
      expect(await names(second), ['a.md']);

      // The background reconciliation converges the index with the disk.
      await expectConverged(() async => (await names(second)).contains('b.md'));
      await second.close();
      await second.dispose();
    },
  );

  test('resume becomes ready from the last index, then reconciles', () async {
    // A previous session indexed the library...
    final first = makeController();
    await first.open(root.path, create: false);
    await first.close();
    await first.dispose();

    // ...and its process died, leaving the persisted last-library path.
    final settingsDb = await appDb();
    await AppSettingsRepo(settingsDb).setLastLibraryPath(root.path);
    await settingsDb.close();

    // While the app was closed, a note appeared on disk.
    File(p.join(root.path, 'b.md')).writeAsStringSync('b');

    // A fresh controller (a restart) resumes non-blockingly...
    final second = makeController();
    await second.resume();
    expect(second.phase, LibraryPhase.ready);
    expect(await names(second), ['a.md']);

    // ...and the background reconciliation converges.
    await expectConverged(() async => (await names(second)).contains('b.md'));
    await second.close();
    await second.dispose();
  });

  test('each library keeps its own index across a switch', () async {
    // T-ML-03: with one shared index, opening the second library scanned
    // over the first one's rows and coming back re-scanned from scratch.
    final other = Directory(p.join(tmp.path, 'other'))..createSync();
    File(p.join(other.path, 'z.md')).writeAsStringSync('z');

    final first = makeController();
    await first.open(root.path, create: false);
    expect(await names(first), ['a.md']);
    await first.close();
    await first.dispose();

    final second = makeController();
    await second.open(other.path, create: false);
    expect(await names(second), ['z.md']);
    await second.close();
    await second.dispose();

    // Back to the first library, without waiting for a scan: what comes
    // up is its own index, not the one the second library left behind.
    final third = makeController();
    await third.open(root.path, create: false);
    expect(await names(third), ['a.md']);
    await third.close();
    await third.dispose();
  });

  test('opening a library puts it on the known list', () async {
    // T-ML-04: opening is the only registration step there is.
    final controller = makeController();
    await controller.open(root.path, create: false);
    await controller.close();
    await controller.dispose();

    final db = await appDb();
    final entry = (await LibraryRegistry(db).all()).single;
    expect(entry.path, root.path);
    expect(entry.name, 'library');
    await db.close();
  });

  test('closing a library leaves it on the known list', () async {
    // Closing is not forgetting: the list survives so the home screen can
    // offer it again.
    final controller = makeController();
    await controller.open(root.path, create: false);
    await controller.close();
    await controller.dispose();

    final db = await appDb();
    expect(await LibraryRegistry(db).all(), hasLength(1));
    await db.close();
  });

  test('forgetting the open library closes it, index and all', () async {
    // #286: the library on screen goes first, or the entry that names its
    // index would be dropped while a live session was reading that index.
    final controller = LibraryController(
      appDb,
      indexDbFactory: indexDb,
      indexFileOf: (libraryPath) async =>
          File(p.join(tmp.path, '${p.basename(libraryPath)}.db')),
      rescanInterval: const Duration(hours: 1),
      syncSecrets: FakeSyncSecretStore(),
    );
    await controller.open(root.path, create: false);
    final indexFile = File(p.join(tmp.path, 'library.db'));
    expect(indexFile.existsSync(), isTrue);

    await controller.forgetLibrary(root.path);

    expect(controller.phase, LibraryPhase.none);
    expect(controller.root, isNull);
    expect(await LibraryRegistry(await controller.appDatabase).all(), isEmpty);
    expect(indexFile.existsSync(), isFalse);
    // The folder is a library still; only the entry is gone.
    expect(root.existsSync(), isTrue);
    await controller.dispose();
  });

  test('forgetting a library drops its sync state and password', () async {
    final secrets = FakeSyncSecretStore();
    final controller = LibraryController(
      appDb,
      indexDbFactory: indexDb,
      rescanInterval: const Duration(hours: 1),
      syncSecrets: secrets,
    );
    await controller.open(root.path, create: false);
    await controller.close();
    final store = SyncStore(await controller.appDatabase);
    const elsewhere = '/somewhere/else';
    for (final library in [root.path, elsewhere]) {
      await store.saveDestination(
        libraryPath: library,
        url: Uri.parse('http://nas/dav/'),
      );
      await store.enqueue(library, 'a.md', SyncOpKind.changed);
      await secrets.write(library, 'pw');
    }

    await controller.forgetLibrary(root.path);
    expect(await store.destination(root.path), isNull);
    expect(await store.pendingOps(root.path), isEmpty);
    expect(await secrets.read(root.path), isNull);
    expect(await store.destination(elsewhere), isNotNull);
    expect(await secrets.read(elsewhere), 'pw');
    await controller.dispose();
  });

  test('a failing keychain does not stop forgetting a library', () async {
    final controller = LibraryController(
      appDb,
      indexDbFactory: indexDb,
      rescanInterval: const Duration(hours: 1),
      syncSecrets: _BrokenSecrets(),
    );
    await controller.open(root.path, create: false);
    await controller.close();
    await controller.forgetLibrary(root.path);
    expect(await LibraryRegistry(await controller.appDatabase).all(), isEmpty);
    await controller.dispose();
  });

  test(
    'a workspace slot keeps writing to its library after the close',
    () async {
      // #1083: the shell's last writes (where each note was left) arrive as
      // its views go down, after the session has closed the library: they
      // used to read "the library open now" and be dropped.
      final controller = LibraryController(
        appDb,
        indexDbFactory: indexDb,
        rescanInterval: const Duration(hours: 1),
      );
      await controller.open(root.path, create: false);
      final slot = controller.workspaceSlot;
      await controller.close();
      expect(controller.root, isNull);

      await slot.save(Workspace.empty.open('a.md'));
      await controller.open(root.path, create: false);

      expect((await controller.workspaceSlot.load()).activePath, 'a.md');
      expect((await slot.load()).activePath, 'a.md');
      await controller.close();
      await controller.dispose();
    },
  );

  test('opening a library whose index file is garbage rebuilds it', () async {
    // #368: the index is derived data and deleting it is the documented
    // repair, but only `forgetLibrary` did so — and it takes the registry
    // row, the workspace, the settings and the sync destination with it.
    // A corrupt file must cost the file, not the library.
    //
    // The index runs on its own isolate, as the app opens it
    // (`defaultIndexDatabase`): the sqlite error arrives wrapped, and the
    // rebuild has to see through that.
    File indexFileOf(String libraryPath) =>
        File(p.join(tmp.path, '${p.basename(libraryPath)}.db'));
    LibraryController controller() => LibraryController(
      appDb,
      indexDbFactory: (libraryPath) async => IndexDatabase(
        NativeDatabase.createInBackground(
          indexFileOf(libraryPath),
          setup: indexDatabaseSetup,
        ),
      ),
      indexFileOf: (libraryPath) async => indexFileOf(libraryPath),
      rescanInterval: const Duration(hours: 1),
    );

    final first = controller();
    await first.open(root.path, create: false);
    expect(await names(first), ['a.md']);
    // The workspace the rebuild must not cost: the note was open, on this
    // device, when the app last ran.
    await first.workspaceSlot.save(Workspace.empty.open('a.md'));
    await first.close();
    await first.dispose();

    // A disk that filled, or a killed migration: the file is no database.
    indexFileOf(root.path)
        .writeAsStringSync('this is not a sqlite database at all');

    final second = controller();
    await second.open(root.path, create: false);

    // It opens ready on a rebuilt index...
    expect(second.phase, LibraryPhase.ready);
    expect(second.lastError, isNull);
    // ...holding the notes again...
    expect(await names(second), ['a.md']);
    // ...and nothing else went with the damage: its registry row and the
    // workspace it had are still there.
    final db = await second.appDatabase;
    expect((await LibraryRegistry(db).all()).single.path, root.path);
    expect((await second.workspaceSlot.load()).activePath, 'a.md');
    await second.close();
    await second.dispose();

    // A resume opens without the blocking scan, from the last index — and a
    // rebuilt index has no last state: it must not open empty and wait for
    // the reconciliation to fill it.
    indexFileOf(root.path)
        .writeAsStringSync('this is not a sqlite database at all');
    final resumed = LibraryController(
      appDb,
      indexDbFactory: (libraryPath) async => IndexDatabase(
        NativeDatabase.createInBackground(
          indexFileOf(libraryPath),
          setup: indexDatabaseSetup,
        ),
      ),
      indexFileOf: (libraryPath) async => indexFileOf(libraryPath),
      rescanInterval: const Duration(hours: 1),
      resumeReconcileDelay: const Duration(hours: 1),
    );
    await resumed.open(root.path, create: false);
    expect(resumed.phase, LibraryPhase.ready);
    expect(await names(resumed), ['a.md']);
    await resumed.close();
    await resumed.dispose();
  });

  test('a closed session reads no tree at all', () async {
    // The index belongs to the open library, so there is nothing to read
    // before the first open — and the tree UI asks anyway.
    final controller = makeController();
    expect(await controller.tree.children(0), isEmpty);
    expect(await controller.tree.rows(const []), isEmpty);
    expect(await controller.tree.folders(), isEmpty);
    expect(await controller.searchSource, isNull);
    expect(await controller.tagSource, isNull);
    expect(await controller.linkSource, isNull);
    await controller.dispose();
  });

  test(
    'the library has one links object, whoever asks (#842, #846, #847)',
    () async {
      // The mentions, previews and dead links keep caches; a surface that asked
      // for a fresh object each time would never find what another had read.
      final controller = makeController();
      await controller.open(root.path, create: false);

      final first = await controller.linkSource;
      expect(first, isNotNull);
      expect(identical(await controller.linkSource, first), isTrue);

      await controller.close();
      expect(await controller.linkSource, isNull);
      await controller.open(root.path, create: false);
      expect(
        identical(await controller.linkSource, first),
        isFalse,
        reason: 'another open is another library: its own caches',
      );
      await controller.close();
      await controller.dispose();
    },
  );

  test(
    "the links hear of index writes, not of the session's bumps (#867)",
    () async {
      final controller = makeController();
      await controller.open(root.path, create: false);
      final links = (await controller.linkSource)!;
      var heard = 0;
      final sub = links.changes.listen((_) => heard++);
      await Future<void>.delayed(Duration.zero);

      controller.notify();
      await Future<void>.delayed(Duration.zero);
      expect(heard, 0, reason: 'a setting bump writes nothing to the index');

      File(p.join(root.path, 'b.md')).writeAsStringSync('b');
      await controller.rescanNow();
      await Future<void>.delayed(Duration.zero);
      expect(heard, greaterThan(0), reason: 'a note indexed is an index write');

      await sub.cancel();
      await controller.close();
      await controller.dispose();
    },
  );

  test('a disk-originated change moves the revision', () async {
    final controller = makeController();
    await controller.open(root.path, create: false);
    final before = controller.revision;

    File(p.join(root.path, 'b.md')).writeAsStringSync('b');
    await controller.rescanNow();

    expect(controller.revision, greaterThan(before));
    expect(await names(controller), containsAll(<String>['a.md', 'b.md']));

    // A rescan that changes nothing does not move the revision again.
    final quiet = controller.revision;
    await controller.rescanNow();
    expect(controller.revision, quiet);

    await controller.close();
    await controller.dispose();
  });

  test('a note saved while the watch restarts is indexed at once', () async {
    // The watch is fed by the test: its first stream ends, as an inotify
    // limit or a FUSE hiccup ends the OS one, and the next stays open. The
    // periodic rescan is an hour away, so only the watcher's own word can
    // bring the note in.
    // Indexed once already, so this open reads the notes before it returns
    // instead of in a background pass that would find the note by itself.
    final earlier = makeController();
    await earlier.open(root.path, create: false);
    await earlier.close();
    await earlier.dispose();

    final ended = StreamController<WatchChange>();
    final next = StreamController<WatchChange>();
    addTearDown(next.close);
    var opened = 0;
    final controller = LibraryController(
      appDb,
      indexDbFactory: indexDb,
      rescanInterval: const Duration(hours: 1),
      watchSource: (_) => opened++ == 0 ? ended.stream : next.stream,
    );
    await controller.open(root.path, create: false);

    // Saved while nothing watches: no event will ever name it.
    File(p.join(root.path, 'b.md')).writeAsStringSync('b');
    await ended.close();

    await expectConverged(
      () async => (await names(controller)).contains('b.md'),
    );
    expect(opened, 2);
    await controller.close();
    await controller.dispose();
  });

  test('the paths the watcher reports reach the open editors, absolute '
      "like the note's own (#1055)", () async {
    final watched = StreamController<WatchChange>();
    addTearDown(watched.close);
    final controller = LibraryController(
      appDb,
      indexDbFactory: indexDb,
      rescanInterval: const Duration(hours: 1),
      watchSource: (_) => watched.stream,
    );
    await controller.open(root.path, create: false);

    final note = p.join(root.path, 'a.md');
    final heard = controller.externalChanges.first.timeout(
      const Duration(seconds: 5),
    );
    File(note).writeAsStringSync('rewritten by another program');
    watched.add(WatchChange(note));

    final paths = await heard;
    expect(paths, {note});
    // What a note view compares its own path with.
    expect(p.isAbsolute(paths.single), isTrue);
    expect(p.equals(paths.single, p.join(root.path, 'a.md')), isTrue);
    await controller.close();
    await controller.dispose();
  });

  test('a disposed controller never reopens the settings file', () async {
    // A rescan still running when the controller was let go closed the
    // library after it — and reopened the settings file to do it, which
    // came back while the test's folder was being deleted.
    final controller = makeController();
    await controller.open(root.path, create: false);
    await controller.close();
    await controller.dispose();
    final settings = File(p.join(tmp.path, 'niman.db'))..deleteSync();
    await expectLater(controller.appDatabase, throwsStateError);
    expect(settings.existsSync(), isFalse);
  });

  test('treeSort persists and flips the children order', () async {
    final first = makeController();
    await first.open(root.path, create: false);
    File(p.join(root.path, 'b.md')).writeAsStringSync('b');
    File(p.join(root.path, 'c.md')).writeAsStringSync('c');
    await first.rescanNow();

    // Default: directories first, then ascending names.
    expect((await first.tree.children(0)).map((note) => note.name).toList(), [
      'a.md',
      'b.md',
      'c.md',
    ]);

    // Descending flips the name sort (dirs stay first).
    await first.librarySettings.setTreeSort(TreeSort.nameDesc);
    expect(
      (await first.tree.children(
        0,
        sort: TreeSort.nameDesc,
      )).map((n) => n.name).toList(),
      ['c.md', 'b.md', 'a.md'],
    );
    // A later order round-trips as its own id, direction and all (#726).
    await first.librarySettings.setTreeSort(TreeSort.sizeDesc);
    expect(
      (await first.tree.children(
        0,
        sort: TreeSort.sizeDesc,
      )).map((n) => n.name).toList(),
      ['a.md', 'b.md', 'c.md'],
      reason: 'the three size 1, the name breaking ties',
    );
    await first.close();
    await first.dispose();

    // A fresh controller (an app restart) sees the persisted choice.
    final second = makeController();
    await second.open(root.path, create: false);
    expect(await second.librarySettings.treeSort, TreeSort.sizeDesc);
    await second.close();
    await second.dispose();
  });

  test('the folded todo sections persist, Done folded by default', () async {
    final first = makeController();
    await first.open(root.path, create: false);
    expect(await first.librarySettings.todoCollapsedSections, {'done'});

    await first.librarySettings.setTodoCollapsedSections({
      'due.later',
      'priority.A',
    });
    expect(await first.librarySettings.todoCollapsedSections, {
      'due.later',
      'priority.A',
    });
    // Everything open is an answer of its own, not the default again.
    await first.librarySettings.setTodoCollapsedSections(<String>{});
    expect(await first.librarySettings.todoCollapsedSections, isEmpty);
    await first.librarySettings.setTodoCollapsedSections({'done', 'due.none'});
    await first.close();
    await first.dispose();

    final second = makeController();
    await second.open(root.path, create: false);
    expect(await second.librarySettings.todoCollapsedSections, {
      'done',
      'due.none',
    });
    await second.librarySettings.setTodoCollapsedSections(<String>{});
    await second.close();
    await second.dispose();

    final third = makeController();
    await third.open(root.path, create: false);
    expect(await third.librarySettings.todoCollapsedSections, isEmpty);
    await third.close();
    await third.dispose();
  });

  test('deleting a book drops where it was left', () async {
    // #492: the write no longer prunes an absent file on its own, so the
    // deletion has to. The indexer's prune of the deleted path is what the
    // library saw leave, and it takes the reading position with it.
    File(p.join(root.path, 'book.epub')).writeAsBytesSync([0]);
    final controller = makeController();
    await controller.open(root.path, create: false);
    final positions = ReadingPositions(root.path);
    await positions.write('book.epub', const PdfLocation(page: 5));
    expect(await positions.read('book.epub'), const PdfLocation(page: 5));

    await controller.ops!.delete('book.epub');

    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (await positions.read('book.epub') != null) {
      if (DateTime.now().isAfter(deadline)) {
        fail('the deleted book kept its reading position');
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    await controller.close();
    await controller.dispose();
  });

  test('deleting a deck drops its review states', () async {
    // #533: the same rule as for a book — the indexer's prune of the
    // deleted path is what the library saw leave.
    File(p.join(root.path, 'deck.md')).writeAsStringSync('a :: b\n');
    final controller = makeController();
    await controller.open(root.path, create: false);
    final store = ReviewStore(root.path);
    await store.write(
      'deck.md',
      'a',
      ReviewState(
        ef: 2.5,
        interval: 1,
        reps: 1,
        due: DateTime(2026, 10, 15),
        at: DateTime.utc(2026, 10, 14),
      ),
    );
    expect(await store.read('deck.md'), isNotEmpty);

    await controller.ops!.delete('deck.md');

    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while ((await store.read('deck.md')).isNotEmpty) {
      if (DateTime.now().isAfter(deadline)) {
        fail('the deleted deck kept its review states');
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    await controller.close();
    await controller.dispose();
  });

  test('deleting a downloaded book drops where it came from', () async {
    // #1521: the same rule as for a reading position.
    File(p.join(root.path, 'Libri', 'a.epub'))
      ..parent.createSync()
      ..writeAsBytesSync([0]);
    final controller = makeController();
    await controller.open(root.path, create: false);
    final origins = BookOrigins(root.path);
    await origins.record(
      'Libri/a.epub',
      BookOrigin(
        catalogId: 'c1',
        entryId: 'urn:1',
        url: 'https://books.example.org/1.epub',
        at: DateTime.utc(2026, 12, 11),
      ),
    );
    expect(await origins.originOf('Libri/a.epub'), isNotNull);

    // The origins say when they changed: the real event is awaited.
    final dropped = BookOrigins.changes.firstWhere((r) => r == root.path);
    await controller.ops!.delete('Libri/a.epub');
    await dropped.timeout(const Duration(seconds: 60));

    expect(await origins.originOf('Libri/a.epub'), isNull);
    await controller.close();
    await controller.dispose();
  });

  test(
    "a library has its catalogs' books, made and read by nothing until used, "
    'and gone with it (#1521)',
    () async {
      final controller = makeController();
      expect(controller.librarySettings.books, isNull);
      await controller.open(root.path, create: false);
      final books = controller.librarySettings.books!;
      expect(books.root, root.path);
      expect(controller.librarySettings.catalogs, same(books.catalogs));
      // Opening reads and makes nothing of them.
      expect(books.origins.isLoaded, isFalse);
      expect(Directory(p.join(root.path, 'Libri')).existsSync(), isFalse);

      await controller.close();
      expect(controller.librarySettings.books, isNull);
      expect(controller.librarySettings.catalogs, isNull);
      await controller.dispose();
    },
  );
}

final class _BrokenSecrets implements SyncSecretStore {
  @override
  Future<String?> read(String libraryPath) async => null;

  @override
  Future<void> write(String libraryPath, String password) async {}

  @override
  Future<void> delete(String libraryPath) =>
      Future.error(Exception('no keychain'));
}

/// Holds the first statement of every full scan until [_release] completes,
/// and says when it is held.
final class _HoldScan extends QueryInterceptor {
  new(this._release, this._held);

  final Future<void> _release;
  final Completer<void> _held;

  @override
  Future<void> runCustom(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    if (statement.contains('incremental_vacuum')) {
      if (!_held.isCompleted) _held.complete();
      await _release;
    }
    await super.runCustom(executor, statement, args);
  }
}
