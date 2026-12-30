// What a sync asks of the server, in requests and in time over a link of
// 30 ms, for the four jobs whose cost is round trips and not bytes:
//
//   * a run with nothing to do over 60 folders, on a server with no
//     collection ETags, so that each is listed;
//   * 100 notes edited and sent;
//   * a folder of 100 notes renamed;
//   * a library both sides hold already, met for the first time.
//
// The requests are the same on every machine, so they are what is asserted;
// the time is printed, and has its bar only under `NIMAN_PERF=1`
// (AGENTS.md, #329).
// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 3))
library;

import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/sync/sync_engine.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/sync/webdav/webdav_client.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_sync_secret_store.dart';
import '../fakes/fake_webdav_server.dart';

/// Whether this run holds the bars (AGENTS.md, #329).
final bool _strict = Platform.environment['NIMAN_PERF'] == '1';

const _latency = Duration(milliseconds: 30);

/// A library of its own and the engine that syncs it.
final class _Device {
  new(this.root)
    : index = IndexDatabase(NativeDatabase.memory()),
      app = AppDatabase(NativeDatabase.memory());

  final Directory root;
  final IndexDatabase index;
  final AppDatabase app;

  late final NoteOps ops = NoteOps(
    root: root.path,
    db: index,
    indexer: Indexer(index),
    config: LibraryConfigRepo(root.path),
  );
  late final SyncStore store = SyncStore(app);
  late final SyncEngine engine = SyncEngine(
    root: root.path,
    ops: ops,
    store: store,
    secrets: FakeSyncSecretStore(),
    clientFactory: (destination, _) =>
        WebDavClient(url: Uri.parse(destination.url)),
  );

  static int _tick = 0;

  void write(String path, String text) => File(p.join(root.path, path))
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(text)
    ..setLastModifiedSync(DateTime.now().add(Duration(seconds: ++_tick)));

  Future<void> close() async {
    await ops.writer.indexed;
    await index.close();
    await app.close();
    await root.delete(recursive: true);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('the round trips of a sync', () async {
    final server = await FakeWebDavServer.start()
      ..collectionEtags = false
      ..checksums = true;
    addTearDown(server.close);
    Future<_Device> device() async {
      final made = _Device(
        Directory(
          p.normalize(
            (await Directory.systemTemp.createTemp('niman_trips')).path,
          ),
        ),
      );
      addTearDown(made.close);
      await made.store.saveDestination(
        libraryPath: made.root.path,
        url: server.url,
      );
      return made;
    }

    /// Syncs [of], and answers how many requests it took.
    Future<int> run(String what, _Device of, {int? barMs}) async {
      server
        ..latency = _latency
        ..requests.clear();
      final clock = Stopwatch()..start();
      final report = (await of.engine.run()).report;
      final ms = clock.elapsedMilliseconds;
      server.latency = null;
      final asked = [
        for (final r in server.requests)
          if (!r.path.contains('.niman-probe') && r.method != 'OPTIONS') r,
      ].length;
      print('$what: $asked requests, $ms ms (${report.summary()})');
      expect(report.clean, isTrue, reason: report.summary());
      if (_strict && barMs != null) expect(ms, lessThan(barMs));
      return asked;
    }

    final a = await device();
    for (var i = 0; i < 60; i++) {
      a.write('Folders/$i/note.md', 'folder $i');
    }
    for (var i = 0; i < 100; i++) {
      a.write('Notes/$i.md', 'note $i');
    }
    await a.engine.run();

    final listings = await run('60 folders, nothing to do', a, barMs: 1200);

    for (var i = 0; i < 100; i++) {
      a.write('Notes/$i.md', 'note $i, edited');
    }
    final edits = await run('100 notes edited', a, barMs: 2500);

    Directory(p.join(a.root.path, 'Notes'))
        .renameSync(p.join(a.root.path, 'Renamed'));
    final renamed = await run('a folder of 100 notes renamed', a, barMs: 1500);

    final b = await device();
    for (var i = 0; i < 60; i++) {
      b.write('Folders/$i/note.md', 'folder $i');
    }
    for (var i = 0; i < 100; i++) {
      b.write('Renamed/$i.md', 'note $i, edited');
    }
    final met = await run('160 notes both sides hold', b, barMs: 2500);

    // A listing of each folder, and what the job itself asks for.
    expect(listings, lessThan(80));
    expect(edits - listings, 100);
    expect(renamed - listings, lessThan(10));
    expect(met - listings, lessThan(10));
  });
}
