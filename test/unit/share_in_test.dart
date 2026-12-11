// #40: the share-in channel — the payloads the Android bridge sends, the
// cold-start request and the ones that arrive while the app runs.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/launch_requests.dart';
import 'package:niman/src/core/share_in.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('niman/share');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    messenger.setMockMethodCallHandler(channel, (call) async {
      return null;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  group('the payload', () {
    test('a text share carries its text', () {
      final request = shareRequestFrom({'type': 'text', 'text': 'hello'});
      expect(request, isA<SharedText>());
      expect((request! as SharedText).text, 'hello');
      expect((request as SharedText).subject, isNull);
    });

    test('a text share carries the subject a browser gives it', () {
      final request = shareRequestFrom({
        'type': 'text',
        'text': 'https://example.com/a',
        'subject': 'A page',
      });
      expect((request! as SharedText).subject, 'A page');
      final blank = shareRequestFrom({
        'type': 'text',
        'text': 'https://example.com/a',
        'subject': '  ',
      });
      expect((blank! as SharedText).subject, isNull);
    });

    test('a file share carries the copy and the name it came with', () {
      final request = shareRequestFrom({
        'type': 'file',
        'path': '/cache/niman-share/Report.md',
        'name': 'Report.md',
      });
      expect(request, isA<SharedFile>());
      final file = request! as SharedFile;
      expect(file.path, '/cache/niman-share/Report.md');
      expect(file.name, 'Report.md');
    });

    test('a file share without a name still imports', () {
      final request = shareRequestFrom({'type': 'file', 'path': '/tmp/x'});
      expect((request! as SharedFile).name, 'Shared.md');
    });

    test('nothing unusable gets through', () {
      expect(shareRequestFrom(null), isNull);
      expect(shareRequestFrom('text'), isNull);
      expect(shareRequestFrom({'type': 'text'}), isNull);
      expect(shareRequestFrom({'type': 'text', 'text': '   '}), isNull);
      expect(shareRequestFrom({'type': 'file'}), isNull);
      expect(shareRequestFrom({'type': 'image', 'path': '/x'}), isNull);
    });
  });

  group('the channel service', () {
    test('the launch request is the host payload, once', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method != 'consumeLaunchRequest') return null;
        return {'type': 'text', 'text': 'from a cold start'};
      });
      final service = PlatformShareInService();
      final request = await service.consumeLaunchRequest();
      expect((request! as SharedText).text, 'from a cold start');

      messenger.setMockMethodCallHandler(channel, (call) async => null);
      expect(await service.consumeLaunchRequest(), isNull);
      await service.dispose();
    });

    test('a share the host pushes reaches the stream', () async {
      final service = PlatformShareInService();
      final seen = <ShareRequest>[];
      final subscription = service.requests.listen(seen.add);

      await messenger.handlePlatformMessage(
        'niman/share',
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('share', {'type': 'text', 'text': 'while running'}),
        ),
        (_) {},
      );
      await Future<void>.delayed(Duration.zero);

      expect(seen, hasLength(1));
      expect((seen.single as SharedText).text, 'while running');
      await subscription.cancel();
      await service.dispose();
    });

    test(
      'a share that arrives before anyone listens is kept, not dropped',
      () async {
        // No shell yet (the library picker is up): the request waits and is
        // delivered to the first listener.
        final service = PlatformShareInService();
        await messenger.handlePlatformMessage(
          'niman/share',
          const StandardMethodCodec().encodeMethodCall(
            const MethodCall('share', {'type': 'text', 'text': 'early'}),
          ),
          (_) {},
        );
        await Future<void>.delayed(Duration.zero);

        final seen = <ShareRequest>[];
        final subscription = service.requests.listen(seen.add);
        await Future<void>.delayed(Duration.zero);

        expect(seen, hasLength(1));
        expect((seen.single as SharedText).text, 'early');
        await subscription.cancel();
        await service.dispose();
      },
    );

    test('a host without the channel answers nothing', () async {
      messenger.setMockMethodCallHandler(channel, null);
      final service = PlatformShareInService();
      expect(await service.consumeLaunchRequest(), isNull);
      await service.dispose();
    });
  });

  group('an item the platform keeps until it is acknowledged (#1496)', () {
    final acks = <Object?>[];

    setUp(() {
      acks.clear();
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'ack') acks.add(call.arguments);
        if (call.method == 'consumeLaunchRequest') {
          return {'type': 'text', 'text': 'at launch', 'id': 'item-1'};
        }
        return null;
      });
    });

    Future<void> arrives(Object? payload) => messenger.handlePlatformMessage(
      'niman/share',
      const StandardMethodCodec().encodeMethodCall(
        MethodCall('share', payload),
      ),
      (_) {},
    );

    test(
      'the share a launch carried is acknowledged once it is read',
      () async {
        final service = PlatformShareInService();
        final request = await service.consumeLaunchRequest();
        expect((request! as SharedText).text, 'at launch');
        expect(acks, ['item-1']);
        await service.dispose();
      },
    );

    test(
      'a share that arrives is acknowledged once the service has it',
      () async {
        final service = PlatformShareInService();
        final seen = <ShareRequest>[];
        service.requests.listen(seen.add);
        await arrives({'type': 'text', 'text': 'later', 'id': 'item-2'});
        await Future<void>.delayed(Duration.zero);
        expect(seen, hasLength(1));
        expect(acks, ['item-2']);
        await service.dispose();
      },
    );

    test(
      'one that cannot be read is acknowledged too, so it is not sent again',
      () async {
        final service = PlatformShareInService();
        await arrives({'type': 'nothing', 'id': 'item-3'});
        expect(acks, ['item-3']);
        await service.dispose();
      },
    );

    test(
      'a share with no id, as Android sends it, acknowledges nothing',
      () async {
        final service = PlatformShareInService();
        service.requests.listen((_) {});
        await arrives({'type': 'text', 'text': 'android'});
        await Future<void>.delayed(Duration.zero);
        expect(acks, isEmpty);
        await service.dispose();
      },
    );
  });

  group('a book opened with Niman (#281)', () {
    late Directory dir;
    late LaunchRequests launches;
    late PlatformShareInService service;
    late List<LaunchedBook> books;
    late List<ShareRequest> shared;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('niman_share_book_');
      launches = LaunchRequests();
      books = [];
      launches.books.listen(books.add);
      service = PlatformShareInService(launches: launches);
      shared = [];
      service.requests.listen(shared.add);
    });
    tearDown(() async {
      await service.dispose();
      await launches.dispose();
      dir.deleteSync(recursive: true);
    });

    String book(String name) => writeTestEpub(
      p.join(dir.path, name),
      chapters: const [(path: 'one.xhtml', body: '<p>Arrakis</p>')],
    ).path;

    Future<void> arrives(Map<String, String> payload) async {
      await messenger.handlePlatformMessage(
        'niman/share',
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('share', payload),
        ),
        (_) {},
      );
      // The file is looked into before it is told what it is.
      for (var i = 0; i < 50; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        if (books.isNotEmpty || shared.isNotEmpty) break;
      }
      await pumpEventQueue();
    }

    Map<String, String> file(String path, String name, {bool opened = false}) =>
        {
          'type': 'file',
          'path': path,
          'name': name,
          if (opened) 'opened': 'true',
        };

    test('the payload says whether the file was opened or sent', () {
      final opened = shareRequestFrom(
        file('/c/a.epub', 'a.epub', opened: true),
      );
      final sent = shareRequestFrom(file('/c/a.epub', 'a.epub'));
      expect((opened! as SharedFile).opened, isTrue);
      expect((sent! as SharedFile).opened, isFalse, reason: 'an old side');
    });

    test('one that is opened goes to be read, its copy the book’s', () async {
      final path = book('1-Dune.epub');
      await arrives(file(path, 'Dune.epub', opened: true));
      expect(books, [(path: path, name: 'Dune.epub', consume: true)]);
      expect(shared, isEmpty);
    });

    test(
      'one that is opened, named by nothing, is told by its bytes',
      () async {
        final path = book('1-msf1234');
        await arrives(file(path, 'msf:1234', opened: true));
        expect(books.single.path, path);
        expect(shared, isEmpty);
      },
    );

    test('a comic that is opened goes to be read, told by its name', () async {
      // Not a book by its bytes: a comic is told by its name alone, which
      // the platform side gives the extension its type says (#1420).
      for (final name in ['Saga.cbz', 'Saga.CBR', 'Akira.cb7', 'Akira.cbt']) {
        final path = p.join(dir.path, '1-$name');
        File(path).writeAsBytesSync([0x50, 0x4b, 3, 4]);
        books.clear();
        await arrives(file(path, name, opened: true));
        expect(books, [(path: path, name: name, consume: true)], reason: name);
        expect(shared, isEmpty);
      }
    });

    test('a comic that is sent is a share, as ever', () async {
      final path = p.join(dir.path, '1-Saga.cbz');
      File(path).writeAsBytesSync([0x50, 0x4b, 3, 4]);
      await arrives(file(path, 'Saga.cbz'));
      expect(books, isEmpty);
      expect((shared.single as SharedFile).path, path);
    });

    test('one that is sent is a share, to be converted', () async {
      final path = book('1-Dune.epub');
      await arrives(file(path, 'Dune.epub'));
      expect(books, isEmpty);
      expect((shared.single as SharedFile).path, path);
    });

    test('a file that is opened and no book is a share, as ever', () async {
      final path = p.join(dir.path, '1-notes.md');
      File(path).writeAsStringSync('# Notes');
      await arrives(file(path, 'notes.md', opened: true));
      expect(books, isEmpty);
      expect((shared.single as SharedFile).name, 'notes.md');
    });

    test('without launch requests, a book opened is a share too', () async {
      final plain = PlatformShareInService();
      final seen = <ShareRequest>[];
      plain.requests.listen(seen.add);
      final path = book('1-Dune.epub');
      await messenger.handlePlatformMessage(
        'niman/share',
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('share', file(path, 'Dune.epub', opened: true)),
        ),
        (_) {},
      );
      await pumpEventQueue();
      expect((seen.single as SharedFile).opened, isTrue);
      await plain.dispose();
    });

    test('a cold start’s book is sorted at start, and is no share', () async {
      final path = book('1-Dune.epub');
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method != 'consumeLaunchRequest') return null;
        return file(path, 'Dune.epub', opened: true);
      });
      await service.routeLaunchedBook();
      expect(books, [(path: path, name: 'Dune.epub', consume: true)]);
      expect(await service.consumeLaunchRequest(), isNull);
    });

    test('a cold start asked for by the shell first is sorted too', () async {
      final path = book('1-Dune.epub');
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method != 'consumeLaunchRequest') return null;
        return file(path, 'Dune.epub', opened: true);
      });
      expect(await service.consumeLaunchRequest(), isNull);
      expect(books, hasLength(1));
    });

    test('a cold start’s text is left for the shell, once', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method != 'consumeLaunchRequest') return null;
        return {'type': 'text', 'text': 'from a cold start'};
      });
      await service.routeLaunchedBook();
      expect(books, isEmpty);
      final request = await service.consumeLaunchRequest();
      expect((request! as SharedText).text, 'from a cold start');
      expect(await service.consumeLaunchRequest(), isNull);
    });

    test('a cold start’s book that is sent is left for the shell', () async {
      final path = book('1-Dune.epub');
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method != 'consumeLaunchRequest') return null;
        return file(path, 'Dune.epub');
      });
      await service.routeLaunchedBook();
      expect(books, isEmpty);
      expect((await service.consumeLaunchRequest())! is SharedFile, isTrue);
    });
  });

  group('the service factory', () {
    test(
      'Android and iOS get the platform service, elsewhere the no-op',
      () async {
        final android = createShareInService(isAndroid: true, isIOS: false);
        expect(android, isA<PlatformShareInService>());
        await android.dispose();
        // iOS's share extension leaves its items for the same channel (#1496).
        final ios = createShareInService(isAndroid: false, isIOS: true);
        expect(ios, isA<PlatformShareInService>());
        await ios.dispose();
        expect(
          createShareInService(isAndroid: false, isIOS: false),
          isA<NoopShareInService>(),
        );
        expect(
          await createShareInService(
            isAndroid: false,
            isIOS: false,
          ).consumeLaunchRequest(),
          isNull,
        );
      },
    );
  });
}
