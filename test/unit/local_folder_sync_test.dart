// A folder on this device, synced by another tool, behind the sync engine
// (#1493): the loopback server over the folder, and two libraries syncing
// through one.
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
import 'package:niman/src/sync/library_sync_service.dart';
import 'package:niman/src/sync/local/local_destination.dart';
import 'package:niman/src/sync/local/local_folder_server.dart';
import 'package:niman/src/sync/sync_engine.dart';
import 'package:niman/src/sync/sync_report.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/sync/webdav/webdav_client.dart';
import 'package:niman/src/sync/webdav/webdav_failure.dart';
import 'package:niman/src/sync/webdav/webdav_probe.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_sync_secret_store.dart';

final class _Device {
  new _(this.root, this.dbDir, this.index, this.app, this.ops, this.store);

  static Future<_Device> create(String name) async {
    final root = await Directory.current.createTemp('niman_local_$name');
    final dbDir = await Directory.current.createTemp('niman_local_db_$name');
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
  );

  static var _tick = 0;

  Future<void> connect(String folder) =>
      store.saveDestination(libraryPath: path, url: localFolderUrl(folder));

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
    await engine.close();
    await ops.writer.indexed;
    await index.close();
    await app.close();
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory shared;

  setUp(() async {
    shared = await Directory.current.createTemp('niman_local_shared');
  });

  tearDown(() async {
    if (shared.existsSync()) await shared.delete(recursive: true);
  });

  group('the address', () {
    test('a folder is a file: URL, and back', () {
      final url = localFolderUrl(shared.path);
      expect(isLocalFolderUrl('$url'), isTrue);
      expect(p.equals(localFolderPath('$url')!, shared.path), isTrue);
      expect(isLocalFolderUrl('https://nas.local/dav/'), isFalse);
      expect(localFolderPath('https://nas.local/dav/'), isNull);
    });

    test('the service takes a folder address, and nothing half of one', () {
      expect(
        LibrarySyncService.parseUrl('${localFolderUrl(shared.path)}').url,
        isNotNull,
      );
      expect(LibrarySyncService.parseUrl('file:///a?b').url, isNull);
      expect(LibrarySyncService.parseUrl('ftp://nas/').url, isNull);
    });
  });

  group('the server', () {
    late LocalFolderServer server;
    late WebDavClient client;

    setUp(() async {
      server = await LocalFolderServer.start(shared.path);
      client = WebDavClient(
        url: server.url,
        username: localFolderUser,
        password: server.password,
      );
    });

    tearDown(() async {
      client.close();
      await server.close();
    });

    Future<WebDavUpload> put(String path, String text, {String? ifMatch}) {
      final bytes = utf8.encode(text);
      return client.upload(
        path,
        open: () => Stream.value(bytes),
        length: bytes.length,
        ifMatch: ifMatch,
      );
    }

    test('is a server the probe is happy with, files ETags and all', () async {
      final capabilities = await probeWebDav(client);
      expect(capabilities.fileEtags, isTrue);
      expect(capabilities.ifMatch, isTrue);
      expect(capabilities.ifNoneMatch, isTrue);
      expect(capabilities.move, isTrue);
      // A folder has no ETag of its own to skip it by.
      expect(capabilities.collectionEtags, isFalse);
      // The probe's scratch folder is gone.
      expect(shared.listSync(), isEmpty);
    });

    test('writes whole files, lists them and reads them back', () async {
      await client.createFolders('notes');
      final up = await put('notes/a.md', 'hello');
      expect(up.etag, isNotNull);
      expect(
        File(p.join(shared.path, 'notes', 'a.md')).readAsStringSync(),
        'hello',
      );
      // No temporary file is left beside it.
      expect(Directory(p.join(shared.path, 'notes')).listSync().length, 1);

      final listing = await client.list('notes');
      expect([for (final f in listing) f.path], ['notes/a.md']);
      expect(listing.single.size, 5);
      expect(listing.single.etag, up.etag);
      expect(utf8.decode(await client.readBytes('notes/a.md')), 'hello');
    });

    test(
      'a same-size rewrite within the clock resolution is a new ETag',
      () async {
        // A FAT32 stick keeps the time to two seconds: another tool's rewrite
        // of the same size right after the first write carries the same one.
        final file = File(p.join(shared.path, 'a.md'));
        final stamp = DateTime.now().subtract(const Duration(seconds: 1));
        file
          ..writeAsStringSync('aaaa')
          ..setLastModifiedSync(stamp);
        Future<String?> etag() async =>
            (await client.list('')).singleWhere((f) => f.path == 'a.md').etag;

        final first = await etag();
        file
          ..writeAsStringSync('bbbb')
          ..setLastModifiedSync(stamp);
        expect(file.lastModifiedSync(), stamp);
        expect(await etag(), isNot(first));
      },
    );

    test('an old file is read once and keeps its ETag', () async {
      final file = File(p.join(shared.path, 'old.md'))
        ..writeAsStringSync('settled')
        ..setLastModifiedSync(DateTime.now().subtract(const Duration(days: 1)));
      Future<String?> etag() async =>
          (await client.list('')).singleWhere((f) => f.path == 'old.md').etag;

      final first = await etag();
      expect(await etag(), first);
      // And a real edit still moves it: the time moves with it.
      file.writeAsStringSync('settled, then edited');
      expect(await etag(), isNot(first));
    });

    test('refuses a write over a version it did not see', () async {
      final first = await put('a.md', 'one');
      await put('a.md', 'changed by another tool');
      await expectLater(
        put('a.md', 'two', ifMatch: first.etag),
        throwsA(isA<WebDavPrecondition>()),
      );
      expect(
        File(p.join(shared.path, 'a.md')).readAsStringSync(),
        'changed by another tool',
      );
    });

    test('moves and deletes', () async {
      await put('a.md', 'x');
      await client.move('a.md', 'b.md');
      expect(File(p.join(shared.path, 'a.md')).existsSync(), isFalse);
      expect(File(p.join(shared.path, 'b.md')).existsSync(), isTrue);
      expect(await client.delete('b.md'), isTrue);
      expect(shared.listSync(), isEmpty);
    });

    test('asks for its password, and keeps to its folder', () async {
      final credentials = utf8.encode('$localFolderUser:${server.password}');
      final basic = 'Basic ${base64.encode(credentials)}';
      final raw = HttpClient();
      addTearDown(raw.close);
      Future<int> status(String path, {bool auth = true}) async {
        final request = await raw.getUrl(server.url.replace(path: path));
        if (auth) {
          request.headers.set('Authorization', basic);
        }
        final response = await request.close();
        await response.drain<void>();
        return response.statusCode;
      }

      File(p.join(shared.path, 'a.md')).writeAsStringSync('x');
      expect(await status('/dav/a.md', auth: false), 401);
      expect(await status('/dav/a.md'), 200);
      // A client normalizes `..` away, so the request is written by hand.
      File(p.join(shared.parent.path, 'outside.md'))
          .writeAsStringSync('secret');
      addTearDown(
        () => File(p.join(shared.parent.path, 'outside.md')).delete(),
      );
      final socket = await Socket.connect(
        InternetAddress.loopbackIPv4,
        server.url.port,
      );
      socket.write(
        'GET /dav/..%2f..%2foutside.md HTTP/1.1\r\nHost: x\r\n'
        'Authorization: $basic'
        '\r\nConnection: close\r\n\r\n',
      );
      final answer = await utf8.decodeStream(socket);
      expect(answer, isNot(contains('secret')));
      expect(answer, matches(RegExp(r'^HTTP/1\.1 (400|404)')));
      expect(await status('/elsewhere/a.md'), 404);
    });

    test('a folder that is not there is not served', () async {
      await expectLater(
        LocalFolderServer.start(p.join(shared.path, 'nowhere')),
        throwsA(isA<LocalFolderMissing>()),
      );
    });
  });

  group('two libraries through one folder', () {
    late _Device a;
    late _Device b;

    setUp(() async {
      a = await _Device.create('a');
      b = await _Device.create('b');
      await a.connect(shared.path);
      await b.connect(shared.path);
    });

    tearDown(() async {
      await a.close();
      await b.close();
    });

    test('a note travels, is edited, renamed and deleted', () async {
      a.write('Notes/first.md', 'one');
      final first = await a.sync();
      expect(first.aborted, isNull);
      expect(
        File(p.join(shared.path, 'Notes', 'first.md')).existsSync(),
        isTrue,
      );

      await b.sync();
      expect(b.read('Notes/first.md'), 'one');

      b.write('Notes/first.md', 'one, edited on b');
      await b.sync();
      await a.sync();
      expect(a.read('Notes/first.md'), 'one, edited on b');

      File(p.join(a.path, 'Notes', 'first.md')).deleteSync();
      await a.sync();
      expect(
        File(p.join(shared.path, 'Notes', 'first.md')).existsSync(),
        isFalse,
      );
    });

    test('an edit by another tool in the folder reaches the library', () async {
      a.write('x.md', 'from a');
      await a.sync();
      // What Syncthing or Dropbox does when the other device's edit lands.
      File(p.join(shared.path, 'x.md'))
        ..writeAsStringSync('from the other tool')
        ..setLastModifiedSync(DateTime.now().add(const Duration(hours: 1)));
      await a.sync();
      expect(a.read('x.md'), 'from the other tool');
    });

    test(
      'a folder that is not there is a server not reached, and comes back',
      () async {
        a.write('x.md', 'x');
        await a.sync();
        final moved = '${shared.path}-away';
        shared.renameSync(moved);
        addTearDown(() async {
          final away = Directory(moved);
          if (away.existsSync()) away.renameSync(shared.path);
        });

        final report = await a.sync();
        expect(report.aborted, SyncAbort.offline);

        Directory(moved).renameSync(shared.path);
        final again = await a.sync();
        expect(again.aborted, isNull);
      },
    );

    test('a folder never there is offline at the first run', () async {
      final c = await _Device.create('c');
      addTearDown(c.close);
      await c.connect(p.join(shared.path, 'not-yet'));
      final report = await c.sync();
      expect(report.aborted, SyncAbort.offline);
    });
  });
}
