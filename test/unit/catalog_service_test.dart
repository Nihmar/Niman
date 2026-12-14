import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/catalog/catalog_secret.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';

import '../fakes/fake_catalog_secret_store.dart';
import '../fakes/fake_opds_server.dart';

const _feed =
    '<feed xmlns="http://www.w3.org/2005/Atom"><title>calibre-web</title></feed>';

CatalogFound _found(
  String url, {
  String title = 'calibre-web',
  String user = '',
  String? fingerprint,
}) => CatalogFound(
  address: CatalogAddress.parse(url),
  title: title,
  credentialsNeeded: user.isNotEmpty,
  searchable: false,
  user: user,
  trustedFingerprint: fingerprint,
);

void main() {
  late Directory lib;
  late LibraryConfigRepo repo;
  late FakeCatalogSecretStore secrets;
  late CatalogService service;

  setUp(() async {
    lib = await Directory.current.createTemp('niman_catalog_service_');
    repo = LibraryConfigRepo(lib.path);
    secrets = FakeCatalogSecretStore();
    service = CatalogService(
      libraryPath: lib.path,
      config: repo,
      secrets: secrets,
    );
  });

  tearDown(() => lib.delete(recursive: true));

  Map<String, Object?> file() =>
      jsonDecode(File('${lib.path}/.niman/settings.json').readAsStringSync())
          as Map<String, Object?>;

  group('add', () {
    test(
      'keeps the list in the settings and the password on the device',
      () async {
        final catalog = await service.add(
          _found('https://books.example.org/opds', user: 'reader'),
          password: 'pa55-word',
        );
        expect(catalog.name, 'calibre-web');
        expect(catalog.url, 'https://books.example.org/opds');
        expect(catalog.user, 'reader');
        expect(catalog.id, matches(RegExp(r'^[0-9a-f]{16}$')));
        expect(await service.list(), [catalog]);

        final text = File('${lib.path}/.niman/settings.json')
            .readAsStringSync();
        expect(text, isNot(contains('pa55-word')));
        expect(file()['catalogs'], {
          catalog.id: {
            'name': 'calibre-web',
            'url': 'https://books.example.org/opds',
            'user': 'reader',
          },
        });
        expect(
          await secrets.read(lib.path, catalog.id),
          const CatalogSecret(
            origin: 'https://books.example.org',
            password: 'pa55-word',
          ),
        );
      },
    );

    test('the name given wins over the feed title, blank falls back', () async {
      final named = await service.add(
        _found('https://a.example/o'),
        name: ' Mine ',
      );
      expect(named.name, 'Mine');
      final blank = await service.add(
        _found('https://b.example/o'),
        name: '  ',
      );
      expect(blank.name, 'calibre-web');
      final untitled = await service.add(
        _found('https://c.example/o', title: ' '),
      );
      expect(untitled.name, 'c.example');
    });

    test(
      'an open catalog stores no secret; a trusted certificate does',
      () async {
        final open = await service.add(_found('https://a.example/o'));
        expect(await secrets.read(lib.path, open.id), isNull);
        final selfSigned = await service.add(
          _found('https://b.example/o', fingerprint: 'AB:CD'),
        );
        expect(
          await secrets.read(lib.path, selfSigned.id),
          const CatalogSecret(
            origin: 'https://b.example',
            trustedFingerprint: 'AB:CD',
          ),
        );
      },
    );

    test('a password with no user is not kept', () async {
      final catalog = await service.add(
        _found('https://a.example/o'),
        password: 'x',
      );
      expect(await secrets.read(lib.path, catalog.id), isNull);
    });

    test(
      'a refused secret leaves no catalog; a refused list no secret',
      () async {
        secrets.writeFailure = Exception('keychain says no');
        await expectLater(
          service.add(_found('https://a.example/o', user: 'u'), password: 'p'),
          throwsException,
        );
        expect(await service.list(), isEmpty);

        secrets.writeFailure = null;
        final blocker = File('${lib.path}/.niman')..writeAsStringSync('a file');
        await expectLater(
          service.add(_found('https://a.example/o', user: 'u'), password: 'p'),
          throwsA(isA<Object>()),
        );
        expect(secrets.secrets, isEmpty);
        blocker.deleteSync();
      },
    );

    test('the sync is told when the list changes', () async {
      var written = 0;
      repo.onWritten = () => written++;
      await service.add(_found('https://a.example/o'));
      expect(written, 1);
    });
  });

  group('an empty password', () {
    test('is stored when it was given, and the catalog does not ask', () async {
      final catalog = await service.add(
        _found('https://a.example/o', user: 'me@example.org'),
        password: '',
      );
      expect((await secrets.read(lib.path, catalog.id))!.password, '');
      final access = await service.access(catalog);
      expect(access.needsPassword, isFalse);
      expect(access.credentials!.username, 'me@example.org');
      expect(access.credentials!.password, '');
    });

    test('is not the same as none: that one still asks', () async {
      final catalog = await service.add(
        _found('https://a.example/o', user: 'me@example.org'),
      );
      expect(await secrets.read(lib.path, catalog.id), isNull);
      expect((await service.access(catalog)).needsPassword, isTrue);
    });

    test('given later replaces the password the device held', () async {
      final catalog = await service.add(
        _found('https://a.example/o', user: 'u'),
        password: 'old',
      );
      await service.update(catalog.id, password: '');
      expect((await secrets.read(lib.path, catalog.id))!.password, '');
      expect((await service.access(catalog)).needsPassword, isFalse);
    });

    test('left out of an update leaves the password as it was', () async {
      final catalog = await service.add(
        _found('https://a.example/o', user: 'u'),
        password: '',
      );
      await service.update(catalog.id, name: 'Renamed');
      expect((await secrets.read(lib.path, catalog.id))!.password, '');
    });

    test('a user changed does not carry the old password', () async {
      final catalog = await service.add(
        _found('https://a.example/o', user: 'old', fingerprint: 'AB'),
        password: 'old-pass',
      );
      await service.update(catalog.id, user: 'new');
      final secret = (await secrets.read(lib.path, catalog.id))!;
      expect(secret.password, isNull);
      expect(secret.trustedFingerprint, 'AB');
      final changed = (await service.byId(catalog.id))!;
      expect((await service.access(changed)).needsPassword, isTrue);
    });

    test('a user changed with a password of its own keeps that one', () async {
      final catalog = await service.add(
        _found('https://a.example/o', user: 'old'),
        password: 'old-pass',
      );
      await service.update(catalog.id, user: 'new', password: '');
      final changed = (await service.byId(catalog.id))!;
      final access = await service.access(changed);
      expect(access.credentials!.username, 'new');
      expect(access.credentials!.password, '');
    });

    test('is still for one origin: it is not offered to another', () async {
      final catalog = await service.add(
        _found('https://a.example/o', user: 'u'),
        password: '',
      );
      final moved = catalog.copyWith(url: 'https://evil.example/o');
      final access = await service.access(moved);
      expect(access.needsPassword, isTrue);
      expect(access.credentials, isNull);
    });
  });

  group('update', () {
    late String id;

    setUp(() async {
      id = (await service.add(
        _found(
          'https://books.example.org/opds',
          user: 'reader',
          fingerprint: 'AB',
        ),
        password: 'pa55',
      )).id;
    });

    test('a rename keeps the secret and the id', () async {
      await service.update(id, name: ' Home books ');
      final catalog = (await service.byId(id))!;
      expect(catalog.name, 'Home books');
      expect(catalog.url, 'https://books.example.org/opds');
      expect((await secrets.read(lib.path, id))!.password, 'pa55');
    });

    test('a new path on the same server keeps the secret', () async {
      await service.update(id, url: 'books.example.org/v2/opds');
      expect(
        (await service.byId(id))!.url,
        'https://books.example.org/v2/opds',
      );
      final secret = (await secrets.read(lib.path, id))!;
      expect(secret.password, 'pa55');
      expect(secret.trustedFingerprint, 'AB');
    });

    test('another server drops the old password and certificate', () async {
      await service.update(id, url: 'https://elsewhere.example/opds');
      expect(await secrets.read(lib.path, id), isNull);
      final access = await service.access((await service.byId(id))!);
      expect(access.needsPassword, isTrue);
      expect(access.trustedFingerprint, isNull);
    });

    test('another server with the new password keeps just that', () async {
      await service.update(
        id,
        url: 'https://elsewhere.example/opds',
        password: 'new-pass',
      );
      expect(
        await secrets.read(lib.path, id),
        const CatalogSecret(
          origin: 'https://elsewhere.example',
          password: 'new-pass',
        ),
      );
    });

    test('a new password and a new certificate replace the old', () async {
      await service.update(id, password: 'changed', trustedFingerprint: 'CD');
      final secret = (await secrets.read(lib.path, id))!;
      expect(secret.password, 'changed');
      expect(secret.trustedFingerprint, 'CD');
    });

    test('a catalog left with no user keeps no password', () async {
      await service.update(id, user: '');
      expect((await service.byId(id))!.user, '');
      final secret = (await secrets.read(lib.path, id))!;
      expect(secret.password, isNull);
      expect(secret.trustedFingerprint, 'AB');
    });

    test('a user changed on a device with no password asks for one', () async {
      secrets.secrets.clear();
      await service.update(id, user: 'other');
      final catalog = (await service.byId(id))!;
      expect((await service.access(catalog)).needsPassword, isTrue);
      await service.update(id, password: 'typed');
      expect((await service.access(catalog)).credentials?.password, 'typed');
    });

    test('an address that is none throws and changes nothing', () async {
      await expectLater(
        service.update(id, url: 'ftp://x/y'),
        throwsA(isA<CatalogAddressException>()),
      );
      expect((await service.byId(id))!.url, 'https://books.example.org/opds');
    });

    test('a catalog that is gone is left alone', () async {
      await service.update('nope', name: 'x');
      expect(await service.list(), hasLength(1));
      expect(secrets.secrets, hasLength(1));
    });
  });

  group('remove', () {
    test('takes the catalog and its secret, and only its own', () async {
      final a = await service.add(
        _found('https://a.example/o', user: 'u'),
        password: 'one',
      );
      final b = await service.add(
        _found('https://b.example/o', user: 'u'),
        password: 'two',
      );
      await service.remove(a.id);
      expect((await service.list()).map((c) => c.id), [b.id]);
      expect(await secrets.read(lib.path, a.id), isNull);
      expect((await secrets.read(lib.path, b.id))!.password, 'two');
      expect(file()['catalogs'], isNot(contains(a.id)));
      await service.remove(a.id);
    });

    test('the last one leaves no catalogs key', () async {
      final a = await service.add(_found('https://a.example/o'));
      await service.remove(a.id);
      expect(file(), isNot(contains('catalogs')));
    });
  });

  group('access', () {
    test('an open catalog needs nothing', () async {
      final catalog = await service.add(_found('https://a.example/o'));
      final access = await service.access(catalog);
      expect(access.credentials, isNull);
      expect(access.needsPassword, isFalse);
    });

    test('gives the account and the certificate, per origin', () async {
      final catalog = await service.add(
        _found('https://a.example/o', user: 'reader', fingerprint: 'AB'),
        password: 'pw',
      );
      final access = await service.access(catalog);
      expect(access.credentials!.username, 'reader');
      expect(access.credentials!.password, 'pw');
      expect(access.trustedFingerprint, 'AB');
      expect(access.needsPassword, isFalse);
    });

    test('a catalog that came with the sync needs the password', () async {
      final catalog = await service.add(
        _found('https://a.example/o', user: 'reader'),
        password: 'pw',
      );
      secrets.secrets.clear(); // another device: the list, not the secret
      final access = await service.access(catalog);
      expect(access.needsPassword, isTrue);
      expect(access.credentials, isNull);
    });

    test('a password given for one server is not offered to another', () async {
      final catalog = await service.add(
        _found('https://a.example/o', user: 'reader', fingerprint: 'AB'),
        password: 'pw',
      );
      // The address was edited on another device and came with the sync.
      final moved = catalog.copyWith(url: 'https://evil.example/o');
      final access = await service.access(moved);
      expect(access.needsPassword, isTrue);
      expect(access.credentials, isNull);
      expect(access.trustedFingerprint, isNull);
    });

    test(
      'is what the client takes: a catalog added through the probe',
      () async {
        final server = await FakeOpdsServer.start((r) {
          final ok =
              r.headers.value(HttpHeaders.authorizationHeader) ==
              'Basic ${base64.encode(utf8.encode('reader:pw'))}';
          if (!ok) {
            r.response.statusCode = HttpStatus.unauthorized;
            r.response.headers.set(
              HttpHeaders.wwwAuthenticateHeader,
              'Basic realm="c"',
            );
            return;
          }
          r.response.headers.contentType = ContentType.parse(
            'application/atom+xml',
          );
          r.response.write(_feed);
        });
        addTearDown(server.close);
        final result = await service.probe(
          '${server.url('/opds')}',
          user: 'reader',
          password: 'pw',
        );
        final catalog = await service.add(
          result as CatalogFound,
          password: 'pw',
        );
        final access = await service.access(catalog);
        expect(access.credentials!.basicHeader, contains('Basic '));
        expect(catalog.name, 'calibre-web');
      },
    );
  });

  group('accountChanges', () {
    late List<String> told;

    setUp(() {
      told = [];
      service.accountChanges.listen(told.add);
    });

    test('tell the catalog whose address, user, password or certificate '
        'changed', () async {
      final catalog = await service.add(
        _found('https://books.example.org/opds', user: 'reader'),
        password: 'one',
      );
      expect(told, isEmpty, reason: 'a new catalog has no old account');

      await service.update(catalog.id, password: 'two');
      await service.update(catalog.id, trustedFingerprint: 'AB:CD');
      await service.update(catalog.id, user: 'other');
      await service.update(catalog.id, url: 'https://books.example.org/new');
      expect(told, List.filled(4, catalog.id));
    });

    test('do not tell a rename', () async {
      final catalog = await service.add(
        _found('https://books.example.org/opds'),
      );
      await service.update(catalog.id, name: 'Home');
      expect(told, isEmpty);
    });

    test(
      'tell a removal, and nothing of a catalog that is not there',
      () async {
        final catalog = await service.add(
          _found('https://books.example.org/opds'),
        );
        await service.remove(catalog.id);
        expect(told, [catalog.id]);
        told.clear();
        await service.update('missing', password: 'x');
        expect(told, isEmpty);
      },
    );

    test('end with the service', () async {
      var done = false;
      service.accountChanges.listen(null, onDone: () => done = true);
      service.close();
      await Future<void>.delayed(Duration.zero);
      expect(done, isTrue);
    });
  });
}
