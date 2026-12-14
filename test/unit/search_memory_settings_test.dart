// Where the saved and the recent searches live (#1462): the saved ones in the
// library's `.niman/settings.json`, so they travel with it, the recent ones in
// the device's own store; and what a write leaves of the rest of the file.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/device_settings_store.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/search/saved_search.dart';
import 'package:niman/src/search/search_lists.dart';

void main() {
  late Directory lib;
  late MemoryDeviceSettingsStore device;
  late LibraryConfigRepo repo;
  late File file;

  Map<String, Object?> fileJson() =>
      (jsonDecode(file.readAsStringSync()) as Map).cast<String, Object?>();

  setUp(() async {
    lib = await Directory.current.createTemp('niman_search_memory_');
    device = MemoryDeviceSettingsStore();
    repo = LibraryConfigRepo(lib.path, device: device);
    file = LibraryConfigStore(lib.path).file;
  });

  tearDown(() async {
    await lib.delete(recursive: true);
  });

  test('a library that never saves a search has no key for it', () async {
    await repo.update((c) => c.copyWith(historyVersions: 4));
    expect(fileJson().containsKey('savedSearches'), isFalse);
    expect(fileJson().containsKey('recentSearches'), isFalse);
  });

  test('the saved searches are in the library file, in order', () async {
    await repo.update(
      (c) => c.copyWith(
        savedSearches: withSaved(
          withSaved(c.savedSearches, 'in:Projects #work'),
          'budget',
        ),
      ),
    );
    expect(fileJson()['savedSearches'], [
      {'query': 'in:Projects #work'},
      {'query': 'budget'},
    ]);
    // Another device opening the folder reads them.
    final other = LibraryConfigRepo(
      lib.path,
      device: MemoryDeviceSettingsStore(),
    );
    expect(
      [for (final search in (await other.config).savedSearches) search.query],
      ['in:Projects #work', 'budget'],
    );
  });

  test("the recent searches are the device's, never the file's", () async {
    await repo.update(
      (c) => c.copyWith(recentSearches: withRecent(c.recentSearches, 'milk')),
    );
    expect(fileJson().containsKey('recentSearches'), isFalse);
    expect((await device.read(lib.path))!['recentSearches'], ['milk']);
    final again = LibraryConfigRepo(lib.path, device: device);
    expect((await again.config).recentSearches, ['milk']);
    // A device that never searched here starts with none.
    final other = LibraryConfigRepo(
      lib.path,
      device: MemoryDeviceSettingsStore(),
    );
    expect((await other.config).recentSearches, isEmpty);
  });

  test('a recent search written does not touch the library file', () async {
    await repo.update((c) => c.copyWith(historyVersions: 4));
    final before = file.readAsStringSync();
    var written = 0;
    repo.onWritten = () => written++;
    await repo.update(
      (c) => c.copyWith(recentSearches: withRecent(c.recentSearches, 'milk')),
    );
    expect(file.readAsStringSync(), before);
    expect(written, 0);
  });

  test('keys the file has that this build does not know survive', () async {
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      jsonEncode({
        'futureSetting': {'a': 1},
        'savedSearches': [
          {'query': 'a b', 'name': 'AB', 'colour': 'red'},
          {
            'query': 'c d',
            'sharedWith': ['x'],
          },
        ],
      }),
    );
    final fresh = LibraryConfigRepo(lib.path, device: device);
    await fresh.update(
      (c) =>
          c.copyWith(savedSearches: renamedSaved(c.savedSearches, 'c d', 'CD')),
    );
    final json = fileJson();
    expect(json['futureSetting'], {'a': 1});
    expect(json['savedSearches'], [
      {'query': 'a b', 'name': 'AB', 'colour': 'red'},
      {
        'query': 'c d',
        'name': 'CD',
        'sharedWith': ['x'],
      },
    ]);
  });

  test('a change is made on the list the file holds when it is made', () async {
    await repo.update((c) => c.copyWith(savedSearches: withSaved([], 'mine')));
    // A sync brings the file of another device, with a search of its own.
    file.writeAsStringSync(
      jsonEncode({
        'savedSearches': [
          {'query': 'mine'},
          {'query': 'theirs'},
        ],
      }),
    );
    await repo.reload();
    await repo.update(
      (c) => c.copyWith(savedSearches: withSaved(c.savedSearches, 'newer')),
    );
    expect(
      [
        for (final entry in fileJson()['savedSearches']! as List)
          (entry as Map)['query'],
      ],
      ['mine', 'theirs', 'newer'],
    );
  });

  test('a malformed list is no searches, and is not an error', () async {
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(jsonEncode({'savedSearches': 'oops'}));
    expect((await repo.config).savedSearches, isEmpty);
    expect((await repo.config).recentSearches, isEmpty);
  });

  test('equal searches make equal configs', () {
    const a = LibraryConfig.defaults;
    final b = a.copyWith(savedSearches: [const SavedSearch('x')]);
    expect(a == b, isFalse);
    expect(b == a.copyWith(savedSearches: [const SavedSearch('x')]), isTrue);
    expect(a == a.copyWith(recentSearches: ['x']), isFalse);
  });
}
