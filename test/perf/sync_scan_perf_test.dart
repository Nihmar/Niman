// What a sync with nothing to do costs the isolate that draws the app.
//
// The library is the one of the log of 2026-12-24: 12,000 files, most of them
// in two folders of 6,000. A run lists both sides, reads the agreed rows and
// plans, once a minute and at every pause of the typing. All of that ran on
// the UI isolate, where nothing is drawn and no key is handled meanwhile: on
// the phone each of the two listings held it for 600 ms.
//
// The number is the **longest hold**: the longest time this isolate, which
// stands for the app's, went without a turn of its event loop while the run
// was going. The server lives in an isolate of its own, and the settings
// database is opened as the app opens it. It is printed for a full run and for
// the quick one that follows an edit.
//
// Every run asserts a backstop; the frame of a 60 Hz screen is asserted by
// `NIMAN_PERF=1 flutter test test/perf/sync_scan_perf_test.dart` (AGENTS.md,
// #329).
// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 5))
library;

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/app_database_recovery.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/sync/sync_engine.dart';
import 'package:niman/src/sync/sync_scanner_blocking.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/sync/webdav/webdav_client.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_sync_secret_store.dart';
import '../fakes/fake_webdav_server_isolate.dart';

/// Whether this run holds the design's bar (AGENTS.md, #329).
final bool _strict = Platform.environment['NIMAN_PERF'] == '1';

const int _filesPerFolder = 6000;

/// The bars, in milliseconds: the backstop is well under what one listing of
/// 6,000 files costs to read on a fast machine.
const int _backstopMs = 150;
const int _frameMs = 16;

/// The longest time this isolate goes without a turn of its event loop.
final class _HoldMeter {
  new() {
    _turn();
  }

  final Stopwatch _clock = Stopwatch()..start();
  int _last = 0;
  int _longest = 0;
  bool _on = true;

  void _turn() {
    final now = _clock.elapsedMicroseconds;
    if (now - _last > _longest) _longest = now - _last;
    _last = now;
    if (_on) Timer.run(_turn);
  }

  /// Stops, and answers the longest hold in milliseconds.
  double stop() {
    _turn();
    _on = false;
    return _longest / 1000;
  }
}

double _median(List<double> values) =>
    ([...values]..sort())[values.length ~/ 2];

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test(
    'a sync of 12,000 files leaves the calling isolate its frames',
    () async {
      final root = await Directory.systemTemp.createTemp('niman_perf_scan');
      final dbDir = await Directory.systemTemp.createTemp('niman_perf_scan_db');
      final server = await IsolatedWebDavServer.start();
      final index = IndexDatabase(NativeDatabase.memory());
      final app = await openAppDatabaseRecovering(
        File(p.join(dbDir.path, 'app.db')),
      );
      addTearDown(() async {
        await server.close();
        await index.close();
        await app.close();
        await root.delete(recursive: true);
        await dbDir.delete(recursive: true);
      });

      final paths = [
        for (var i = 0; i < _filesPerFolder; i++) ...[
          'Books/Some Author ${i % 97} - A Title of the Usual Length $i.epub',
          'Attachments/Pages/Another Title of the Usual Length $i.html',
        ],
        'Note.md',
      ];
      await Directory(p.join(root.path, 'Books')).create();
      await Directory(p.join(root.path, 'Attachments', 'Pages'))
          .create(recursive: true);
      for (var i = 0; i < paths.length; i += 200) {
        await Future.wait([
          for (final path in paths.skip(i).take(200))
            File(p.join(root.path, path)).writeAsString('x'),
        ]);
      }
      // The log's server: no ETags, so every folder is listed at every run.
      await server.strip();
      await server.putMany(paths);

      // Both sides agree already: the rows a first sync would have recorded.
      final libraryPath = p.normalize(root.path);
      final store = SyncStore(app);
      await store.saveDestination(libraryPath: libraryPath, url: server.url);
      final client = WebDavClient(url: server.url);
      final listed = {
        for (final folder in ['', 'Books', 'Attachments/Pages'])
          for (final item in await client.list(folder)) item.path: item,
      };
      client.close();
      final local = await scanLocalFiles(libraryPath);
      await store.putItems([
        for (final path in paths)
          SyncItem(
            libraryPath: libraryPath,
            path: path,
            localSha256: 'a' * 64,
            localSize: local[path]!.size,
            localMtimeMs: local[path]!.mtimeMs,
            remoteEtag: listed[path]!.etag,
            remoteSize: listed[path]!.size!,
            remoteMtimeMs: listed[path]!.modified!.millisecondsSinceEpoch,
            remoteUnverified: false,
            syncedAtMs: 1,
          ),
      ]);

      final engine = SyncEngine(
        root: libraryPath,
        ops: NoteOps(
          root: libraryPath,
          db: index,
          indexer: Indexer(index),
          config: LibraryConfigRepo(libraryPath),
        ),
        store: store,
        secrets: FakeSyncSecretStore(),
        clientFactory: (destination, password) =>
            WebDavClient(url: Uri.parse(destination.url)),
      );
      addTearDown(engine.close);

      Future<double> hold({required bool quick}) async {
        if (quick) {
          await store.enqueue(libraryPath, 'Note.md', SyncOpKind.changed);
        }
        final clock = Stopwatch()..start();
        final meter = _HoldMeter();
        final report = (await engine.run(quick: quick)).report;
        final longest = meter.stop();
        expect(report.summary(), 'nothing to do');
        print(
          'sync-scan ${quick ? 'quick' : 'full '}: longest hold '
          '${longest.toStringAsFixed(1)} ms of ${clock.elapsedMilliseconds} ms',
        );
        return longest;
      }

      // The first run warms the code up, as the app's has been by then; it also
      // probes the server.
      await hold(quick: false);
      final full = <double>[];
      final quick = <double>[];
      for (var i = 0; i < 5; i++) {
        full.add(await hold(quick: false));
        quick.add(await hold(quick: true));
      }

      final bar = _strict ? _frameMs : _backstopMs;
      print('sync-scan bar: $bar ms (${_strict ? 'NIMAN_PERF' : 'backstop'})');
      // The median: one hold of a busy machine is not the code's.
      expect(_median(full), lessThan(bar), reason: 'the full runs');
      expect(_median(quick), lessThan(bar), reason: 'the quick runs');
    },
  );
}
