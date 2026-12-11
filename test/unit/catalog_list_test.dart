import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_id.dart';
import 'package:niman/src/opds/catalog/catalog_list.dart';
import 'package:niman/src/sync/state_merge.dart';

const _web = Catalog(
  id: 'aaaa000000000001',
  name: 'calibre-web',
  url: 'https://books.example.org/opds',
  user: 'reader',
);
const _komga = Catalog(
  id: 'bbbb000000000002',
  name: 'Komga',
  url: 'http://nas.home:25600/opds/v1.2/catalog',
);

void main() {
  group('Catalog', () {
    test('reads its fields, trimmed, and keeps what it does not know', () {
      final catalog = Catalog.fromJson('x1', {
        'name': '  Library  ',
        'url': ' https://a.example/opds ',
        'user': ' me ',
        'futureField': {'a': 1},
      })!;
      expect(catalog.id, 'x1');
      expect(catalog.name, 'Library');
      expect(catalog.url, 'https://a.example/opds');
      expect(catalog.user, 'me');
      expect(catalog.toJson(), {
        'name': 'Library',
        'url': 'https://a.example/opds',
        'user': 'me',
        'futureField': {'a': 1},
      });
    });

    test('a missing name is the host, a missing user is none', () {
      final catalog = Catalog.fromJson('x1', {'url': 'http://nas:8080/o'})!;
      expect(catalog.name, 'nas');
      expect(catalog.user, '');
      expect(catalog.toJson().containsKey('user'), isFalse);
    });

    test('what is not a web address is not a catalog', () {
      for (final junk in <Object?>[
        null,
        'a string',
        <Object?>[],
        <String, Object?>{},
        {'url': 7},
        {'url': 'ftp://host/opds'},
        {'url': 'not a url'},
        {'url': '/relative/path'},
      ]) {
        expect(Catalog.fromJson('x1', junk), isNull, reason: '$junk');
      }
      expect(Catalog.fromJson('', {'url': 'https://a.example/'}), isNull);
    });

    test('the origin is the scheme, host and port the password is for', () {
      expect(_web.origin, 'https://books.example.org');
      expect(_komga.origin, 'http://nas.home:25600');
      expect(
        Catalog.originOf(Uri.parse('HTTPS://Books.Example.org:443/x')),
        'https://books.example.org',
      );
      expect(Catalog.originOf(Uri.parse('https://h:8443/x')), 'https://h:8443');
    });

    test('its description leaves the address and the account out', () {
      expect('$_web', isNot(contains('example.org')));
      expect('$_web', isNot(contains('reader')));
    });
  });

  group('CatalogList', () {
    test('round trips in order, with the unknown fields and entries', () {
      final json = {
        _web.id: _web.toJson(),
        'junk': 'not a catalog',
        _komga.id: {..._komga.toJson(), 'later': true},
        'empty': <String, Object?>{},
      };
      final list = CatalogList.fromJson(json);
      expect(list.items.map((c) => c.id), [_web.id, _komga.id]);
      expect(list.unreadable.keys, ['junk', 'empty']);
      final written = list.toJson();
      expect(
        jsonEncode(written),
        jsonEncode({
          _web.id: _web.toJson(),
          _komga.id: {..._komga.toJson(), 'later': true},
          'junk': 'not a catalog',
          'empty': <String, Object?>{},
        }),
      );
      expect(CatalogList.fromJson(written), list);
    });

    test('anything but an object is no catalogs', () {
      for (final value in <Object?>[
        null,
        3,
        'x',
        <Object?>[_web.toJson()],
      ]) {
        expect(CatalogList.fromJson(value).isEmpty, isTrue);
      }
    });

    test('put adds at the end or replaces in place; removed drops one', () {
      var list = const CatalogList().put(_web).put(_komga);
      expect(list.items, [_web, _komga]);
      list = list.put(_web.copyWith(name: 'renamed'));
      expect(list.items.map((c) => c.name), ['renamed', 'Komga']);
      expect(list.byId(_komga.id), _komga);
      expect(list.byId('nope'), isNull);
      list = list.removed(_web.id);
      expect(list.items, [_komga]);
      expect(identical(list.removed('nope'), list), isTrue);
      expect(
        list.changed(_komga.id, (c) => c.copyWith(user: 'u')).items.single.user,
        'u',
      );
      expect(identical(list.changed('nope', (c) => c), list), isTrue);
    });

    test('order is part of equality', () {
      final a = const CatalogList().put(_web).put(_komga);
      final b = const CatalogList().put(_komga).put(_web);
      expect(a, isNot(b));
      expect(a, const CatalogList().put(_web).put(_komga));
    });
  });

  test('new ids are 16 hex digits and do not repeat', () {
    final ids = {for (var i = 0; i < 200; i++) newCatalogId()};
    expect(ids, hasLength(200));
    for (final id in ids) {
      expect(id, matches(RegExp(r'^[0-9a-f]{16}$')));
    }
    expect(newCatalogId(Random(1)), newCatalogId(Random(1)));
  });

  group('in the library settings', () {
    late Directory lib;
    late LibraryConfigStore store;

    setUp(() async {
      lib = await Directory.current.createTemp('niman_catalogs_');
      store = LibraryConfigStore(lib.path);
    });

    tearDown(() => lib.delete(recursive: true));

    test('no catalogs write no key, so the file stays as it was', () async {
      await store.write(LibraryConfig.defaults);
      expect(store.file.readAsStringSync(), isNot(contains('catalogs')));
      expect((await store.read()).catalogs.isEmpty, isTrue);
    });

    test(
      'catalogs round trip through settings.json, no password in it',
      () async {
        final config = LibraryConfig.defaults.copyWith(
          catalogs: const CatalogList().put(_web).put(_komga),
        );
        expect(await store.write(config), isTrue);
        final text = store.file.readAsStringSync();
        expect(text, contains('"catalogs"'));
        expect(text, contains('"reader"'));
        expect(text, isNot(contains('password')));
        expect(text, isNot(contains('fingerprint')));
        final read = await store.read();
        expect(read, config);
        expect(read.catalogs.items, [_web, _komga]);
        // Written again as it was read: nothing to rewrite.
        expect(await store.write(read), isFalse);
      },
    );

    test('a hand-edited file loses nothing of what it cannot read', () async {
      await store.file.parent.create(recursive: true);
      store.file.writeAsStringSync(
        jsonEncode({
          'catalogs': {
            _web.id: _web.toJson(),
            'broken': {'name': 'no address'},
            'odd': 12,
          },
          'futureSetting': 1,
        }),
      );
      final read = await store.read();
      expect(read.catalogs.items, [_web]);
      await store.write(read.copyWith(trashEnabled: false));
      final file =
          jsonDecode(store.file.readAsStringSync()) as Map<String, Object?>;
      expect(file['catalogs'], {
        _web.id: _web.toJson(),
        'broken': {'name': 'no address'},
        'odd': 12,
      });
      expect(file['futureSetting'], 1);
    });

    test('a catalogs key that is not an object is read as none', () async {
      await store.file.parent.create(recursive: true);
      store.file.writeAsStringSync('{"catalogs": ["x"]}');
      final read = await store.read();
      expect(read.catalogs.isEmpty, isTrue);
      expect(read.extra.containsKey('catalogs'), isFalse);
    });

    test('catalogs are a library key: the device store never holds them', () {
      expect(LibraryConfig.deviceKeys, isNot(contains('catalogs')));
      final config = LibraryConfig.defaults.copyWith(
        catalogs: const CatalogList().put(_web),
      );
      expect(config.libraryJsonMap(), contains('catalogs'));
      expect(config.deviceJsonMap(), isNot(contains('catalogs')));
    });
  });

  group('merged by the sync', () {
    String json(Object? catalogs, [Map<String, Object?> more = const {}]) =>
        jsonEncode({'trashEnabled': true, ...more, 'catalogs': ?catalogs});

    Map<String, Object?>? merge(
      Object? base,
      Object? local,
      Object? remote, {
      bool localNewer = true,
    }) {
      final text = mergeSettingsJson(
        base: json(base),
        local: json(local),
        remote: json(remote),
        localNewer: localNewer,
      );
      if (text == null) return null;
      final merged = jsonDecode(text) as Map<String, Object?>;
      return (merged['catalogs'] as Map?)?.cast<String, Object?>() ?? {};
    }

    Map<String, Object?> entry(String name, [String user = '']) => {
      'name': name,
      'url': 'https://h/$name',
      'user': ?(user.isEmpty ? null : user),
    };

    test('a catalog added on each device is on both', () {
      final merged = merge(
        {'a': entry('a')},
        {'a': entry('a'), 'b': entry('b')},
        {'a': entry('a'), 'c': entry('c')},
      );
      expect(merged!.keys, ['a', 'b', 'c']);
    });

    test('a rename on one and a new user on the other both land', () {
      final merged = merge(
        {'a': entry('a')},
        {'a': entry('A')..['url'] = 'https://h/a'},
        {
          'a': {...entry('a'), 'user': 'me'},
        },
        localNewer: false,
      );
      expect(merged!['a'], {'name': 'A', 'url': 'https://h/a', 'user': 'me'});
    });

    test('the same field changed on both takes the newer file', () {
      final base = {'a': entry('a')};
      final local = {'a': entry('x')};
      final remote = {'a': entry('y')};
      expect((merge(base, local, remote)!['a']! as Map)['name'], 'x');
      expect(
        (merge(base, local, remote, localNewer: false)!['a']! as Map)['name'],
        'y',
      );
    });

    test('a catalog removed on one side and untouched on the other goes', () {
      final merged = merge(
        {'a': entry('a'), 'b': entry('b')},
        {'b': entry('b')},
        {'a': entry('a'), 'b': entry('b'), 'c': entry('c')},
      );
      expect(merged!.keys, ['b', 'c']);
    });

    test('all of them removed on one side is a side with none', () {
      final base = {'a': entry('a')};
      expect(merge(base, null, base), isEmpty);
      expect(merge(base, base, null), isEmpty);
      expect(merge(null, {'a': entry('a')}, null), {'a': entry('a')});
    });

    test('a catalogs value that is not an object is merged as any key', () {
      final text = mergeSettingsJson(
        base: json(null),
        local: json('junk'),
        remote: json(null),
        localNewer: false,
      );
      expect((jsonDecode(text!) as Map)['catalogs'], 'junk');
    });
  });
}
