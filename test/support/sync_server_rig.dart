import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/sync/library_sync_service.dart';
import 'package:niman/src/sync/server/server_account.dart';
import 'package:niman/src/sync/server/server_client.dart';
import 'package:niman/src/sync/server/server_connection.dart';
import 'package:niman/src/sync/server/server_entry.dart';
import 'package:niman/src/sync/server/server_host.dart';
import 'package:niman/src/sync/server/server_url.dart';
import 'package:niman/src/sync/sync_engine.dart';
import 'package:niman/src/sync/sync_report.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_sync_secret_store.dart';

/// The real sync server (`server/`), built with the `go` on this computer.
final class SyncServerRig {
  new _(this._program, this.data);

  static final String? _go = _findGo();

  static String? _findGo() {
    try {
      return Process.runSync('go', ['version']).exitCode == 0 ? 'go' : null;
    } on ProcessException {
      return null;
    }
  }

  /// Why the tests cannot run here, or null.
  static final String? skip = _go == null
      ? 'needs Go, to build the server'
      : null;

  static String? _built;

  static Future<String> _build() async {
    if (_built case final built?) return built;
    final dir = await Directory.systemTemp.createTemp('niman_server_bin');
    final program = p.join(
      dir.path,
      Platform.isWindows ? 'niman-server.exe' : 'niman-server',
    );
    final made = await Process.run('go', [
      'build',
      '-o',
      program,
      '.',
    ], workingDirectory: 'server');
    if (made.exitCode != 0) throw StateError('go build: ${made.stderr}');
    return _built = program;
  }

  /// Deletes the program built.
  static void clean() {
    if (_built case final built?) {
      File(built).parent.deleteSync(recursive: true);
    }
    _built = null;
  }

  /// A new server, running.
  static Future<SyncServerRig> start() async {
    ServerHost.folder = () async => null;
    final rig = SyncServerRig._(
      await _build(),
      await Directory.systemTemp.createTemp('niman_server_data'),
    );
    await rig.run();
    return rig;
  }

  final String _program;

  /// The folder of its data.
  final Directory data;

  /// The code its first device enters.
  late String code;

  /// Its address.
  late Uri url;

  int _port = 0;
  late Process _process;

  /// Starts it, on the port it had before.
  Future<void> run() async {
    _process = await Process.start(_program, [
      '-data',
      data.path,
      '-listen',
      '127.0.0.1:$_port',
    ]);
    unawaited(_process.stderr.drain<void>());
    final up = Completer<void>();
    _process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
          final at = RegExp(r', on 127\.0\.0\.1:(\d+),').firstMatch(line);
          if (at != null) {
            _port = int.parse(at.group(1)!);
            url = Uri.parse('http://127.0.0.1:$_port');
            if (!up.isCompleted) up.complete();
          }
          final code = RegExp(r'Setup code: (\S+)').firstMatch(line);
          if (code != null) this.code = code.group(1)!;
        });
    await up.future;
    // The code is on the lines after.
    while (true) {
      try {
        await ServerEntry.info(url);
        return;
      } on Object {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    }
  }

  /// Runs the program for something else than serving.
  Future<String> command(List<String> arguments) async {
    final done = await Process.run(_program, [
      arguments.first,
      '-data',
      data.path,
      ...arguments.skip(1),
    ]);
    if (done.exitCode != 0) throw StateError('${done.stderr}');
    return '${done.stdout}'.trim();
  }

  /// The memory it uses, in bytes, where the system says (Linux).
  int? get memory {
    final status = File('/proc/${_process.pid}/status');
    if (!status.existsSync()) return null;
    final line = RegExp(r'VmRSS:\s+(\d+) kB')
        .firstMatch(status.readAsStringSync());
    return line == null ? null : int.parse(line.group(1)!) * 1024;
  }

  /// Stops it, its data staying.
  Future<void> stop() async {
    _process.kill();
    await _process.exitCode;
  }

  /// Stops it for good.
  Future<void> close() async {
    await stop();
    await data.delete(recursive: true);
  }
}

/// A device with a library, syncing for real.
final class SyncServerDevice {
  new _(
    this.root,
    this.dbDir,
    this.index,
    this.indexer,
    this.app,
    this.ops,
    this.store,
  );

  /// A device with an empty library.
  static Future<SyncServerDevice> create(String name) async {
    final root = await Directory.systemTemp.createTemp('niman_server_$name');
    final dbDir = await Directory.systemTemp.createTemp('niman_server_db');
    final index = IndexDatabase(
      NativeDatabase(File(p.join(dbDir.path, 'index.sqlite'))),
    );
    final path = p.normalize(root.path);
    final app = AppDatabase(NativeDatabase.memory());
    final indexer = Indexer(index);
    return SyncServerDevice._(
      root,
      dbDir,
      index,
      indexer,
      app,
      NoteOps(
        root: path,
        db: index,
        indexer: indexer,
        config: LibraryConfigRepo(path),
      ),
      SyncStore(app),
    );
  }

  final Directory root;
  final Directory dbDir;
  final IndexDatabase index;
  final Indexer indexer;
  final AppDatabase app;
  final NoteOps ops;
  final SyncStore store;
  final FakeSyncSecretStore secrets = FakeSyncSecretStore();

  String get path => p.normalize(root.path);

  late final SyncEngine engine = SyncEngine(
    root: path,
    ops: ops,
    store: store,
    secrets: secrets,
  );

  /// Who this device is, once it is in.
  late ServerAccount account;

  late ServerClient client = ServerClient(account);

  /// Puts the library on [space] of the server, as [account].
  Future<void> connect(ServerAccount account, String space) async {
    this.account = account;
    await ServerAccountStore(secrets).write(account);
    ops.syncHints = (path, kind, {fromPath}) => _hints = _hints.then(
      (_) => store.enqueue(this.path, path, kind, fromPath: fromPath),
    );
    await store.saveDestination(
      libraryPath: path,
      url: serverUrl(account.url, space),
      username: account.user,
    );
  }

  /// Puts the library on the WebDAV folder at [url], for a comparison.
  Future<void> connectWebDav(Uri url) async {
    ops.syncHints = (path, kind, {fromPath}) => _hints = _hints.then(
      (_) => store.enqueue(this.path, path, kind, fromPath: fromPath),
    );
    await secrets.write(path, 'perf');
    await store.saveDestination(libraryPath: path, url: url, username: 'perf');
  }

  /// The connection of the engine.
  ServerConnection get connection => engine.servers.current!;

  Future<void> _hints = Future.value();

  static var _tick = 0;

  void write(String rel, String text) => writeBytes(rel, utf8.encode(text));

  void writeBytes(String rel, List<int> bytes) {
    File(p.joinAll([path, ...rel.split('/')]))
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes)
      ..setLastModifiedSync(DateTime.now().add(Duration(seconds: ++_tick)));
  }

  File file(String rel) => File(p.joinAll([path, ...rel.split('/')]));

  String? read(String rel) =>
      file(rel).existsSync() ? file(rel).readAsStringSync() : null;

  /// The notes and files, without what is the app's own.
  List<String> get files => [
    for (final entry in Directory(path).listSync(recursive: true))
      if (entry is File)
        if (p.split(p.relative(entry.path, from: path)) case final parts
            when !parts.first.startsWith('.'))
          parts.join('/'),
  ]..sort();

  Future<SyncReport> sync() async {
    await indexer.fullScan(path);
    await _hints;
    final report = (await engine.run()).report;
    await ops.writer.indexed;
    return report;
  }

  /// The library's sync as the app starts it: by itself from here on.
  LibrarySyncService? service;

  /// Starts [service].
  Future<LibrarySyncService> start() async {
    final service = this.service = LibrarySyncService(
      root: path,
      engine: engine,
      store: store,
      secrets: secrets,
    );
    ops.syncHints = service.hint;
    await service.start();
    return service;
  }

  /// Waits until [done] holds, looking again as time goes.
  static Future<void> until(bool Function() done) async {
    while (!done()) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }

  Future<void> close() async {
    await service?.close();
    await engine.close();
    await ops.writer.indexed;
    await index.close();
    await app.close();
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  }
}
