// What a sync costs with the sync server (server/), and with a WebDAV server
// beside it when one is named: a first upload, a run with nothing to do, one
// edit, a folder renamed, a first download, and the memory of the server.
//
// Every run asserts that both ends have the same files, and prints the times:
//   NIMAN_SYNC_FILES=100000 flutter test test/perf/sync_server_perf_test.dart
// NIMAN_WEBDAV_URL=<an empty folder of a WebDAV server> measures that too.
// The numbers are what a perf run is read for.
// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 60))
library;

import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/sync/server/server_entry.dart';
import 'package:niman/src/sync/server/server_link.dart';

import '../support/sync_server_rig.dart';

final int _files = int.parse(Platform.environment['NIMAN_SYNC_FILES'] ?? '300');
final String? _webdav = Platform.environment['NIMAN_WEBDAV_URL'];
const _inFolder = 100;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tearDownAll(SyncServerRig.clean);

  Future<void> run(SyncServerDevice device, String what) async {
    await device.indexer.fullScan(device.path);
    final clock = Stopwatch()..start();
    final report = (await device.engine.run()).report;
    print('  ${what.padRight(28)} ${clock.elapsedMilliseconds} ms');
    expect(report.aborted, isNull, reason: report.abortDetail);
    expect(report.failures, isEmpty);
    await device.ops.writer.indexed;
  }

  Future<void> measure(SyncServerDevice a, SyncServerDevice b) async {
    final words = List.filled(40, 'Some words of a note, none of them new. ');
    for (var i = 0; i < _files; i++) {
      final folder = i ~/ _inFolder;
      File('${a.path}/${folder ~/ 50}/$folder/Note $i.md')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('# Note $i\n\n${words.join()}\n');
    }
    await run(a, 'first upload');
    await run(a, 'nothing to do');
    a.write('0/0/Note 0.md', 'edited\n');
    await run(a, 'one edit');
    await run(b, 'first download');
    a.write('0/0/Note 1.md', 'edited\n');
    await run(a, 'one edit');
    await run(b, 'one edit, received');
    await a.ops.rename('0/0', 'Renamed');
    await run(a, 'a folder of $_inFolder renamed');
    await run(b, 'the same, received');
    expect(b.files, a.files);
    expect(b.read('0/Renamed/Note 1.md'), 'edited\n');
  }

  test('the sync server, $_files files', () async {
    final server = await SyncServerRig.start();
    final a = await SyncServerDevice.create('a');
    final b = await SyncServerDevice.create('b');
    addTearDown(() async {
      for (final device in [a, b]) {
        device.client.close();
        await device.close();
      }
      await server.close();
    });
    const entry = ServerEntry(label: 'perf');
    a.account = await entry.setup(server.url, code: server.code, name: 'Ada');
    final space = await a.client.createSpace('Notes');
    await a.connect(a.account, space);
    final link = ServerLink.parse('${await a.client.deviceLink()}')!;
    await b.connect(await entry.join(await entry.open(link), name: ''), space);
    print('The sync server, $_files files:');
    await measure(a, b);
    if (server.memory case final bytes?) {
      print('  memory of the server         ${bytes >> 20} MiB');
    }
  }, skip: SyncServerRig.skip);

  test('WebDAV, $_files files', () async {
    final devices = [
      await SyncServerDevice.create('a'),
      await SyncServerDevice.create('b'),
    ];
    for (final device in devices) {
      addTearDown(device.close);
      await device.connectWebDav(Uri.parse(_webdav!));
    }
    print('WebDAV, $_files files:');
    await measure(devices.first, devices.last);
  }, skip: _webdav == null ? 'needs NIMAN_WEBDAV_URL' : null);
}
