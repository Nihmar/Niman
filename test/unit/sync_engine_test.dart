import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/bookmark_notes.dart';
import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/core/settings/device_settings_store.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/home/home_action.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/sync_engine.dart';
import 'package:niman/src/sync/sync_failure.dart';
import 'package:niman/src/sync/sync_report.dart';
import 'package:niman/src/sync/sync_step_pool.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/sync/webdav/webdav_client.dart';
import 'package:niman/src/sync/webdav/webdav_probe.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_sync_secret_store.dart';
import '../fakes/fake_webdav_server.dart';
import '../fakes/undetachable_http_client.dart';

/// Counts the connections the test's own isolate opens: the one that stands
/// for the app's. A worker isolate has overrides of its own, so its
/// connections do not count.
final class _ConnectionCounter extends HttpOverrides {
  int opened = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)
        ..connectionFactory = (uri, proxyHost, proxyPort) {
          opened++;
          return Socket.startConnect(uri.host, uri.port);
        };
}

/// One device: its own library folder, index, app database and engine,
/// all pointed at the same server.
final class _Device {
  new _(
    this.root,
    this.dbDir,
    this.index,
    this.app,
    this.ops,
    this.store, {
    this.timeout = const Duration(seconds: 5),
    this.httpClient,
    this.transferConcurrency = kSyncTransferConcurrency,
  }) : secrets = FakeSyncSecretStore();

  static Future<_Device> create(
    String name, {
    Duration timeout = const Duration(seconds: 5),
    HttpClient? httpClient,
    DeviceSettingsStore? device,
    int transferConcurrency = kSyncTransferConcurrency,
  }) async {
    final root = await Directory.current.createTemp('niman_sync_$name');
    final dbDir = await Directory.current.createTemp('niman_sync_db_$name');
    final index = IndexDatabase(
      NativeDatabase(File(p.join(dbDir.path, 'index.sqlite'))),
    );
    final app = AppDatabase(NativeDatabase.memory());
    final path = p.normalize(root.path);
    final ops = NoteOps(
      root: path,
      db: index,
      indexer: Indexer(index),
      config: LibraryConfigRepo(path, device: device),
    );
    return _Device._(
      root,
      dbDir,
      index,
      app,
      ops,
      SyncStore(app),
      timeout: timeout,
      httpClient: httpClient,
      transferConcurrency: transferConcurrency,
    );
  }

  final Directory root;
  final Directory dbDir;
  final IndexDatabase index;
  final AppDatabase app;
  final NoteOps ops;
  final SyncStore store;
  final FakeSyncSecretStore secrets;

  /// How long the engine's client waits for the next chunk of a body.
  final Duration timeout;

  /// The transport the engine's client reaches the server over; null for
  /// a real [HttpClient].
  final HttpClient? httpClient;

  /// How many transfers the engine runs at once.
  final int transferConcurrency;

  String get path => p.normalize(root.path);

  late final engine = SyncEngine(
    root: path,
    ops: ops,
    store: store,
    secrets: secrets,
    transferConcurrency: transferConcurrency,
    clientFactory: (destination, password) => WebDavClient(
      url: Uri.parse(destination.url),
      username: destination.username,
      password: password,
      timeout: timeout,
      httpClient: httpClient,
    ),
  );

  static var _tick = 0;

  Future<void> connect(
    Uri url, {
    String user = '',
    String password = '',
  }) async {
    await store.saveDestination(libraryPath: path, url: url, username: user);
    if (password.isNotEmpty) await secrets.write(path, password);
  }

  /// Writes [text] at [rel] with an mtime no earlier write can share.
  void write(String rel, String text) {
    File(p.join(path, rel))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(text)
      ..setLastModifiedSync(DateTime.now().add(Duration(seconds: ++_tick)));
  }

  /// Writes raw [bytes] at [rel], for a note whose bytes are not valid
  /// UTF-8 and that a [String] write would re-encode.
  void writeBytes(String rel, List<int> bytes) {
    File(p.join(path, rel))
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes)
      ..setLastModifiedSync(DateTime.now().add(Duration(seconds: ++_tick)));
  }

  String? read(String rel) {
    final file = File(p.join(path, rel));
    return file.existsSync() ? file.readAsStringSync() : null;
  }

  void delete(String rel) => File(p.join(path, rel)).deleteSync();

  Future<SyncReport> sync({SyncConfirm? confirm}) async {
    final report = (await engine.run(confirm: confirm)).report;
    await ops.writer.indexed;
    return report;
  }

  Future<SyncReport> quick() async {
    final report = (await engine.run(quick: true)).report;
    await ops.writer.indexed;
    return report;
  }

  Future<void> hint(String rel, SyncOpKind kind, {String? from}) =>
      store.enqueue(path, rel, kind, fromPath: from);

  Future<List<String>> queue() async => [
    for (final op in await store.pendingOps(path))
      '${op.kind} ${op.path} x${op.attempts}',
  ];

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
      ..putFile('.keep', const []); // the folder exists remotely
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

  String remoteText(String path) => utf8.decode(server.file(path)!);

  /// Requests after the capability probe, as `VERB path`.
  List<String> dataRequests() => [
    for (final r in server.requests)
      if (!r.path.contains('.niman-probe')) '${r.method} ${r.path}',
  ];

  test(
    'a first sync uploads and downloads, and a second has nothing to do',
    () async {
      a
        ..write('Notes/Plan.md', 'plan')
        ..write('assets/pic.png', 'png-bytes');
      server.putFile('Remote.md', utf8.encode('from the server'));

      final first = await a.sync();
      expect(first.clean, isTrue, reason: first.summary());
      expect(first.done[SyncActionKind.upload], 2);
      expect(first.done[SyncActionKind.download], 1);
      expect(remoteText('Notes/Plan.md'), 'plan');
      expect(remoteText('assets/pic.png'), 'png-bytes');
      expect(a.read('Remote.md'), 'from the server');
      expect(
        (await a.store.items(a.path)).keys,
        unorderedEquals(['Notes/Plan.md', 'assets/pic.png', 'Remote.md']),
      );
      expect(server.paths.where((x) => x.startsWith('.niman-probe')), isEmpty);
      expect((await a.store.capabilities(a.path))!.fileEtags, isTrue);

      final second = await a.sync();
      expect(second.summary(), 'nothing to do');
      expect((await a.store.destination(a.path))!.lastError, isNull);
    },
  );

  test('a run asks and reads the listings on a worker isolate', () async {
    final counter = _ConnectionCounter();
    final saved = HttpOverrides.current;
    HttpOverrides.global = counter;
    addTearDown(() => HttpOverrides.global = saved);
    a.write('Notes/Plan.md', 'plan');
    await a.sync();
    expect(counter.opened, greaterThan(0), reason: 'the probe is asked here');

    counter.opened = 0;
    server.requests.clear();
    final second = await a.sync();
    expect(second.summary(), 'nothing to do');
    expect(server.requests.map((r) => r.method), contains('PROPFIND'));
    expect(counter.opened, 0, reason: 'nothing of the run was asked here');
  });

  test(
    'an edit travels to the other device, keeping history and the base',
    () async {
      a.write('a.md', 'one');
      await a.sync();
      await b.sync();
      expect(b.read('a.md'), 'one');

      b.write('a.md', 'two');
      final up = await b.sync();
      expect(up.done[SyncActionKind.upload], 1);
      expect(
        server.requests.any(
          (r) => r.method == 'PUT' && r.headers['if-match'] != null,
        ),
        isTrue,
        reason: 'the edit is guarded with If-Match',
      );
      expect(remoteText('a.md'), 'two');

      final down = await a.sync();
      expect(down.done[SyncActionKind.download], 1, reason: down.summary());
      expect(a.read('a.md'), 'two');

      final manifest = await a.ops.noteHistory('a.md');
      final replaced = manifest.versions.where(
        (v) => v.reason == HistoryReason.sync,
      );
      expect(
        await a.ops.readNoteVersion('a.md', replaced.first.number),
        'one',
        reason: 'the text the download replaced is a version',
      );
      final base = manifest.pins[syncBasePin];
      expect(base, isNotNull);
      expect(await a.ops.readNoteVersion('a.md', base!), 'two');
      expect((await a.store.item(a.path, 'a.md'))!.baseVersion, base);
    },
  );

  test('a deletion travels, and lands in the other device trash', () async {
    a
      ..write('gone.md', 'bye')
      ..write('kept.md', 'hi');
    await a.sync();
    await b.sync();

    a.delete('gone.md');
    final report = await a.sync();
    expect(report.done[SyncActionKind.deleteRemote], 1);
    expect(server.exists('gone.md'), isFalse);

    final there = await b.sync();
    expect(there.done[SyncActionKind.trashLocal], 1, reason: there.summary());
    expect(b.read('gone.md'), isNull);
    expect(File(p.join(b.path, '.trash', 'gone.md')).existsSync(), isTrue);
    expect((await b.ops.trashItems()).map((t) => t.originalPath), ['gone.md']);
    expect(await b.store.item(b.path, 'gone.md'), isNull);
    expect(b.read('kept.md'), 'hi');
  });

  test('an edit wins over a deletion on the other device', () async {
    a.write('a.md', 'v1');
    await a.sync();
    await b.sync();

    a.delete('a.md');
    await a.sync();
    b.write('a.md', 'v2 edited');
    final report = await b.sync();
    expect(report.done[SyncActionKind.upload], 1, reason: report.summary());
    expect(remoteText('a.md'), 'v2 edited');

    await a.sync();
    expect(a.read('a.md'), 'v2 edited');
  });

  test(
    'both sides edited differently: a conflict, nothing overwritten',
    () async {
      a.write('a.md', 'base');
      await a.sync();
      await b.sync();

      a.write('a.md', 'mine');
      b.write('a.md', 'theirs');
      await b.sync();
      final report = await a.sync();
      expect(report.conflicts.single.path, 'a.md');
      expect(report.conflicts.single.baseVersion, isNotNull);
      expect(report.clean, isFalse);
      expect(a.read('a.md'), 'mine');
      expect(remoteText('a.md'), 'theirs');
      expect(
        await a.ops.readNoteVersion(
          'a.md',
          report.conflicts.single.baseVersion!,
        ),
        'base',
      );
    },
  );

  test(
    'both sides created the same content: recorded, no transfer back',
    () async {
      a.write('same.md', 'identical');
      b.write('same.md', 'identical');
      await a.sync();
      final report = await b.sync();
      expect(report.conflicts, isEmpty);
      expect(report.done[SyncActionKind.conflict], 1);
      expect(await b.store.item(b.path, 'same.md'), isNotNull);
    },
  );

  Map<String, Object?> jsonOf(String? text) =>
      (jsonDecode(text!) as Map).cast<String, Object?>();

  test(
    'library settings: a key both changed is left to the merge, not a clock',
    () async {
      a.write('.niman/settings.json', '{"historyVersions": 3}');
      await a.sync();
      b.write('.niman/settings.json', '{"historyVersions": 7}');
      final report = await b.sync();
      // Which value is newer is B's clock against the one that wrote the
      // remote file, not a shared one: neither side is written over and
      // the path is reported (#350).
      expect(report.conflicts.single.path, '.niman/settings.json');
      expect(jsonOf(remoteText('.niman/settings.json')), {
        'historyVersions': 3,
      });
      expect(jsonOf(b.read('.niman/settings.json')), {'historyVersions': 7});
    },
  );

  // #350: the remote mtime is the uploading device's clock (X-OC-Mtime),
  // so comparing it with the local mtime let a device running fast decide
  // every conflicted settings key. The clock no longer decides: both
  // sides keep their text and the path is reported.
  test(
    'library settings: a fast clock does not decide a differed key',
    () async {
      server.ocMtime = true; // the server keeps the writer's mtime
      a.write('.niman/settings.json', '{"historyVersions": 3}');
      await a.sync();
      await b.sync();

      b.write('.niman/settings.json', '{"historyVersions": 9}');
      await b.sync(); // B's later edit is on the server
      a.write('.niman/settings.json', '{"historyVersions": 5}');
      // A's clock is an hour fast: by mtimes A's value is the newer one.
      File(p.join(a.path, '.niman/settings.json'))
          .setLastModifiedSync(DateTime.now().add(const Duration(hours: 1)));

      final report = await a.sync();
      expect(report.conflicts.single.path, '.niman/settings.json');
      // Neither the server's 9 nor A's 5 is written over.
      expect(jsonOf(remoteText('.niman/settings.json')), {
        'historyVersions': 9,
      });
      expect(jsonOf(a.read('.niman/settings.json')), {'historyVersions': 5});
    },
  );

  test('library settings changed on two devices keep both changes', () async {
    a.write(
      '.niman/settings.json',
      '{"trashEnabled": true, "historyVersions": 10}',
    );
    await a.sync();
    await b.sync();
    a.write(
      '.niman/settings.json',
      '{"trashEnabled": false, "historyVersions": 10}',
    );
    b.write(
      '.niman/settings.json',
      '{"trashEnabled": true, "historyVersions": 3}',
    );
    await a.sync();
    final report = await b.sync();
    expect(report.conflicts, isEmpty, reason: report.summary());
    final both = {'trashEnabled': false, 'historyVersions': 3};
    expect(jsonOf(b.read('.niman/settings.json')), both);
    expect(jsonOf(remoteText('.niman/settings.json')), both);
    await a.sync();
    expect(jsonOf(a.read('.niman/settings.json')), both);
    expect(
      (await b.store.item(b.path, '.niman/settings.json'))!.baseText,
      b.read('.niman/settings.json'),
      reason: 'the agreement is the next merge base',
    );
  });

  test('the Home changed on two devices keeps both tiles (#535)', () async {
    a.write(
      '.niman/home.json',
      '{"recent": {"kind": "recent", "grid": [0, 0, 1, 2]}, '
          '"pinned": {"kind": "pinned", "grid": [1, 0, 1, 1]}}',
    );
    await a.sync();
    await b.sync();
    a.write(
      '.niman/home.json',
      '{"recent": {"kind": "recent", "grid": [2, 0, 1, 2]}, '
          '"pinned": {"kind": "pinned", "grid": [1, 0, 1, 1]}}',
    );
    b.write(
      '.niman/home.json',
      '{"recent": {"kind": "recent", "grid": [0, 0, 1, 2]}, '
          '"pinned": {"kind": "pinned", "grid": [1, 0, 1, 1], "hidden": true}}',
    );
    await a.sync();
    final report = await b.sync();
    expect(report.conflicts, isEmpty, reason: report.summary());
    final both = {
      'recent': {
        'kind': 'recent',
        'grid': [2, 0, 1, 2],
      },
      'pinned': {
        'kind': 'pinned',
        'grid': [1, 0, 1, 1],
        'hidden': true,
      },
    };
    expect(jsonOf(b.read('.niman/home.json')), both);
    await a.sync();
    expect(jsonOf(a.read('.niman/home.json')), both);
  });

  test('template counters keep the highest on each side', () async {
    a.write('.niman/counters.json', '{"meeting": 2}');
    await a.sync();
    await b.sync();
    a.write('.niman/counters.json', '{"meeting": 5}');
    b.write('.niman/counters.json', '{"meeting": 3, "quest": 1}');
    await a.sync();
    await b.sync();
    final highest = {'meeting': 5, 'quest': 1};
    expect(jsonOf(b.read('.niman/counters.json')), highest);
    expect(jsonOf(remoteText('.niman/counters.json')), highest);
  });

  test('personal words added on two devices end up on both', () async {
    a.write('.niman/dictionary.txt', 'Niman\n');
    await a.sync();
    await b.sync();
    a.write('.niman/dictionary.txt', 'Niman\nWebDAV\n');
    b.write('.niman/dictionary.txt', 'Niman\nKaTeX\n');
    await a.sync();
    final report = await b.sync();
    expect(report.conflicts, isEmpty, reason: report.summary());
    expect(report.changedLocally, contains('.niman/dictionary.txt'));
    expect(b.read('.niman/dictionary.txt'), 'Niman\nKaTeX\nWebDAV\n');
    await a.sync();
    expect(a.read('.niman/dictionary.txt'), 'Niman\nKaTeX\nWebDAV\n');
  });

  test(
    'library settings that do not parse are a conflict, not a take-over',
    () async {
      a.write('.niman/settings.json', '{"historyVersions": 3}');
      await a.sync();
      b.write('.niman/settings.json', '{broken');
      final report = await b.sync();
      expect(report.conflicts, hasLength(1));
      expect(report.conflicts.single.path, '.niman/settings.json');
      // Neither side was replaced: the server keeps A's settings and B keeps
      // the file it wrote.
      expect(remoteText('.niman/settings.json'), '{"historyVersions": 3}');
      expect(b.read('.niman/settings.json'), '{broken');
      // And A does not pull the broken copy over its own good one.
      final after = await a.sync();
      expect(after.conflicts, isEmpty);
      expect(a.read('.niman/settings.json'), '{"historyVersions": 3}');
      expect(remoteText('.niman/settings.json'), '{"historyVersions": 3}');
    },
  );

  test(
    'a broken state file on the server does not replace the local one',
    () async {
      a.write('.niman/settings.json', '{"historyVersions": 3}');
      await a.sync();
      // Another tool leaves a half-written file on the server (#336): the plan
      // is a download, and a download must not go through.
      server.putFile('.niman/settings.json', utf8.encode('{broken'));
      final report = await a.sync();
      expect(report.conflicts, hasLength(1));
      expect(report.conflicts.single.path, '.niman/settings.json');
      expect(a.read('.niman/settings.json'), '{"historyVersions": 3}');
      expect(remoteText('.niman/settings.json'), '{broken');
    },
  );

  test(
    'a broken state file here does not replace the one on the server',
    () async {
      a.write('.niman/settings.json', '{"historyVersions": 3}');
      await a.sync();
      // A hand edit leaves a syntax error: the plan is an upload, and an
      // upload must not go through either — `.niman/` has no history.
      a.write('.niman/settings.json', '{broken');
      final report = await a.sync();
      expect(report.conflicts, hasLength(1), reason: report.summary());
      expect(report.conflicts.single.path, '.niman/settings.json');
      expect(remoteText('.niman/settings.json'), '{"historyVersions": 3}');
      expect(a.read('.niman/settings.json'), '{broken');
    },
  );

  test('library settings deleted on the server are put back', () async {
    a.write('.niman/settings.json', '{"historyVersions": 3}');
    await a.sync();
    server.remove('.niman/settings.json');
    final report = await a.sync();
    expect(report.done[SyncActionKind.trashLocal], isNull);
    expect(a.read('.niman/settings.json'), '{"historyVersions": 3}');
    expect(remoteText('.niman/settings.json'), '{"historyVersions": 3}');
  });

  test('library settings deleted here come back from the server', () async {
    a.write('.niman/settings.json', '{"historyVersions": 3}');
    await a.sync();
    a.delete('.niman/settings.json');
    final report = await a.sync();
    expect(report.done[SyncActionKind.deleteRemote], isNull);
    expect(remoteText('.niman/settings.json'), '{"historyVersions": 3}');
    expect(a.read('.niman/settings.json'), '{"historyVersions": 3}');
  });

  test('files both sides hold alike are told by the server checksum, not '
      'downloaded', () async {
    server.checksums = true;
    a
      ..write('same.md', 'the same')
      ..write('Dir/pic.png', 'png-bytes')
      ..write('other.md', 'as long');
    expect((await a.sync()).clean, isTrue);
    // A file another program left there, with no checksum.
    server.putFile('plain.md', utf8.encode('plain'));
    b
      ..write('same.md', 'the same')
      ..write('Dir/pic.png', 'png-bytes')
      ..write('other.md', 'AS LONG')
      ..write('plain.md', 'plain');
    server.requests.clear();

    final first = await b.sync();
    expect(first.done[SyncActionKind.record], 2, reason: first.summary());
    expect(first.conflicts.single.path, 'other.md');
    expect(
      dataRequests().where((r) => r.startsWith('GET')),
      unorderedEquals(['GET /dav/other.md', 'GET /dav/plain.md']),
    );
    // What was recorded is what a download would have: an edit travels.
    b.write('same.md', 'the same, and more');
    expect((await b.sync()).done[SyncActionKind.upload], 1);
    expect(remoteText('same.md'), 'the same, and more');
  });

  test('a local rename is one MOVE, not a new upload', () async {
    a.write('Old name.md', 'content');
    await a.sync();
    final before = dataRequests().length;
    final file = File(p.join(a.path, 'Old name.md'));
    final mtime = file.lastModifiedSync();
    Directory(p.join(a.path, 'Moved')).createSync();
    file.renameSync(p.join(a.path, 'Moved', 'New name.md'));
    File(p.join(a.path, 'Moved', 'New name.md')).setLastModifiedSync(mtime);

    final report = await a.sync();
    expect(report.done[SyncActionKind.moveRemote], 1, reason: report.summary());
    final after = dataRequests().sublist(before);
    expect(after.where((r) => r.startsWith('MOVE ')), hasLength(1));
    expect(after.where((r) => r.startsWith('PUT ')), isEmpty);
    expect(remoteText('Moved/New name.md'), 'content');
    expect(server.exists('Old name.md'), isFalse);
    expect(await a.store.item(a.path, 'Moved/New name.md'), isNotNull);
    expect(await a.store.item(a.path, 'Old name.md'), isNull);
    expect((await a.sync()).summary(), 'nothing to do');
  });

  group('a folder renamed here', () {
    setUp(() async {
      a
        ..write('Old/one.md', 'one')
        ..write('Old/empty.md', '')
        ..write('Old/also empty.md', '')
        ..write('Old/sub/two.md', 'two')
        ..write('Else.md', 'else');
      expect((await a.sync()).clean, isTrue);
      await b.sync();
    });

    void rename() =>
        Directory(p.join(a.path, 'Old')).renameSync(p.join(a.path, 'New'));

    List<String> sent(String verb) => [
      for (final r in dataRequests())
        if (r.startsWith('$verb ')) r,
    ];

    /// What [report] and the server show once the folder has moved.
    Future<void> hasMoved(SyncReport report) async {
      expect(report.done, {
        SyncActionKind.moveRemote: 4,
      }, reason: report.summary());
      expect(sent('PUT'), isEmpty);
      expect(sent('DELETE'), isEmpty);
      expect(remoteText('New/one.md'), 'one');
      expect(remoteText('New/sub/two.md'), 'two');
      expect(remoteText('New/empty.md'), '');
      expect(server.paths.where((x) => x.endsWith('.md')), hasLength(5));
      expect(
        (await a.store.items(a.path)).keys,
        unorderedEquals([
          'New/one.md',
          'New/empty.md',
          'New/also empty.md',
          'New/sub/two.md',
          'Else.md',
        ]),
      );
      expect((await a.sync()).summary(), 'nothing to do');
      // The base is kept, so an edit of each side still merges.
      expect(
        (await a.store.item(a.path, 'New/one.md'))!.baseVersion,
        isNotNull,
      );
      await b.sync();
      expect(b.read('New/sub/two.md'), 'two');
      expect(b.read('Old/one.md'), isNull);
    }

    test('is one MOVE, with a new file in it sent after', () async {
      rename();
      server.requests.clear();
      final report = await a.sync();
      expect(sent('MOVE'), ['MOVE /dav/Old/']);
      expect(server.exists('Old'), isFalse);
      await hasMoved(report);

      Directory(p.join(a.path, 'New')).renameSync(p.join(a.path, 'Newer'));
      a
        ..write('Newer/three.md', 'three')
        ..write('New/four.md', 'four');
      server.requests.clear();
      final more = await a.sync();
      expect(more.done, {
        SyncActionKind.moveRemote: 4,
        SyncActionKind.upload: 2,
      }, reason: more.summary());
      expect(sent('MOVE'), ['MOVE /dav/New/']);
      expect(remoteText('Newer/three.md'), 'three');
      expect(remoteText('New/four.md'), 'four');
    });

    test('is one MOVE from the queue too', () async {
      rename();
      await a.hint('New', SyncOpKind.moved, from: 'Old');
      server.requests.clear();
      final report = await a.quick();
      expect(sent('MOVE'), ['MOVE /dav/Old/']);
      expect(await a.queue(), isEmpty);
      await hasMoved(report);
    });

    test('is moved file by file where folders cannot be', () async {
      server.refuseFolderMoves = 500;
      // Probed so, and then found out: the server has changed since.
      for (final known in [true, false]) {
        final caps = (await a.store.capabilities(a.path))!;
        await a.store.setCapabilities(
          a.path,
          WebDavCapabilities.fromJson({
            ...caps.toJson(),
            'folderMove': !known,
          })!,
        );
        if (known) {
          rename();
          server.requests.clear();
          final report = await a.sync();
          expect(sent('MOVE'), hasLength(4));
          await hasMoved(report);
          continue;
        }
        Directory(p.join(a.path, 'New')).renameSync(p.join(a.path, 'Newer'));
        server.requests.clear();
        final report = await a.sync();
        expect(report.done, {SyncActionKind.moveRemote: 4});
        expect(sent('MOVE'), hasLength(5));
        expect((await a.sync()).summary(), 'nothing to do');
      }
    });

    test('leaves where it is what another device put in it', () async {
      server.putFile('Old/theirs.md', utf8.encode('theirs'));
      rename();
      server.requests.clear();
      final report = await a.sync();
      expect(report.clean, isTrue, reason: report.summary());
      expect(sent('MOVE'), hasLength(4));
      expect(remoteText('Old/theirs.md'), 'theirs');
      expect(a.read('Old/theirs.md'), 'theirs');
    });

    test('keeps a rewrite that lands during the run', () async {
      rename();
      var listings = 0;
      server.beforeAnswer = (request) {
        // The second listing of the folder is the look before the move.
        if (request.method != 'PROPFIND' || request.path != '/dav/Old/') return;
        if (++listings == 2) {
          server.putFile('Old/one.md', utf8.encode('one, on the NAS'));
        }
      };
      final report = await a.sync();
      server.beforeAnswer = null;
      expect(listings, greaterThanOrEqualTo(2));
      expect(report.skipped, ['New/one.md'], reason: report.summary());
      expect(remoteText('Old/one.md'), 'one, on the NAS');
      await a.sync();
      expect([a.read('Old/one.md'), a.read('New/one.md')], contains('one'));
      expect([
        a.read('Old/one.md'),
        a.read('New/one.md'),
      ], contains('one, on the NAS'));
    });

    test('takes for a change one written as the folder goes', () async {
      rename();
      server.beforeAnswer = (request) {
        if (request.method != 'MOVE') return;
        // As long as what was there, and a minute later.
        final clock = server.clock;
        server
          ..clock = (() => clock().add(const Duration(minutes: 1)))
          ..putFile('Old/one.md', utf8.encode('ONE'))
          ..clock = clock;
      };
      await a.sync();
      server.beforeAnswer = null;
      expect(remoteText('New/one.md'), 'ONE');
      final next = await a.sync();
      expect(next.done, {SyncActionKind.download: 1}, reason: next.summary());
      expect(a.read('New/one.md'), 'ONE');
    });

    test('that is gone there does not say folders cannot be moved', () async {
      rename();
      var listings = 0;
      server.beforeAnswer = (request) {
        if (request.method != 'PROPFIND' || request.path != '/dav/Old/') return;
        if (++listings == 2) server.remove('Old');
      };
      await a.sync();
      server.beforeAnswer = null;
      expect((await a.store.capabilities(a.path))!.folderMove, isTrue);
      await a.sync();
      await a.sync();
      expect(a.read('New/one.md'), 'one');
      expect(remoteText('New/one.md'), 'one');
    });

    test('that moved with no answer is settled by the next run', () async {
      rename();
      server.beforeAnswer = (request) {
        // The folder has moved, and nothing more is heard.
        if (request.method == 'PROPFIND' && request.path == '/dav/New/') {
          server.failNext(503, count: 50);
        }
      };
      final report = await a.sync();
      server
        ..beforeAnswer = null
        ..clearFailures();
      expect(report.clean, isFalse);
      expect(server.exists('New/one.md'), isTrue);

      server.requests.clear();
      for (var run = 0; run < 2; run++) {
        await a.sync();
      }
      expect(sent('PUT'), isEmpty);
      expect((await a.sync()).summary(), 'nothing to do');
      expect(a.read('New/one.md'), 'one');
      expect(remoteText('New/sub/two.md'), 'two');
      expect(server.exists('Old'), isFalse);
    });
  });

  // #163: a server that answers a PROPFIND for a missing file with a 207
  // holding a 404 made every new file look taken on the server, and the
  // upload was skipped on every run, forever.
  test(
    'a new file uploads to a server that answers "missing" with a 207',
    () async {
      // Without preconditions the run looks before each PUT, as that
      // session's server made it.
      server
        ..missingAsMultistatus = true
        ..preconditions = false;
      a
        ..write('.niman/settings.json', '{"lineNumbers": true}')
        ..write('New.md', 'new');
      final report = await a.sync();
      expect(report.clean, isTrue, reason: report.summary());
      expect(report.skipped, isEmpty);
      expect(remoteText('.niman/settings.json'), '{"lineNumbers": true}');
      expect(remoteText('New.md'), 'new');
    },
  );

  // A server (or its proxy) that leaves dot entries out of a folder listing
  // but serves them by path: the scan never saw `.niman/`, the look before the
  // PUT found `.niman/settings.json`, and the upload was skipped as "changed
  // during the sync" on every run — reported as failing, N runs in a row.
  test(
    'library settings sync on a server whose listing hides dot folders',
    () async {
      server
        ..hideDotEntries = true
        ..preconditions = false;
      a.write('.niman/settings.json', '{"historyVersions": 3}');
      var report = await a.sync();
      expect(report.skipped, isEmpty, reason: report.summary());
      expect(remoteText('.niman/settings.json'), '{"historyVersions": 3}');

      b.write(
        '.niman/settings.json',
        '{"historyVersions": 3, "lineNumbers": true}',
      );
      report = await b.sync();
      expect(report.skipped, isEmpty, reason: report.summary());
      // The settings merge key by key and are written back formatted: the
      // JSON is what they agree on, not the bytes.
      expect(jsonOf(remoteText('.niman/settings.json')), {
        'historyVersions': 3,
        'lineNumbers': true,
      });

      report = await a.sync();
      expect(report.skipped, isEmpty, reason: report.summary());
      expect(jsonOf(a.read('.niman/settings.json')), {
        'historyVersions': 3,
        'lineNumbers': true,
      });
      expect((await a.sync()).summary(), 'nothing to do');
      expect((await b.sync()).summary(), 'nothing to do');
    },
  );

  // The walk asks for the state files by name when the listing hides their
  // folder. Finding the first made the folder count as listed, so the others
  // were never asked for: each read as gone from the server, was planned as an
  // upload, and was skipped by the look before the PUT, on every run.
  test('every library state file is found on a server whose listing hides dot '
      'folders', () async {
    server
      ..hideDotEntries = true
      ..preconditions = false;
    const reading = '.niman/reading.json';
    const home = '.niman/home.json';
    a
      ..write('.niman/settings.json', '{"historyVersions": 3}')
      ..write(reading, '{"Books/a.epub": {"at": 1, "progress": 0.1}}')
      ..write(home, '{"tiles": {}}');
    expect((await a.sync()).skipped, isEmpty);

    final again = await a.sync();
    expect(again.skipped, isEmpty, reason: again.summary());
    expect(again.summary(), 'nothing to do');

    // A device that has a copy of its own of one, and none of the other.
    b.write(home, '{"tiles": {}}');
    final other = await b.sync();
    expect(other.skipped, isEmpty, reason: other.summary());
    expect(b.read(reading), a.read(reading));
    expect((await b.sync()).summary(), 'nothing to do');
  });

  // #723: a note rewritten while the run reads it — after the scan hashed
  // it, with the same size and the same mtime, so the state guard cannot
  // tell — must not be recorded as if the planned bytes had gone up. What
  // the upload sent is what the row would describe, and it is not the plan.
  test('a rewrite inside the upload is skipped, not recorded', () async {
    a.write('a.md', 'one');
    final file = File(p.join(a.root.path, 'a.md'));
    final before = file.statSync();
    var rewritten = false;
    final report = (await a.engine.run(
      onProgress: (stage, _, _) {
        if (stage != SyncStage.applying || rewritten) return;
        rewritten = true;
        file
          ..writeAsStringSync('two')
          ..setLastModifiedSync(before.modified);
      },
    )).report;

    expect(rewritten, isTrue);
    expect(report.skipped, ['a.md'], reason: report.summary());
    expect(
      report.done[SyncActionKind.upload],
      isNull,
      reason: 'the upload of the planned bytes was not recorded',
    );
    // The server holds the bytes that were read; no row claims they are
    // the plan, so the next run decides the path again.
    expect(remoteText('a.md'), 'two');
    expect(await a.store.items(a.path), isEmpty, reason: 'no row recorded');
  });

  // A weak ETag cannot carry If-Match, so the client drops it: an upload
  // planned as guarded by one went out with no guard and no look first,
  // and wrote over a rewrite made while the plan was applied.
  test('with weak ETags a rewrite during the run is not overwritten', () async {
    server.weakEtags = true;
    a.write('a.md', 'one');
    await a.sync();
    expect((await a.store.capabilities(a.path))!.ifMatch, isTrue);
    a.write('a.md', 'two, from here');

    var rewritten = false;
    final report = (await a.engine.run(
      onProgress: (stage, _, _) {
        if (stage == SyncStage.applying && !rewritten) {
          rewritten = true;
          server.putFile('a.md', utf8.encode('three, from elsewhere'));
        }
      },
    )).report;
    await a.ops.writer.indexed;
    expect(
      report.done[SyncActionKind.upload],
      isNull,
      reason: report.summary(),
    );
    expect(report.skipped, ['a.md']);
    expect(remoteText('a.md'), 'three, from elsewhere');
  });

  group('a bare server (no ETags, no preconditions, no MOVE)', () {
    setUp(() {
      server
        ..etags = false
        ..collectionEtags = false
        ..preconditions = false
        ..supportMove = false;
    });

    test('a resolution still sees the server move on', () async {
      a.write('a.md', 'base');
      await a.sync();
      await b.sync();
      a.write('a.md', 'mine');
      b.write('a.md', 'theirs');
      await b.sync();
      expect((await a.sync()).conflicts.single.path, 'a.md');
      final shown = await a.engine.conflictTexts('a.md');
      expect(shown.remoteEtag, isNull);
      b.write('a.md', 'theirs, later');
      await b.sync();
      await expectLater(
        a.engine.resolveConflict('a.md', keepLocal: true, shown: shown),
        throwsA(isA<SyncFailure>().having((f) => f.moved, 'moved', isTrue)),
      );
      expect(remoteText('a.md'), 'theirs, later');
    });

    test('edits and deletions still travel both ways', () async {
      a
        ..write('a.md', 'one')
        ..write('b.md', 'bee');
      expect((await a.sync()).clean, isTrue);
      expect((await b.sync()).clean, isTrue);
      expect(b.read('a.md'), 'one');

      b
        ..write('a.md', 'two, longer')
        ..delete('b.md');
      final report = await b.sync();
      expect(report.clean, isTrue, reason: report.summary());
      // Without If-Match every write is checked with a PROPFIND first.
      final puts = server.requests.where(
        (r) => r.method == 'PUT' && !r.path.contains('.niman-probe'),
      );
      expect(puts, isNotEmpty);
      expect(puts.every((r) => r.headers['if-match'] == null), isTrue);

      final back = await a.sync();
      expect(back.clean, isTrue, reason: back.summary());
      expect(a.read('a.md'), 'two, longer');
      expect(a.read('b.md'), isNull);
    });

    test('a same-second rewrite of equal size is caught by hashing', () async {
      a.write('a.md', 'aaa');
      await a.sync();
      final row = (await a.store.item(a.path, 'a.md'))!;
      expect(row.remoteUnverified, isTrue, reason: 'uploaded this second');

      // Another device rewrites it in the same second, same size.
      server.putFile('a.md', utf8.encode('bbb'));
      final report = await a.sync();
      expect(report.done[SyncActionKind.download], 1, reason: report.summary());
      expect(a.read('a.md'), 'bbb');
    });

    // #350: with no ETags a same-second rewrite of the same size leaves
    // every field of the listing equal, so the look before the write read
    // it as unchanged and the DELETE destroyed the other device's edit.
    test('a same-second rewrite is not destroyed by a DELETE', () async {
      // One frozen second for every write: the rewrite below cannot move
      // the mtime, and there is no ETag to tell it apart either.
      server.clock = () => DateTime.utc(2026, 9, 27, 12);

      a.write('a.md', 'aaa');
      await a.sync();
      a.delete('a.md');

      // Another device rewrites the same three bytes while the plan is
      // being applied.
      var rewritten = false;
      final report = (await a.engine.run(
        onProgress: (stage, _, _) {
          if (stage == SyncStage.applying && !rewritten) {
            rewritten = true;
            server.putFile('a.md', utf8.encode('bbb'));
          }
        },
      )).report;
      await a.ops.writer.indexed;
      expect(
        report.done[SyncActionKind.deleteRemote],
        isNull,
        reason: report.summary(),
      );
      expect(report.skipped, ['a.md']);
      expect(remoteText('a.md'), 'bbb', reason: 'the rewrite is still there');
    });

    // The guard before a merge upload judged the doubt by the agreed row,
    // which describes the remote the merge replaces, not the one it was
    // built from: a row recorded long ago reads as verified, and a
    // same-second rewrite after the merge's download was written over.
    test('a same-second rewrite is not destroyed by a merge', () async {
      var now = DateTime.utc(2026, 9, 27, 12);
      server.clock = () => now;
      String note(String first) => '# Title\n$first\ntwo\nthree\n';

      a.write('note.md', note('one'));
      expect((await a.sync()).clean, isTrue);
      now = now.add(const Duration(minutes: 1));
      // Hashed and recorded again, a minute on: the row is verified now.
      expect((await a.sync()).clean, isTrue);
      final row = (await a.store.item(a.path, 'note.md'))!;
      expect(row.remoteUnverified, isFalse);
      expect((await b.sync()).clean, isTrue);

      // One frozen second: B's edit and the rewrite below share it.
      now = now.add(const Duration(minutes: 1));
      b.write('note.md', note('ONE'));
      expect((await b.sync()).clean, isTrue);
      a.write('note.md', '# Title\none\ntwo\nthree, mine\n');

      // Another device rewrites B's line, same size, once A has downloaded
      // the copy its merge is built from.
      var fetched = false;
      var rewritten = false;
      server.beforeAnswer = (request) {
        if (!request.path.endsWith('/note.md')) return;
        if (request.method == 'GET') fetched = true;
        if (request.method == 'PROPFIND' && fetched && !rewritten) {
          rewritten = true;
          server.putFile('note.md', utf8.encode(note('Uno')));
        }
      };
      final report = await a.sync();
      expect(rewritten, isTrue);
      expect(report.skipped, ['note.md'], reason: report.summary());
      expect(remoteText('note.md'), note('Uno'), reason: 'the rewrite stays');
      expect(a.read('note.md'), '# Title\none\ntwo\nthree, mine\n');
    });

    // #495: the merge's fetch left the remote body in a temp next to the
    // note, and the guard stopping the upload (`_ChangedDuringSync`, after
    // the download) threw past every delete: one more
    // `.note.md.niman-tmp-sync-<µs>` in the library folder on each retry,
    // until the next open's sweep.
    test('a merge the guard stops leaves no fetched temp behind', () async {
      var now = DateTime.utc(2026, 9, 27, 12);
      server.clock = () => now;
      String note(String first) => '# Title\n$first\ntwo\nthree\n';
      List<String> temps() => [
        for (final entry in a.root.listSync())
          if (p.basename(entry.path).contains('niman-tmp-sync')) entry.path,
      ];

      a.write('note.md', note('one'));
      expect((await a.sync()).clean, isTrue);
      now = now.add(const Duration(minutes: 1));
      expect((await a.sync()).clean, isTrue);
      expect((await b.sync()).clean, isTrue);

      now = now.add(const Duration(minutes: 1));
      b.write('note.md', note('ONE'));
      expect((await b.sync()).clean, isTrue);
      a.write('note.md', '# Title\none\ntwo\nthree, mine\n');

      // Another device rewrites B's line once A has downloaded the copy
      // its merge is built from.
      var fetched = false;
      var rewritten = false;
      server.beforeAnswer = (request) {
        if (!request.path.endsWith('/note.md')) return;
        if (request.method == 'GET') fetched = true;
        if (request.method == 'PROPFIND' && fetched && !rewritten) {
          rewritten = true;
          server.putFile('note.md', utf8.encode(note('Uno')));
        }
      };
      final stopped = await a.sync();
      expect(rewritten, isTrue);
      expect(stopped.skipped, ['note.md'], reason: stopped.summary());
      expect(
        temps(),
        isEmpty,
        reason: 'the temp the merge fetched goes when the merge stops',
      );
      expect(a.read('note.md'), '# Title\none\ntwo\nthree, mine\n');

      // With nothing rewriting the remote, the merge goes through and
      // still consumes the temp.
      server.beforeAnswer = null;
      final merged = await a.sync();
      expect(merged.merged, ['note.md'], reason: merged.summary());
      expect(temps(), isEmpty, reason: 'the temp is consumed by the merge');
      expect(a.read('note.md'), '# Title\nUno\ntwo\nthree, mine\n');
      expect(remoteText('note.md'), '# Title\nUno\ntwo\nthree, mine\n');
    });

    // #1613: two devices rewrote the same card. Neither text is lost, and the
    // run says which whiteboard has two cards to look at.
    test('a whiteboard text rewritten twice is kept twice, and said', () async {
      String board(String text, {int x = 0}) =>
          '\uFEFF{\n\t"nodes":[\n\t\t'
          '{"id":"a","type":"text","text":"$text",'
          '"x":$x,"y":0,"width":200,"height":80}\n'
          '\t],\n\t"edges":[]\n}\n';
      a.write('Plan.canvas', board('one'));
      expect((await a.sync()).clean, isTrue);
      expect((await a.sync()).clean, isTrue);
      expect((await b.sync()).clean, isTrue);

      // A card moved here and its text changed there: nothing to say.
      b.write('Plan.canvas', board('two'));
      expect((await b.sync()).clean, isTrue);
      a.write('Plan.canvas', board('one', x: 40));
      final quiet = await a.sync();
      expect(quiet.merged, ['Plan.canvas'], reason: quiet.summary());
      expect(quiet.keptTwice, isEmpty);
      // Byte for byte, the byte order mark too.
      expect(server.file('Plan.canvas'), utf8.encode(board('two', x: 40)));
      expect((await b.sync()).clean, isTrue);

      b.write('Plan.canvas', board('two, there', x: 40));
      expect((await b.sync()).clean, isTrue);
      a.write('Plan.canvas', board('two, here!', x: 40));
      final report = await a.sync();
      expect(report.clean, isTrue, reason: report.summary());
      expect(report.merged, ['Plan.canvas']);
      expect(report.keptTwice, ['Plan.canvas']);
      final merged = remoteText('Plan.canvas');
      expect(merged, allOf(contains('two, there'), contains('two, here!')));
      expect(a.read('Plan.canvas'), merged);
    });

    test('a rename becomes delete + upload', () async {
      a.write('x.md', 'x');
      await a.sync();
      File(p.join(a.path, 'x.md')).renameSync(p.join(a.path, 'y.md'));
      final report = await a.sync();
      expect(report.clean, isTrue, reason: report.summary());
      expect(server.exists('x.md'), isFalse);
      expect(remoteText('y.md'), 'x');
    });
  });

  group('safety', () {
    test(
      'an emptied remote does not empty the library without a yes',
      () async {
        for (var i = 0; i < 12; i++) {
          a.write('n$i.md', 'note $i');
        }
        await a.sync();
        for (var i = 0; i < 12; i++) {
          server.remove('n$i.md');
        }

        final refused = await a.sync();
        expect(refused.aborted, SyncAbort.notConfirmed);
        expect(a.read('n0.md'), 'note 0');

        var asked = false;
        final confirmed = await a.sync(
          confirm: (plan, {required firstSync}) async {
            asked = true;
            expect(firstSync, isFalse);
            expect(plan.looksLikeMassDeletion, isTrue);
            return true;
          },
        );
        expect(asked, isTrue);
        expect(confirmed.done[SyncActionKind.trashLocal], 12);
        expect(a.read('n0.md'), isNull);
      },
    );

    test('of files deleted elsewhere, one edited meanwhile stays', () async {
      for (var i = 0; i < 12; i++) {
        a.write('n$i.md', 'note $i');
      }
      await a.sync();
      for (var i = 0; i < 12; i++) {
        server.remove('n$i.md');
      }

      final report = await a.sync(
        confirm: (plan, {required firstSync}) async {
          a.write('n2.md', 'edited after the plan was made');
          return true;
        },
      );

      expect(report.done[SyncActionKind.trashLocal], 11);
      expect(report.skipped, ['n2.md']);
      expect(a.read('n1.md'), isNull);
      expect(a.read('n3.md'), isNull);
      expect(a.read('n2.md'), 'edited after the plan was made');
    });

    test('files that only changed date are recorded, one edited meanwhile is '
        'left for the next run', () async {
      for (var i = 0; i < 5; i++) {
        a.write('n$i.md', 'note $i');
      }
      await a.sync();
      final before = await a.store.items(a.path);
      final later = DateTime(2030, 1, 2, 3, 4, 6);
      for (var i = 0; i < 5; i++) {
        File(p.join(a.path, 'n$i.md')).setLastModifiedSync(later);
      }
      // Its upload is where the plan is made and nothing is recorded yet.
      a.write('a-first.md', 'new');
      server.beforeAnswer = (request) {
        if (request.method == 'PUT' && request.path.endsWith('a-first.md')) {
          a.write('n2.md', 'edited after the plan was made');
        }
      };

      final report = await a.sync();
      server.beforeAnswer = null;

      expect(report.done[SyncActionKind.record], 4);
      expect(report.skipped, ['n2.md']);
      final rows = await a.store.items(a.path);
      for (final name in ['n0.md', 'n1.md', 'n3.md', 'n4.md']) {
        expect(rows[name]!.localMtimeMs, later.millisecondsSinceEpoch);
        expect(rows[name]!.baseVersion, before[name]!.baseVersion);
      }
      expect(rows['n2.md'], before['n2.md'], reason: 'not agreed on');
      expect((await a.sync()).clean, isTrue);
      expect(remoteText('n2.md'), 'edited after the plan was made');
    });

    test('a first sync asks, and a refusal touches nothing', () async {
      a.write('a.md', 'local');
      final report = await a.sync(
        confirm: (plan, {required firstSync}) async {
          expect(firstSync, isTrue);
          expect(plan.count(SyncActionKind.upload), 1);
          return false;
        },
      );
      expect(report.aborted, SyncAbort.notConfirmed);
      expect(server.exists('a.md'), isFalse);
    });

    test(
      'a missing remote folder aborts instead of reading as empty',
      () async {
        a.write('a.md', 'x');
        await a.sync();
        await a.store.saveDestination(
          libraryPath: a.path,
          url: server.url.resolve('missing/'),
        );
        final report = await a.sync();
        expect(report.aborted, isNotNull);
        expect(a.read('a.md'), 'x');
      },
    );

    test('no destination, no password, wrong password, no server', () async {
      final lone = await _Device.create('lone');
      addTearDown(lone.close);
      expect((await lone.sync()).aborted, SyncAbort.notConfigured);

      await lone.connect(server.url, user: 'ale');
      expect((await lone.sync()).aborted, SyncAbort.missingPassword);

      server.credentials = (user: 'ale', password: 'right');
      await lone.secrets.write(lone.path, 'wrong');
      final denied = await lone.sync();
      expect(denied.aborted, SyncAbort.authentication);
      expect(
        (await lone.store.destination(lone.path))!.lastError,
        contains('authentication'),
      );

      await lone.secrets.write(lone.path, 'right');
      expect((await lone.sync()).aborted, isNull);

      await server.close();
      final offline = await lone.sync();
      expect(offline.aborted, SyncAbort.offline);
      server = await FakeWebDavServer.start(); // for tearDown
    });

    // #1162: the row an upload records came from the listing after the
    // PUT, so another device's write landing between the two was recorded
    // as agreed — and this device's next edit went over it unasked.
    test(
      'a write landing between the PUT and its listing stays a conflict',
      () async {
        String note(String line) => '# Plan\n$line\nship it\n';
        // Weak ETags: the answer to the PUT is not enough, and it is listed.
        server.weakEtags = true;
        a.write('note.md', note('test it'));
        expect((await a.sync()).clean, isTrue);

        a.write('note.md', note('test it here'));
        var put = false;
        var rewritten = false;
        server.beforeAnswer = (request) {
          if (!request.path.endsWith('/note.md')) return;
          if (request.method == 'PUT') put = true;
          if (request.method == 'PROPFIND' && put && !rewritten) {
            rewritten = true;
            server.putFile('note.md', utf8.encode(note('test it on the NAS')));
          }
        };
        final report = await a.sync();
        server.beforeAnswer = null;
        expect(rewritten, isTrue);
        expect(report.skipped, ['note.md'], reason: report.summary());

        a.write('note.md', note('test it on the phone'));
        final next = await a.sync();
        expect(next.conflicts.single.path, 'note.md', reason: next.summary());
        expect(remoteText('note.md'), note('test it on the NAS'));
      },
    );

    test('an upload whose answer has the ETag is not listed again, and a '
        'write right after it is still seen', () async {
      a.write('note.md', '# Plan\ntest it\nship it\n');
      expect((await a.sync()).clean, isTrue);
      final caps = (await a.store.capabilities(a.path))!;
      expect(caps.putEtags, isTrue);

      a.write('note.md', '# Plan\ntest it here\nship it\n');
      server.requests.clear();
      expect((await a.sync()).done[SyncActionKind.upload], 1);
      expect(
        [
          for (final r in server.requests)
            if (r.path.endsWith('note.md')) r.method,
        ],
        ['PUT'],
      );
      expect((await a.sync()).summary(), 'nothing to do');

      // Another device's write, before anything here listed the file again.
      a.write('note.md', '# Plan\ntest it on the desk\nship it\n');
      expect((await a.sync()).clean, isTrue);
      server.putFile(
        'note.md',
        utf8.encode('# Plan\ntest it on the NAS\nship it\n'),
      );
      a.write('note.md', '# Plan\ntest it on the phone\nship it\n');
      final next = await a.sync();
      expect(next.conflicts.single.path, 'note.md', reason: next.summary());
      expect(remoteText('note.md'), contains('on the NAS'));
    });

    test('a new file is listed once where the server has file ids', () async {
      server.fileIds = true;
      a.write('note.md', 'one');
      expect((await a.sync()).clean, isTrue);
      expect((await a.store.item(a.path, 'note.md'))!.remoteFileId, isNotNull);
      a.write('note.md', 'two');
      server.requests.clear();
      await a.sync();
      expect(dataRequests().where((r) => r.endsWith('note.md')), [
        'PUT /dav/note.md',
      ]);
      expect((await a.store.item(a.path, 'note.md'))!.remoteFileId, isNotNull);
    });

    test('a failing file is reported and the others still sync', () async {
      a.write('a.md', 'a');
      await a.sync();
      a
        ..write('a.md', 'a2')
        ..write('b.md', 'b');
      // The first PUT of the run answers 507; the rest go through.
      server.failPutsTo('a.md', 507);
      final report = await a.sync();
      expect(report.failures.single.path, 'a.md');
      expect(remoteText('b.md'), 'b');
      expect(report.aborted, isNull);
      expect((await a.store.destination(a.path))!.lastError, contains('a.md'));

      final retry = await a.sync();
      expect(retry.clean, isTrue, reason: retry.summary());
      expect(remoteText('a.md'), 'a2');
    });

    test('an upload the server drops fails alone while it answers the rest '
        '(#617)', () async {
      a.write('a.md', 'a');
      await a.sync();
      // Past its limit the server closes the connection under the PUT,
      // and answers every other request.
      server.maxPutBytes = 1000;
      a
        ..write('big.md', 'x' * 5000)
        ..write('b.md', 'b');
      final report = await a.sync();
      expect(report.aborted, isNull, reason: report.summary());
      expect(report.failures.single.path, 'big.md');
      expect(
        report.failures.single.error,
        allOf(
          contains('PUT big.md'),
          contains('may limit the size of uploads'),
        ),
      );
      expect(remoteText('b.md'), 'b');
      expect(
        (await a.store.destination(a.path))!.lastError,
        contains('big.md'),
      );

      // The limit raised, the next run sends it.
      server.maxPutBytes = null;
      final retry = await a.sync();
      expect(retry.clean, isTrue, reason: retry.summary());
      expect(remoteText('big.md'), 'x' * 5000);
    });

    test('an upload that answers 413 says why', () async {
      a.write('big.md', 'x' * 5000);
      server.failPutsTo('big.md', 413);
      final report = await a.sync();
      expect(report.aborted, isNull, reason: report.summary());
      expect(
        report.failures.single.error,
        allOf(contains('413'), contains('may limit the size of uploads')),
      );
    });

    test('a dropped request with the server gone too stops the run as '
        'offline', () async {
      a.write('a.md', 'a');
      await a.sync();
      server.maxPutBytes = 1000;
      a.write('big.md', 'x' * 5000);
      // The PUT is dropped, and the check after it is not answered either.
      server.beforeAnswer = (request) {
        if (request.method == 'PUT') server.failNext(503, count: 3, after: 1);
      };
      final report = await a.sync();
      expect(report.aborted, SyncAbort.offline, reason: report.summary());
      expect(report.abortDetail, contains('PUT big.md'));
    });

    test(
      'a download whose body stalls fails that file, and records it',
      () async {
        // The connection cannot be detached, so dropping the socket is not
        // what releases the temp file's sink: the client's own copy of the
        // body has to end on the stall.
        final transport = UndetachableHttpClient();
        addTearDown(transport.dispose);
        final stalled = await _Device.create(
          'stalled',
          timeout: const Duration(milliseconds: 500),
          httpClient: transport,
        );
        addTearDown(stalled.close);
        await stalled.connect(server.url);
        server
          ..putFile('Remote.md', utf8.encode('from the server'))
          ..stallNextGet();

        final report = await stalled.sync();

        // The server still answers: the stall fails that file alone, and
        // the run goes on (#617).
        expect(report.aborted, isNull, reason: report.summary());
        expect(report.failures.single.path, 'Remote.md');
        expect(
          (await stalled.store.destination(stalled.path))!.lastError,
          isNotNull,
          reason: 'the run settled its own failure',
        );
        expect(stalled.read('Remote.md'), isNull);
        expect(
          stalled.root.listSync().where(
            (e) => p.basename(e.path).contains('niman-tmp-sync'),
          ),
          isEmpty,
          reason: 'the fetched temp is gone',
        );
      },
    );

    test('a download whose body stalls on a plain HttpClient fails that file '
        'and drops the connection (#495)', () async {
      final stalled = await _Device.create(
        'stalled',
        timeout: const Duration(milliseconds: 500),
      );
      addTearDown(stalled.close);
      await stalled.connect(server.url);
      server
        ..putFile('Remote.md', utf8.encode('from the server'))
        ..stallNextGet();

      final report = await stalled.sync();

      expect(report.aborted, isNull, reason: report.summary());
      expect(report.failures.single.path, 'Remote.md');
      expect(
        (await stalled.store.destination(stalled.path))!.lastError,
        isNotNull,
        reason: 'the run settled its own failure',
      );
      expect(stalled.read('Remote.md'), isNull);
      expect(
        stalled.root.listSync().where(
          (e) => p.basename(e.path).contains('niman-tmp-sync'),
        ),
        isEmpty,
        reason: 'the fetched temp is gone, so its handle is too',
      );
      await server.stalledConnectionsClosed.timeout(
        const Duration(seconds: 10),
        onTimeout: () =>
            fail('the stalled connection was left open after the run'),
      );
    });
  });

  // #774: a folder renamed on another device arrives as one move per note,
  // and this device's own Home — which no sync carries — names the folder
  // itself. It follows the folder once the moves leave nothing in it, and
  // stays where it is when the folder keeps a note.
  group('a folder renamed elsewhere', () {
    HomeLayout meetingIn(String folder) => HomeLayout([
      HomeTile(
        id: 'actions',
        kind: HomeTileKind.actions,
        cell: (x: 0, y: 0, w: 2, h: 1),
        at: 0,
        actions: [
          HomeAction(
            id: 'm',
            label: 'Meeting',
            kind: HomeActionKind.newNote,
            folder: folder,
          ),
        ],
      ),
    ]);

    late _Device c;

    setUp(() async {
      server.fileIds = true;
      c = await _Device.create('home', device: MemoryDeviceSettingsStore());
      await c.connect(server.url);
    });

    tearDown(() => c.close());

    Future<String?> deviceFolder() async =>
        (await c.ops.home).device!['actions']!.actions.single.folder;

    test("carries this device's Home actions to the new name", () async {
      a
        ..write('Work/a.md', 'one')
        ..write('Work/Sub/b.md', 'two');
      await a.sync();
      await c.sync();
      await c.ops.setHome(meetingIn('Work'), onDevice: true);

      Directory(p.join(a.path, 'Work')).renameSync(p.join(a.path, 'Projects'));
      await a.sync();
      final report = await c.sync();

      expect(
        report.done[SyncActionKind.moveLocal],
        2,
        reason: report.summary(),
      );
      expect(c.read('Projects/a.md'), 'one');
      expect(c.read('Projects/Sub/b.md'), 'two');
      expect(await deviceFolder(), 'Projects');
    });

    test('leaves them on a folder that keeps a note', () async {
      a
        ..write('Work/a.md', 'one')
        ..write('Work/b.md', 'two');
      await a.sync();
      await c.sync();
      await c.ops.setHome(meetingIn('Work'), onDevice: true);

      Directory(p.join(a.path, 'Projects')).createSync();
      File(p.join(a.path, 'Work', 'a.md'))
          .renameSync(p.join(a.path, 'Projects', 'a.md'));
      await a.sync();
      final report = await c.sync();

      expect(
        report.done[SyncActionKind.moveLocal],
        1,
        reason: report.summary(),
      );
      expect(c.read('Projects/a.md'), 'one');
      expect(await deviceFolder(), 'Work');
    });

    test('leaves them on a folder a note here goes back up to', () async {
      a.write('Work/a.md', 'one');
      await a.sync();
      await c.sync();
      await c.ops.setHome(meetingIn('Work'), onDevice: true);
      c.write('Work/new.md', 'written here meanwhile');

      Directory(p.join(a.path, 'Work')).renameSync(p.join(a.path, 'Projects'));
      await a.sync();
      final report = await c.sync();

      expect(
        report.done[SyncActionKind.moveLocal],
        1,
        reason: report.summary(),
      );
      expect(remoteText('Work/new.md'), 'written here meanwhile');
      expect(await deviceFolder(), 'Work');
    });
  });

  group('one conflict at a time', () {
    Future<void> makeConflict() async {
      a.write('a.md', 'base');
      await a.sync();
      await b.sync();
      a.write('a.md', 'mine');
      b.write('a.md', 'theirs');
      await b.sync();
      final report = await a.sync();
      expect(report.conflicts.single.path, 'a.md');
    }

    test('both texts can be read', () async {
      await makeConflict();
      final texts = await a.engine.conflictTexts('a.md');
      expect(texts.local, 'mine');
      expect(texts.remote, 'theirs');
    });

    test('keeping this device uploads it and the next sync is quiet', () async {
      await makeConflict();
      await a.engine.resolveConflict('a.md', keepLocal: true);
      expect(remoteText('a.md'), 'mine');
      expect((await a.sync()).summary(), 'nothing to do');
      await b.sync();
      expect(b.read('a.md'), 'mine');
    });

    test(
      'keeping the server replaces the file and keeps ours in history',
      () async {
        await makeConflict();
        await a.engine.resolveConflict('a.md', keepLocal: false);
        expect(a.read('a.md'), 'theirs');
        final versions = (await a.ops.noteHistory('a.md')).versions;
        final kept = versions.lastWhere((v) => v.reason == HistoryReason.sync);
        final texts = <String>[
          for (final v in versions)
            await a.ops.readNoteVersion('a.md', v.number),
        ];
        expect(texts, contains('mine'));
        expect(kept, isNotNull);
        expect((await a.sync()).summary(), 'nothing to do');
      },
    );

    test('the server moving on after the texts were read wins', () async {
      await makeConflict();
      final shown = await a.engine.conflictTexts('a.md');
      // Another device edits again while the user is choosing.
      b.write('a.md', 'theirs, later');
      await b.sync();
      for (final keepLocal in [true, false]) {
        await expectLater(
          a.engine.resolveConflict('a.md', keepLocal: keepLocal, shown: shown),
          throwsA(isA<SyncFailure>().having((f) => f.moved, 'moved', isTrue)),
        );
      }
      await expectLater(
        a.engine.resolveMerged('a.md', 'merged', shown: shown),
        throwsA(isA<SyncFailure>().having((f) => f.moved, 'moved', isTrue)),
      );
      expect(remoteText('a.md'), 'theirs, later', reason: 'not written over');
      expect(a.read('a.md'), 'mine');

      // Read again, the resolution goes through.
      final fresh = await a.engine.conflictTexts('a.md');
      expect(fresh.remote, 'theirs, later');
      await a.engine.resolveMerged('a.md', 'merged', shown: fresh);
      expect(remoteText('a.md'), 'merged');
    });

    test(
      'an edit here after the texts were read is not written over',
      () async {
        await makeConflict();
        final shown = await a.engine.conflictTexts('a.md');
        a.write('a.md', 'mine, typed on');
        await expectLater(
          a.engine.resolveConflict('a.md', keepLocal: false, shown: shown),
          throwsA(isA<SyncFailure>().having((f) => f.moved, 'moved', isTrue)),
        );
        expect(a.read('a.md'), 'mine, typed on');
        expect(remoteText('a.md'), 'theirs');
      },
    );

    // #763: a save landing after the resolution hashed the note and before
    // its upload read it sends bytes the hash does not describe. Outside a
    // run's guard that must still come out as a SyncFailure — the screen
    // catches nothing else and would spin for ever — and as a moved one, so
    // the screen reads both sides again.
    for (final merged in [true, false]) {
      test('a save during the ${merged ? 'merged' : 'kept'} upload fails '
          'as moved', () async {
        a.write('sub/a.md', 'base');
        await a.sync();
        await b.sync();
        a.write('sub/a.md', 'mine');
        b.write('sub/a.md', 'theirs');
        await b.sync();
        expect((await a.sync()).conflicts.single.path, 'sub/a.md');
        final shown = await a.engine.conflictTexts('sub/a.md');
        // The resolution's run context knows no folder but the root, so
        // the upload creates `sub` first: the save lands there, after the
        // hash and before the file is opened.
        var saved = false;
        server.beforeAnswer = (request) {
          if (request.method != 'MKCOL' || saved) return;
          saved = true;
          a.write('sub/a.md', 'typed on during the upload');
        };
        await expectLater(
          merged
              ? a.engine.resolveMerged('sub/a.md', 'merged', shown: shown)
              : a.engine.resolveConflict(
                  'sub/a.md',
                  keepLocal: true,
                  shown: shown,
                ),
          throwsA(isA<SyncFailure>().having((f) => f.moved, 'moved', isTrue)),
        );
        server.beforeAnswer = null;
        expect(saved, isTrue);
        expect(a.read('sub/a.md'), 'typed on during the upload');
        // The server got the save; read again, both sides are that save,
        // and the next run agrees on it with nothing to resolve.
        expect(remoteText('sub/a.md'), 'typed on during the upload');
        final report = await a.sync();
        expect(report.conflicts, isEmpty, reason: report.summary());
        expect(remoteText('sub/a.md'), 'typed on during the upload');
      });
    }

    test('unchanged sides resolve as shown', () async {
      await makeConflict();
      final shown = await a.engine.conflictTexts('a.md');
      await a.engine.resolveConflict('a.md', keepLocal: false, shown: shown);
      expect(a.read('a.md'), 'theirs');
    });

    test('a resolution without a destination fails as SyncFailure', () async {
      final lone = await _Device.create('lone2');
      addTearDown(lone.close);
      await expectLater(
        lone.engine.resolveConflict('a.md', keepLocal: true),
        throwsA(
          isA<SyncFailure>().having(
            (f) => f.reason,
            'reason',
            SyncAbort.notConfigured,
          ),
        ),
      );
    });
  });

  test(
    'progress reports the stages and counts; changed paths are listed',
    () async {
      server
        ..putFile('r1.md', utf8.encode('one'))
        ..putFile('r2.md', utf8.encode('two'));
      a.write('l.md', 'local');
      final stages = <SyncStage>[];
      final counts = <(int, int)>[];
      final report = (await a.engine.run(
        onProgress: (stage, done, total) {
          if (stages.isEmpty || stages.last != stage) stages.add(stage);
          if (stage == SyncStage.applying) counts.add((done, total));
        },
      )).report;
      expect(stages, [
        SyncStage.connecting,
        SyncStage.scanning,
        SyncStage.comparing,
        SyncStage.applying,
      ]);
      expect(counts, [(0, 3), (1, 3), (2, 3)]);
      expect(report.changedLocally, {'r1.md', 'r2.md'});
    },
  );

  group('merge', () {
    String note(List<String> lines) => '${lines.join('\n')}\n';

    /// Both devices start from the same four-line note.
    Future<void> shared() async {
      a.write('note.md', note(['# Title', 'one', 'two', 'three']));
      final first = await a.sync();
      expect(first.clean, isTrue, reason: first.summary());
      final second = await b.sync();
      expect(second.clean, isTrue, reason: second.summary());
    }

    test('edits in different places merge without asking', () async {
      await shared();
      a.write('note.md', note(['# Title', 'one', 'two', 'three', 'four']));
      b.write('note.md', note(['# Notes', 'one', 'two', 'three']));
      await b.sync();

      final report = await a.sync();
      expect(report.merged, ['note.md'], reason: report.summary());
      expect(report.conflicts, isEmpty);
      expect(report.changedLocally, contains('note.md'));
      final merged = note(['# Notes', 'one', 'two', 'three', 'four']);
      expect(a.read('note.md'), merged);
      expect(remoteText('note.md'), merged);

      // The text the merge replaced is in the history, and the base moved
      // on: the next sync has nothing to do.
      final manifest = await a.ops.noteHistory('note.md');
      final texts = [
        for (final v in manifest.versions)
          await a.ops.readNoteVersion('note.md', v.number),
      ];
      expect(
        texts,
        contains(note(['# Title', 'one', 'two', 'three', 'four'])),
        reason: 'the text the merge replaced here',
      );
      final base = manifest.pins[syncBasePin];
      expect(await a.ops.readNoteVersion('note.md', base!), merged);
      expect((await a.sync()).summary(), 'nothing to do');
      expect((await b.sync()).done[SyncActionKind.download], 1);
      expect(b.read('note.md'), merged);
    });

    test("a book's bookmarks outlive it, changed on two devices "
        '(#1573)', () async {
      const book = 'Books/Dune.epub';
      CompanionNotes notes(_Device d) => CompanionNotes(
        fields: FieldRepo(d.index),
        links: LinkResolver(d.index),
        ops: d.ops,
      );
      Future<void> bookmark(_Device d, int line, String name) async {
        await notes(d).write(
          Annotation(
            path: book,
            place: EpubLocation(
              chapter: 'OEBPS/ch1.xhtml',
              line: line,
              chars: (start: 0, end: 7),
            ),
            label: name,
            quote: 'Words $line',
            bookmark: true,
          ),
          folder: 'Annotations',
          suffix: 'Annotation',
          linkType: LinkType.wikilink,
        );
        await d.ops.writer.indexed;
      }

      Future<List<String?>> names(_Device d) async => [
        for (final mark in await notes(d).marksOf(book))
          if (mark.isBookmark) mark.label,
      ];
      a.write(book, 'not read here');
      await Indexer(a.index).fullScan(a.path);
      await a.sync();
      await bookmark(a, 2, 'Here');
      await bookmark(a, 8, 'There');
      expect((await a.sync()).clean, isTrue);
      expect((await b.sync()).clean, isTrue);
      expect(await names(b), ['Here', 'There']);

      // One renamed there, another made here: both are kept.
      final first = (await notes(b).marksOf(book)).first;
      await BookmarkNotes(notes(b)).rename(first, 'The start');
      await b.ops.writer.indexed;
      await bookmark(a, 12, 'Later');
      expect((await b.sync()).clean, isTrue);
      final report = await a.sync();
      expect(report.conflicts, isEmpty);
      expect(report.merged, hasLength(1), reason: report.summary());
      expect(await names(a), ['The start', 'There', 'Later']);
      await b.sync();
      expect(await names(b), ['The start', 'There', 'Later']);
    });

    test('a remote-only change still merges, without touching the row '
        'twice', () async {
      await shared();
      b.write('note.md', note(['# Title', 'one', 'TWO', 'three']));
      await b.sync();
      a.write('note.md', note(['# Title', 'one', 'two', 'three', 'four']));

      final report = await a.sync();
      expect(report.merged, ['note.md'], reason: report.summary());
      expect(
        a.read('note.md'),
        note(['# Title', 'one', 'TWO', 'three', 'four']),
      );
      expect((await a.store.item(a.path, 'note.md'))!.baseVersion, isNotNull);
    });

    test(
      'overlapping edits stay a conflict, with the base to merge on',
      () async {
        await shared();
        a.write('note.md', note(['# Title', 'one', 'mine', 'three']));
        b.write('note.md', note(['# Title', 'one', 'theirs', 'three']));
        await b.sync();

        final report = await a.sync();
        expect(report.merged, isEmpty);
        expect(report.conflicts.single.path, 'note.md');
        expect(a.read('note.md'), note(['# Title', 'one', 'mine', 'three']));

        final texts = await a.engine.conflictTexts('note.md');
        expect(texts.base, note(['# Title', 'one', 'two', 'three']));
        expect(texts.local, note(['# Title', 'one', 'mine', 'three']));
        expect(texts.remote, note(['# Title', 'one', 'theirs', 'three']));

        final chosen = note(['# Title', 'one', 'mine', 'theirs', 'three']);
        await a.engine.resolveMerged('note.md', chosen, shown: texts);
        await a.ops.writer.indexed;
        expect(a.read('note.md'), chosen);
        expect(remoteText('note.md'), chosen);
        expect((await a.sync()).summary(), 'nothing to do');
        expect(
          (await a.store.destination(a.path))!.lastError,
          isNull,
          reason: 'the conflict is over',
        );
      },
    );

    test('without a base both sides are left alone', () async {
      // A file that never had a sync base: both devices created it.
      a.write('fresh.txt', note(['mine']));
      b.write('fresh.txt', note(['theirs']));
      await b.sync();
      final report = await a.sync();
      expect(report.merged, isEmpty);
      expect(report.conflicts.single.path, 'fresh.txt');
      expect(report.conflicts.single.baseVersion, isNull);
      expect(a.read('fresh.txt'), note(['mine']));
      expect(remoteText('fresh.txt'), note(['theirs']));
    });

    test('task files started on both devices merge into one list', () async {
      a.write('todo.txt', note(['buy milk', 'pay rent']));
      b.write('todo.txt', note(['call mum', 'buy milk']));
      await b.sync();
      final report = await a.sync();
      expect(report.conflicts, isEmpty, reason: report.summary());
      expect(report.merged, ['todo.txt']);
      final merged = note(['buy milk', 'pay rent', 'call mum']);
      expect(a.read('todo.txt'), merged);
      expect(remoteText('todo.txt'), merged);
      await b.sync();
      expect(b.read('todo.txt'), merged);
    });

    test(
      'a calendar file created on both devices merges without a base',
      () async {
        // The first sync of a library two devices each started a calendar
        // in: no base, and the day line is still one line.
        a.write(
          'calendar.txt',
          note(['2026-10-12 w42 Mon  9-12 thesis. 15-16 meeting.']),
        );
        b.write('calendar.txt', note(['2026-10-12 w42 Mon  18-19 jogging.']));
        await b.sync();
        final report = await a.sync();
        expect(report.conflicts, isEmpty, reason: report.summary());
        expect(report.merged, ['calendar.txt']);
        final merged = note([
          '2026-10-12 w42 Mon  9-12 thesis. 15-16 meeting. 18-19 jogging.',
        ]);
        expect(a.read('calendar.txt'), merged);
        expect(remoteText('calendar.txt'), merged);
      },
    );

    test('calendar events added on both devices merge into one day', () async {
      // The collision the calendar-aware merge exists for (#730): two
      // devices each add an event to the same day line.
      final one = note(['2026-10-12 w42 Mon  9-12 thesis.']);
      a.write('calendar.txt', one);
      await a.sync();
      await b.sync();

      a.write(
        'calendar.txt',
        note(['2026-10-12 w42 Mon  9-12 thesis. 15-16 meeting.']),
      );
      b.write(
        'calendar.txt',
        note(['2026-10-12 w42 Mon  9-12 thesis. 18-19 jogging.']),
      );
      await b.sync();
      final report = await a.sync();
      expect(report.conflicts, isEmpty, reason: report.summary());
      expect(report.merged, ['calendar.txt']);
      final merged = note([
        '2026-10-12 w42 Mon  9-12 thesis. 15-16 meeting. 18-19 jogging.',
      ]);
      expect(a.read('calendar.txt'), merged);
      expect(remoteText('calendar.txt'), merged);
      await b.sync();
      expect(b.read('calendar.txt'), merged);
    });

    test('tasks checked on both devices all reach done.txt', () async {
      a.write('done.txt', note(['x 2026-09-20 old']));
      await a.sync();
      await b.sync();
      a.write('done.txt', note(['x 2026-09-20 old', 'x 2026-09-21 mine']));
      b.write('done.txt', note(['x 2026-09-20 old', 'x 2026-09-21 theirs']));
      await b.sync();
      final report = await a.sync();
      expect(report.conflicts, isEmpty, reason: report.summary());
      final merged = note([
        'x 2026-09-20 old',
        'x 2026-09-21 mine',
        'x 2026-09-21 theirs',
      ]);
      expect(a.read('done.txt'), merged);
      expect(remoteText('done.txt'), merged);
    });

    test('a todo.txt deeper in the library is a note like any other', () async {
      a.write('Dir/todo.txt', note(['mine']));
      b.write('Dir/todo.txt', note(['theirs']));
      await b.sync();
      expect((await a.sync()).conflicts.single.path, 'Dir/todo.txt');
    });

    // #350: both sides were decoded with `allowMalformed`, so a merge
    // re-encoded bytes it could not read — an untouched Latin-1 byte came
    // back as U+FFFD, here and on the server.
    test('a note with bytes UTF-8 cannot decode is not merged over', () async {
      List<int> latin(String text) => latin1.encode(text);
      void writeNote(_Device device, String text) =>
          device.writeBytes('note.md', latin(text));

      writeNote(a, '# Title\ncafé\nlast\n');
      expect((await a.sync()).clean, isTrue);
      expect((await b.sync()).clean, isTrue);

      // Distinct regions, both keeping the Latin-1 é (0xE9).
      writeNote(a, '# Notes\ncafé\nlast\n');
      writeNote(b, '# Title\ncafé\nfin\n');
      final up = await b.sync();
      expect(up.clean, isTrue, reason: up.summary());

      final report = await a.sync();
      expect(report.merged, isEmpty, reason: report.summary());
      expect(report.conflicts.single.path, 'note.md');
      expect(
        File(p.join(a.path, 'note.md')).readAsBytesSync(),
        latin('# Notes\ncafé\nlast\n'),
        reason: 'A keeps its bytes',
      );
      expect(
        server.file('note.md'),
        latin('# Title\ncafé\nfin\n'),
        reason: "the server keeps B's bytes",
      );
    });
  });

  group('quick sync and the queue', () {
    /// PROPFINDs that list a folder's children.
    List<String> listings() => [
      for (final r in server.requests)
        if (r.method == 'PROPFIND' && r.headers['depth'] == '1') r.path,
    ];

    setUp(() async {
      a
        ..write('a.md', 'one')
        ..write('Dir/x.md', 'x')
        ..write('Dir/y.md', 'y');
      final first = await a.sync();
      expect(first.clean, isTrue, reason: first.summary());
      server.requests.clear();
    });

    test('uploads only the queued paths, without listing folders', () async {
      a
        ..write('a.md', 'two')
        ..write('Dir/x.md', 'not queued');
      await a.hint('a.md', SyncOpKind.changed);

      final report = await a.quick();
      expect(report.quick, isTrue);
      expect(report.done[SyncActionKind.upload], 1, reason: report.summary());
      expect(remoteText('a.md'), 'two');
      expect(remoteText('Dir/x.md'), 'x', reason: 'not queued, not looked at');
      expect(listings(), isEmpty);
      expect(report.hintsDone, 1);
      expect(await a.queue(), isEmpty);

      // The full sync still finds what no hint pointed at.
      final full = await a.sync();
      expect(full.done[SyncActionKind.upload], 1, reason: full.summary());
      expect(remoteText('Dir/x.md'), 'not queued');
    });

    test('with nothing due it does not even connect', () async {
      final report = await a.quick();
      expect(report.summary(), 'nothing to do');
      expect(server.requests, isEmpty);
    });

    test('is never a first sync, and leaves the hints alone', () async {
      b.write('b.md', 'new device');
      await b.hint('b.md', SyncOpKind.changed);
      final report = await b.quick();
      expect(report.aborted, SyncAbort.notConfirmed);
      expect(server.exists('b.md'), isFalse);
      expect(await b.queue(), ['changed b.md x0']);
    });

    test('a queued rename becomes a MOVE', () async {
      await a.ops.writer.indexed;
      File(p.join(a.path, 'a.md')).renameSync(p.join(a.path, 'b.md'));
      await a.hint('b.md', SyncOpKind.moved, from: 'a.md');

      final report = await a.quick();
      expect(
        report.done[SyncActionKind.moveRemote],
        1,
        reason: report.summary(),
      );
      expect(server.exists('a.md'), isFalse);
      expect(remoteText('b.md'), 'one');
      expect(server.requests.where((r) => r.method == 'PUT'), isEmpty);
      expect((await a.store.items(a.path)).keys, contains('b.md'));
    });

    test('a queued folder deletion deletes every file under it', () async {
      Directory(p.join(a.path, 'Dir')).deleteSync(recursive: true);
      await a.hint('Dir', SyncOpKind.deleted);

      final report = await a.quick();
      expect(
        report.done[SyncActionKind.deleteRemote],
        2,
        reason: report.summary(),
      );
      expect(server.exists('Dir/x.md'), isFalse);
      expect(server.exists('Dir/y.md'), isFalse);
      expect(remoteText('a.md'), 'one');
    });

    test(
      'a file missing remotely is left for the full sync to trash',
      () async {
        server.remove('a.md');
        await a.hint('a.md', SyncOpKind.changed);

        final report = await a.quick();
        expect(report.deferred.single.kind, SyncActionKind.trashLocal);
        expect(a.read('a.md'), 'one');
        expect(await a.queue(), isEmpty);

        final full = await a.sync();
        expect(full.done[SyncActionKind.trashLocal], 1);
        expect(a.read('a.md'), isNull);
      },
    );

    test('a server that goes away keeps the queue, which resumes', () async {
      a.write('a.md', 'written offline');
      await a.hint('a.md', SyncOpKind.changed);
      server.failNext(503, retryAfter: '30');

      final down = await a.quick();
      expect(down.aborted, SyncAbort.offline);
      expect(down.retryAfter, const Duration(seconds: 30));
      expect(down.hintsFailed, 1);
      expect(await a.queue(), ['changed a.md x1']);
      expect(
        (await a.store.pendingOps(a.path)).single.lastError,
        contains('offline'),
      );
      expect(await a.store.dueOps(a.path), isEmpty, reason: 'backing off');
      expect(remoteText('a.md'), 'one');

      await a.store.retryNow(a.path);
      final up = await a.quick();
      expect(up.clean, isTrue, reason: up.summary());
      expect(remoteText('a.md'), 'written offline');
      expect(await a.queue(), isEmpty);
    });

    test('a path that fails backs off alone', () async {
      a
        ..write('a.md', 'two')
        ..write('Dir/x.md', 'x2');
      await a.hint('a.md', SyncOpKind.changed);
      await a.hint('Dir/x.md', SyncOpKind.changed);
      server.failPutsTo('Dir/x.md', 507);

      final report = await a.quick();
      expect(report.failures.single.path, 'Dir/x.md');
      expect(await a.queue(), ['changed Dir/x.md x1']);
      expect(remoteText('a.md'), 'two');
    });

    test('an automatic full sync leaves a backing-off hint and its path '
        'alone; once it is due, it goes (#163)', () async {
      a.write('a.md', 'two');
      await a.hint('a.md', SyncOpKind.changed);
      final op = (await a.store.pendingOps(a.path)).single;
      await a.store.failOp(op, 'offline');
      await a.hint('Dir/gone.md', SyncOpKind.deleted);

      final report = await a.sync();
      expect(report.clean, isTrue, reason: report.summary());
      expect(report.waiting.map((d) => d.path), ['a.md']);
      expect(report.hintsDone, 1);
      expect(remoteText('a.md'), 'one');
      expect(await a.queue(), ['changed a.md x1']);

      // What a sync the user asks for does first.
      await a.store.retryNow(a.path);
      final again = await a.sync();
      expect(again.clean, isTrue, reason: again.summary());
      expect(remoteText('a.md'), 'two');
      expect(await a.queue(), isEmpty);
    });

    test(
      'a path skipped run after run is reported as failing (#163)',
      () async {
        await a.hint('a.md', SyncOpKind.changed);
        SyncReport? last;
        for (var run = 1; run <= SyncEngine.stuckAfter; run++) {
          a.write('a.md', 'v$run');
          await a.store.retryNow(a.path);
          var rewritten = false;
          last = (await a.engine.run(
            onProgress: (stage, _, _) {
              // The file changes under the run, every time.
              if (stage == SyncStage.applying && !rewritten) {
                rewritten = true;
                a.write('a.md', 'v$run and more');
              }
            },
          )).report;
          await a.ops.writer.indexed;
          expect(last.skipped, ['a.md']);
          expect(
            last.failures.isEmpty,
            run < SyncEngine.stuckAfter,
            reason: 'run $run',
          );
        }
        expect(last!.clean, isFalse);
        expect(last.failures.single.path, 'a.md');
        expect(last.failures.single.error, contains('3 runs in a row'));
      },
    );

    test('a hint rewritten during the run survives it', () async {
      a.write('a.md', 'two');
      await a.hint('a.md', SyncOpKind.changed);
      Future<void>? rewrite;
      await a.engine.run(
        quick: true,
        onProgress: (stage, _, _) {
          // Lands once the run has read the older hint.
          if (stage == SyncStage.scanning) {
            rewrite ??= a.hint('a.md', SyncOpKind.changed);
          }
        },
      );
      await rewrite;
      await a.ops.writer.indexed;
      expect(await a.queue(), ['changed a.md x0']);
    });
  });

  // #1107: what a run moved and how long each phase took, so a slow sync
  // says whether the link or the work is to blame.
  group('the transfer report', () {
    // Holds the server's answer for [pause] by blocking the isolate it
    // shares with the test: a phase then takes at least that long, which a
    // loopback transfer of a few KB never does by itself.
    void slow(Duration pause, bool Function(FakeWebDavRequest) when) {
      final previous = server.beforeAnswer;
      server.beforeAnswer = (request) {
        previous?.call(request);
        if (!when(request)) return;
        final clock = Stopwatch()..start();
        while (clock.elapsed < pause) {}
      };
    }

    // No ETags, and a clock that stands still: a rewrite is always in the
    // second of the upload, so only the content tells it from the original.
    void bareServer() {
      final now = DateTime.now();
      server
        ..etags = false
        ..collectionEtags = false
        ..preconditions = false
        ..supportMove = false
        ..clock = () => now;
    }

    bool isData(FakeWebDavRequest r) => !r.path.contains('.niman-probe');

    test('counts what an upload sent and a download received', () async {
      final text = 'x' * 200000;
      a.write('big.md', text);
      final up = await a.sync();
      expect(up.bytesUp, greaterThanOrEqualTo(text.length));
      expect(up.bytesUp, lessThan(text.length + 4096));
      expect(up.bytesDown, 0);

      final down = await b.sync();
      expect(down.bytesDown, greaterThanOrEqualTo(text.length));
      expect(down.bytesDown, lessThan(text.length + 4096));
      expect(down.bytesUp, lessThan(4096));
      expect(down.bytesHashed, 0);
    });

    test('counts the merged text a merge uploads', () async {
      String note(List<String> lines) => '${lines.join('\n')}\n';
      a.write('note.md', note(['# Title', 'one', 'two', 'three']));
      await a.sync();
      await b.sync();
      a.write('note.md', note(['# Title', 'one', 'two', 'three', 'four']));
      b.write('note.md', note(['# Notes', 'one', 'two', 'three']));
      await b.sync();

      final report = await a.sync();

      final merged = utf8.encode(
        note(['# Notes', 'one', 'two', 'three', 'four']),
      );
      expect(report.merged, ['note.md'], reason: report.summary());
      expect(report.bytesUp, greaterThanOrEqualTo(merged.length));
      expect(report.bytesUp, lessThan(merged.length + 1024));
      expect(report.bytesDown, greaterThan(0), reason: 'the remote copy');
    });

    test('counts a hash by download apart from the notes fetched', () async {
      bareServer();
      a.write('a.md', 'aaa');
      await a.sync();
      // Another device rewrites it in the same second, same size: only the
      // content tells, so the run downloads it to hash it.
      server.putFile('a.md', utf8.encode('bbb'));

      final report = await a.sync();

      expect(report.done[SyncActionKind.download], 1, reason: report.summary());
      expect(report.bytesHashed, 3, reason: 'the hash download');
      expect(report.bytesDown, 3, reason: 'the note fetched after it');
    });

    test('times the three phases of a run', () async {
      const pause = Duration(milliseconds: 25);
      a.write('a.md', 'a');
      slow(pause, (r) => isData(r) && r.method == 'PROPFIND');
      slow(pause, (r) => isData(r) && r.method == 'PUT');

      final report = await a.sync();

      expect(report.scanMs, greaterThanOrEqualTo(pause.inMilliseconds));
      expect(report.applyMs, greaterThanOrEqualTo(pause.inMilliseconds));
    });

    test('times the hashing of a run that hashes by download', () async {
      const pause = Duration(milliseconds: 25);
      bareServer();
      a.write('a.md', 'aaa');
      await a.sync();
      server.putFile('a.md', utf8.encode('bbb'));
      slow(pause, (r) => r.method == 'GET');

      final report = await a.sync();

      expect(report.bytesHashed, 3);
      expect(report.hashMs, greaterThanOrEqualTo(pause.inMilliseconds));
    });

    test('an aborted run keeps the time it spent applying', () async {
      const pause = Duration(milliseconds: 25);
      a
        ..write('one.md', 'one')
        ..write('two.md', 'two');
      var puts = 0;
      server.beforeAnswer = (request) {
        if (request.method == 'PUT' && isData(request) && ++puts == 2) {
          server.failNext(401);
        }
      };
      slow(pause, (r) => r.method == 'PUT' && isData(r));

      final report = await a.sync();

      expect(report.aborted, SyncAbort.authentication);
      expect(report.applyMs, greaterThanOrEqualTo(2 * pause.inMilliseconds));
      expect(report.bytesUp, greaterThan(0), reason: 'what went before it');
    });

    test('an aborted run keeps the time it spent scanning', () async {
      const pause = Duration(milliseconds: 25);
      a.write('a.md', 'a');
      server.beforeAnswer = (request) {
        if (request.method == 'PROPFIND' && isData(request)) {
          server.failNext(401);
        }
      };
      slow(pause, (r) => r.method == 'PROPFIND' && isData(r));

      final report = await a.sync();

      expect(report.aborted, SyncAbort.authentication);
      expect(report.scanMs, greaterThanOrEqualTo(pause.inMilliseconds));
    });

    test('an aborted run keeps the time it spent hashing', () async {
      const pause = Duration(milliseconds: 25);
      bareServer();
      a.write('a.md', 'aaa');
      await a.sync();
      server.putFile('a.md', utf8.encode('bbb'));
      server.beforeAnswer = (request) {
        if (request.method == 'GET') server.failNext(401);
      };
      slow(pause, (r) => r.method == 'GET');

      final report = await a.sync();

      expect(report.aborted, SyncAbort.authentication);
      expect(report.hashMs, greaterThanOrEqualTo(pause.inMilliseconds));
    });
  });

  // #1107: the transfers of a run overlap, a few at a time; every other step
  // is a barrier that keeps the plan's order.
  group('parallel transfers', () {
    bool isData(FakeWebDavRequest r) => !r.path.contains('.niman-probe');

    Future<_Device> device(
      String name, {
      int concurrency = kSyncTransferConcurrency,
    }) async {
      final d = await _Device.create(name, transferConcurrency: concurrency);
      await d.connect(server.url);
      addTearDown(d.close);
      return d;
    }

    test('uploads of distinct files overlap, four at most', () async {
      for (var i = 0; i < 12; i++) {
        a.write('f$i.md', 'file $i');
      }
      server.holdTransfers = const Duration(milliseconds: 150);

      final report = await a.sync();

      expect(report.clean, isTrue, reason: report.summary());
      expect(report.done[SyncActionKind.upload], 12);
      expect(
        server.peakTransfers,
        inInclusiveRange(2, kSyncTransferConcurrency),
      );
      for (var i = 0; i < 12; i++) {
        expect(remoteText('f$i.md'), 'file $i');
      }
    });

    test('downloads overlap too, and land whole', () async {
      for (var i = 0; i < 12; i++) {
        server.putFile('d$i.md', utf8.encode('remote $i'));
      }
      server.holdTransfers = const Duration(milliseconds: 150);

      final report = await a.sync();

      expect(report.clean, isTrue, reason: report.summary());
      expect(report.done[SyncActionKind.download], 12);
      expect(
        server.peakTransfers,
        inInclusiveRange(2, kSyncTransferConcurrency),
      );
      for (var i = 0; i < 12; i++) {
        expect(a.read('d$i.md'), 'remote $i');
      }
      expect((await a.store.items(a.path)).keys.length, 12);
    });

    test('deletes on the server overlap, four at most', () async {
      for (var i = 0; i < 9; i++) {
        a.write('d$i.md', 'file $i');
      }
      a.write('kept.md', 'kept');
      await a.sync();
      for (var i = 0; i < 9; i++) {
        a.delete('d$i.md');
      }
      server
        ..peakTransfers = 0
        ..holdTransfers = const Duration(milliseconds: 150);

      final report = await a.sync(
        confirm: (plan, {required firstSync}) async => true,
      );

      expect(report.clean, isTrue, reason: report.summary());
      expect(report.done[SyncActionKind.deleteRemote], 9);
      expect(
        server.peakTransfers,
        inInclusiveRange(2, kSyncTransferConcurrency),
      );
      expect(server.exists('d8.md'), isFalse);
      expect((await a.store.items(a.path)).keys, ['kept.md']);
    });

    test('a pool of one is the serial run it replaces', () async {
      final serial = await device('serial', concurrency: 1);
      for (var i = 0; i < 6; i++) {
        serial.write('s$i.md', 'file $i');
      }
      server.holdTransfers = const Duration(milliseconds: 50);

      final report = await serial.sync();

      expect(report.done[SyncActionKind.upload], 6);
      expect(server.peakTransfers, 1);
      final puts = [
        for (final r in server.requests)
          if (r.method == 'PUT' && isData(r)) r.path,
      ];
      expect(puts, [for (var i = 0; i < 6; i++) '/dav/s$i.md']);
    });

    test('a delete waits for the uploads before it, and holds back the '
        'ones after it', () async {
      a.write('b-gone.md', 'gone');
      await a.sync();
      a.delete('b-gone.md');
      for (var i = 1; i <= 3; i++) {
        a
          ..write('a$i.md', 'first $i')
          ..write('c$i.md', 'last $i');
      }
      server
        ..requests.clear()
        ..holdTransfers = const Duration(milliseconds: 150);

      final report = await a.sync();

      expect(report.clean, isTrue, reason: report.summary());
      expect(report.done[SyncActionKind.deleteRemote], 1);
      final order = [
        for (final r in server.requests)
          if ((r.method == 'PUT' || r.method == 'DELETE') && isData(r))
            '${r.method} ${r.path.split('/').last}',
      ];
      final delete = order.indexOf('DELETE b-gone.md');
      expect(delete, greaterThanOrEqualTo(0), reason: '$order');
      final before = order.sublist(0, delete);
      final after = order.sublist(delete + 1);
      expect(
        before,
        unorderedEquals(['PUT a1.md', 'PUT a2.md', 'PUT a3.md']),
        reason: '$order',
      );
      expect(
        after,
        unorderedEquals(['PUT c1.md', 'PUT c2.md', 'PUT c3.md']),
        reason: '$order',
      );
    });

    test('uploads into one new folder send one MKCOL', () async {
      for (var i = 0; i < 6; i++) {
        a.write('shared/u$i.md', 'file $i');
      }
      server.holdTransfers = const Duration(milliseconds: 100);

      final report = await a.sync();

      expect(report.clean, isTrue, reason: report.summary());
      expect(report.done[SyncActionKind.upload], 6);
      final makes = [
        for (final r in server.requests)
          if (r.method == 'MKCOL' && isData(r)) r.path,
      ];
      expect(makes, ['/dav/shared/']);
    });

    test('the report counts every byte of overlapping transfers', () async {
      var total = 0;
      for (var i = 0; i < 8; i++) {
        final text = '${'x' * (20000 + i)}$i';
        total += text.length;
        a.write('big$i.md', text);
      }
      server.holdTransfers = const Duration(milliseconds: 50);

      final up = await a.sync();

      expect(up.bytesUp, greaterThanOrEqualTo(total));
      expect(up.bytesUp, lessThan(total + 8 * 1024));
      expect(up.bytesDown, 0);

      final down = await b.sync();

      expect(down.bytesDown, total);
      expect(down.bytesHashed, 0);
    });

    test('a refused login ends the run and cancels the transfers in flight, '
        'their temp files with them', () async {
      for (var i = 0; i < 8; i++) {
        server.putFile('d$i.md', utf8.encode('x' * 2000));
      }
      var gets = 0;
      server.beforeAnswer = (request) {
        if (request.method != 'GET' || !isData(request)) return;
        gets++;
        // The first body crawls in; the third request finds the login
        // refused.
        if (gets == 1) server.trickleNextGet = const Duration(seconds: 1);
        if (gets == 3) server.credentials = (user: 'u', password: 'p');
      };
      final clock = Stopwatch()..start();

      final report = await a.sync();

      expect(report.aborted, SyncAbort.authentication);
      expect(
        clock.elapsed,
        lessThan(const Duration(seconds: 4)),
        reason: 'the crawling body was cut, not waited for',
      );
      expect(report.failures, isEmpty, reason: 'cut short is not failed');
      expect(report.applyMs, greaterThan(0));
      final leftovers = [
        for (final entity in a.root.listSync(recursive: true))
          if (p.basename(entity.path).contains('niman-tmp-sync')) entity.path,
      ];
      expect(leftovers, isEmpty);
    });

    test('a refused login while uploads overlap ends the run', () async {
      for (var i = 0; i < 12; i++) {
        a.write('f$i.md', 'file $i');
      }
      server.holdTransfers = const Duration(milliseconds: 100);
      var puts = 0;
      server.beforeAnswer = (request) {
        if (request.method == 'PUT' && isData(request) && ++puts == 5) {
          server.credentials = (user: 'u', password: 'p');
        }
      };

      final report = await a.sync();

      expect(report.aborted, SyncAbort.authentication);
      expect(report.failures, isEmpty);
      expect(
        server.paths.where((path) => path.startsWith('f')).length,
        lessThan(12),
      );
    });

    test('remote files are hashed a few at a time', () async {
      final now = DateTime.now();
      server
        ..etags = false
        ..collectionEtags = false
        ..preconditions = false
        ..supportMove = false
        ..clock = () => now;
      for (var i = 0; i < 8; i++) {
        a.write('h$i.md', 'aaa');
      }
      await a.sync();
      // Rewritten in the same second, same size: only the content tells.
      for (var i = 0; i < 8; i++) {
        server.putFile('h$i.md', utf8.encode('bbb'));
      }
      server
        ..requests.clear()
        ..peakTransfers = 0
        ..holdTransfers = const Duration(milliseconds: 100);

      final report = await a.sync();

      expect(report.bytesHashed, 8 * 3, reason: report.summary());
      expect(report.done[SyncActionKind.download], 8);
      expect(
        server.peakTransfers,
        inInclusiveRange(2, kSyncTransferConcurrency),
      );
    });
  });
}
