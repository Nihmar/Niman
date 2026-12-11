// Skipping the remote folders whose collection ETag has not changed (#1492):
// what makes it safe, run against the fake server that can turn collection
// ETags off.
import 'dart:convert';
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
import 'package:niman/src/sync/sync_report.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/sync/webdav/webdav_client.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_sync_secret_store.dart';
import '../fakes/fake_webdav_server.dart';

/// One device: a library, its index and database, an engine on the server.
final class _Device {
  new _(this.root, this.dbDir, this.index, this.app, this.ops, this.store);

  static Future<_Device> create(String name) async {
    final root = await Directory.current.createTemp('niman_skip_$name');
    final dbDir = await Directory.current.createTemp('niman_skip_db_$name');
    final index = IndexDatabase(
      NativeDatabase(File(p.join(dbDir.path, 'index.sqlite'))),
    );
    final app = AppDatabase(NativeDatabase.memory());
    final path = p.normalize(root.path);
    final ops = NoteOps(
      root: path,
      db: index,
      indexer: Indexer(index),
      config: LibraryConfigRepo(path),
    );
    return _Device._(root, dbDir, index, app, ops, SyncStore(app));
  }

  final Directory root;
  final Directory dbDir;
  final IndexDatabase index;
  final AppDatabase app;
  final NoteOps ops;
  final SyncStore store;
  final FakeSyncSecretStore secrets = FakeSyncSecretStore();

  String get path => p.normalize(root.path);

  late final engine = SyncEngine(
    root: path,
    ops: ops,
    store: store,
    secrets: secrets,
    clientFactory: (destination, password) => WebDavClient(
      url: Uri.parse(destination.url),
      username: destination.username,
      password: password,
      timeout: const Duration(seconds: 5),
    ),
  );

  static var _tick = 0;

  Future<void> connect(Uri url) =>
      store.saveDestination(libraryPath: path, url: url);

  void write(String rel, String text) {
    File(p.join(path, rel))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(text)
      ..setLastModifiedSync(DateTime.now().add(Duration(seconds: ++_tick)));
  }

  String? read(String rel) {
    final file = File(p.join(path, rel));
    return file.existsSync() ? file.readAsStringSync() : null;
  }

  Future<SyncReport> sync() async {
    final report = (await engine.run()).report;
    await ops.writer.indexed;
    return report;
  }

  Future<void> close() async {
    await ops.writer.indexed;
    await index.close();
    await app.close();
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late FakeWebDavServer server;
  late _Device a;
  late _Device b;

  setUp(() async {
    server = await FakeWebDavServer.start()
      ..putFile('.keep', const []);
    a = await _Device.create('a');
    b = await _Device.create('b');
    await a.connect(server.url);
    await b.connect(server.url);
  });

  tearDown(() async {
    await a.close();
    await b.close();
    await server.close();
  });

  /// The folders a run PROPFINDed with Depth: 1, as the server saw it.
  Future<List<String>> listed(Future<Object?> Function() run) async {
    final before = server.requests.length;
    await run();
    return [
      for (final request in server.requests.skip(before))
        if (request.method == 'PROPFIND' && request.headers['depth'] == '1')
          Uri.decodeComponent(request.path)
              .replaceFirst('/dav/', '')
              .replaceFirst(RegExp(r'/$'), ''),
    ];
  }

  void seed() {
    a
      ..write('Alpha/one.md', 'one')
      ..write('Alpha/sub/two.md', 'two')
      ..write('Beta/three.md', 'three');
  }

  test('an unchanged library lists its root and nothing else', () async {
    seed();
    await a.sync(); // uploads everything
    await a.sync(); // lists every folder, remembers them
    final folders = await listed(a.sync);
    expect(folders, ['']);
    expect(
      (await a.store.folders.etags(a.path)).keys,
      containsAll(['Alpha', 'Alpha/sub', 'Beta']),
    );
  });

  test('a change deep in one folder lists that path and no other', () async {
    seed();
    await a.sync();
    await b.sync();
    await a.sync();
    await a.sync();

    b.write('Alpha/sub/two.md', 'two, edited on b');
    await b.sync();

    final folders = await listed(a.sync);
    expect(folders.toSet(), {'', 'Alpha', 'Alpha/sub'});
    expect(a.read('Alpha/sub/two.md'), 'two, edited on b');
    // And nothing is lost for the folders it did not list.
    expect(a.read('Beta/three.md'), 'three');
    expect(a.read('Alpha/one.md'), 'one');
  });

  test(
    'a file added in a skipped folder is still found when it changes',
    () async {
      seed();
      await a.sync();
      await b.sync();
      await a.sync();
      await a.sync();

      b.write('Beta/four.md', 'four');
      await b.sync();
      await a.sync();
      expect(a.read('Beta/four.md'), 'four');
      expect(a.read('Alpha/sub/two.md'), 'two');
    },
  );

  test(
    'a folder deleted on the server is forgotten, and walked again',
    () async {
      seed();
      await a.sync();
      await a.sync();
      expect((await a.store.folders.etags(a.path)).keys, contains('Alpha/sub'));

      server.remove('Alpha');
      await a.sync();
      final kept = (await a.store.folders.etags(a.path)).keys;
      expect(kept, isNot(contains('Alpha')));
      expect(kept, isNot(contains('Alpha/sub')));
      expect(kept, contains('Beta'));
    },
  );

  test(
    'a server with no collection ETags lists every folder every run',
    () async {
      server.collectionEtags = false;
      seed();
      await a.sync();
      await a.sync();
      final folders = await listed(a.sync);
      expect(folders.toSet(), {'', 'Alpha', 'Alpha/sub', 'Beta'});
      expect(await a.store.folders.etags(a.path), isEmpty);
    },
  );

  test('another destination takes none of what was remembered', () async {
    seed();
    await a.sync();
    await a.sync();
    expect(await a.store.folders.etags(a.path), isNotEmpty);

    await a.store.saveDestination(
      libraryPath: a.path,
      url: Uri.parse('${server.url}other/'),
    );
    expect(await a.store.folders.etags(a.path), isEmpty);
  });

  test(
    'the listing a folder is remembered with reads back as it was',
    () async {
      seed();
      await a.sync();
      await a.sync();
      final text = await a.store.folders.listing(a.path, 'Alpha');
      final decoded = jsonDecode(text!) as Map<String, Object?>;
      expect(decoded['folders'], ['Alpha/sub']);
      expect(
        [for (final f in decoded['files']! as List<Object?>) (f! as Map)['p']],
        ['Alpha/one.md'],
      );
    },
  );
}
