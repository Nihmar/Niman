// The sync engine against the real sync server (server/), through the adapter
// that encrypts: two devices of one person, and people who share.
// On a Mac: the server is built and run there, and it works on real files.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/db/attachments_table.dart';
import 'package:niman/src/sync/server/outside_files.dart';
import 'package:niman/src/sync/server/server_account.dart';
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_connection.dart';
import 'package:niman/src/sync/server/server_dav.dart';
import 'package:niman/src/sync/server/server_entry.dart';
import 'package:niman/src/sync/server/server_format.dart';
import 'package:niman/src/sync/server/server_host.dart';
import 'package:niman/src/sync/server/server_link.dart';
import 'package:niman/src/sync/server/server_past.dart';
import 'package:path/path.dart' as p;

import '../support/live_test_editor.dart';
import '../support/sync_server_rig.dart';

const _entry = ServerEntry(label: 'test');

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late SyncServerRig server;
  final devices = <SyncServerDevice>[];

  setUp(() async => server = await SyncServerRig.start());
  tearDown(() async {
    for (final device in devices) {
      device.client.close();
      await device.close();
    }
    devices.clear();
    await server.close();
  });
  tearDownAll(SyncServerRig.clean);

  Future<SyncServerDevice> device(String name) async {
    final made = await SyncServerDevice.create(name);
    devices.add(made);
    return made;
  }

  /// The first device, whose person owns the server, and its library.
  Future<(SyncServerDevice, String)> first() async {
    final a = await device('a');
    a.account = await _entry.setup(server.url, code: server.code, name: 'Ada');
    final space = await a.client.createSpace('Notes');
    await a.connect(a.account, space);
    return (a, space);
  }

  /// Another device of the person of [of].
  Future<SyncServerDevice> second(SyncServerDevice of, String space) async {
    final b = await device('b');
    final link = ServerLink.parse('${await of.client.deviceLink()}')!;
    final welcome = await _entry.open(link);
    expect(welcome.forDevice, isTrue);
    await b.connect(await _entry.join(welcome, name: ''), space);
    return b;
  }

  /// A device of someone else, let into [space] as [role].
  Future<SyncServerDevice> guest(
    SyncServerDevice of,
    String space,
    ServerRole role,
  ) async {
    final b = await device('guest');
    final link = ServerLink.parse('${await of.client.invite(space, role)}')!;
    final welcome = await _entry.open(link);
    expect((welcome.role, welcome.from), (role, 'Ada'));
    await b.connect(await _entry.join(welcome, name: 'Bob'), space);
    return b;
  }

  group('two devices of one person', () {
    test('everything a sync does, with nothing changed in it', () async {
      final (a, space) = await first();
      final b = await second(a, space);
      final big = randomBytes((4 << 20) + 12345);
      a
        ..write('Città/Nota 🎵.md', 'one\n\ntwo\n\nthree\n')
        ..write('b.md', 'b\n')
        ..writeBytes('img/photo.bin', big);
      final up = await a.sync();
      expect(up.aborted, isNull, reason: up.abortDetail);
      expect(up.failures, isEmpty);
      await b.sync();
      expect(b.files, a.files);
      expect(b.read('Città/Nota 🎵.md'), a.read('Città/Nota 🎵.md'));
      expect(b.file('img/photo.bin').readAsBytesSync(), big);

      // Both edit: the two edits meet.
      a.write('Città/Nota 🎵.md', 'ONE\n\ntwo\n\nthree\n');
      b.write('Città/Nota 🎵.md', 'one\n\ntwo\n\nTHREE\n');
      await a.sync();
      await b.sync();
      await a.sync();
      expect(a.read('Città/Nota 🎵.md'), 'ONE\n\ntwo\n\nTHREE\n');
      expect(b.read('Città/Nota 🎵.md'), 'ONE\n\ntwo\n\nTHREE\n');

      // The same words: the user chooses.
      a.write('b.md', 'apple\n');
      b.write('b.md', 'pear\n');
      await a.sync();
      final report = await b.sync();
      expect(report.conflicts.map((c) => c.path), ['b.md']);
      await b.engine.resolveConflict('b.md', keepLocal: true);
      await a.sync();
      expect(a.read('b.md'), 'pear\n');

      // A folder renamed, a note deleted.
      await a.ops.rename('Città', 'Paese');
      await a.ops.delete('b.md');
      await a.sync();
      await b.sync();
      expect(b.files, ['Paese/Nota 🎵.md', 'img/photo.bin']);

      // With nothing to do, nothing is done.
      final idle = await a.sync();
      expect(idle.aborted, isNull);
      expect(idle.summary(), 'nothing to do');
    });

    test('what one changes reaches the other by itself', () async {
      final (a, space) = await first();
      final b = await second(a, space);
      a.write('a.md', 'one\n');
      await a.sync();
      await b.sync();
      while (!b.connection.connected) {
        await b.connection.events.first;
      }
      final heard = b.connection.events
          .where((event) => event is ServerChanged)
          .first;
      a.write('a.md', 'two\n');
      await a.sync();
      expect((await heard as ServerChanged).paths, {'a.md'});
    });

    test('a save reaches the other library by itself', () async {
      final (a, space) = await first();
      final b = await second(a, space);
      a.write('a.md', 'one\n');
      await a.sync();
      await b.sync();
      final there = await b.start();
      final here = await a.start();
      await SyncServerDevice.until(
        () => there.server.connected && here.server.connected,
      );
      final clock = Stopwatch()..start();
      await a.ops.saveNote('a.md', 'two\n');
      await SyncServerDevice.until(() => b.read('a.md') == 'two\n');
      printOnFailure('${clock.elapsedMilliseconds} ms');
      await b.ops.rename('a.md', 'c');
      await SyncServerDevice.until(() => a.files.join() == 'c.md');
    });

    test('a server restored from an old copy deletes nothing', () async {
      final (a, _) = await first();
      a.write('a.md', 'one\n');
      await a.sync();
      final copy = '${server.data.path}-copy';
      await server.command(['backup', copy]);
      a
        ..write('b.md', 'after the copy\n')
        ..write('a.md', 'edited after the copy\n');
      await a.sync();
      await server.stop();
      await server.data.delete(recursive: true);
      await Directory(copy).rename(server.data.path);
      await server.run();

      var wentBack = false;
      final hearing = a.engine.servers.events.listen((event) {
        wentBack = wentBack || event is ServerWentBack;
      });
      // The first ends with nothing done, and what was agreed is forgotten.
      var report = await a.sync();
      while (!wentBack || report.aborted != null) {
        report = await a.sync();
      }
      await hearing.cancel();
      // Neither text is known to come from the other: the user chooses.
      expect(report.conflicts.map((c) => c.path), ['a.md']);
      expect(a.files, ['a.md', 'b.md']);
      expect(a.read('a.md'), 'edited after the copy\n');
      expect(a.read('b.md'), 'after the copy\n');
    });

    test('a device taken off is out, and the others follow', () async {
      final (a, space) = await first();
      final b = await second(a, space);
      a.write('a.md', 'one\n');
      await a.sync();
      await b.sync();
      final lost = await device('lost');
      final link = await a.client.deviceLink();
      await lost.connect(
        await _entry.join(await _entry.open(link), name: ''),
        space,
      );
      await lost.sync();
      expect(lost.read('a.md'), 'one\n');

      await a.client.removeDevice(lost.account.device);
      expect(a.client.account.seeds, hasLength(2));
      final out = await lost.sync();
      expect(out.aborted, isNotNull);

      Future<void> again(SyncServerDevice device) async {
        await device.engine.servers.drop();
        await device.connect(device.client.account, space);
      }

      await again(a);
      // The other hears of the new keys by itself, whenever it syncs.
      Future<ServerAccount?> kept() =>
          ServerAccountStore(b.secrets).read(server.url);
      while ((await kept())!.seeds.length < 2) {
        await b.sync();
      }
      expect((await kept())!.seeds, a.client.account.seeds);
      a.write('a.md', 'two\n');
      final done = await a.sync();
      expect(done.failures, isEmpty, reason: '${done.abortDetail}');
      await b.sync();
      expect(b.read('a.md'), 'two\n');

      // From the code on paper alone, the past included.
      final code = recoveryCode(a.client.account.seeds.last);
      final c = await device('c');
      await c.connect(
        await _entry.recover(server.url, readRecoveryCode(code)!, name: 'Ada'),
        space,
      );
      await c.sync();
      expect(c.read('a.md'), 'two\n');
      final devices = (await c.client.me()).devices;
      expect([for (final one in devices) one.label], ['test', 'test', 'test']);
    });

    test('a name XML has a use for, and a file cut short', () async {
      final (a, space) = await first();
      a
        ..write('Q&A <1>.md', 'one\n')
        ..write('R&D/a&lt;b.md', 'two\n')
        ..writeBytes('big.pdf', randomBytes(pieceSize + 100000));
      expect((await a.sync()).failures, isEmpty);
      expect((await a.sync()).summary(), 'nothing to do');
      // The second of the two pieces is lost by the server's disk.
      final pieces = [
        for (final one in Directory(
          p.join(server.data.path, 'objects'),
        ).listSync(recursive: true))
          if (one is File) one,
      ]..sort((x, y) => x.lengthSync().compareTo(y.lengthSync()));
      pieces.first.deleteSync();
      final b = await second(a, space);
      expect((await b.sync()).failures, isNotEmpty);
      expect(b.files, ['Q&A <1>.md', 'R&D/a&lt;b.md']);
    });

    test('the past of a file, and a deleted one', () async {
      final (a, space) = await first();
      for (final text in ['one', 'two', 'three']) {
        a.write('a.md', '$text\n');
        await a.sync();
      }
      final place = await a.connection.locate('a.md');
      final past = ServerPast(a.client);
      var versions = await past.versions(space, place.id);
      expect(versions, hasLength(3));
      expect(versions.first.by, 'Ada');
      expect(utf8.decode(await past.contentOf(versions.last)), 'one\n');
      await past.keep(versions.last, keep: true);
      versions = await past.versions(space, place.id);
      expect(versions.last.kept, isTrue);

      await a.ops.delete('a.md');
      await a.sync();
      final gone = await past.deleted(space);
      expect(gone.single.content.path, 'a.md');
      expect(utf8.decode(await past.contentOf(gone.single)), 'three\n');
      // Back, on every device; and gone for good the second time.
      await a.connection.restore(space, gone.single.content);
      expect((await a.sync()).clean, isTrue);
      expect(a.read('a.md'), 'three\n');
      expect(await past.deleted(space), isEmpty);
      a.file('a.md').deleteSync();
      await a.sync();
      await past.erase((await past.deleted(space)).single);
      expect(await past.deleted(space), isEmpty);

      // One's own file comes back as one's own.
      const own = '.niman/reading.json';
      a.write(own, '{"book.epub": {"at": 1}}');
      await a.sync();
      // The sync deletes none of these: only what else asks the adapter.
      final http = HttpClient();
      addTearDown(http.close);
      final request = await http.deleteUrl(a.connection.url.resolve(own));
      final login = '$serverDavUser:${a.connection.password}';
      request.headers.set(
        'authorization',
        'Basic ${base64.encode(utf8.encode(login))}',
      );
      expect((await request.close()).statusCode, 204);
      await a.connection.restore(
        space,
        (await past.deleted(space)).single.content,
      );
      expect((await a.sync()).failures, isEmpty);
      expect(a.read(own), contains('"at": 1}'));
      final heads = await a.client.api.call('GET', 'spaces/$space/heads');
      expect(
        (heads['entries']! as List<Object?>).single,
        containsPair('owner', a.account.user),
      );
    });
  }, skip: SyncServerRig.skip);

  group('people', () {
    test('share a library, each with their own place in a book', () async {
      final (a, space) = await first();
      a
        ..write('a.md', 'one\n')
        ..write('.niman/reading.json', '{"book.epub": {"at": 1}}')
        ..write('.niman/settings.json', '{"theme": "x"}');
      await a.sync();
      final b = await guest(a, space, ServerRole.editor);
      await b.sync();
      expect(b.read('a.md'), 'one\n');
      expect(b.read('.niman/settings.json'), isNotNull);
      expect(b.read('.niman/reading.json'), isNull);
      b
        ..write('.niman/reading.json', '{"book.epub": {"at": 99}}')
        ..write('b.md', 'from Bob\n');
      await b.sync();
      await a.sync();
      expect(a.read('b.md'), 'from Bob\n');
      expect(a.read('.niman/reading.json'), contains('"at": 1}'));

      final info = await a.client.info(space);
      expect(info.title, 'Notes');
      expect(info.people.map((p) => (p.name, p.role, p.me)), [
        ('Ada', ServerRole.owner, true),
        ('Bob', ServerRole.editor, false),
      ]);

      // Out: at once, and what is written next is not for them.
      await a.client.removePerson(space, b.account.user);
      expect((await b.sync()).aborted, isNotNull);
      a.write('a.md', 'after\n');
      final done = await a.sync();
      expect(done.clean, isTrue, reason: '$done ${done.abortDetail}');
    });

    test('an owner who is one no more: who they let in stays', () async {
      final (a, space) = await first();
      a.write('a.md', 'by Ada\n');
      await a.sync();
      final bob = await guest(a, space, ServerRole.owner);
      bob.write('b.md', 'by Bob\n');
      await bob.sync();
      final carl = await device('carl');
      final link = await bob.client.invite(space, ServerRole.editor);
      await carl.connect(
        await _entry.join(await _entry.open(link), name: 'Carl'),
        space,
      );
      // Ada made the library, and let in the one who makes her a reader.
      await bob.client.setRole(space, a.account.user, ServerRole.reader);
      await carl.sync();
      expect(carl.read('a.md'), 'by Ada\n');
      carl.write('c.md', 'by Carl\n');
      expect((await carl.sync()).clean, isTrue);
      expect((await a.client.info(space)).role, ServerRole.reader);
      await bob.client.setRole(space, a.account.user, ServerRole.owner);
      await a.client.setRole(space, bob.account.user, ServerRole.reader);
      await a.engine.servers.drop();
      await bob.engine.servers.drop();
      for (final one in [a, bob, carl]) {
        await one.sync();
        expect(one.files, ['a.md', 'b.md', 'c.md']);
      }
      expect(bob.connection.isReadOnly('b.md'), isTrue);

      // Out, and back to read: what he wrote is still his.
      await a.client.removePerson(space, bob.account.user);
      final again = await a.client.invite(space, ServerRole.reader);
      await _entry.join(
        await _entry.open(again),
        name: 'Bob',
        known: bob.account,
      );
      final late = await guest(a, space, ServerRole.reader);
      await late.sync();
      expect(late.read('b.md'), 'by Bob\n');
    });

    test('a shared folder closed to one leaves them what they have', () async {
      final folder = await Directory.systemTemp.createTemp('niman_server_mem');
      addTearDown(() => folder.delete(recursive: true));
      ServerHost.folder = () async => folder.path;
      final (a, space) = await first();
      a
        ..write('Work/a.md', 'one\n')
        ..write('own.md', 'mine\n');
      await a.sync();
      final bob = await guest(a, space, ServerRole.editor);
      final shared = await a.client.createSpace('Work', kind: 'folder');
      await a.client.alignMounts(space, [shared]);
      await a.connection.shareFolder('Work', shared);
      await bob.sync();
      expect(bob.files, ['Work/a.md', 'own.md']);

      await a.client.removePerson(shared, bob.account.user);
      for (var run = 0; run < 2; run++) {
        bob.write('own.md', 'by Bob $run\n');
        final done = await bob.sync();
        expect(done.clean, isTrue, reason: '$done ${done.abortDetail}');
        expect(bob.files, ['Work/a.md', 'own.md']);
        expect(bob.connection.isReadOnly('Work/a.md'), isTrue);
        // The next time as after another start of the app.
        await bob.engine.servers.drop();
      }
    });

    test('a folder of many small files comes back whole', () async {
      final (a, _) = await first();
      for (var i = 0; i < 160; i++) {
        a.writeBytes('Work/$i.png', randomBytes(60000));
      }
      await a.sync();
      final shared = await a.client.createSpace('Work', kind: 'folder');
      await a.connection.shareFolder('Work', shared);
      await a.connection.unshare(shared);
      await a.client.deleteSpace(shared);
      expect((await a.sync()).summary(), 'nothing to do');
      expect(await a.connection.mounts(), isEmpty);
      expect(a.files, hasLength(160));
    });

    test('a folder shared stays where it is, and moves whole', () async {
      final (a, space) = await first();
      final b = await second(a, space);
      a
        ..write('Work/Plan/a.md', 'plan\n')
        ..write('Work/Plan/deep/b.md', 'deep\n')
        ..write('Work/private.md', 'mine\n');
      await a.sync();
      await b.sync();

      final shared = await a.client.createSpace('Plan', kind: 'folder');
      await a.connection.shareFolder('Work/Plan', shared);
      // To the engine nothing happened, on either device.
      expect((await a.sync()).summary(), 'nothing to do');
      expect((await b.sync()).summary(), 'nothing to do');
      expect((await a.connection.mounts()).single.path, 'Work/Plan');

      final bob = await guest(a, shared, ServerRole.reader);
      await bob.sync();
      expect(bob.files, ['a.md', 'deep/b.md']);
      expect(bob.connection.isReadOnly('a.md'), isTrue);

      b.write('Work/Plan/new.md', 'new\n');
      await b.sync();
      await a.ops.rename('Work/Plan', 'Project');
      await a.sync();
      await b.sync();
      expect(b.files, a.files);
      expect(b.files, contains('Work/Project/new.md'));
      await bob.sync();
      expect(bob.files, ['a.md', 'deep/b.md', 'new.md']);

      // Out of the folder is out of the share, and the other way.
      await a.ops.move('Work/Project/a.md', 'Work');
      await a.ops.move('Work/private.md', 'Work/Project');
      await a.sync();
      await b.sync();
      await bob.sync();
      expect(b.files, a.files);
      expect(bob.files, ['deep/b.md', 'new.md', 'private.md']);

      await a.connection.unshare(shared);
      await a.client.deleteSpace(shared);
      expect((await a.sync()).summary(), 'nothing to do');
      expect((await b.sync()).summary(), 'nothing to do');
      expect(await a.connection.mounts(), isEmpty);
      expect((await bob.sync()).aborted, isNotNull);
      expect(bob.files, hasLength(3));
    });

    test('a move across the edge of a share is told apart', () async {
      final (a, _) = await first();
      for (final path in [
        'Work/Plan/a.md',
        'Work/private.md',
        'Other/b.md',
        'Free/c.md',
        'Free/shown.md',
      ]) {
        a.write(path, 'one\n');
      }
      await a.sync();
      final service = await a.start();
      final server = service.server;
      await SyncServerDevice.until(() => server.connected);
      await server.shareFolder('Work/Plan');
      await server.shareFolder('Other');
      await server.shareNote('Free/shown.md', const []);
      Future<(String, String?, bool)> move(
        List<String> paths,
        String to,
      ) async {
        final (:outOf, :into, :nested) = await server.crossingOf(paths, to);
        return (outOf.join(' '), into, nested);
      }

      expect(await move(['Work/private.md'], 'Work/Plan'), (
        '',
        'Work/Plan',
        false,
      ));
      expect(await move(['Work/Plan/a.md'], ''), ('Work/Plan', null, false));
      expect(await move(['Work/Plan/a.md', 'Free/c.md'], 'Other/deep'), (
        'Work/Plan',
        'Other',
        false,
      ));
      // Within one, or where nothing is shared, or what is shared itself.
      expect(await move(['Work/Plan/a.md'], 'Work/Plan/deep'), (
        '',
        null,
        false,
      ));
      expect(await move(['Free/c.md'], 'Work'), ('', null, false));
      expect(await move(['Work/Plan'], 'Free'), ('', null, false));
      expect(await move(['Free/shown.md'], 'Work'), ('', null, false));
      // One share would be in another.
      for (final path in ['Work/Plan', 'Work', 'Free/shown.md', 'Free']) {
        expect((await move([path], 'Other')).$3, isTrue, reason: path);
      }

      // Put there all the same, it stays a share of its own.
      await a.ops.move('Work/Plan', 'Other');
      await a.sync();
      a.write('Other/Plan/new.md', 'new\n');
      await a.sync();
      expect((await a.sync()).summary(), 'nothing to do');
      final places = {
        for (final path in ['Other/Plan/new.md', 'Other/Plan/a.md'])
          (await a.connection.locate(path)).space,
      };
      expect(places, hasLength(1));
      expect(
        places,
        isNot(contains((await a.connection.locate('Other/b.md')).space)),
      );
    });

    test('a folder is given the pictures its notes show', () async {
      final (a, _) = await first();
      a
        ..write('Trip/a.md', '![](../img/sea.png)\n![[in.png]]\n')
        ..write('Trip/in.png', 'in')
        ..write('img/sea.png', 'sea')
        ..write('img/other.png', 'other')
        ..write('Trips.md', '![](img/sea.png) ![](img/other.png)\n');
      await a.sync();
      await a.indexer.fullScan(a.path);
      await ensureAttachments(a.index);
      final queries = AttachmentQueries(a.index);
      expect(await outsideFiles(queries, 'Trip', const []), ['img/sea.png']);
      expect(await outsideFiles(queries, 'Trip', const ['img']), isEmpty);

      await bringFilesIn(a.ops, ['img/sea.png'], 'Trip', () async {});
      expect(a.read('Trip/attachments/sea.png'), 'sea');
      expect(a.read('Trips.md'), contains('Trip/attachments/sea.png'));
      expect(a.read('Trip/a.md'), contains('(attachments/sea.png)'));
      await a.ops.writer.indexed;
      expect(await outsideFiles(queries, 'Trip', const []), isEmpty);
      final report = await a.sync();
      expect(report.clean, isTrue);
      final shared = await a.client.createSpace('Trip', kind: 'folder');
      await a.connection.shareFolder('Trip', shared);
      final bob = await guest(a, shared, ServerRole.reader);
      await bob.sync();
      expect(bob.files, ['a.md', 'attachments/sea.png', 'in.png']);
    });

    test('those of the library are in its shared folder', () async {
      final (a, space) = await first();
      a.write('Work/a.md', 'one\n');
      await a.sync();
      final bob = await guest(a, space, ServerRole.editor);
      await bob.sync();
      final service = await a.start();
      await SyncServerDevice.until(() => service.server.connected);
      final shared = await service.server.shareFolder('Work');
      expect(await service.server.sharedAt('Work'), shared);
      expect((await bob.sync()).summary(), 'nothing to do');
      bob.write('Work/b.md', 'by Bob\n');
      expect((await bob.sync()).clean, isTrue);
      await SyncServerDevice.until(() => a.read('Work/b.md') == 'by Bob\n');

      // Someone new in the library has the folder too, and loses it with it.
      final carl = await guest(a, space, ServerRole.reader);
      Future<List<String>> inside() async => [
        for (final person in (await a.client.info(shared)).people)
          if (person.automatic) person.role.name,
      ];
      while ((await inside()).length < 2) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      await carl.sync();
      expect(carl.files, ['Work/a.md', 'Work/b.md']);
      expect(carl.connection.isReadOnly('Work/a.md'), isTrue);
      await a.client.removePerson(space, carl.account.user);
      while ((await inside()).length > 1) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(await inside(), ['editor']);
    });

    test('a reader changes nothing, and loses nothing', () async {
      final (a, space) = await first();
      a
        ..write('a.md', 'one\n')
        ..write('b.md', 'keep\n')
        ..write('c.md', 'name\n');
      await a.sync();
      final bob = await guest(a, space, ServerRole.reader);
      await bob.sync();
      bob
        ..write('a.md', 'by Bob\n')
        ..write('own.md', 'only here\n');
      await bob.indexer.fullScan(bob.path);
      await bob.ops.delete('b.md');
      await bob.ops.rename('c.md', 'other');
      final done = await bob.sync();
      expect(done.failures, isEmpty);
      expect(bob.files, ['a.md', 'b.md', 'c.md', 'other.md', 'own.md']);
      expect(bob.read('a.md'), 'one\n');
      expect([
        for (final version in (await bob.ops.history.manifestOf(
          'a.md',
        )).versions)
          await bob.ops.history.readVersion('a.md', version.number),
      ], contains('by Bob\n'));
      await a.sync();
      expect(a.files, ['a.md', 'b.md', 'c.md']);
      expect(a.read('a.md'), 'one\n');
    });

    test('a note shared with its picture, for someone to write in', () async {
      final (a, space) = await first();
      a
        ..write('Trip/Day one.md', '![](img/sea.png)\n')
        ..write('Trip/img/sea.png', 'png')
        ..write('Trip/Other.md', 'other\n');
      await a.sync();
      final shared = await a.client.createSpace('Day one', kind: 'note');
      await a.connection.shareNote('Trip/Day one.md', shared, [
        'Trip/img/sea.png',
      ]);
      expect((await a.sync()).summary(), 'nothing to do');
      final bob = await guest(a, shared, ServerRole.editor);
      await bob.sync();
      expect(bob.files, ['Day one.md', 'img/sea.png']);
      bob
        ..write('Day one.md', '![](img/sea.png)\nand Bob\n')
        ..write('img/bob.png', 'png2');
      await bob.sync();
      await a.sync();
      expect(a.read('Trip/Day one.md'), endsWith('and Bob\n'));
      expect(a.read('Trip/img/bob.png'), 'png2');

      await a.ops.move('Trip/Day one.md', '');
      final moved = await a.sync();
      expect(moved.failures, isEmpty);
      expect(await a.connection.mounts(), hasLength(1));
      expect(a.read('Trip/img/bob.png'), 'png2');
      bob.write('Day one.md', 'moved?\n');
      await bob.sync();
      await a.sync();
      expect(a.read('Day one.md'), 'moved?\n');
      expect(bob.files, contains('Day one.md'));
      expect(space, isNotEmpty);
    });
  }, skip: SyncServerRig.skip);

  group('a note open on two devices', () {
    /// Two devices of one person, syncing by themselves, with `a.md` on both.
    Future<(SyncServerDevice, SyncServerDevice)> both() async {
      final (a, space) = await first();
      a.write('a.md', '# List\n\n- milk\n- bread\n');
      await a.sync();
      final b = await second(a, space);
      await b.sync();
      for (final one in [a, b]) {
        final service = await one.start();
        await SyncServerDevice.until(() => service.server.connected);
      }
      return (a, b);
    }

    Future<String?> onServer(SyncServerDevice device) async =>
        (await device.connection.locate('a.md')).live;

    test('each sees what the other writes, and the file is one', () async {
      final (a, b) = await both();
      final ada = LiveTestEditor(a, 'a.md');
      await SyncServerDevice.until(() => ada.live.room.isNotEmpty);
      // Written before the other comes, and not saved yet.
      ada.type('- milk', ', two bottles');
      final bob = LiveTestEditor(b, 'a.md');
      await SyncServerDevice.until(() => bob.text.contains('two bottles'));

      final clock = Stopwatch()..start();
      ada.type('- bread', ' and butter');
      await SyncServerDevice.until(() => bob.text.contains('and butter'));
      printOnFailure('live: ${clock.elapsedMilliseconds} ms');
      // Both at once, for a while.
      for (var i = 0; i < 40; i++) {
        ada.type('# List', '$i');
        bob.type('- bread', '.');
        await Future<void>.delayed(const Duration(milliseconds: 15));
      }
      bool same() => ada.text == bob.text && ada.live.quiet && bob.live.quiet;
      await SyncServerDevice.until(same);
      expect('.'.allMatches(ada.text), hasLength(40));
      expect(ada.live.people.single.name, 'Ada');
      expect(ada.live.leads, isNot(bob.live.leads));

      // The caret of the other follows the text it is in.
      bob.selection = (anchor: 3, extent: 3);
      bob.live.moved();
      await SyncServerDevice.until(() => ada.live.people.single.extent == 3);
      ada.type('', 'xx');
      await SyncServerDevice.until(() => bob.live.people.single.extent == 2);

      await SyncServerDevice.until(same);
      final text = ada.text;
      await ada.close();
      await bob.close();
      while (await onServer(a) != '${a.engine.servers.live.marks['a.md']}') {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect((await a.sync()).clean, isTrue);
      expect((await b.sync()).clean, isTrue);
      expect((await a.sync()).summary(), 'nothing to do');
      expect((a.read('a.md'), b.read('a.md')), (text, text));
      expect(a.files, ['a.md']);
      expect(b.files, ['a.md']);
    });

    test('the network goes and comes back: nothing is lost', () async {
      final (a, b) = await both();
      final ada = LiveTestEditor(a, 'a.md');
      await SyncServerDevice.until(() => ada.live.room.isNotEmpty);
      final bob = LiveTestEditor(b, 'a.md');
      await SyncServerDevice.until(() => bob.live.rev >= 0);
      await server.stop();
      await SyncServerDevice.until(() => !ada.live.others && !bob.live.others);
      ada.type('- milk', ' (Ada)');
      bob.type('- bread', ' (Bob)');
      await server.run();
      await SyncServerDevice.until(
        () => ada.text == bob.text && ada.text.contains('(Bob)'),
      );
      expect(ada.text, '# List\n\n- milk (Ada)\n- bread (Bob)\n');
      await ada.close();
      await bob.close();
    });

    test('what a third writes elsewhere enters once', () async {
      final (a, b) = await both();
      final ada = LiveTestEditor(a, 'a.md');
      await SyncServerDevice.until(() => ada.live.room.isNotEmpty);
      final bob = LiveTestEditor(b, 'a.md');
      await SyncServerDevice.until(() => bob.live.rev >= 0);
      bob.type('- milk', '!');
      await SyncServerDevice.until(() => ada.text.contains('milk!'));
      final (leader, other) = ada.live.leads ? (ada, bob) : (bob, ada);
      while (await onServer(leader.device) == null) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }

      final c = await second(a, a.connection.space);
      await c.sync();
      c.write('a.md', '${c.read('a.md')}- eggs\n');
      expect((await c.sync()).clean, isTrue);
      // It lands in the file of the one who saves, whose editor takes it in.
      await SyncServerDevice.until(
        () => leader.device.read('a.md')!.contains('- eggs'),
      );
      expect(other.device.read('a.md'), isNot(contains('- eggs')));
      leader.type('- bread\n', '- eggs\n');
      await SyncServerDevice.until(() => other.text.contains('- eggs'));
      await ada.close();
      await bob.close();
      for (final one in [a, b, c, a]) {
        await one.sync();
      }
      expect(c.read('a.md'), '# List\n\n- milk!\n- bread\n- eggs\n');
      expect(
        (a.read('a.md'), b.read('a.md')),
        (c.read('a.md'), c.read('a.md')),
      );
    });

    test('a reader sees it written, and writes nothing', () async {
      final (a, space) = await first();
      a.write('a.md', 'one\n');
      await a.sync();
      final bob = await guest(a, space, ServerRole.reader);
      await bob.sync();
      for (final one in [a, bob]) {
        final service = await one.start();
        await SyncServerDevice.until(() => service.server.connected);
      }
      final reading = LiveTestEditor(bob, 'a.md')..saves = false;
      final writing = LiveTestEditor(a, 'a.md');
      await SyncServerDevice.until(() => reading.live.rev >= 0);
      writing.type('one', ' two');
      await SyncServerDevice.until(() => reading.text == 'one two\n');
      expect(reading.live.ownsText, isTrue);
      expect(writing.live.leads, isTrue);
      await writing.close();
      await SyncServerDevice.until(() => bob.read('a.md') == 'one two\n');
      await reading.close();
    });
  }, skip: SyncServerRig.skip);
}
