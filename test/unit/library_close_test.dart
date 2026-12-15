// A library that closes ends what still writes to its index before the index
// closes: a scan, a stem pass or a late write used to go on into the closing
// database, cut in the middle of a transaction.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart'
    show
        ApplyInterceptor,
        QueryExecutor,
        QueryInterceptor,
        TransactionExecutor,
        driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/index_work.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/db/stem_state.dart';
import 'package:niman/src/library/file_watcher.dart';
import 'package:niman/src/library/indexing_status.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/shelf/shelf_book_queries.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/fake_sync_secret_store.dart';

/// Watches one index connection: holds a commit for as long as a test asks,
/// and keeps whether the connection closed with a transaction still open.
final class _Connection extends QueryInterceptor {
  int _open = 0;

  /// Transactions begun and ended so far.
  int begun = 0;

  bool closed = false;
  bool cut = false;

  /// Completes when a commit is being held.
  Completer<void>? held;
  Completer<void>? _gate;

  /// Holds the next commit until [release].
  Future<void> holdNextCommit() {
    _gate = Completer<void>();
    return (held = Completer<void>()).future;
  }

  void release() {
    _gate?.complete();
    _gate = null;
  }

  @override
  TransactionExecutor beginTransaction(QueryExecutor parent) {
    _open++;
    begun++;
    return super.beginTransaction(parent);
  }

  @override
  Future<void> commitTransaction(TransactionExecutor inner) async {
    final gate = _gate;
    final held = this.held;
    if (gate != null && held != null && !held.isCompleted) {
      held.complete();
      await gate.future;
    }
    await super.commitTransaction(inner);
    _open--;
  }

  @override
  Future<void> rollbackTransaction(TransactionExecutor inner) async {
    _open--;
    await super.rollbackTransaction(inner);
  }

  @override
  Future<void> close(QueryExecutor inner) {
    closed = true;
    cut = _open > 0;
    return super.close(inner);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const folders = 12;

  late Directory tmp;
  late Directory root;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('niman_close_');
    root = Directory(p.join(tmp.path, 'library'))..createSync();
    for (var i = 0; i < folders; i++) {
      final folder = Directory(p.join(root.path, 'f$i'))..createSync();
      File(p.join(folder.path, 'n$i.md')).writeAsStringSync('the cats $i\n');
    }
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  /// Long enough for a close that does not wait to have closed.
  Future<void> aWhile() =>
      Future<void>.delayed(const Duration(milliseconds: 200));

  Future<int> contentRows(IndexDatabase db) async {
    final row = await db
        .customSelect(
          'SELECT count(*) AS c FROM notes '
          'WHERE is_dir = 0 AND sha256 IS NOT NULL',
        )
        .getSingle();
    return row.read<int>('c');
  }

  group('a library', () {
    late List<_Connection> connections;
    late StreamController<WatchChange> silent;
    late LibraryController controller;

    File indexFile(String libraryPath) =>
        File(p.join(tmp.path, '${p.basename(libraryPath)}.db'));

    setUp(() {
      connections = [];
      silent = StreamController<WatchChange>.broadcast();
      controller = LibraryController(
        () async =>
            AppDatabase(NativeDatabase(File(p.join(tmp.path, 'niman.db')))),
        indexDbFactory: (path) async {
          final connection = _Connection();
          connections.add(connection);
          return IndexDatabase(
            NativeDatabase(indexFile(path)).interceptWith(connection),
          );
        },
        indexFileOf: (path) async => indexFile(path),
        rescanInterval: const Duration(hours: 1),
        resumeReconcileDelay: const Duration(hours: 1),
        watchSource: (_) => silent.stream,
        syncSecrets: FakeSyncSecretStore(),
      );
    });

    tearDown(() async {
      for (final connection in connections) {
        connection.release();
      }
      await controller.dispose();
      await silent.close();
    });

    /// Opens the library and answers once its first content read holds a
    /// transaction open.
    Future<_Connection> openMidRead() async {
      await controller.open(root.path, create: false);
      final connection = connections.single;
      await connection.holdNextCommit();
      expect(IndexingStatus.contentOwed.value, isTrue);
      return connection;
    }

    /// Runs [closing] while [connection]'s scan is inside a transaction:
    /// the database waits for it, and the scan takes no step after it.
    Future<void> expectWaits(
      _Connection connection,
      Future<void> Function() closing,
    ) async {
      var done = false;
      final ending = closing().whenComplete(() => done = true);
      await aWhile();
      expect(connection.closed, isFalse, reason: 'a transaction is open');
      expect(done, isFalse);
      connection.release();
      await ending;
      expect(connection.closed, isTrue);
      expect(connection.cut, isFalse);
    }

    test('closes its index after the step the first read is in, and the '
        'next open reads the rest', () async {
      final connection = await openMidRead();
      await expectWaits(connection, controller.close);

      // It stopped between two steps rather than walk every folder.
      final left = IndexDatabase(NativeDatabase(indexFile(root.path)));
      expect(await contentRows(left), lessThan(folders));
      await left.close();

      await controller.open(root.path, create: false);
      await controller.rescanNow();
      await controller.close();
      final whole = IndexDatabase(NativeDatabase(indexFile(root.path)));
      expect(await contentRows(whole), folders);
      await whole.close();
    });

    test('closes its index after the book the Shelf is writing', () async {
      writeTestEpub(
        p.join(root.path, 'zeno.epub'),
        chapters: [(path: 'c1.xhtml', body: '<p>Trieste.</p>')],
        title: 'Zeno',
      );
      await controller.open(root.path, create: false);
      await controller.rescanNow();
      final connection = connections.single;
      final shelf = controller.librarySettings.shelf!;
      final held = connection.holdNextCommit();
      await shelf.want();
      await held;
      await expectWaits(connection, controller.close);

      final left = IndexDatabase(NativeDatabase(indexFile(root.path)));
      final book = await ShelfBookQueries(left).byPaths(['zeno.epub']);
      expect(book['zeno.epub']!.title, 'Zeno');
      await left.close();
    });

    test(
      'rebuilt while it is read deletes an index nothing writes to',
      () async {
        final connection = await openMidRead();
        await expectWaits(connection, controller.rebuildIndex);
        expect(connections, hasLength(2));
        expect(controller.lastError, isNull);
        await controller.rescanNow();
        await controller.close();
        final whole = IndexDatabase(NativeDatabase(indexFile(root.path)));
        expect(await contentRows(whole), folders);
        await whole.close();
      },
    );

    test('forgotten while it is read leaves no index file', () async {
      final connection = await openMidRead();
      await expectWaits(connection, () => controller.forgetLibrary(root.path));
      final left = [
        for (final entity in tmp.listSync())
          if (p.basename(entity.path).startsWith('library.db'))
            p.basename(entity.path),
      ];
      expect(left, isEmpty);
    });
  });

  group('an indexer', () {
    late _Connection connection;
    late IndexDatabase db;
    late Indexer indexer;

    setUp(() {
      connection = _Connection();
      db = IndexDatabase(NativeDatabase.memory().interceptWith(connection));
      addTearDown(db.close);
      indexer = Indexer(db);
    });

    test('closing stops a scan between two folders, and prunes nothing on '
        'half a walk', () async {
      await indexer.fullScan(root.path);
      // Gone from the first folder walked: a scan that ends prunes it.
      File(p.join(root.path, 'f0', 'n0.md')).deleteSync();
      var steps = 0;
      Future<void>? closing;
      final removed = <String>{};
      indexer
        ..onRemoved = removed.addAll
        // The setup, the root, the first folder: then the library closes.
        ..beforeScanStep = () async {
          if (++steps == 4) closing = indexer.close();
        };
      await indexer.fullScan(root.path);
      await closing;
      expect(steps, lessThan(folders));
      expect(removed, isEmpty);
      expect(await Indexer(db).dao.find('f0/n0.md'), isNotNull);

      final next = Indexer(db)..onRemoved = removed.addAll;
      await next.fullScan(root.path);
      expect(removed, {'f0/n0.md'});
    });

    test(
      'a scan that had ended when the index closed tells what it pruned',
      () async {
        await indexer.fullScan(root.path);
        File(p.join(root.path, 'f0', 'n0.md')).deleteSync();
        Future<void>? closing;
        final removed = <String>{};
        indexer
          ..onRemoved = removed.addAll
          // The setup, the root, the folders and the pairing: what is left is
          // the step that puts the scan's tables away.
          ..beforeScanStep = () async {
            if (await indexer.dao.find('f0/n0.md') == null) {
              closing ??= indexer.close();
            }
          };
        await indexer.fullScan(root.path);
        expect(closing, isNotNull);
        await closing;
        expect(removed, {'f0/n0.md'});
      },
    );

    test('closing stops the stem pass, which loses no note', () async {
      await indexer.setStemLanguages({StemLanguage.italian});
      await indexer.fullScan(root.path);
      expect(await indexer.setStemLanguages({StemLanguage.english}), isTrue);
      Future<void>? closing;
      indexer.onProgress = (_) => closing ??= indexer.close();
      await indexer.restemNotes(root.path);
      expect(closing, isNotNull);
      await closing;
      // A read cut short is not a note no one can read: every digest stays.
      expect(await contentRows(db), folders);
      expect(await StemState(db).pending, isNotNull);

      final next = Indexer(db);
      await next.setStemLanguages({StemLanguage.english});
      await next.restemNotes(root.path);
      expect(await StemState(db).done, 'en');
    });

    test('closing makes the writes asked for before it, and refuses the '
        'ones after', () async {
      await indexer.fullScan(root.path);
      final made = p.join(root.path, 'f1', 'made.md');
      File(made).writeAsStringSync('made\n');
      final write = indexer.applyEvents(root.path, [made]);
      await indexer.close();
      await write;
      expect(await Indexer(db).dao.find('f1/made.md'), isNotNull);

      await expectLater(
        indexer.applyEvents(root.path, [made]),
        throwsStateError,
      );
      final begun = connection.begun;
      await indexer.fullScan(root.path);
      expect(connection.begun, begun, reason: 'no scan starts');
    });

    test(
      'closing ends a first walk, which says the tree is not whole',
      () async {
        final held = connection.holdNextCommit();
        final first = indexer.indexTreeFirst(root.path);
        final failed = expectLater(first, throwsStateError);
        await held;
        final closing = indexer.close();
        connection.release();
        await closing;
        await failed;
      },
    );
  });

  group('IndexWork', () {
    test('waits for a pass beside the lock', () async {
      final work = IndexWork();
      final gate = Completer<void>();
      unawaited(work.pass(() => gate.future));
      var closed = false;
      final closing = work.close().whenComplete(() => closed = true);
      await aWhile();
      expect(work.stopping, isTrue);
      expect(closed, isFalse);
      gate.complete();
      await closing;
    });

    test(
      'waits no longer than it is told for a step that does not end',
      () async {
        final work = IndexWork();
        final gate = Completer<void>();
        final step = work.step(() => gate.future);
        var ran = false;
        final behind = work.step(() async => ran = true);
        final refused = expectLater(behind, throwsStateError);
        await work.close(wait: const Duration(milliseconds: 50));
        gate.complete();
        await step;
        await refused;
        expect(ran, isFalse);
      },
    );

    test('cuts short a read that starts once it is closing', () async {
      final work = IndexWork();
      await work.close();
      expect(
        await work.cancellable((cancel) async => cancel.isCancelled),
        isTrue,
      );
    });
  });
}
