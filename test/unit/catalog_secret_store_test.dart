import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/opds/catalog/catalog_secret.dart';
import 'package:niman/src/opds/catalog/catalog_secret_store.dart';
import 'package:path/path.dart' as p;

/// The Mac Keychain of a build without the `keychain-access-groups`
/// entitlement (#1244), as `sync_secrets_test.dart` simulates it: the data
/// protection keychain refuses writes with `errSecMissingEntitlement` and
/// finds nothing, the login keychain keeps the entry.
final class _Keychain extends FlutterSecureStoragePlatform {
  final Map<String, String> values = {};

  static bool _dataProtection(Map<String, String> options) =>
      options['usesDataProtectionKeychain'] == 'true';

  static Never _refuse() => throw PlatformException(
    code: 'Unexpected security result code',
    message: 'Code: -34018, Message: A required entitlement is not present.',
    details: -34018,
  );

  @override
  Future<void> write({
    required String key,
    required String value,
    required Map<String, String> options,
  }) async {
    if (_dataProtection(options)) _refuse();
    values[key] = value;
  }

  @override
  Future<String?> read({
    required String key,
    required Map<String, String> options,
  }) async => _dataProtection(options) ? null : values[key];

  @override
  Future<void> delete({
    required String key,
    required Map<String, String> options,
  }) async {
    if (_dataProtection(options)) _refuse();
    values.remove(key);
  }

  @override
  Future<bool> containsKey({
    required String key,
    required Map<String, String> options,
  }) async => values.containsKey(key);

  @override
  Future<Map<String, String>> readAll({
    required Map<String, String> options,
  }) async => values;

  @override
  Future<void> deleteAll({required Map<String, String> options}) async =>
      values.clear();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  final work = p.join('libraries', 'Work');
  const secret = CatalogSecret(
    origin: 'https://books.example.org',
    password: 'pa55-word',
    trustedFingerprint: 'AB:CD:EF',
  );

  test('one entry per library and catalog, as JSON', () async {
    final store = SecureCatalogSecretStore();
    await store.write('$work${p.separator}', 'cat1', secret);
    await store.write(work, 'cat2', const CatalogSecret(origin: 'http://nas'));
    expect(await store.read(work, 'cat1'), secret);
    expect(await store.read(work, 'cat3'), isNull);
    expect(await store.read(p.join('libraries', 'Home'), 'cat1'), isNull);

    expect(SecureCatalogSecretStore.keyOf(work, 'cat1'), 'opds.$work.cat1');
    const storage = FlutterSecureStorage();
    expect(
      await storage.read(key: 'opds.$work.cat1'),
      '{"origin":"https://books.example.org","password":"pa55-word",'
      '"fingerprint":"AB:CD:EF"}',
    );
    // Only what there is is written.
    expect(
      await storage.read(key: 'opds.$work.cat2'),
      '{"origin":"http://nas"}',
    );
  });

  test('replaced, deleted, and deleted again without a fuss', () async {
    final store = SecureCatalogSecretStore();
    await store.write(work, 'cat1', secret);
    const next = CatalogSecret(origin: 'https://other', password: 'changed');
    await store.write(work, 'cat1', next);
    expect(await store.read(work, 'cat1'), next);
    await store.delete(work, 'cat1');
    expect(await store.read(work, 'cat1'), isNull);
    await store.delete(work, 'cat1');
  });

  test('a value that is not a secret reads as none', () async {
    const storage = FlutterSecureStorage();
    final store = SecureCatalogSecretStore();
    for (final junk in ['not json', '[1]', '{}', '{"origin": 5}']) {
      await storage.write(key: 'opds.$work.cat1', value: junk);
      expect(await store.read(work, 'cat1'), isNull, reason: junk);
    }
  });

  test('no password or fingerprint reaches the log or a description', () async {
    AppLog.clear();
    final store = SecureCatalogSecretStore();
    await store.write(work, 'cat1', secret);
    await store.read(work, 'cat1');
    await store.delete(work, 'cat1');
    final log = AppLog.dump();
    expect(log, contains('cat1'));
    expect(log, isNot(contains('pa55-word')));
    expect(log, isNot(contains('AB:CD:EF')));
    expect('$secret', isNot(contains('pa55-word')));
    expect('$secret', isNot(contains('AB:CD:EF')));
  });

  test('an empty password is kept, and is not no password', () async {
    final store = SecureCatalogSecretStore();
    const blank = CatalogSecret(
      origin: 'https://books.example.org',
      password: '',
    );
    await store.write(work, 'cat1', blank);
    final read = await store.read(work, 'cat1');
    expect(read!.password, '');
    expect(read.isEmpty, isFalse);
    expect(
      read,
      isNot(const CatalogSecret(origin: 'https://books.example.org')),
    );
  });

  test('a secret with neither is empty', () {
    expect(const CatalogSecret(origin: 'http://nas').isEmpty, isTrue);
    expect(secret.isEmpty, isFalse);
  });

  group('macOS without the keychain entitlement (#1244)', () {
    late _Keychain keychain;

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      FlutterSecureStoragePlatform.instance = keychain = _Keychain();
    });

    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('the login keychain takes, gives and forgets the entry', () async {
      final store = SecureCatalogSecretStore();
      await store.write(work, 'cat1', secret);
      expect(keychain.values.keys, ['opds.$work.cat1']);
      expect(await store.read(work, 'cat1'), secret);
      // A new process: the entry is found in the login keychain.
      expect(await SecureCatalogSecretStore().read(work, 'cat1'), secret);
      await store.delete(work, 'cat1');
      expect(keychain.values, isEmpty);
      expect(await store.read(work, 'cat1'), isNull);
    });
  });
}
