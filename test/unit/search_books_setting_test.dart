// The library's `searchBooks` switch (#1510): off by default, kept in the
// library's own settings file, and an observable value that follows the file,
// so a switch a sync brings from another device is heard here.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory lib;

  setUp(() => lib = Directory.systemTemp.createTempSync('niman_books_cfg_'));
  tearDown(() => lib.deleteSync(recursive: true));

  File settingsFile() => File(p.join(lib.path, '.niman', 'settings.json'));

  test('is off by default and survives the file', () async {
    expect(LibraryConfig.defaults.searchBooks, isFalse);
    expect(LibraryConfig.fromJsonMap(const {}).searchBooks, isFalse);
    final on = LibraryConfig.defaults.copyWith(searchBooks: true);
    expect(on.toJsonMap()['searchBooks'], isTrue);
    expect(LibraryConfig.fromJsonMap(on.toJsonMap()).searchBooks, isTrue);
    expect(on == LibraryConfig.defaults, isFalse);
    // A value that is no boolean is the default.
    expect(
      LibraryConfig.fromJsonMap(const {'searchBooks': 'yes'}).searchBooks,
      isFalse,
    );
  });

  test('is written to the library file, not kept on the device', () async {
    expect(LibraryConfig.deviceKeys, isNot(contains('searchBooks')));
    final repo = LibraryConfigRepo(lib.path);
    await repo.update((c) => c.copyWith(searchBooks: true));
    final json = jsonDecode(settingsFile().readAsStringSync()) as Map;
    expect(json['searchBooks'], isTrue);
  });

  test('the observable value follows reads, writes and a reload', () async {
    final repo = LibraryConfigRepo(lib.path);
    final seen = <bool>[];
    repo.searchBooks.addListener(() => seen.add(repo.searchBooks.value));
    expect(repo.searchBooks.value, isFalse);
    await repo.config;
    await repo.update((c) => c.copyWith(searchBooks: true));
    expect(repo.searchBooks.value, isTrue);
    // Another device's switch arrives with the file, and the repo reloads.
    final file = settingsFile();
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    file.writeAsStringSync(jsonEncode({...json, 'searchBooks': false}));
    await repo.reload();
    expect(repo.searchBooks.value, isFalse);
    expect(seen, [true, false]);
  });

  test('a library whose file says nothing reads it as off', () async {
    settingsFile()
      ..createSync(recursive: true)
      ..writeAsStringSync('{"trashEnabled": true}');
    final repo = LibraryConfigRepo(lib.path);
    expect((await repo.config).searchBooks, isFalse);
    expect(repo.searchBooks.value, isFalse);
  });

  test('with Search itself switched off nothing is read', () async {
    final repo = LibraryConfigRepo(lib.path);
    await repo.update(
      (c) => c.copyWith(
        searchBooks: true,
        features: c.features.withSwitch(LibraryFeature.search, on: false),
      ),
    );
    expect(repo.searchBooks.value, isFalse);
    // The switch itself is kept, and reads again when Search comes back.
    expect((await repo.config).searchBooks, isTrue);
    await repo.update(
      (c) => c.copyWith(
        features: c.features.withSwitch(LibraryFeature.search, on: true),
      ),
    );
    expect(repo.searchBooks.value, isTrue);
  });
}
