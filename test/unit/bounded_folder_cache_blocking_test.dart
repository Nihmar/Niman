// The walks of a bounded cache's folder (#1526), which others change while
// they go: a file or the folder itself that went after it was seen.
// On a Mac: a folder walked while it changes lists differently.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/bounded_folder_cache_blocking.dart';
import 'package:path/path.dart' as p;

/// A folder whose listing runs a callback before it is answered: what another
/// hand does between the listing and the look at each file.
final class _Folder implements Directory {
  new(this._real, this._listed);

  final Directory _real;
  final void Function() _listed;

  @override
  String get path => _real.path;

  @override
  bool existsSync() => _real.existsSync();

  @override
  List<FileSystemEntity> listSync({
    bool recursive = false,
    bool followLinks = true,
  }) {
    final entries = _real.listSync(
      recursive: recursive,
      followLinks: followLinks,
    );
    _listed();
    return entries;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('niman_bounded_'));
  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  File file(String name) => File(p.join(root.path, name));

  void write(String name, int size, int day) => file(name)
    ..writeAsBytesSync(List.filled(size, 0))
    ..setLastModifiedSync(DateTime(2026, 1, day));

  /// Runs [walk] with `a.1` deleted once the folder was listed.
  T losing<T>(T Function() walk) => IOOverrides.runZoned(
    walk,
    createDirectory: (path) => _Folder(
      Zone.root.run(() => Directory(path)),
      () => file('a.1').deleteSync(),
    ),
  );

  setUp(() {
    write('a.1', 10, 1);
    write('a.2', 20, 2);
    write('b.1', 40, 3);
  });

  test('a file gone since the listing is not counted', () {
    expect(folderSize(root.path), 70);
    expect(losing(() => folderSize(root.path)), 60);
  });

  test('a trim goes on without it, the oldest first', () {
    expect(losing(() => trimFolder(root.path, 45)), 40);
    expect(file('a.2').existsSync(), isFalse);
    expect(file('b.1').existsSync(), isTrue);
  });

  test('dropping by prefix goes on without it', () {
    expect(losing(() => removePrefixed(root.path, 'a.')), 20);
    expect(namesWithPrefix(root.path, ''), ['b.1']);
  });

  test('a folder that is not there holds nothing', () {
    root.deleteSync(recursive: true);
    expect(folderSize(root.path), 0);
    expect(trimFolder(root.path, 0), 0);
    expect(namesWithPrefix(root.path, 'a'), isEmpty);
    expect(removePrefixed(root.path, 'a'), 0);
  });
}
