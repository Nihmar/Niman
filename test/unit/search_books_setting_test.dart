// The library's `searchBooks` switch (#1510): off by default, kept in the
// library's own settings file, and an observable value that follows the file,
// so a switch a sync brings from another device is heard here. What the books'
// reading is asked is known only from a file that was read: a missing,
// unreadable or invalid one is the defaults standing in, and says nothing.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/books_switch.dart';
import 'package:niman/src/core/settings/device_settings_store.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:path/path.dart' as p;

/// A device store whose read waits for the test.
final class _SlowDevice implements DeviceSettingsStore {
  final Completer<void> gate = Completer<void>();

  @override
  Future<Map<String, Object?>?> read(String libraryPath) async {
    await gate.future;
    return const {};
  }

  @override
  Future<void> write(String libraryPath, Map<String, Object?> settings) async {}

  @override
  Future<void> remove(String libraryPath) async {}
}

void main() {
  late Directory lib;

  setUp(() => lib = Directory.systemTemp.createTempSync('niman_books_cfg_'));
  tearDown(() => lib.deleteSync(recursive: true));

  File settingsFile([Directory? in_]) =>
      File(p.join((in_ ?? lib).path, '.niman', 'settings.json'));

  void write(String text, [Directory? in_]) => settingsFile(in_)
    ..createSync(recursive: true)
    ..writeAsStringSync(text);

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
    write('{"searchBooks": false}');
    final repo = LibraryConfigRepo(lib.path);
    final seen = <BooksSwitch>[];
    repo.searchBooks.addListener(() => seen.add(repo.searchBooks.value));
    // Not known before the file is read.
    expect(repo.searchBooks.value, BooksSwitch.held);
    await repo.config;
    expect(repo.searchBooks.value, BooksSwitch.off);
    await repo.update((c) => c.copyWith(searchBooks: true));
    expect(repo.searchBooks.value, BooksSwitch.on);
    // Another device's switch arrives with the file, and the repo reloads.
    final json =
        jsonDecode(settingsFile().readAsStringSync()) as Map<String, Object?>;
    settingsFile().writeAsStringSync(
      jsonEncode({...json, 'searchBooks': false}),
    );
    await repo.reload();
    expect(repo.searchBooks.value, BooksSwitch.off);
    expect(seen, [BooksSwitch.off, BooksSwitch.on, BooksSwitch.off]);
  });

  test('a file that cannot be read is not an off: the reading is held, not '
      'ended', () async {
    for (final broken in [null, '', '[1, 2]', '{"searchBooks": tru']) {
      final dir = Directory.systemTemp.createTempSync('niman_books_bad_');
      addTearDown(() => dir.deleteSync(recursive: true));
      if (broken != null) write(broken, dir);
      final repo = LibraryConfigRepo(dir.path);
      await repo.config;
      expect(
        repo.searchBooks.value,
        BooksSwitch.held,
        reason: 'the file is ${broken ?? 'missing'}',
      );
    }
  });

  test('a switch that was on, then a file that goes unreadable under a '
      'reload, is held and not off', () async {
    write('{"searchBooks": true}');
    final repo = LibraryConfigRepo(lib.path);
    await repo.config;
    expect(repo.searchBooks.value, BooksSwitch.on);
    // A sync that rewrites the file: for a moment it is not valid.
    write('{"searchBooks": tr');
    await repo.reload();
    expect(repo.searchBooks.value, BooksSwitch.held);
    write('{"searchBooks": true}');
    await repo.reload();
    expect(repo.searchBooks.value, BooksSwitch.on);
  });

  test('the notifier a closed library shared is not moved by a read of it '
      'that lands late', () async {
    final shared = ValueNotifier(BooksSwitch.held);
    write('{"searchBooks": false}');
    final slow = _SlowDevice();
    final closed = LibraryConfigRepo(
      lib.path,
      device: slow,
      searchBooks: shared,
    );
    final late = closed.config;
    // The library is closed and another one is opened on the same notifier.
    closed.detach();
    final other = Directory.systemTemp.createTempSync('niman_books_other_');
    addTearDown(() => other.deleteSync(recursive: true));
    write('{"searchBooks": true}', other);
    final open = LibraryConfigRepo(other.path, searchBooks: shared);
    await open.config;
    expect(shared.value, BooksSwitch.on);
    slow.gate.complete();
    await late;
    expect(shared.value, BooksSwitch.on);
  });

  test('with Search itself switched off nothing is read, and the switch is '
      'kept', () async {
    final repo = LibraryConfigRepo(lib.path);
    await repo.update(
      (c) => c.copyWith(
        searchBooks: true,
        features: c.features.withSwitch(LibraryFeature.search, on: false),
      ),
    );
    expect(repo.searchBooks.value, BooksSwitch.held);
    expect((await repo.config).searchBooks, isTrue);
    await repo.update(
      (c) => c.copyWith(
        features: c.features.withSwitch(LibraryFeature.search, on: true),
      ),
    );
    expect(repo.searchBooks.value, BooksSwitch.on);
  });

  test('an edit of another setting over a file that could not be read does '
      'not turn the switch off: only an edit of the switch does', () async {
    write('{"searchBooks": tru');
    final repo = LibraryConfigRepo(lib.path);
    await repo.config;
    expect(repo.searchBooks.value, BooksSwitch.held);
    // The defaults are written over the unreadable file, `searchBooks: false`
    // among them: that is not an off the user chose.
    await repo.update((c) => c.copyWith(linkPreview: false));
    expect(
      jsonDecode(settingsFile().readAsStringSync()),
      containsPair('searchBooks', false),
    );
    expect(repo.searchBooks.value, BooksSwitch.held);
    // Read again, the file says off and still means nothing here.
    await repo.reload();
    expect(repo.searchBooks.value, BooksSwitch.held);
    // The user switches it on, and off: those are theirs.
    await repo.update((c) => c.copyWith(searchBooks: true));
    expect(repo.searchBooks.value, BooksSwitch.on);
    await repo.update((c) => c.copyWith(searchBooks: false));
    expect(repo.searchBooks.value, BooksSwitch.off);
  });

  test('a file that says on ends the doubt', () async {
    write('{"searchBooks": tru');
    final repo = LibraryConfigRepo(lib.path);
    await repo.config;
    await repo.update((c) => c.copyWith(linkPreview: false));
    write('{"searchBooks": true}');
    await repo.reload();
    expect(repo.searchBooks.value, BooksSwitch.on);
    write('{"searchBooks": false}');
    await repo.reload();
    expect(repo.searchBooks.value, BooksSwitch.off);
  });
}
